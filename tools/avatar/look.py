"""Surface colour as a function of rest position (sRGB 0-1), plus roughness per piece."""
import numpy as np
import design as D
from sdf import step


def mix(a, b, t):
    return a * (1 - t[:, None]) + np.asarray(b) * t[:, None]


def flat(rgb):
    return lambda p, n: np.tile(np.asarray(rgb, float), (len(p), 1))


def blob(p, c, r):
    return np.exp(-(((p - np.asarray(c)) / np.asarray(r)) ** 2).sum(1))


def skin(p, n):
    q = D.fold(p)
    c = flat((0.800, 0.590, 0.460))(p, n)
    warm = (0.800, 0.440, 0.360)
    c = mix(c, warm, 0.34 * blob(q, (0.056, 1.523, 0.085), (0.024, 0.017, 0.05)))
    c = mix(c, warm, 0.26 * blob(q, (0, 1.533, D.NOSE_Z + 0.015), (0.016, 0.012, 0.02)))
    c = mix(c, warm, 0.35 * blob(q, (0.108, 1.55, -0.012), (0.012, 0.03, 0.02)))
    for k in (0.100, 0.135):
        c = mix(c, warm, 0.22 * blob(q, D.hand_point(k, 0.0, 0.0), (0.02, 0.02, 0.06)))
    x = np.abs(p[:, 0])
    line = D.mouth_line(p[:, 0])
    top = line + 0.0088 * np.sqrt(np.clip(1 - (x / 0.0235) ** 2, 0, 1)) - 0.0014 * np.exp(-((x / 0.004) ** 2))
    bottom = line - 0.0108 * np.sqrt(np.clip(1 - (x / 0.0215) ** 2, 0, 1))
    y = p[:, 1]
    lips = step(top - y, -0.0008, 0.0012) * step(y - bottom, -0.0010, 0.0016) * (x < 0.0235) * (p[:, 2] > 0.06)
    c = mix(c, (0.690, 0.370, 0.330), 0.85 * lips)
    seam = np.exp(-(((y - line) / 0.0011) ** 2)) * (x < 0.0245) * (p[:, 2] > 0.06)
    return mix(c, (0.330, 0.140, 0.120), 0.85 * seam)


def eyeball(p, n):
    q = p - D.EYE * np.stack([np.sign(p[:, 0]), np.ones(len(p)), np.ones(len(p))], 1)
    s = np.sign(p[:, 0])
    r = np.hypot(q[:, 0] + 0.0020 * s, (q[:, 1] + 0.0004) * 0.94)
    c = flat((0.945, 0.940, 0.930))(p, n)
    ring = step(r, 0.0045, 0.0132)
    iris = mix(flat((0.420, 0.235, 0.120))(p, n), (0.170, 0.085, 0.045), ring)
    c = np.where((r < 0.0140)[:, None], iris, c)
    c = np.where((r < 0.0068)[:, None], 0.035, c)
    glint = np.hypot(q[:, 0] + 0.0020 * s - 0.0044, q[:, 1] - 0.0056) < 0.0030
    small = np.hypot(q[:, 0] + 0.0020 * s + 0.0045, q[:, 1] + 0.0050) < 0.0014
    return np.where((glint | small)[:, None], 1.0, c)


def hair(p, n):
    x, y, z = p.T
    around = np.arctan2(x - 0.030, z + 0.045)
    radial = np.hypot(x - 0.030, z + 0.045)
    strand = 0.5 + 0.5 * np.sin(around * 95 + radial * 90 + 2 * np.sin(around * 13))
    return mix(flat((0.150, 0.092, 0.062))(p, n), (0.255, 0.160, 0.105), 0.28 * strand)


def cotton(p, n):
    return flat((0.870, 0.850, 0.805))(p, n) * (1 + 0.012 * np.sin(p[:, 1] * 2600))[:, None]


def denim(p, n):
    q = D.fold(p)
    y = p[:, 1]
    c = flat((0.165, 0.235, 0.375))(p, n)
    front = step(n[:, 2], 0.0, 0.8)
    worn = 0.55 * np.exp(-(((y - 0.66) / 0.13) ** 2)) + 0.40 * np.exp(-(((y - 0.46) / 0.07) ** 2))
    c = mix(c, (0.400, 0.500, 0.640), np.clip(worn * front + 0.05, 0, 1))
    weave = 0.035 * np.sin((q[:, 0] + y + p[:, 2]) * 2400) + 0.030 * D.wrinkle(p, 2.0, 60)
    c = c * (1 + weave)[:, None]
    dash = np.sin(y * 900) > -0.35
    thread = np.zeros(len(p), bool)
    thread |= (np.abs(y - 0.0665) < 0.0010) & (np.sin(np.arctan2(q[:, 0] - 0.09, p[:, 2]) * 55) > -0.35)
    for off in (0.0055, 0.0095):
        thread |= (np.abs(p[:, 2] + 0.004 - off) < 0.0009) & (q[:, 0] > 0.10) & dash
    pocket = 0.885 - 0.045 * np.sqrt(np.clip((q[:, 0] - 0.070) / 0.075, 0, 1))
    for off in (0.0, 0.005):
        thread |= (np.abs(y - pocket - off) < 0.0009) & (q[:, 0] > 0.072) & (p[:, 2] > 0.01)
    u, v = q[:, 0] - 0.074, y - 0.838
    edge = np.maximum(np.abs(u) - 0.043, np.maximum(v - 0.050, -v - 0.050 + 0.30 * np.abs(u)))
    thread |= (np.abs(edge) < 0.0011) & (n[:, 2] < -0.3) & (y > 0.70)
    return np.where(thread[:, None], np.array((0.760, 0.520, 0.260)), c)


def canvas(p, n):
    q = D.fold(p)
    c = flat((0.900, 0.890, 0.870))(p, n)
    return np.where(((p[:, 2] < -0.020 + 0.45 * (p[:, 1] - 0.05)))[:, None], np.array((0.300, 0.430, 0.390)), c)


LASH, BROW = flat((0.070, 0.045, 0.040)), flat((0.165, 0.100, 0.068))
SOLE, LACE, SOCK = flat((0.965, 0.955, 0.930)), flat((0.985, 0.980, 0.965)), flat((0.930, 0.925, 0.910))
RIB = flat((0.845, 0.822, 0.775))
