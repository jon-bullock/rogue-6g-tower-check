"""Height of the first surface under an east-north point.

The ray starts one meter above the scene's maximum z and goes straight down.
The device height is that surface plus 0.5 m, so the radio sits just above the mesh.
A point with no surface is moved onto one. A scene with no horizontal surface
keeps the radio inside the box at 0.5 m.
"""
import json
import math
import sys

import mitsuba as mi
import numpy as np

from link_paths import SCENES, load_named_scene

CLEARANCE_M = 0.5
DEFAULT_POINTS = [
    [-600, -400],
    [700, -300],
    [-200, 800],
    [700, 300],
    [0, 500],
    [0, -200],
    [0, 0],
    [200, 400],
    [0, -400],
    [150, -250],
    [-100, -500],
    [-200, -400],
    [0, -80],
    [700, 220],
    [0, -600],
]


def surface_z(mi_scene, x, y):
    box = mi_scene.bbox()
    z0 = float(box.max.z) + 1.0
    ray = mi.Ray3f(
        o=mi.Point3f(float(x), float(y), z0),
        d=mi.Vector3f(0.0, 0.0, -1.0),
    )
    si = mi_scene.ray_intersect(ray)
    valid = np.array(si.is_valid()).reshape(-1)
    if valid.size == 0 or not bool(valid[0]):
        return None
    distance = float(np.array(si.t).reshape(-1)[0])
    return z0 - distance


def xy_box(mi_scene):
    box = mi_scene.bbox()
    return float(box.min.x), float(box.min.y), float(box.max.x), float(box.max.y)


def grid_points(bounds, count):
    xmin, ymin, xmax, ymax = bounds
    span_x = xmax - xmin
    span_y = ymax - ymin
    if span_x <= 0 or span_y <= 0:
        return [(xmin, ymin)]
    nx = count
    ny = count
    found = []
    for ix in range(nx):
        for iy in range(ny):
            found.append((
                xmin + (ix + 0.5) * span_x / nx,
                ymin + (iy + 0.5) * span_y / ny,
            ))
    return found


def surface_candidates(mi_scene):
    found = []
    for east, north in grid_points(xy_box(mi_scene), 11):
        hit = surface_z(mi_scene, east, north)
        if hit is not None:
            found.append((east, north, hit + CLEARANCE_M))
    return found


def air_candidates(mi_scene):
    return [(east, north, CLEARANCE_M) for east, north in grid_points(xy_box(mi_scene), 5)]


def angle_diff(left, right):
    gap = (left - right + math.pi) % (2 * math.pi) - math.pi
    return abs(gap)


def choose_site(origin, candidates, used, bounds):
    ox, oy = origin
    origin_angle = math.atan2(ox, oy)
    xmin, ymin, xmax, ymax = bounds
    span = max(xmax - xmin, ymax - ymin, 1.0)
    min_sep = max(0.2, 0.08 * span)
    best = None
    best_key = None
    for site in candidates:
        if used:
            sep = min(math.hypot(site[0] - ux, site[1] - uy) for ux, uy in used)
        else:
            sep = 1.0e9
        key = (0 if sep >= min_sep else 1, angle_diff(math.atan2(site[0], site[1]), origin_angle), -sep)
        if best_key is None or key < best_key:
            best_key = key
            best = site
    if best is not None and len(candidates) > 1:
        candidates.remove(best)
    return best


def place_points(scene_name, points):
    scene = load_named_scene(scene_name)
    mi_scene = scene.mi_scene
    bounds = xy_box(mi_scene)
    unique = []
    unique_at = {}
    for east, north in points:
        key = (round(float(east), 3), round(float(north), 3))
        if key not in unique_at:
            unique_at[key] = len(unique)
            unique.append((float(east), float(north)))
    placed = []
    missing = []
    used = []
    for index, (east, north) in enumerate(unique):
        hit = surface_z(mi_scene, east, north)
        if hit is None:
            placed.append(None)
            missing.append(index)
        else:
            placed.append((east, north, hit + CLEARANCE_M))
            used.append((east, north))
    if missing:
        candidates = surface_candidates(mi_scene)
        if not candidates:
            candidates = air_candidates(mi_scene)
        for index in missing:
            site = choose_site(unique[index], candidates, used, bounds)
            if site is None:
                site = ((bounds[0] + bounds[2]) / 2.0, (bounds[1] + bounds[3]) / 2.0, CLEARANCE_M)
            placed[index] = site
            used.append((site[0], site[1]))
    rows = []
    for east, north in points:
        key = (round(float(east), 3), round(float(north), 3))
        px, py, pz = placed[unique_at[key]]
        rows.append({
            "from_east": float(east),
            "from_north": float(north),
            "east": float(px),
            "north": float(py),
            "height": float(pz),
            "moved": abs(float(px) - float(east)) > 1e-3 or abs(float(py) - float(north)) > 1e-3,
        })
    return rows


def measure(scene_name, points):
    scene = load_named_scene(scene_name)
    mi_scene = scene.mi_scene
    rows = []
    for east, north in points:
        hit = surface_z(mi_scene, east, north)
        if hit is None:
            rows.append({"east": float(east), "north": float(north), "height": 0.0, "hit": False})
        else:
            rows.append({
                "east": float(east),
                "north": float(north),
                "height": float(hit) + CLEARANCE_M,
                "hit": True,
            })
    return rows


def write_catalog(path):
    catalog = {"clearance_m": CLEARANCE_M, "scenes": {}}
    for name in SCENES:
        print(name, flush=True)
        catalog["scenes"][name] = measure(name, DEFAULT_POINTS)
    with open(path, "w", encoding="utf-8") as handle:
        json.dump(catalog, handle)
    print("wrote", path, flush=True)


def main():
    if len(sys.argv) == 3 and sys.argv[1] == "--catalog":
        write_catalog(sys.argv[2])
        return
    with open(sys.argv[1], "r", encoding="utf-8") as handle:
        req = json.load(handle)
    if req.get("place"):
        rows = place_points(str(req["scene"]), req["points"])
    else:
        rows = measure(str(req["scene"]), req["points"])
    with open(sys.argv[2], "w", encoding="utf-8") as handle:
        json.dump({"clearance_m": CLEARANCE_M, "rows": rows}, handle)


if __name__ == "__main__":
    main()
