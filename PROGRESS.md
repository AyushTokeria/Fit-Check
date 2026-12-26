# Progress log

Start here in a new session, and update this with every change. Newest entry first. Details live in [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) (what exists and why), [docs/PLAN.md](docs/PLAN.md) (what's planned) and [docs/QUESTIONS.md](docs/QUESTIONS.md) (decisions for the owner).

## Where things stand

- **Done earlier:** onboarding, body profile, Settings, selfie and face customiser, Home, all using a 2D placeholder avatar.
- **New:** a 3D avatar on Home, scaled to the user's height, in a white T-shirt, jeans and sneakers.
- **Not yet checked:** the 3D avatar's Swift code has never been compiled or run, because it was written on Linux without Xcode. The model files were checked by posing and rendering them in Blender.

## Next

1. Build, run all the tests, and fix whatever Xcode reports.
2. Check lighting, shadows, framing and frame rate on an iPhone.
3. Get answers to questions 31 and 32 (skin tone and face; one avatar or two), then move onboarding, Settings and the walk-on finale to the 3D avatar.
4. Wardrobe core (M2).

## Things to know about the 3D avatar

- `tools/avatar` generates the models: shapes and skeleton in `design.py`, colours in `look.py`. All original, so no licences.
- Garments are shaped from the body's own surface and share its 17 joints. To add one, write a shape like `shirt` in `design.py`, add it to `PIECES` in `build.py`, and add a case to `AvatarPiece`.
- `STANDING` in `tools/avatar/preview.py` must match `FigurePose.standing`.
- USD files are written directly with `usd-core`, not Blender's exporter: Y up, metres, joints with no rest rotation.
- Rough edges: stitching is slightly uneven close up, and each hand is a single joint, so fingers don't move.

## Log

### 2026-12-26

- Decided: 3D, generic, height only. Replaced the Anny plan with our own generated model in a Tomodachi-meets-GTA style.
- Built the model generator, seven models, a preview renderer, the 3D view and its tests, and put it on Home.
- Merged the app from `main` into `remote-branch`; nothing from it was removed.
- Moved the README's status up and started this log.
