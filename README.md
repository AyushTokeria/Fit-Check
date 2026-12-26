# Fit Check

Fit Check is an iOS app that turns your real wardrobe into outfits worn by an avatar built from your own measurements. Version 1 (wardrobe, avatar, outfit builder) runs fully on-device and is planned to launch in the UK and US.

## Status

In early development.

| Area | State |
|---|---|
| Foundation (app shell, SwiftData models, tests) | Done |
| Body profile, onboarding and Settings | Done |
| Avatar setup: selfie, face customiser, skin tone | Done (selfie checked on the simulator only) |
| Avatar art | 2D placeholder; a real 3D avatar built on [Anny](docs/ANNY.md) is planned |
| Wardrobe, filters, background removal, catalogue matching | Not started |
| Outfit builder | Not started |

[docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) has the detailed log.

## Requirements

- Xcode 27 (or later)
- iOS 27.0 SDK and simulator runtime

## Setup

1. Clone the repository.
2. Open `Fit Check.xcodeproj` in Xcode.
3. Select the `Fit Check` scheme and an iOS Simulator destination, then Run (`Cmd+R`).

## Building and testing from the command line

```sh
xcodebuild -project "Fit Check.xcodeproj" -scheme "Fit Check" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro Max" build

xcodebuild -project "Fit Check.xcodeproj" -scheme "Fit Check" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro Max" test
```

If that simulator isn't installed, use any iOS 27.0+ one from `xcrun simctl list devices available`.

## Documentation

- [docs/PLAN.md](docs/PLAN.md): product scope, data model, architecture and build order
- [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md): what has been built, decisions and gotchas
- [docs/QUESTIONS.md](docs/QUESTIONS.md): decisions waiting on the owner
- [docs/ANNY.md](docs/ANNY.md): research on building the 3D avatar on Anny
- [CLAUDE.md](CLAUDE.md): coding and architecture conventions
