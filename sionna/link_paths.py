"""Paths from Sionna RT for one tower and one phone.

Usage: python link_paths.py request.json response.json
request.json: {"tx": [east, north, up], "rx": [east, north, up], "fc": 3.5e9, "scene": "empty"}
scene is "empty" or a name from sionna.rt.scene, such as "floor_wall".

The request may include "paths": direct, specular, diffuse, refraction,
diffraction, edge diffraction, and max depth. Omitted switches keep the
built-in search: direct path, specular reflection, and diffraction, depth 2.
Delays are flight times. They are not shifted so the first arrival is zero.
"""
import json
import sys

import drjit as dr
import numpy as np
import sionna.rt as rt
from sionna.rt import InteractionType, PlanarArray, PathSolver, Receiver, Transmitter, load_scene

SCENES = (
    "floor_wall",
    "simple_reflector",
    "double_reflector",
    "triple_reflector",
    "simple_wedge",
    "box",
    "box_one_screen",
    "box_two_screens",
    "box_knife",
    "simple_street_canyon",
    "simple_street_canyon_with_cars",
    "etoile",
    "munich",
    "florence",
    "san_francisco",
)


def load_named_scene(name):
    if name in ("", "empty"):
        return load_scene()
    if name not in SCENES:
        raise RuntimeError("Unknown Sionna scene: " + name)
    return load_scene(getattr(rt.scene, name))


def collect_paths(paths):
    valid = np.array(paths.valid).reshape(-1).astype(bool)
    tau = np.array(paths.tau, dtype=float).reshape(-1)
    real, imag = paths.a
    real = np.array(real, dtype=float).reshape(-1)
    imag = np.array(imag, dtype=float).reshape(-1)
    theta = np.array(paths.theta_r, dtype=float).reshape(-1)
    phi = np.array(paths.phi_r, dtype=float).reshape(-1)
    count = valid.size
    if not (tau.size == count and real.size == count and imag.size == count
            and theta.size == count and phi.size == count):
        raise RuntimeError("Sionna path arrays have different lengths.")
    keep = valid & np.isfinite(tau) & np.isfinite(real) & np.isfinite(imag) & (tau >= 0)
    # East component of the unit direction from the phone toward the incoming ray.
    # On a horizontal path this is the sine used by the two-antenna phase step.
    sin_bearing = np.sin(theta) * np.cos(phi)
    north_bearing = np.sin(theta) * np.sin(phi)
    order = np.argsort(tau[keep], kind="mergesort")
    chosen = np.flatnonzero(keep)[order]
    kind_of = kinds_for(paths, count)
    listed = []
    for index in chosen:
        listed.append({
            "tau": float(tau[index]),
            "real": float(real[index]),
            "imag": float(imag[index]),
            "sin_bearing": float(sin_bearing[index]),
            "north_bearing": float(north_bearing[index]),
            "kind": kind_of[int(index)],
        })
    return listed


def kinds_for(paths, count):
    """One label per flattened path: direct, bounce, corner, or arrival."""
    try:
        inter = np.array(paths.interactions)
        tau = np.array(paths.tau)
        if inter.shape[1:] != tau.shape:
            inter = np.reshape(inter, (inter.shape[0],) + tuple(tau.shape))
        flat = np.reshape(inter, (inter.shape[0], -1))
        if flat.shape[1] != count:
            return ["arrival"] * count
        return [path_kind(flat[:, index]) for index in range(count)]
    except Exception:
        return ["arrival"] * count


def path_kind(steps):
    steps = np.asarray(steps).reshape(-1)
    steps = steps[steps != InteractionType.NONE]
    if steps.size == 0:
        return "direct"
    refract = getattr(InteractionType, "REFRACTION", None)
    if refract is not None and np.any(steps == refract):
        return "refract"
    if np.any(steps == InteractionType.DIFFRACTION):
        return "corner"
    if np.any((steps == InteractionType.SPECULAR) | (steps == InteractionType.DIFFUSE)):
        return "bounce"
    return "arrival"


def solver_kwargs(raw):
    """PathSolver switches. Missing keys keep the built-in search."""
    raw = raw or {}

    def flag(name, fallback):
        if name not in raw or raw[name] is None:
            return fallback
        return bool(raw[name])

    depth = raw.get("maxDepth", 2)
    try:
        depth = int(round(float(depth)))
    except (TypeError, ValueError):
        depth = 2
    return {
        "max_depth": min(5, max(0, depth)),
        "los": flag("los", True),
        "specular_reflection": flag("specularReflection", True),
        "diffuse_reflection": flag("diffuseReflection", False),
        "refraction": flag("refraction", False),
        "diffraction": flag("diffraction", True),
        "edge_diffraction": flag("edgeDiffraction", False),
        "seed": 1,
    }


def receiver_chunk(nrx, max_depth):
    """How many phones one PathSolver call can hold.

    The solver builds an index of length max_depth * 1_000_000 * phones.
    At depth 5, 150 phones asks the GPU for a 4 GB block and the allocation fails.
    The ray count stays at the solver default, so a phone matches a one-phone trial.
    """
    depth = max(1, int(max_depth))
    samples = 1_000_000
    # 64 million entries is 256 MB of 32-bit indices.
    limit = 64_000_000
    return max(1, min(int(nrx), limit // (depth * samples)))


def missing_reason(scene_name, options):
    parts = []
    if options["los"]:
        parts.append("the direct path")
    if options["specular_reflection"] or options["diffuse_reflection"]:
        parts.append("the wall bounces")
    if options["refraction"]:
        parts.append("the refracted rays")
    if options["diffraction"] or options["edge_diffraction"]:
        parts.append("the corner bend")
    if not parts:
        detail = "Every path type is off."
    else:
        detail = "Missing: " + ", ".join(parts) + "."
    return "Sionna returned no path for scene " + scene_name + ". " + detail


def batch_kinds(paths, nrx):
    """One kind list per receiver. A missing interaction tensor leaves the caller on arrival."""
    try:
        inter = np.array(paths.interactions)
        if inter.ndim != 4 or inter.shape[1] < nrx:
            return None
        kinds = []
        for index in range(nrx):
            kinds.append([
                path_kind(inter[:, index, 0, path_index])
                for path_index in range(inter.shape[3])
            ])
        return kinds
    except Exception:
        return None


def collect_batch(paths, nrx):
    """One path list per receiver. An empty list means that receiver heard nothing."""
    tau = np.array(paths.tau)[:, 0, :]
    kinds = batch_kinds(paths, nrx)
    real = np.array(paths.a[0])[:, 0, 0, 0, :]
    imag = np.array(paths.a[1])[:, 0, 0, 0, :]
    theta = np.array(paths.theta_r)[:, 0, :]
    phi = np.array(paths.phi_r)[:, 0, :]
    valid = np.array(paths.valid).astype(bool)[:, 0, :]
    listed = []
    for index in range(nrx):
        one = []
        keep = valid[index] & np.isfinite(tau[index]) & (tau[index] >= 0)
        labeled = kinds[index] if kinds is not None else None
        for path_index in np.flatnonzero(keep):
            kind = "arrival"
            if labeled is not None:
                kind = labeled[int(path_index)]
            one.append({
                "tau": float(tau[index, path_index]),
                "real": float(real[index, path_index]),
                "imag": float(imag[index, path_index]),
                "sin_bearing": float(np.sin(theta[index, path_index]) * np.cos(phi[index, path_index])),
                "north_bearing": float(np.sin(theta[index, path_index]) * np.sin(phi[index, path_index])),
                "kind": kind,
            })
        listed.append(one)
    return listed


def main():
    with open(sys.argv[1], "r", encoding="utf-8") as handle:
        req = json.load(handle)
    scene_name = str(req.get("scene", "empty")).strip().lower()
    scene = load_named_scene(scene_name)
    scene.frequency = float(req.get("fc", 3.5e9))
    scene.tx_array = PlanarArray(num_rows=1, num_cols=1, pattern="iso", polarization="V")
    scene.rx_array = PlanarArray(num_rows=1, num_cols=1, pattern="iso", polarization="V")
    options = solver_kwargs(req.get("paths"))
    receivers = req["rx"]
    many = isinstance(receivers, list) and len(receivers) > 0 and isinstance(receivers[0], (list, tuple))
    scene.add(Transmitter("tx", position=[float(v) for v in req["tx"]]))
    if not many:
        scene.add(Receiver("rx", position=[float(v) for v in receivers]))
        paths = PathSolver(deterministic=True)(scene, **options)
        listed = collect_paths(paths)
        if len(listed) == 0:
            raise RuntimeError(missing_reason(scene_name, options))
        payload = {"paths": listed}
    else:
        listed = []
        chunk = receiver_chunk(len(receivers), options["max_depth"])
        for start in range(0, len(receivers), chunk):
            group = receivers[start:start + chunk]
            names = []
            for index, receiver in enumerate(group):
                name = f"rx{start + index}"
                names.append(name)
                scene.add(Receiver(name, position=[float(v) for v in receiver]))
            paths = PathSolver(deterministic=True)(scene, **options)
            listed.extend(collect_batch(paths, len(group)))
            del paths
            scene.remove(names)
            dr.flush_malloc_cache()
        with open(sys.argv[2], "w", encoding="utf-8") as handle:
            for one in listed:
                handle.write(json.dumps(pack_link(one)) + "\n")
        return
    with open(sys.argv[2], "w", encoding="utf-8") as handle:
        json.dump(payload, handle)


def pack_link(one):
    if len(one) == 0:
        return {"n": 0}
    return {
        "n": len(one),
        "tau": [item["tau"] for item in one],
        "real": [item["real"] for item in one],
        "imag": [item["imag"] for item in one],
        "sin_bearing": [item["sin_bearing"] for item in one],
        "north_bearing": [item["north_bearing"] for item in one],
        "kind": [item.get("kind", "arrival") for item in one],
    }


if __name__ == "__main__":
    main()
