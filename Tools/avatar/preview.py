"""Pose and render the exported USDZ files. Usage: python preview.py <usdz folder> <out.png> [view] [pose] [heights]"""
import glob
import math
import os
import sys
import tempfile
import zipfile

import bpy
import numpy as np
from pxr import Gf, Usd, UsdGeom, UsdSkel
from scipy.spatial.transform import Rotation as R

VIEWS = {  # yaw degrees, target height, width of frame in metres, aspect
    "front": (0, 0.88, 1.95, 0.62), "three": (32, 0.88, 1.95, 0.62), "side": (90, 0.88, 1.95, 0.62),
    "back": (180, 0.88, 1.95, 0.62), "face": (12, 1.56, 0.46, 1.0), "faceside": (70, 1.56, 0.46, 1.0),
    "feet": (35, 0.12, 0.50, 1.3), "torso": (20, 1.10, 0.85, 1.0), "hand": (60, 0.80, 0.5, 1.0)}
# Must match AvatarPose.standing in the app: euler degrees (x, y, z) for each left/right pair, mirrored on the right.
STANDING = {"UpperArm": (4, 0, -22), "Forearm": (-14, 0, -4), "Hand": (-4, 0, 3), "Thigh": (0, 6, 1.5), "Foot": (0, 4, -1.5)}
WALK = {"leftThigh": (-28, 0, 0), "leftShin": (12, 0, 0), "rightThigh": (22, 0, 0), "rightShin": (32, 0, 0),
        "leftUpperArm": (24, 0, -22), "rightUpperArm": (-26, 0, 22), "leftForearm": (-22, 0, 0), "rightForearm": (-34, 0, 0)}


def pose(name):
    if name == "rest":
        return {}
    if name == "walk":
        return WALK
    out = {}
    for k, (x, y, z) in STANDING.items():
        out[f"left{k}"], out[f"right{k}"] = (x, y, z), (x, -y, -z)
    return out


def load(path, angles):
    stage = Usd.Stage.Open(path)
    root = UsdSkel.Root(stage.GetDefaultPrim())
    cache = UsdSkel.Cache()
    cache.Populate(root, Usd.PrimDefaultPredicate)
    skel = UsdSkel.Skeleton(stage.GetPrimAtPath(root.GetPath().AppendChild("Skeleton")))
    query = cache.GetSkelQuery(skel)
    local = []
    for j, m in zip(skel.GetJointsAttr().Get(), skel.GetRestTransformsAttr().Get()):
        x, y, z, w = R.from_euler("xyz", angles.get(j.split("/")[-1], (0, 0, 0)), degrees=True).as_quat()
        local.append(Gf.Matrix4d().SetRotate(Gf.Quatd(w, x, y, z)) * m)
    model = np.array(UsdSkel.ConcatJointTransforms(query.GetTopology(), local))
    bind = np.array(skel.GetBindTransformsAttr().Get())
    xf = np.linalg.inv(bind) @ model
    geo = UsdGeom.Mesh(stage.GetPrimAtPath(root.GetPath().AppendChild("Mesh")))
    b = UsdSkel.BindingAPI(geo)
    ix = np.array(b.GetJointIndicesPrimvar().Get()).reshape(-1, 4)
    wt = np.array(b.GetJointWeightsPrimvar().Get()).reshape(-1, 4)
    m = (xf[ix] * wt[..., None, None]).sum(1)
    v, n = np.array(geo.GetPointsAttr().Get()), np.array(geo.GetNormalsAttr().Get())
    v = np.einsum("ni,nij->nj", np.c_[v, np.ones(len(v))], m)[:, :3]
    n = np.einsum("ni,nij->nj", n, m[:, :3, :3])
    t = np.array(geo.GetFaceVertexIndicesAttr().Get()).reshape(-1, 3)
    uv = np.array(UsdGeom.PrimvarsAPI(geo).GetPrimvar("st").Get())
    rough = stage.GetPrimAtPath(root.GetPath().AppendPath("Material/Surface")).GetAttribute("inputs:roughness").Get()
    tmp = tempfile.mkdtemp()
    with zipfile.ZipFile(path) as z:
        png = next(x for x in z.namelist() if x.endswith(".png"))
        return v, n / np.linalg.norm(n, axis=1, keepdims=True), t, uv, rough, z.extract(png, tmp)


def main(folder, out, view="three", pose_name="standing", heights="1.70"):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    heights = [float(h) for h in heights.split(",")]
    for path in sorted(glob.glob(os.path.join(folder, "*.usdz"))):
        v, n, t, uv, rough, png = load(path, pose(pose_name))
        mat = bpy.data.materials.new("m")
        mat.use_nodes = True
        nodes = mat.node_tree
        bsdf = next(x for x in nodes.nodes if x.type == "BSDF_PRINCIPLED")
        bsdf.inputs["Roughness"].default_value = rough
        tex = nodes.nodes.new("ShaderNodeTexImage")
        tex.image = bpy.data.images.load(png)
        nodes.links.new(tex.outputs[0], bsdf.inputs["Base Color"])
        for i, h in enumerate(heights):
            s = h / 1.70
            p = v * s + [(i - (len(heights) - 1) / 2) * 0.75, 0, 0]
            me = bpy.data.meshes.new("m")
            me.from_pydata(np.c_[p[:, 0], -p[:, 2], p[:, 1]].tolist(), [], t.tolist())
            me.uv_layers.new().data.foreach_set("uv", uv[t.reshape(-1)].reshape(-1))
            me.polygons.foreach_set("use_smooth", [True] * len(t))
            me.normals_split_custom_set_from_vertices(np.c_[n[:, 0], -n[:, 2], n[:, 1]].tolist())
            me.materials.append(mat)
            sc.collection.objects.link(bpy.data.objects.new("m", me))
    bpy.ops.mesh.primitive_plane_add(size=30)
    floor = bpy.data.materials.new("f")
    floor.use_nodes = True
    next(x for x in floor.node_tree.nodes if x.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0.55, 0.60, 0.62, 1)
    bpy.context.object.data.materials.append(floor)
    yaw, target, frame, aspect = VIEWS[view]
    if len(heights) > 1:
        frame, aspect, target = 2.45, 1.1, 1.02
    a = math.radians(yaw)
    dist = frame * 3.2
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
    cam.data.sensor_fit = "VERTICAL"
    cam.data.angle = 2 * math.atan(frame / 2 / dist)
    cam.location = (math.sin(a) * dist, -math.cos(a) * dist, target + dist * 0.05)
    cam.rotation_euler = (math.pi / 2 - 0.05, 0, a)
    sc.collection.objects.link(cam)
    sc.camera = cam
    for off, el, power, size in ((-40, 45, 120, 2.0), (50, 25, 35, 3.0), (170, 50, 80, 1.5)):
        b = math.radians(off) + a
        light = bpy.data.objects.new("l", bpy.data.lights.new("l", "AREA"))
        light.data.energy, light.data.size = power, size
        e = math.radians(el)
        light.location = (math.sin(b) * 3 * math.cos(e), -math.cos(b) * 3 * math.cos(e), 1.1 + 3 * math.sin(e))
        light.rotation_euler = (math.pi / 2 - e, 0, b)
        sc.collection.objects.link(light)
    sc.world = bpy.data.worlds.new("w")
    sc.world.use_nodes = True
    sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.75, 0.80, 0.85, 1)
    sc.world.node_tree.nodes["Background"].inputs[1].default_value = 0.45
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 24
    sc.cycles.use_denoising = True
    sc.view_settings.view_transform = "Standard"
    sc.render.resolution_y = 900
    sc.render.resolution_x = int(900 * aspect)
    sc.render.filepath = os.path.abspath(out)
    bpy.ops.render.render(write_still=True)


main(*sys.argv[1:])
