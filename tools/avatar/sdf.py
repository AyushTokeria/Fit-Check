"""Signed distance helpers and a sparse mesher. Units are metres, Y up, character faces +Z."""
import numpy as np
from scipy.interpolate import PchipInterpolator
from skimage.measure import marching_cubes


def smin(a, b, k):
    h = np.clip(k - np.abs(a - b), 0, None) / k
    return np.minimum(a, b) - h * h * k * 0.25


def smax(a, b, k):
    return -smin(-a, -b, k)


def step(x, lo, hi):
    t = np.clip((x - lo) / (hi - lo), 0, 1)
    return t * t * (3 - 2 * t)


def ellipsoid(p, c, r):
    q = (p - np.asarray(c)) / np.asarray(r)
    k0 = np.linalg.norm(q, axis=1)
    k1 = np.linalg.norm(q / np.asarray(r), axis=1)
    return np.where(k1 > 1e-6, k0 * (k0 - 1) / np.maximum(k1, 1e-6), -min(r))


def capsule(p, a, b, ra, rb):
    a, b = np.asarray(a), np.asarray(b)
    ab = b - a
    t = np.clip((p - a) @ ab / (ab @ ab), 0, 1)
    return np.linalg.norm(p - a - t[:, None] * ab, axis=1) - (ra + (rb - ra) * t)


class Loft:
    """Elliptical tube along an axis. `keys` rows: distance, half-width u, half-depth v, u offset, v offset."""

    def __init__(self, origin, axis, u, keys, power=2.0):
        self.o = np.asarray(origin, float)
        self.a = np.asarray(axis, float) / np.linalg.norm(axis)
        self.u = np.asarray(u, float) / np.linalg.norm(u)
        self.v = np.cross(self.u, self.a)
        keys = np.asarray([list(k) + [0] * (5 - len(k)) for k in keys], float)
        keys = keys[np.argsort(keys[:, 0])]
        self.lo, self.hi = keys[0, 0], keys[-1, 0]
        self.f = PchipInterpolator(keys[:, 0], keys[:, 1:])
        self.n = power

    def __call__(self, p, grow=0.0):
        q = p - self.o
        t = q @ self.a
        ru, rv, cu, cv = self.f(np.clip(t, self.lo, self.hi)).T
        ru, rv = ru + grow, rv + grow
        x, y = np.abs(q @ self.u - cu) / ru, np.abs(q @ self.v - cv) / rv
        radial = ((x**self.n + y**self.n) ** (1 / self.n) - 1) * np.minimum(ru, rv)
        ends = np.abs(t - (self.lo + self.hi) / 2) - (self.hi - self.lo) / 2
        return np.hypot(np.maximum(radial, 0), np.maximum(ends, 0)) + np.minimum(np.maximum(radial, ends), 0)


def only(mask, f, p, far=1.0):
    """Evaluate f where mask holds; elsewhere it is too far away to matter."""
    d = np.full(len(p), far)
    if mask.any():
        d[mask] = f(p[mask])
    return d


def gradient(f, p, e=0.0015):
    g = np.stack([f(p + d) - f(p - d) for d in np.eye(3) * e], 1)
    return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9)


def mesh(f, lo, hi, voxel):
    """Marching cubes that only evaluates blocks near the surface."""
    B = 8
    lo = np.asarray(lo, float)
    nb = np.ceil((np.asarray(hi) - lo) / (voxel * B)).astype(int)
    idx = np.stack(np.meshgrid(*[np.arange(n) for n in nb], indexing="ij"), -1).reshape(-1, 3)
    size = voxel * B
    centre = f(lo + (idx + 0.5) * size)
    vol = np.repeat(np.repeat(np.repeat(centre.reshape(nb), B, 0), B, 1), B, 2).astype(np.float32)
    near = idx[np.abs(centre) < size * 2.0]
    cell = np.stack(np.meshgrid(*[np.arange(B)] * 3, indexing="ij"), -1).reshape(-1, 3)
    for part in np.array_split(near, max(1, len(near) // 800)):
        ijk = (part[:, None] * B + cell[None]).reshape(-1, 3)
        vol[tuple(ijk.T)] = f(lo + ijk * voxel)
    v, t, _, _ = marching_cubes(vol, 0.0)
    return lo + v * voxel, t
