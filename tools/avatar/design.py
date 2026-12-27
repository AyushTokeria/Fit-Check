"""The avatar's shape: body, face, hair and starter outfit, plus the skeleton they share."""
import numpy as np
from sdf import Loft, capsule, ellipsoid, only, smin, smax, step

REFERENCE_HEIGHT = 1.70

ARM = np.array([0.52, -0.854, 0.0])
ARM /= np.linalg.norm(ARM)
PALM = np.array([-ARM[1], ARM[0], 0.0])  # points away from the body
SHOULDER = np.array([0.163, 1.302, -0.008])
UPPER, FORE = 0.250, 0.225
ELBOW = SHOULDER + ARM * UPPER
WRIST = ELBOW + ARM * FORE
HIP = np.array([0.080, 0.870, 0.0])
KNEE = np.array([0.086, 0.480, 0.004])
ANKLE = np.array([0.090, 0.085, -0.012])

_joints = [
    ("hips", None, (0, 0.92, 0)),
    ("spine", "hips", (0, 1.03, 0)),
    ("chest", "spine", (0, 1.17, 0)),
    ("neck", "chest", (0, 1.385, -0.012)),
    ("head", "neck", (0, 1.455, 0.0)),
]
for side, s in (("left", 1), ("right", -1)):
    m = np.array([s, 1, 1])
    _joints += [
        (f"{side}UpperArm", "chest", SHOULDER * m),
        (f"{side}Forearm", f"{side}UpperArm", ELBOW * m),
        (f"{side}Hand", f"{side}Forearm", WRIST * m),
        (f"{side}Thigh", "hips", HIP * m),
        (f"{side}Shin", f"{side}Thigh", KNEE * m),
        (f"{side}Foot", f"{side}Shin", ANKLE * m),
    ]
JOINTS = [(n, p, np.asarray(c, float)) for n, p, c in _joints]
JOINT_INDEX = {n: i for i, (n, _, _) in enumerate(JOINTS)}


def weights(p):
    """Skin weights as a function of rest position, so every garment bends exactly like the body."""
    w = np.zeros((len(p), len(JOINTS)))
    y, x = p[:, 1], p[:, 0]
    middle = 0.012 + 0.075 * step(y, 0.765, 0.840)  # hems blend across the legs instead of splitting
    left = step(x, -middle, middle)
    leg = 1 - step(y, 0.775, 0.905)
    arms = np.zeros(len(p))
    for side, s, share in (("left", 1, left), ("right", -1, 1 - left)):
        q = p * np.array([s, 1, 1]) - SHOULDER
        a = q @ ARM
        r = np.linalg.norm(q - a[:, None] * ARM, axis=1)
        arm = step(a, -0.035, 0.065) * (1 - step(r, 0.085, 0.125))
        fore, hand = step(a, UPPER - 0.04, UPPER + 0.04), step(a, UPPER + FORE - 0.025, UPPER + FORE + 0.02)
        w[:, JOINT_INDEX[f"{side}UpperArm"]] = arm * (1 - fore)
        w[:, JOINT_INDEX[f"{side}Forearm"]] = arm * fore * (1 - hand)
        w[:, JOINT_INDEX[f"{side}Hand"]] = arm * fore * hand
        arms += arm
        shin, foot = 1 - step(y, KNEE[1] - 0.05, KNEE[1] + 0.05), 1 - step(y, 0.07, 0.13)
        l = leg * share * (1 - arm)
        w[:, JOINT_INDEX[f"{side}Thigh"]] = l * (1 - shin)
        w[:, JOINT_INDEX[f"{side}Shin"]] = l * shin * (1 - foot)
        w[:, JOINT_INDEX[f"{side}Foot"]] = l * shin * foot
    up = [step(y, 0.96, 1.08), step(y, 1.10, 1.24), step(y, 1.36, 1.41), step(y, 1.425, 1.475)]
    trunk = np.ones(len(p))
    for name, nxt in zip(("hips", "spine", "chest", "neck"), up):
        w[:, JOINT_INDEX[name]] = trunk * (1 - nxt)
        trunk = trunk * nxt
    w[:, JOINT_INDEX["head"]] = trunk
    legs = w[:, [i for n, i in JOINT_INDEX.items() if n.endswith(("Thigh", "Shin", "Foot"))]].sum(1)
    for n in ("hips", "spine", "chest", "neck", "head"):
        w[:, JOINT_INDEX[n]] *= (1 - np.clip(arms, 0, 1)) * (1 - legs)
    w *= np.where(w > 0.01, 1, 0)
    return w / w.sum(1, keepdims=True)


def fold(p):
    q = p.copy()
    q[:, 0] = np.abs(q[:, 0])
    return q


# ---------------------------------------------------------------- body

TORSO = Loft((0, 0, 0), (0, 1, 0), (1, 0, 0), [
    (0.800, 0.128, 0.088, 0, 0.004), (0.870, 0.152, 0.104, 0, 0.006), (0.950, 0.143, 0.097, 0, 0.000),
    (1.040, 0.132, 0.088, 0, -0.002), (1.140, 0.145, 0.097, 0, -0.002), (1.235, 0.160, 0.104, 0, 0.000),
    (1.310, 0.138, 0.086, 0, 0.006), (1.350, 0.098, 0.066, 0, 0.004), (1.385, 0.062, 0.054, 0, 0.000)], 2.35)
ARM_LOFT = Loft(SHOULDER, ARM, (0, 0, 1), [
    (0.000, 0.050, 0.047), (0.050, 0.048, 0.046), (0.140, 0.042, 0.042), (0.235, 0.035, 0.035),
    (0.290, 0.038, 0.037), (0.380, 0.031, 0.028), (0.475, 0.0265, 0.0205), (0.500, 0.028, 0.020)])
_leg = ANKLE - HIP
LEG_LOFT = Loft(HIP, _leg, (1, 0, 0), [
    (-0.02, 0.074, 0.086), (0.060, 0.076, 0.085), (0.200, 0.066, 0.074), (0.350, 0.052, 0.056),
    (0.400, 0.050, 0.054), (0.500, 0.050, 0.055, 0, 0.012), (0.640, 0.037, 0.040, 0, 0.004), (0.785, 0.031, 0.036)])


def hand_point(along, out, fwd):
    return WRIST + ARM * along + PALM * out + np.array([0, 0, 1.0]) * fwd


def hand(p):
    q = np.stack([(p - WRIST) @ ARM, (p - WRIST) @ PALM, p[:, 2] - WRIST[2]], 1)
    d = ellipsoid(q, (0.048, 0.0, 0.002), (0.056, 0.0165, 0.039))
    d = smin(d, capsule(q, (0.075, 0.001, 0.026), (0.075, 0.001, -0.024), 0.0125, 0.0115), 0.02)
    for fwd, length, r in ((0.0300, 0.066, 0.0090), (0.0105, 0.074, 0.0092), (-0.0090, 0.068, 0.0088), (-0.0275, 0.052, 0.0080)):
        a = np.array((0.078, 0.001, fwd))
        b = a + np.array((length * 0.50, -0.006, fwd * 0.10))
        c = b + np.array((length * 0.44, -0.019, fwd * 0.02))
        d = smin(d, np.minimum(capsule(q, a, b, r, r * 0.97), capsule(q, b, c, r * 0.97, r * 0.82)), 0.006)
    t0, t1, t2 = (0.022, -0.004, 0.024), (0.052, -0.014, 0.050), (0.083, -0.022, 0.059)
    thumb = np.minimum(capsule(q, t0, t1, 0.0140, 0.0112), capsule(q, t1, t2, 0.0112, 0.0092))
    return smin(d, thumb, 0.014)


EYE = np.array([0.0370, 1.5630, 0.0])
EYE_R = np.array([0.0215, 0.0245, 0.0180])


def skull(p):
    q = fold(p)
    d = ellipsoid(q, (0, 1.600, -0.006), (0.099, 0.100, 0.112))
    d = smin(d, ellipsoid(q, (0, 1.525, 0.020), (0.083, 0.090, 0.088)), 0.05)
    d = smin(d, ellipsoid(q, (0, 1.462, 0.056), (0.036, 0.030, 0.036)), 0.055)
    d = smin(d, ellipsoid(q, (0.050, 1.520, 0.056), (0.032, 0.028, 0.034)), 0.035)
    return d


def surface_z(f, x, y):
    """Front-most z where f crosses zero."""
    z = np.linspace(0.20, 0.0, 2001)
    d = f(np.stack([np.full_like(z, x), np.full_like(z, y), z], 1))
    return float(z[np.argmax(d < 0)])


EYE[2] = surface_z(skull, EYE[0], EYE[1]) - 0.0135
NOSE_Z = surface_z(skull, 0, 1.532)
MOUTH_Y = 1.4905
MOUTH_Z = surface_z(skull, 0, MOUTH_Y)


def mouth_line(x):
    return MOUTH_Y + 6.5 * x * x


def head(p):
    q = fold(p)
    d = skull(p)
    d = smin(d, capsule(q, (0, 1.572, NOSE_Z - 0.010), (0, 1.538, NOSE_Z + 0.006), 0.0070, 0.0105), 0.022)
    d = smin(d, ellipsoid(q, (0, 1.5335, NOSE_Z + 0.0075), (0.0125, 0.0105, 0.0125)), 0.010)
    d = smin(d, ellipsoid(q, (0.0105, 1.5300, NOSE_Z + 0.0005), (0.0075, 0.0070, 0.0090)), 0.007)
    d = smax(d, -ellipsoid(q, (0.0058, 1.5235, NOSE_Z + 0.0060), (0.0032, 0.0030, 0.0045)), 0.003)
    for dy, ry, rz, w in ((0.0050, 0.0052, 0.0080, 0.0215), (-0.0060, 0.0062, 0.0092, 0.0185)):
        bent = q.copy()
        bent[:, 1] -= 6.5 * q[:, 0] ** 2
        bent[:, 2] += 5.0 * q[:, 0] ** 2
        d = smin(d, ellipsoid(bent, (0, MOUTH_Y + dy, MOUTH_Z - 0.0020), (w, ry, rz)), 0.006)
    crease = np.hypot(p[:, 1] - mouth_line(p[:, 0]), 0.55 * (p[:, 2] - MOUTH_Z - 0.0062 + 5.0 * p[:, 0] ** 2)) - 0.0016
    d = smax(d, -np.maximum(crease, np.abs(p[:, 0]) - 0.0225), 0.003)
    lid = smin(d, ellipsoid(q, EYE, EYE_R * 1.13), 0.012)
    d = smax(lid, -socket(q), 0.002)
    ear = ellipsoid(q, (0.101, 1.548, -0.012), (0.0115, 0.0300, 0.0190))
    ear = smax(ear, -ellipsoid(q, (0.1135, 1.551, -0.005), (0.0085, 0.0195, 0.0110)), 0.006)
    return smin(d, ear, 0.010)


def foot(p):
    q = fold(p)
    d = ellipsoid(q, (0.096, 0.030, 0.055), (0.040, 0.030, 0.105))
    return smin(d, ellipsoid(q, (0.090, 0.040, -0.025), (0.030, 0.038, 0.036)), 0.04)


def body(p, armless=False):
    q = fold(p)
    x, y = q[:, 0], q[:, 1]
    d = only(y > 0.66, TORSO, q)
    d = smin(d, only(y > 1.2, lambda r: capsule(r, (0, 1.33, -0.014), (0, 1.47, 0.000), 0.056, 0.049), q), 0.045)
    d = smin(d, only(y < 1.10, LEG_LOFT, q), 0.035)
    d = smin(d, only(y < 0.30, foot, q), 0.03)
    if armless:
        return d
    d = smin(d, only(y > 1.2, lambda r: capsule(r, (0.03, 1.362, -0.012), (0.122, 1.313, -0.010), 0.034, 0.036), q), 0.03)
    arm = smin(only(y > 1.1, lambda r: ellipsoid(r, SHOULDER + (-0.004, -0.014, 0), (0.051, 0.050, 0.051)), q),
               only((x > 0.03) & (y > 0.75), ARM_LOFT, q), 0.03)
    d = smin(d, smin(arm, only((x > 0.33) & (y < 1.12), hand, q), 0.018), 0.045)
    return smin(d, only(y > 1.33, head, p), 0.016)


# ---------------------------------------------------------------- face details, separate so edges stay crisp

def eyeballs(p):
    return ellipsoid(fold(p), EYE, EYE_R)


def socket(q):
    return ellipsoid(q, EYE + (0, -0.0016, 0.004), EYE_R * (1.0, 0.90, 1.0))


def lashes(p):
    """A dark rim that follows the upper edge of the eye opening, heavier at the outer corner."""
    q = fold(p)
    outer = step(q[:, 0], EYE[0] - 0.016, EYE[0] + 0.018)
    u, v = (q[:, 0] - EYE[0]) / (0.87 * EYE_R[0]), (q[:, 1] - EYE[1] + 0.0012) / (0.80 * EYE_R[1])
    ring = (np.hypot(u, v) - 1.03) * 0.0190
    rim = np.maximum(np.abs(ring) - (0.0010 + 0.0010 * outer), np.abs(ellipsoid(q, EYE, EYE_R * 1.10)) - 0.0034)
    return smax(smax(rim, EYE[1] + 0.0060 - 0.0050 * outer - q[:, 1], 0.002), EYE[2] - q[:, 2], 0.002)


def brows(p):
    q = fold(p)
    t = np.clip((q[:, 0] - 0.017) / 0.042, 0, 1)
    line = 1.6010 + 0.0075 * np.sin(np.pi * (0.12 + 0.72 * t)) - 0.0035 * t
    half = 0.0050 * (1 - 0.62 * t**1.6)
    along = np.maximum(0.017 - q[:, 0], q[:, 0] - 0.059)
    d = np.hypot(np.maximum(np.abs(q[:, 1] - line) - half * 0.6, 0), np.maximum(along, 0)) - half * 0.4
    return smax(d, np.abs(skull(p)) - 0.0028, 0.002)


def hair(p):
    x, y, z = p.T
    ang = np.arctan2(x, z)
    side = np.abs(ang)
    crown = step(y, 1.58, 1.70)
    thick = 0.0085 + 0.0240 * crown + 0.010 * crown * step(z, -0.03, 0.09)
    part = np.array([0.030, 0, -0.045])
    around = np.arctan2(x - part[0], z - part[2])
    radial = np.hypot(x - part[0], z - part[2])
    locks = np.sqrt(np.sin(around * 9 + radial * 26 + 0.8 * np.sin(y * 60)) ** 2 + 0.02)
    fine = np.sin(around * 34 + radial * 60)
    thick = thick + (0.0052 * locks + 0.0007 * fine) * (0.35 + 0.65 * step(y, 1.56, 1.66))
    d = skull(p) - thick
    front = 1.6300 + 0.010 * np.sin(ang * 1.7 + 0.5) + 0.0055 * np.abs(np.sin(ang * 6.0 + 0.6))
    temple = 1.5650
    nape = 1.4820
    line = front + (temple - front) * step(side, 0.78, 1.10) + (nape - temple) * step(side, 1.62, 2.25)
    burn = 0.030 * np.exp(-((side - 1.33) / 0.13) ** 2)
    d = smax(d, line - burn - y, 0.010)
    q = fold(p)
    return smax(d, -ellipsoid(q, (0.106, 1.545, -0.010), (0.019, 0.034, 0.024)), 0.006)


# ---------------------------------------------------------------- clothes

def wrinkle(p, seed, scale):
    x, y, z = (p * scale).T
    a = np.sin(x * 1.3 + 1.7 * np.sin(y * 0.9 + seed) + seed) * np.sin(y * 1.1 + 1.3 * np.sin(z * 1.2 + x * 0.7))
    b = np.sin(z * 1.6 + y * 1.4 + 1.1 * np.sin(x * 1.9 + seed * 2))
    return 0.6 * a + 0.4 * b


def shell(outer, wall):
    return np.maximum(outer, -(outer + wall))


SHIRT = Loft((0, 0, 0), (0, 1, 0), (1, 0, 0), [
    (0.780, 0.181, 0.129, 0, 0.004), (0.860, 0.177, 0.127, 0, 0.004), (0.960, 0.166, 0.118, 0, 0.002),
    (1.060, 0.161, 0.112, 0, 0.000), (1.150, 0.166, 0.115, 0, 0.000), (1.235, 0.175, 0.119, 0, 0.000),
    (1.310, 0.150, 0.098, 0, 0.006), (1.350, 0.103, 0.073, 0, 0.002), (1.400, 0.062, 0.060, 0, -0.002)], 2.35)
SLEEVE = Loft(SHOULDER, ARM, (0, 0, 1), [
    (0.000, 0.064, 0.061), (0.060, 0.066, 0.062), (0.130, 0.068, 0.062), (0.260, 0.071, 0.063)])


def neckline(p):
    """Positive below the collar opening, a ring that dips at the front."""
    return 1.3700 - 0.30 * p[:, 2] - p[:, 1]


def shirt_outer(p):
    q = fold(p)
    a = (q - SHOULDER) @ ARM
    out = (q - SHOULDER) @ PALM
    arm = smin(ellipsoid(q, SHOULDER + (-0.003, -0.013, 0), (0.059, 0.057, 0.061)), SLEEVE(q), 0.03)
    d = smin(SHIRT(q), arm, 0.040)
    d = smin(d, body(p) - 0.0075, 0.012)
    d = smin(d, only(p[:, 1] < 1.1, jeans_outer, p) - 0.0085 + 0.035 * step(p[:, 1], 0.95, 1.1), 0.030)
    y = p[:, 1]
    amount = 0.0022 + 0.0030 * (1 - step(y, 0.80, 1.06)) + 0.0022 * step(a, 0.03, 0.14)
    d = d - amount * wrinkle(p, 1.3, 17.0)
    pull = np.sin(((q[:, 0] - 0.17) * 0.75 + (y - 1.20)) * 95) * np.exp(-(((q[:, 0] - 0.13) / 0.06) ** 2 + ((y - 1.19) / 0.06) ** 2))
    d = d - 0.0022 * pull
    for t in (0.1600, 0.1805):
        d = d + 0.0011 * np.exp(-(((a - t) / 0.0016) ** 2)) * (out > -0.080)
    d = d + 0.0011 * np.exp(-(((y - 0.842) / 0.0016) ** 2)) * (out <= -0.080)
    return d


def shirt(p):
    q = fold(p)
    a = (q - SHOULDER) @ ARM
    sleeve = (q - SHOULDER) @ PALM > -0.080
    d = shell(shirt_outer(p), 0.0052)
    d = smax(d, 0.8250 - p[:, 1], 0.003)
    d = smax(d, np.where(sleeve, a - 0.1800, -1.0), 0.003)
    return smax(d, -neckline(p), 0.003)


def collar(p):
    d = np.abs(shirt_outer(p) + 0.0014) - 0.0044
    band = np.abs(neckline(p) - 0.003) - 0.0085
    return smax(np.maximum(d, np.abs(p[:, 0]) - 0.12), band, 0.004)


_trouser = np.array([0.093, 0.0, -0.008]) - np.array([0.080, 0.90, 0.002])
TROUSER = Loft((0.080, 0.90, 0.002), _trouser, (1, 0, 0), [
    (0.000, 0.086, 0.103, 0, 0.0), (0.090, 0.088, 0.099), (0.220, 0.080, 0.088), (0.400, 0.069, 0.074),
    (0.560, 0.064, 0.072, 0, 0.004), (0.720, 0.060, 0.070, 0, 0.002), (0.880, 0.059, 0.071, 0, -0.002)])


def jeans_outer(p):
    q = fold(p)
    y = p[:, 1]
    waist = smax(body(p, armless=True) - 0.0085, 0.76 - y, 0.02)
    d = smin(TROUSER(q), waist, 0.028)
    stack = 1 - step(y, 0.10, 0.24)
    knee = np.exp(-(((y - 0.48) / 0.07) ** 2))
    d = d - (0.0016 + 0.0024 * knee + 0.0012 * stack) * wrinkle(p, 4.1, 21.0)
    d = d - 0.0036 * stack * np.sin(y * 150 + 1.6 * np.sin(np.arctan2(q[:, 0] - 0.09, p[:, 2]) + 0.6))
    crease = np.sin((y * 1.0 - q[:, 0] * 0.55) * 105) * np.exp(-(((q[:, 0] - 0.055) / 0.055) ** 2 + ((y - 0.815) / 0.040) ** 2))
    d = d - 0.0020 * crease * (p[:, 2] > 0)
    d = d + 0.0013 * np.exp(-(((y - 0.062) / 0.0016) ** 2))
    outseam = np.exp(-(((p[:, 2] + 0.004) / 0.0020) ** 2)) * (q[:, 0] > 0.10)
    return d + 0.0014 * outseam


def jeans(p):
    d = shell(jeans_outer(p), 0.0056)
    d = smax(d, 0.0400 - p[:, 1], 0.003)
    return smax(d, p[:, 1] - 0.955, 0.003)


def waistband(p):
    d = np.abs(body(p) - 0.0105) - 0.0036
    return smax(np.maximum(d, np.abs(p[:, 0]) - 0.2), np.abs(p[:, 1] - 0.940) - 0.018, 0.004)


def shoe_outline(q, grow):
    """Distance in the ground plane to a rounded shoe print."""
    z = q[:, 2]
    x = q[:, 0] - 0.0955 - 0.006 * step(z, 0.02, 0.12)
    half = 0.0365 + 0.0100 * step(z, -0.02, 0.09) + grow
    lo, hi = -0.062 - grow, 0.166 + grow
    zc = np.clip(z, lo + half, hi - half * 1.05)
    return np.hypot(x, (z - zc) * np.where(z > 0, 0.95, 1.0)) - half


def shoe_upper(p):
    q = fold(p)
    y, z = q[:, 1], q[:, 2]
    top = 0.116 - 0.056 * step(z, 0.000, 0.120) + 0.008 * (1 - step(z, -0.06, -0.02))
    d = smax(shoe_outline(q, -0.0015 - 0.0) + 0.24 * np.maximum(y - 0.030, 0), y - top, 0.040)
    d = smin(d, foot(p) - 0.007, 0.012)
    d = smax(smax(d, 0.020 - y, 0.004), y - 0.104, 0.004)
    toe = np.abs(z - 0.117 - 0.9 * np.abs(q[:, 0] - 0.1) ** 1.4)
    d = d + 0.0014 * np.exp(-((toe / 0.0018) ** 2))
    heel = np.abs(z + 0.020 - 0.45 * (y - 0.05))
    d = d + 0.0013 * np.exp(-((heel / 0.0018) ** 2))
    opening = ellipsoid(q, (0.091, 0.122, -0.016), (0.036, 0.044, 0.044))
    return smax(d, -opening, 0.006)


def shoe_sole(p):
    q = fold(p)
    y = q[:, 1]
    lift = 0.010 * step(q[:, 2], 0.11, 0.18) ** 2
    d = smax(shoe_outline(q, 0.0045), np.abs(y - 0.0155 - lift * 0.5) - 0.0155 + lift * 0.3, 0.006)
    d = d + 0.0016 * np.exp(-(((y - 0.0235) / 0.0016) ** 2))
    return d + 0.0010 * np.maximum(np.sin(q[:, 2] * 420), 0) * (1 - step(y, 0.006, 0.010))


def laces(p):
    q = fold(p)
    d = np.full(len(p), 1.0)
    for z in (0.030, 0.045, 0.060, 0.075):
        skew = q[:, 2] - z - 0.10 * np.abs(q[:, 0] - 0.0985)
        bar = np.hypot(skew, 0.9 * shoe_upper(p)) - 0.0034
        d = np.minimum(d, smax(bar, np.abs(q[:, 0] - 0.0985) - 0.0185, 0.003))
    return np.maximum(d, 0.045 - q[:, 1])


def socks(p):
    d = np.abs(body(p) - 0.0045) - 0.0030
    return smax(np.maximum(d, 0.055 - p[:, 1]), p[:, 1] - 0.155, 0.003)


def everything(p):
    """The dressed avatar, used for ambient occlusion."""
    y = p[:, 1]
    d = np.minimum(body(p), only(y > 1.40, hair, p))
    for near, f in ((y > 0.74, shirt), (y > 1.28, collar), (y < 1.02, jeans), (y < 0.25, shoe_upper), (y < 0.15, shoe_sole)):
        d = np.minimum(d, only(near, f, p))
    return d
