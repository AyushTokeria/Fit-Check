"""Generate the avatar USDZ files. Usage: python build.py [--draft] [output folder] [piece ...]"""
import os
import sys
import tempfile
from concurrent.futures import ProcessPoolExecutor

os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")

import bpy
import numpy as np
from PIL import Image
from pxr import Gf, Sdf, Usd, UsdGeom, UsdShade, UsdSkel, UsdUtils, Vt
from scipy.ndimage import distance_transform_edt
from scipy.spatial import cKDTree

import design as D
import look as L
from sdf import gradient, mesh

HEAD = ((-0.13, 1.40, -0.15), (0.13, 1.76, 0.17))
FEET = ((-0.17, -0.01, -0.09), (0.17, 0.17, 0.20))
SHIRT = ((-0.42, 0.80, -0.17), (0.42, 1.44, 0.17))
LEGS = ((-0.23, 0.02, -0.16), (0.23, 0.98, 0.16))

# name -> texture size, roughness, [(shape, colour, bounds, voxel, triangle budget)]
PIECES = {
    # The head is meshed more finely; its cut edge sits below the collar line.
    "AvatarBody": (1024, 0.62, [(D.body, L.skin, ((-0.56, -0.01, -0.16), (0.56, 1.335, 0.19)), 0.0020, 22000)]),
    "AvatarHead": (2048, 0.62, [(D.body, L.skin, ((-0.15, 1.33, -0.15), (0.15, 1.72, 0.19)), 0.0011, 24000)]),
    "AvatarFace": (1024, 0.28, [
        (D.eyeballs, L.eyeball, HEAD, 0.0010, 3000),
        (D.lashes, L.LASH, HEAD, 0.0007, 2400),
        (D.brows, L.BROW, HEAD, 0.0008, 2400)]),
    "AvatarHair": (1024, 0.50, [(D.hair, L.hair, HEAD, 0.0016, 16000)]),
    "StarterTShirt": (2048, 0.88, [
        (D.shirt, L.cotton, SHIRT, 0.0021, 26000), (D.collar, L.RIB, SHIRT, 0.0015, 8000)]),
    "StarterJeans": (2048, 0.82, [
        (D.jeans, L.denim, LEGS, 0.0021, 28000), (D.waistband, L.denim, LEGS, 0.0018, 4000)]),
    "StarterSneakers": (1024, 0.70, [
        (D.shoe_upper, L.canvas, FEET, 0.0015, 9000), (D.shoe_sole, L.SOLE, FEET, 0.0014, 8000),
        (D.laces, L.LACE, FEET, 0.0010, 4000), (D.socks, L.SOCK, FEET, 0.0015, 3000)]),
}
HOLLOW = {D.shirt: D.shirt_outer, D.jeans: D.jeans_outer}


def batched(f, p, *rest, size=200_000):
    return np.concatenate([f(p[i:i + size], *[r[i:i + size] for r in rest]) for i in range(0, len(p), size)])


def simplify(v, t, budget):
    me = bpy.data.meshes.new("m")
    me.from_pydata(v.tolist(), [], t.tolist())
    ob = bpy.data.objects.new("m", me)
    bpy.context.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    mod = ob.modifiers.new("d", "DECIMATE")
    mod.ratio = min(1.0, budget / len(t))
    mod.use_collapse_triangulate = True
    bpy.ops.object.modifier_apply(modifier="d")
    me = ob.data
    v = np.array([x.co[:] for x in me.vertices])
    t = np.array([p.vertices[:] for p in me.polygons])
    bpy.data.objects.remove(ob)
    return v, t


def drop_hidden_lining(f, v, t):
    """Keep the inside of a garment only near its openings; elsewhere it can never be seen."""
    inside = batched(HOLLOW[f], v) < -0.0026
    rim = np.abs(batched(HOLLOW[f], v)) < 0.0012
    adjacent = (rim[t].any(1) & inside[t].any(1))
    edge_points = v[np.unique(t[adjacent])]
    far = cKDTree(edge_points).query(v)[0] > 0.035
    keep = ~(inside & far)[t].all(1)
    used, inv = np.unique(t[keep], return_inverse=True)
    return v[used], inv.reshape(-1, 3)


def unwrap(v, t):
    me = bpy.data.meshes.new("u")
    me.from_pydata(v.tolist(), [], t.tolist())
    ob = bpy.data.objects.new("u", me)
    bpy.context.collection.objects.link(ob)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    uv = np.empty(len(t) * 6)
    ob.data.uv_layers.active.data.foreach_get("uv", uv)
    bpy.data.objects.remove(ob)
    return uv.reshape(-1, 3, 2)


def occlusion(p, n):
    o = np.zeros(len(p))
    for h, k in ((0.006, 0.40), (0.016, 0.30), (0.036, 0.20), (0.070, 0.10)):
        o += k * np.clip(1 - D.everything(p + n * h) / h, 0, 1)
    return 1 - o


def paint(uv, v, n, t, ao, owner, colours, size):
    """Rasterise each triangle's rest position into UV space and evaluate the colour there."""
    pos, nor = np.zeros((size, size, 3)), np.zeros((size, size, 3))
    shade = np.ones((size, size))
    who = np.full((size, size), -1)
    px = uv * size - 0.5
    for i in range(len(t)):
        a, b, c = px[i]
        lo = np.maximum(np.floor(px[i].min(0)).astype(int), 0)
        hi = np.minimum(np.ceil(px[i].max(0)).astype(int) + 1, size)
        area = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
        if abs(area) < 1e-9:
            continue
        X, Y = np.meshgrid(np.arange(lo[0], hi[0]), np.arange(lo[1], hi[1]))
        w1 = ((X - a[0]) * (c[1] - a[1]) - (Y - a[1]) * (c[0] - a[0])) / area
        w2 = ((b[0] - a[0]) * (Y - a[1]) - (b[1] - a[1]) * (X - a[0])) / area
        w0 = 1 - w1 - w2
        ok = (w0 > -0.02) & (w1 > -0.02) & (w2 > -0.02)
        if not ok.any():
            continue
        w = np.stack([w0[ok], w1[ok], w2[ok]], 1)
        pos[Y[ok], X[ok]], nor[Y[ok], X[ok]] = w @ v[t[i]], w @ n[t[i]]
        shade[Y[ok], X[ok]] = w @ ao[t[i]]
        who[Y[ok], X[ok]] = owner[i]
    img = np.zeros((size, size, 3))
    for k, colour in enumerate(colours):
        m = who == k
        img[m] = batched(colour, pos[m], nor[m])
    m = who >= 0
    if colours[0] is not L.eyeball:
        img *= (0.50 + 0.50 * shade)[..., None]
    near = distance_transform_edt(~m, return_distances=False, return_indices=True)
    img = img[near[0], near[1]]
    return Image.fromarray((np.clip(img, 0, 1)[::-1] * 255).round().astype(np.uint8))


def write(name, v, n, t, uv, w, roughness, image, out):
    tmp = tempfile.mkdtemp()
    image.save(f"{tmp}/{name}.png", optimize=True)
    stage = Usd.Stage.CreateNew(f"{tmp}/{name}.usdc")
    UsdGeom.SetStageUpAxis(stage, UsdGeom.Tokens.y)
    UsdGeom.SetStageMetersPerUnit(stage, 1.0)
    root = UsdSkel.Root.Define(stage, f"/{name}")
    stage.SetDefaultPrim(root.GetPrim())

    paths = {}
    for joint, parent, _ in D.JOINTS:
        paths[joint] = f"{paths[parent]}/{joint}" if parent else joint
    where = {j: c for j, _, c in D.JOINTS}
    move = lambda c: Gf.Matrix4d().SetTranslate(Gf.Vec3d(*map(float, c)))
    skel = UsdSkel.Skeleton.Define(stage, f"/{name}/Skeleton")
    skel.CreateJointsAttr([paths[j] for j, _, _ in D.JOINTS])
    skel.CreateBindTransformsAttr(Vt.Matrix4dArray([move(c) for _, _, c in D.JOINTS]))
    skel.CreateRestTransformsAttr(Vt.Matrix4dArray([move(c - (where[q] if q else 0)) for _, q, c in D.JOINTS]))

    geo = UsdGeom.Mesh.Define(stage, f"/{name}/Mesh")
    geo.CreateSubdivisionSchemeAttr("none")
    geo.CreatePointsAttr(Vt.Vec3fArray.FromNumpy(v.astype(np.float32)))
    geo.CreateNormalsAttr(Vt.Vec3fArray.FromNumpy(n.astype(np.float32)))
    geo.SetNormalsInterpolation("vertex")
    geo.CreateFaceVertexCountsAttr(Vt.IntArray.FromNumpy(np.full(len(t), 3, np.int32)))
    geo.CreateFaceVertexIndicesAttr(Vt.IntArray.FromNumpy(t.reshape(-1).astype(np.int32)))
    geo.CreateExtentAttr([Gf.Vec3f(*map(float, v.min(0))), Gf.Vec3f(*map(float, v.max(0)))])
    st = UsdGeom.PrimvarsAPI(geo).CreatePrimvar("st", Sdf.ValueTypeNames.TexCoord2fArray, "vertex")
    st.Set(Vt.Vec2fArray.FromNumpy(uv.astype(np.float32)))

    top = np.argsort(-w, 1)[:, :4]
    tw = np.take_along_axis(w, top, 1)
    tw /= tw.sum(1, keepdims=True)
    bind = UsdSkel.BindingAPI.Apply(geo.GetPrim())
    bind.CreateSkeletonRel().SetTargets([skel.GetPath()])
    bind.CreateJointIndicesPrimvar(False, 4).Set(Vt.IntArray.FromNumpy(top.reshape(-1).astype(np.int32)))
    bind.CreateJointWeightsPrimvar(False, 4).Set(Vt.FloatArray.FromNumpy(tw.reshape(-1).astype(np.float32)))
    bind.CreateGeomBindTransformAttr(Gf.Matrix4d(1.0))

    mat = UsdShade.Material.Define(stage, f"/{name}/Material")
    pbr = UsdShade.Shader.Define(stage, f"/{name}/Material/Surface")
    pbr.CreateIdAttr("UsdPreviewSurface")
    pbr.CreateInput("roughness", Sdf.ValueTypeNames.Float).Set(roughness)
    pbr.CreateInput("metallic", Sdf.ValueTypeNames.Float).Set(0.0)
    reader = UsdShade.Shader.Define(stage, f"/{name}/Material/UV")
    reader.CreateIdAttr("UsdPrimvarReader_float2")
    reader.CreateInput("varname", Sdf.ValueTypeNames.String).Set("st")
    tex = UsdShade.Shader.Define(stage, f"/{name}/Material/Colour")
    tex.CreateIdAttr("UsdUVTexture")
    tex.CreateInput("file", Sdf.ValueTypeNames.Asset).Set(f"./{name}.png")
    tex.CreateInput("sourceColorSpace", Sdf.ValueTypeNames.Token).Set("sRGB")
    tex.CreateInput("st", Sdf.ValueTypeNames.Float2).ConnectToSource(
        reader.CreateOutput("result", Sdf.ValueTypeNames.Float2))
    pbr.CreateInput("diffuseColor", Sdf.ValueTypeNames.Color3f).ConnectToSource(
        tex.CreateOutput("rgb", Sdf.ValueTypeNames.Float3))
    mat.CreateSurfaceOutput().ConnectToSource(pbr.CreateOutput("surface", Sdf.ValueTypeNames.Token))
    UsdShade.MaterialBindingAPI.Apply(geo.GetPrim()).Bind(mat)
    stage.GetRootLayer().Save()
    path = os.path.join(out, f"{name}.usdz")
    if not UsdUtils.CreateNewUsdzPackage(f"{tmp}/{name}.usdc", path):
        raise RuntimeError(f"could not package {name}")
    return path


def build(name, out, draft=False):
    size, roughness, parts = PIECES[name]
    if draft:
        size //= 2
        parts = [(f, c, b, voxel * 1.6, n) for f, c, b, voxel, n in parts]
    V, N, T, owner, base = [], [], [], [], 0
    for k, (shape, _, (lo, hi), voxel, budget) in enumerate(parts):
        v, t = mesh(shape, lo, hi, voxel)
        if shape in HOLLOW:
            v, t = drop_hidden_lining(shape, v, t)
        v, t = simplify(v, t, budget)
        n = batched(lambda q: gradient(shape, q), v)
        V.append(v), N.append(n), T.append(t + base), owner.append(np.full(len(t), k))
        base += len(v)
    v, n, t, owner = map(np.concatenate, (V, N, T, owner))
    uv = unwrap(v, t)
    image = paint(uv, v, n, t, batched(occlusion, v, n), owner, [p[1] for p in parts], size)
    corners = np.concatenate([t.reshape(-1, 1), np.round(uv.reshape(-1, 2) * 65536)], 1)
    uniq, first, inv = np.unique(corners, axis=0, return_index=True, return_inverse=True)
    src = t.reshape(-1)[first]
    path = write(name, v[src], n[src], inv.reshape(-1, 3), uv.reshape(-1, 2)[first], D.weights(v[src]), roughness, image, out)
    print(f"{name}: {len(t)} triangles, {len(src)} vertices, {os.path.getsize(path) / 1e6:.2f} MB", flush=True)


if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    args = [a for a in sys.argv[1:] if a != "--draft"]
    out = args[0] if args else os.path.join(here, "..", "..", "Fit Check", "Avatar")
    os.makedirs(out, exist_ok=True)
    with ProcessPoolExecutor(min(4, os.cpu_count())) as pool:
        for job in [pool.submit(build, piece, out, "--draft" in sys.argv) for piece in args[1:] or PIECES]:
            job.result()
