"""Research script: print the structure and sizes of the Anny body model.

Run from a Python 3.10+ virtual environment with `pip install anny==0.6.1`.
Never request another topology or the SMPL extras: those can download
non-commercial data. See docs/ANNY.md.
"""
import collections

import torch
import anny

model = anny.Anny(local_changes="default", facial_actions="all").to(dtype=torch.float32)

print("vertices:", tuple(model.template_vertices.shape))
print("triangles:", tuple(model.faces.shape))
print("bones:", model.bone_count)
print("skin influences per vertex:", tuple(model.vertex_bone_indices.shape))
print("texture coordinates:", tuple(model.texture_coordinates.shape))
print("phenotypes:", model.phenotype_labels)
print("local changes:", len(model.local_change_labels))
print("facial actions:", len(model.facial_action_labels))

blendshapes = model.blendshapes
print("blendshape tensor:", tuple(blendshapes.shape), round(blendshapes.numel() * 4 / 1e6, 1), "MB dense")
groups = collections.defaultdict(lambda: [0, 0])
for index, label in enumerate(model.blendshape_labels):
    group = label.split(":")[0]
    groups[group][0] += 1
    groups[group][1] += int((blendshapes[index].abs().sum(-1) > 1e-7).sum())
total = 0.0
for group, (targets, deltas) in groups.items():
    megabytes = deltas * 8 / 1e6  # float16 xyz plus a uint16 index
    total += megabytes
    print(f"{group:14s} targets {targets:4d} nonzero deltas {deltas:9d} ~{megabytes:5.1f} MB sparse")
print("all groups, sparse float16: ~", round(total, 1), "MB")

# One body: how many targets are active, and is the shaping exactly linear?
coefficients = model.get_phenotype_blendshape_coefficients(
    gender=0.3, age=0.6, height=0.8, weight=0.4
).reshape(-1)
print("active targets for one body:", int((coefficients.abs() > 1e-9).sum()), "of", coefficients.numel())
rest = model.get_rest_vertices(coefficients.reshape(1, -1)).reshape(-1, 3)
linear = model.template_vertices + torch.einsum("n,nvk->vk", coefficients, blendshapes)
print("largest difference from the linear sum (metres):", float((rest - linear).abs().max()))
