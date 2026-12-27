# Anny spike: findings

> **Not being used.** On 2026-12-26 the avatar became generic and height-only, so we model our own. Kept for reference.

Research for building Fit Check's real 3D avatar on **Anny**, NAVER LABS Europe's open human body model. This was done on 2026-10-06. No app code was kept; the throwaway rendering test was deleted. The research script is [tools/anny/inspect_model.py](../tools/anny/inspect_model.py), and the setup rules are in [tools/anny/README.md](../tools/anny/README.md).

**Verdict: go, with conditions** (see the end).

![Anny bodies from baby to older adult, short to tall](images/anny-bodies-by-age.png)

![Two Anny bodies drawn in RealityKit in the simulator](images/anny-spike-rendering.png)

## What Anny is

- A parametric body model from the HUMANS team at NAVER LABS Europe (authors: Brégier, Fiche, Bravo-Sánchez, Lucas, Armando, Weinzaepfel, Rogez, Baradel), published at ECCV 2026. Version tested: **0.6.1**. It is **not** made by Claude or Anthropic.
- It is built on the MakeHuman community's body data and calibrated with World Health Organization statistics, covering **infants to elderly**.
- It is PyTorch, so it cannot run on an iPhone. The plan converts it on a Mac (see "How it would work").

## Licences (read from the repository files)

| Part | Licence | Notes |
|---|---|---|
| Anny code | Apache 2.0 (`LICENSE`, Copyright 2025 NAVER Corp.) | Commercial use allowed. A shipped app must keep the licence text and copyright notice, which means an Acknowledgements page. |
| Body and blendshape data (`data/mpfb2`, from MakeHuman via MPFB2) | CC0 1.0 | No restrictions. |
| Face expression data (`data/faceunits01`, by Mika Suominen) | CC0 1.0 | No restrictions. |
| SOMA topology (`data/soma`) | Apache 2.0 | Not needed. |
| **SMPL-X topology** | **Non-commercial only** | **Must never be used.** |

Cautions:
- The README says the free install "may download non-commercial only assets when needed". Anny downloads them only if an alternative topology or the SMPL extras are requested. We use only the default `anny` topology and rig, pin version 0.6.1, and ship our own converted copy of the default data. Never pass `topology="smplx"`, `"smpl"` or `"soma"`, and never install `anny[smpl]`.
- `pyproject.toml` refers to a `LICENSE_THINGS` file that is not in the repository. It does not change the stated licences, but it is worth a short note to the authors or a legal check before launch.
- I read the licences from the repository files, not legal advice. Have the final licence notices checked before the App Store release.

## The numbers

| | Anny 0.6.1 |
|---|---|
| Vertices | 13,718 (**14,898** render vertices after splitting for UV seams) |
| Triangles | 27,420 |
| Skeleton | 104 bones; up to 9 bones influence each vertex |
| UV coordinates | 21,334 (so textures can be painted on the body) |
| Body controls | 6: gender, age, muscle, weight, height, proportions, plus **cupsize** and **firmness** |
| Blendshape targets | 1,184 in total: 90 core body, 30 ethnicity-style, 180 height, 108 proportions, **216 breast**, 52 facial actions, 508 local changes (254 sliders, left and right) |
| First load | about 36 seconds (it builds a cache), about 13 ms per body afterwards in PyTorch |

Sample heights from the controls (with the A-pose arms): baby 0.67 m, child 1.00 m, teen 1.34 m, adult 1.56 to 1.81 m, tall and heavy 2.14 m, short and light 1.12 m.

## How the shaping works (good news for a Swift port)

- A body is the template mesh **plus a weighted sum of blendshape targets**, then standard skinning. I checked: the rest shape equals `template + Σ coefficient × target` with a **difference of exactly 0.0 m**.
- The 6 body controls become coefficients by piecewise interpolation, and only about **52 of the 1,184** targets are active for any one body. Computing a body on a phone is therefore light (about 52 sparse targets over 14,898 vertices).
- The bone positions and orientations also shape with the same coefficients (`bone_heads_blendshapes` and `bone_orientation_blendshapes`), so the skeleton can be reshaped on the phone too.
- Posing is linear blend skinning with up to 9 influences per vertex, which is cheap on the CPU for 14,898 vertices.

## Size

- Stored densely the blendshapes are **195 MB**, which is far too large.
- Stored sparsely as 16-bit values the whole set is about **40.6 MB**, and the body-shape core (core, ethnicity, height, proportions) about **35.6 MB**. The heavy parts are height (19.6 MB) and proportions (8.6 MB).
- It can shrink further with 8-bit quantisation, removing near-zero values, and dropping targets we don't use (such as the ethnicity-style set). My estimate is **about 10 to 25 MB** compressed. This still needs measuring in the export step.

## What I proved in the simulator

A throwaway export of two Anny bodies (an adult and a child, each under 1 MB) was drawn in **RealityKit using `LowLevelMesh`** in the iOS 27 simulator with lighting. The loaded sizes matched Python (1.10 × 1.70 × 0.43 m for the adult). So the plan's drawing path works: build the mesh in Swift, update its buffer when the shape or pose changes, and show it in a SwiftUI `RealityView`.

## What fits the owner's goals

- **Measurements to body.** Height, weight and proportions are real controls, so the avatar can follow the user's measurements instead of two fixed bodies. A fit from measurements (chest, waist, hips, inseam) to controls still has to be built and tested.
- **Bra size.** Anny has `cupsize` and `firmness` controls and 216 breast targets, so a bra size can reshape the avatar directly.
- **Children.** Anny covers babies to elders, matching the earlier requirement that children can use the app.
- **Inclusive bodies.** Gender is a continuous slider, so the two presets (masc and fem) could later become a range.
- **Face.** The "local change" sliders include nose, ears, chin and jaw (for example `chin-width-incr`, `l-ear-lobe-incr`), so the customiser can reshape a real face. There are also 52 expression targets for later.

## What Anny does not give us

- **Hair, eyes, eyebrows, facial hair, glasses and clothing are not included.** The data folders hold the body mesh, targets and face-expression data only. These need other assets. MakeHuman publishes community assets for them, but **each asset has its own licence**, so every one must be checked (CC0 is fine; attribution or share-alike licences need care). Eyes and hair also need to fit Anny's mesh.
- **No textures or skin tones.** Skin tone would be a material colour, and the base outfit would be painted onto the UV map.
- **No walk animation.** The skeleton can be driven procedurally from the walk-on timeline, so no animation file has to be licensed.

## A decision for the owner: the base mesh is nude

Anny's mesh is an anatomical mannequin, **including the baby, child and teen bodies**. It has only minor nudity-related edits (the nipple blendshapes are off by default), and it is still a nude body. For an app that children may use, I recommend a firm policy:
- the avatar is **always rendered clothed**, with the outfit painted onto the body and no setting that removes it
- no screen, export or screenshot path shows the unclothed mesh
- keep the look stylised and non-detailed

This should be confirmed (and perhaps legally checked against the App Store guidelines on minors) before the avatar is shown to real users.

## How it would work (summary of the plan)

1. A Python script converts Anny on a Mac into one compact binary asset: the rest mesh and UVs, the skeleton and skin weights, only the targets we need (sparse, compressed), the rules that turn controls into coefficients, a table fitting measurements to controls, and golden test bodies. Python is only needed to regenerate the asset.
2. Pure, tested Swift code shapes and poses the body, and must match Python's own vertices on the golden bodies.
3. A SwiftUI `RealityView` draws it behind the existing `AvatarView` API.

## Open questions and risks

1. **Clothed-only policy** (above), and whether to limit the age range at all.
2. **Hair, eyes and eyebrows:** where to get assets that fit Anny's mesh and have clean licences. A short sourcing step is needed before the face phase.
3. **Wardrobe photos on a 3D body:** project the photos onto the body as decals, draw them over a snapshot of the 3D pose, or make 3D garments later. This must be decided before the outfit builder (M7).
4. **Size and speed on a real iPhone:** the asset size after compression and the frame rate while walking need to be measured on a device.
5. **Port effort:** the interpolation that turns controls into coefficients, the bone reshaping and the skinning must be ported and verified. This is the most work in the export phase.
6. **Python on the Mac:** a few GB for PyTorch, used only to regenerate the asset.

## Recommendation

**Go.** Real 3D with Anny is feasible: the licences allow commercial use, the shape maths is simple and exactly linear, the size can be brought down to a reasonable level, and the RealityKit drawing path is proven. The conditions are the clothed-only policy, a plan for hair and eyes, and a decision on how wardrobe photos appear on the 3D body.
