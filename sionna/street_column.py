"""Street columns in a Sionna mesh.

A street or a hillside is one surface. A roof has another surface below it.
The gap that separates those two is 2.5 m.
"""
import mitsuba as mi
import numpy as np

ROOF_GAP = 2.5
PHONE_ABOVE_STREET = 1.5
GROUND_NORMAL = 0.5


def ray_batch(mi_scene, xs, ys, zs, dx, dy, dz):
    n = len(xs)
    ray = mi.Ray3f(
        o=mi.Point3f(mi.Float(xs), mi.Float(ys), mi.Float(zs)),
        d=mi.Vector3f(
            mi.Float(np.full(n, dx)),
            mi.Float(np.full(n, dy)),
            mi.Float(np.full(n, dz)),
        ),
    )
    si = mi_scene.ray_intersect(ray)
    valid = np.array(si.is_valid()).reshape(-1).astype(bool)
    dist = np.array(si.t).reshape(-1).astype(np.float64)
    nz = np.array(si.n.z).reshape(-1).astype(np.float64)
    dist[~valid] = np.inf
    return valid, dist, nz


def column_surfaces(mi_scene, xs, ys, z_sky):
    """Highest surface and the next one down. The next one is NaN on open ground."""
    n = len(xs)
    valid1, dist1, _ = ray_batch(mi_scene, xs, ys, np.full(n, z_sky), 0.0, 0.0, -1.0)
    top = np.full(n, np.nan)
    top[valid1] = z_sky - dist1[valid1]
    z2 = np.full(n, z_sky)
    z2[valid1] = top[valid1] - 0.05
    valid2, dist2, _ = ray_batch(mi_scene, xs, ys, z2, 0.0, 0.0, -1.0)
    second = np.full(n, np.nan)
    both = valid1 & valid2 & np.isfinite(dist2)
    second[both] = z2[both] - dist2[both]
    return top, second


def street_mask(top, second):
    gap = top - second
    roof = np.isfinite(second) & (gap > ROOF_GAP)
    return np.isfinite(top) & ~roof, roof


def surface_under(mi_scene, east, north, height):
    """First surface at or below this point."""
    z0 = float(height) + 1.0
    valid, dist, _ = ray_batch(
        mi_scene,
        np.array([east], dtype=np.float64),
        np.array([north], dtype=np.float64),
        np.array([z0], dtype=np.float64),
        0.0,
        0.0,
        -1.0,
    )
    if not bool(valid[0]) or not np.isfinite(dist[0]):
        return None
    return z0 - float(dist[0])
