# Fit Check

Fit Check is a wardrobe app. Dress your avatar to see how outfits look before you wear them.

**Status:** the 3D avatar is modelled and wired into the app with a height slider, and wears a starter outfit. The Swift code still needs its first build in Xcode. There is no wardrobe yet. See [PROGRESS.md](PROGRESS.md) for the running log.

Long term, it will connect to clothing stores so you can see how items look on your avatar before buying, and pick the right size and style.

![The avatar at 1.45 m, 1.70 m and 1.95 m](docs/avatar.png)

## Avatar design

- **Generic, height only.** Height is the one thing that changes, from 1.20 m to 2.10 m. Proportions stay constant. This keeps the avatar cheap to run and avoids judging anyone's body.
- **Style.** A simple, friendly face and slightly large head (inspired by Tomodachi Life), with realistic body proportions, clothing folds, seams and stitching (inspired by GTA). All models are original.
- **Made by a script.** `Tools/avatar` generates every model, so there are no third-party assets or licences, and any shape can be changed in code.
- **Clothes fit by construction.** Garments are shaped from the same surface as the body and share its 17-joint skeleton, so they move with it.
- **One file per item.** Each piece is its own USDZ, which is how wardrobe and store items can be added later.

## Requirements

- Xcode 27 (or later)
- iOS 27.0 SDK / simulator runtime
- Targets iPhone and iPad (deployment target iOS 27.0)

## Setup

1. Clone the repository.
2. Open `Fit Check.xcodeproj` in Xcode.
3. Select the `Fit Check` scheme and an iOS Simulator destination, then Run (`Cmd+R`).

Drag to turn the avatar, pinch to zoom, and use the slider to set its height.

## Project structure

```
Fit Check/            App target source (SwiftUI)
  Avatar/             Avatar view, pose, height and the USDZ models
Fit CheckTests/       Unit tests (Swift Testing)
Fit Check.xcodeproj/  Xcode project and shared scheme
Tools/avatar/         Python scripts that generate and preview the models
docs/                 Images used in this README
PROGRESS.md           Session log: what was done, decisions, next steps
CLAUDE.md             Conventions and instructions for Claude Code
```

## Building and testing from the command line

Build:

```sh
xcodebuild -project "Fit Check.xcodeproj" -scheme "Fit Check" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro" build
```

Test:

```sh
xcodebuild -project "Fit Check.xcodeproj" -scheme "Fit Check" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro" test
```

If that simulator isn't installed, substitute any available iOS 27.0+ simulator. See [CLAUDE.md](CLAUDE.md) for coding conventions.

## Changing the avatar models

The finished models are committed, so you only need this to change them. It requires Python 3.13.

```sh
cd Tools/avatar
python3.13 -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/python build.py                                       # about a minute; add --draft for a rough pass
.venv/bin/python preview.py "../../Fit Check/Avatar" face.png face
```

Shapes and the skeleton are in `design.py`, colours in `look.py`.
