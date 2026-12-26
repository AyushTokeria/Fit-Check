# Fit Check

Fit Check is a wardrobe app. Dress your avatar to see how outfits look before you wear them.

Long term, it will connect to clothing stores so you can see how items look on your avatar before buying, and pick the right size and style.

## Avatar design

The avatar is generic. Only its height changes, to match the user, and its proportions stay constant. This keeps the avatar simple and cheap to render, so the app runs easily, and it avoids judging or labelling anyone's body.

**Status:** early scaffolding. The project, scheme and test target are set up, but the app is still the Xcode template ("Hello, world!").

**Status:** early scaffolding. The project, scheme and test target are set up, but the app is still the Xcode template ("Hello, world!").

## Requirements

- Xcode 27 (or later)
- iOS 27.0 SDK / simulator runtime
- Targets iPhone and iPad (deployment target iOS 27.0)

## Setup

1. Clone the repository.
2. Open `Fit Check.xcodeproj` in Xcode.
3. Select the `Fit Check` scheme and an iOS Simulator destination, then Run (`Cmd+R`).

## Project structure

```
Fit Check/            App target source (SwiftUI)
Fit CheckTests/       Unit tests (Swift Testing)
Fit Check.xcodeproj/  Xcode project and shared scheme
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
