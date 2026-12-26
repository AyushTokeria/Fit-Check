# CLAUDE.md

## Purpose

Fit Check is a wardrobe app: the user dresses an avatar to preview outfits before wearing them. Long term goal: connect to clothing stores so users can preview items on their avatar before shopping and choose the right size and style.

Avatar design decision: the avatar is generic. Only height is adjustable; proportions are constant. Do not add body-shape or physique customisation. This keeps rendering simple and the app non-judgmental.

<!-- TODO: fill in — what is Fit Check? Who is it for? What problem does it solve? -->

The avatar is 3D (RealityKit). Never hand-edit the USDZ files; change `Tools/avatar` and rebuild them.

## Working agreements

- Read `PROGRESS.md` at the start of a session, and update it with every change.
- Keep `README.md` current with every change, including its status line.
- Commit to the `remote-branch` branch. Do not add `Claude-Session` or `Co-Authored-By` lines to commits, or session links to pull requests.

## Project structure

```
Fit Check/                     # App target source (folder-referenced — new files here are
  Assets.xcassets/             # picked up by Xcode automatically, no project.pbxproj edits needed)
  Avatar/                      # avatar view, pose, height, and generated USDZ models
  ContentView.swift
  Fit_CheckApp.swift           # @main App entry point
Fit CheckTests/                # Unit test target (Swift Testing), hosted in the app
  AvatarTests.swift
Fit Check.xcodeproj/
  project.pbxproj
  xcshareddata/xcschemes/Fit Check.xcscheme   # shared scheme, committed to git
Tools/avatar/                  # Python generator for the USDZ models (not part of the app target)
README.md
PROGRESS.md                    # session log
CLAUDE.md
```

- Single app target: `Fit Check` (iOS, deployment target 27.0, iPhone + iPad).
- Single test target: `Fit CheckTests` (Swift Testing, `TEST_HOST` = the app, can `@testable import Fit_Check`).
- The scheme is shared and committed — do not delete `xcshareddata/xcschemes/Fit Check.xcscheme`.

## Build and test commands

Build for simulator:

```sh
xcodebuild -project "Fit Check.xcodeproj" -scheme "Fit Check" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro" build
```

Run tests:

```sh
xcodebuild -project "Fit Check.xcodeproj" -scheme "Fit Check" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro" test
```

`iPhone 18 Pro` is an iOS 27.0 simulator available on this machine (`xcrun simctl list devices available`). If it's missing on another machine, substitute any available iOS 27.0+ simulator name.

**Claude must run both the build and test commands after making changes, and fix any resulting errors, before considering a task finished.**

## Coding conventions

- SwiftUI only — conform views to `View`, build UI in `body`. No UIKit unless a SwiftUI gap requires it.
- Use Swift concurrency (`async`/`await`, actors) for asynchronous work. Do not use Combine.
- The project uses Swift 5 language mode with approachable concurrency defaults: code is `MainActor`-isolated by default, so UI-facing types are main-actor-isolated unless stated otherwise. Mark non-UI work (networking, parsing, heavy computation) `nonisolated`, and use `@concurrent` on async functions that must run off the main actor. Never put slow work on the main thread.
- Naming: `PascalCase` for types, `camelCase` for properties/methods.
- `@State private var` for local SwiftUI state; `let` for constants; avoid force unwraps.
- 4-space indentation.
- Default to no comments; add one only when the *why* isn't obvious from the code itself.
- Unit tests use Swift Testing (`import Testing`, `@Test`, `#expect`), not XCTest.
