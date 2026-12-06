"""Rogue towers on the street of one Sionna scene.

Usage: python place_rogues.py request.json response.json
request.json: scene, tower [east, north, height], count, seed,
bounds [xmin, ymin, zmin, xmax, ymax, zmax].

count towers are drawn, plus one left out. Each of those sites is a street
column, more than 50 m from the legitimate tower and from the other sites.
Every rogue antenna, including the neighbor and the left-out tower, is at
the legitimate tower's own antenna height. A column whose street is within
0.3 m of that height is skipped.

One more street site is added to the trained set. It sits 200 to 400 m
from the tower.
"""
import json
import random
import sys

import numpy as np

from link_paths import load_named_scene
from street_column import column_surfaces, street_mask, surface_under

SEPARATION = 50.0


def main():
    request = json.loads(open(sys.argv[1], encoding="utf-8").read())
    scene_name = str(request["scene"])
    tower = [float(v) for v in request["tower"]]
    count = int(request["count"])
    seed = int(request["seed"])
    bounds = [float(v) for v in request["bounds"]]
    xmin, ymin, xmax, ymax = bounds[0], bounds[1], bounds[3], bounds[4]
    scene = load_named_scene(scene_name)
    mi_scene = scene.mi_scene
    box = mi_scene.bbox()
    z_sky = float(box.max.z) + 1.0
    under = surface_under(mi_scene, tower[0], tower[1], tower[2])
    if under is None:
        raise RuntimeError("No surface under the legitimate tower.")
    mast = tower[2] - under
    if mast < 0.3:
        raise RuntimeError(
            f"The legitimate tower is {mast:.2f} m above the surface under it. "
            "Raise that tower before training rogues."
        )
    rng = random.Random(seed)
    kept = []
    blocked = [(tower[0], tower[1])]
    tried = 0
    roofs = 0
    while len(kept) < count + 1 and tried < 100000:
        n = min(2000, 100000 - tried)
        xs = np.array([xmin + (xmax - xmin) * rng.random() for _ in range(n)])
        ys = np.array([ymin + (ymax - ymin) * rng.random() for _ in range(n)])
        tried += n
        top, second = column_surfaces(mi_scene, xs, ys, z_sky)
        street, roof = street_mask(top, second)
        roofs += int(np.count_nonzero(roof))
        for x, y, z, ok in zip(xs, ys, top, street):
            if not ok:
                continue
            if any((x - bx) ** 2 + (y - by) ** 2 <= SEPARATION ** 2 for bx, by in blocked):
                continue
            if tower[2] < float(z) + 0.3:
                continue
            kept.append({
                "east": float(x),
                "north": float(y),
                "height": float(tower[2]),
                "street": float(z),
            })
            blocked.append((float(x), float(y)))
            if len(kept) >= count + 1:
                break
        print(f"tried {tried} kept {len(kept)}", flush=True)
    if len(kept) < count + 1:
        raise RuntimeError(
            f"The scene box could not hold {count + 1} rogue towers 50 m apart on the street."
        )
    neighbor = place_neighbor(
        mi_scene, tower, blocked, (xmin, ymin, xmax, ymax), z_sky, rng
    )
    out = {
        "scene": scene_name,
        "seed": seed,
        "mast": float(mast),
        "street_under_tower": float(under),
        "tried": tried,
        "rejected_roof": roofs,
        "sites": kept[:count] + [neighbor],
        "holdout": kept[count],
        "neighbor": neighbor,
    }
    with open(sys.argv[2], "w", encoding="utf-8") as handle:
        json.dump(out, handle)
    print(
        f"DONE mast {mast:.2f} street {under:.2f} kept {count + 1} tried {tried} "
        f"neighbor {neighbor['east']:.2f} {neighbor['north']:.2f} h {neighbor['height']:.2f}",
        flush=True,
    )


def place_neighbor(mi_scene, tower, blocked, box, z_sky, rng):
    """One trained rogue at the tower's own height, 200 to 400 m out."""
    tx, ty, th = tower
    xmin, ymin, xmax, ymax = box
    avoid = [(tx + 100.0, ty + 100.0), (tx + 300.0, ty + 100.0)]
    for _ in range(40000):
        radius = 200.0 + 200.0 * rng.random()
        ang = 2.0 * np.pi * rng.random()
        x = tx + radius * np.cos(ang)
        y = ty + radius * np.sin(ang)
        if x < xmin or x > xmax or y < ymin or y > ymax:
            continue
        if any((x - bx) ** 2 + (y - by) ** 2 <= SEPARATION ** 2 for bx, by in blocked):
            continue
        if any((x - ax) ** 2 + (y - ay) ** 2 <= SEPARATION ** 2 for ax, ay in avoid):
            continue
        top, second = column_surfaces(mi_scene, np.array([x]), np.array([y]), z_sky)
        street, _roof = street_mask(top, second)
        if not bool(street[0]):
            continue
        street_z = float(top[0])
        if th < street_z + 0.3:
            continue
        return {
            "east": float(x),
            "north": float(y),
            "height": float(th),
            "street": street_z,
        }
    raise RuntimeError(
        "No street site 200 to 400 m from the tower could hold a rogue at the tower height."
    )


if __name__ == "__main__":
    main()
