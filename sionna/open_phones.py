"""Open-air phones for one Sionna scene.

Usage: python open_phones.py request.json response.json
request.json: {"scene": "etoile", "count": 300, "seed": 22}

Phones are drawn evenly inside the scene box, 1.5 m above the street.
A roof, a column with a surface underneath, is skipped. A hillside is kept.
A phone under an overhang, or boxed in by walls, is dropped.
"""
import json
import random
import sys

import numpy as np

from link_paths import load_named_scene
from street_column import GROUND_NORMAL, PHONE_ABOVE_STREET, column_surfaces, ray_batch, street_mask

REACH = 80.0
OPEN_M = 20.0
BATCH = 2000


def main():
    request = json.loads(open(sys.argv[1], encoding="utf-8").read())
    scene_name = str(request["scene"])
    count = int(request["count"])
    seed = int(request["seed"])
    scene = load_named_scene(scene_name)
    mi_scene = scene.mi_scene
    box = mi_scene.bbox()
    xmin, xmax = float(box.min.x), float(box.max.x)
    ymin, ymax = float(box.min.y), float(box.max.y)
    z_sky = float(box.max.z) + 1.0
    rng = random.Random(seed)
    kept = []
    tried = 0
    roofs = 0
    missed = 0
    overhead = 0
    boxed = 0
    angles = [(np.cos(step * np.pi / 4.0), np.sin(step * np.pi / 4.0)) for step in range(8)]
    while len(kept) < count and tried < 200000:
        n = min(BATCH, 200000 - tried)
        xs = np.array([xmin + (xmax - xmin) * rng.random() for _ in range(n)])
        ys = np.array([ymin + (ymax - ymin) * rng.random() for _ in range(n)])
        tried += n
        top, second = column_surfaces(mi_scene, xs, ys, z_sky)
        street, roof = street_mask(top, second)
        roofs += int(np.count_nonzero(roof))
        missed += int(np.count_nonzero(~np.isfinite(top)))
        idx = np.flatnonzero(street)
        if idx.size == 0:
            print(f"tried {tried} kept {len(kept)}", flush=True)
            continue
        z_phone = top[idx] + PHONE_ABOVE_STREET
        _, up, _ = ray_batch(mi_scene, xs[idx], ys[idx], z_phone, 0.0, 0.0, 1.0)
        covered = np.isfinite(up)
        overhead += int(np.count_nonzero(covered))
        keep = ~covered
        idx = idx[keep]
        z_phone = z_phone[keep]
        if idx.size == 0:
            print(f"tried {tried} kept {len(kept)}", flush=True)
            continue
        longest = np.zeros(idx.size, dtype=np.float64)
        for dx, dy in angles:
            valid, dist, nz = ray_batch(mi_scene, xs[idx], ys[idx], z_phone, dx, dy, 0.0)
            slope = valid & (np.abs(nz) >= GROUND_NORMAL)
            dist = dist.copy()
            dist[slope] = np.inf
            free = np.minimum(dist, REACH)
            longest = np.maximum(longest, free)
        roomy = longest >= OPEN_M
        boxed += int(np.count_nonzero(~roomy))
        for x, y, z in zip(xs[idx][roomy], ys[idx][roomy], z_phone[roomy]):
            kept.append({"east": float(x), "north": float(y), "height": float(z)})
            if len(kept) >= count:
                break
        print(f"tried {tried} kept {len(kept)}", flush=True)
    if len(kept) < count:
        raise RuntimeError(f"Found {len(kept)} open-air phones in {scene_name}. Asked for {count}.")
    out = {
        "scene": scene_name,
        "seed": seed,
        "phone_above_street": PHONE_ABOVE_STREET,
        "tried": tried,
        "rejected_roof": roofs,
        "rejected_no_street": missed,
        "rejected_overhead": overhead,
        "rejected_boxed_in": boxed,
        "phones": kept[:count],
    }
    with open(sys.argv[2], "w", encoding="utf-8") as handle:
        json.dump(out, handle)
    print(f"DONE kept {count} tried {tried}", flush=True)


if __name__ == "__main__":
    main()
