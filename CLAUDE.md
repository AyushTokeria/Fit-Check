# CLAUDE.md

## Purpose

Fit Check is an iOS app that turns a user's real wardrobe into outfits worn by a body-accurate avatar built from their measurements. v1 (wardrobe, 2D avatar, outfit builder) is fully on-device and launches in the UK and US. A shopping layer that knows the user's size comes later.

The product scope, data model, architecture and milestone build order live in [docs/PLAN.md](docs/PLAN.md). Read it before starting a milestone.

[docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) records what has actually been built: the codebase map, decisions, gotchas and a per-milestone log. **Claude must update it as part of every change** (new files go in the codebase map, decisions and surprises in their sections, and a milestone log entry when a milestone is finished) before considering a task finished.

## Project structure

```
Fit Check/                     # App target source (folder-referenced — new files and subfolders
  Assets.xcassets/             # are picked up by Xcode automatically, no project.pbxproj edits needed)
  Fit_CheckApp.swift           # @main App entry point, attaches the ModelContainer
  RootTabView.swift            # Tab shell: Wardrobe | Outfits | Profile
  Models/                      # SwiftData @Models + AppSchema (model registry, container factory), value types
  Onboarding/  Home/  Wardrobe/  Outfits/  Settings/   # Feature folders (Wardrobe and Outfits are placeholders so far)
  Avatar/                      # Placeholder avatar art, layout, poses, face customiser, skin tones, walk-on timeline
  Selfie/                      # Front-camera capture, face crop, camera availability
  Services/                    # Protocol-based services (image store)
  Shared/                      # Cross-feature views and helpers (wheels, fade-in, preview data)
Fit CheckTests/                # Unit test target (Swift Testing), hosted in the app
Fit Check.xcodeproj/
  project.pbxproj
  xcshareddata/xcschemes/Fit Check.xcscheme   # shared scheme, committed to git
docs/PLAN.md                   # Product and build plan (what we intend to build)
docs/DEVELOPMENT.md            # Development log (what has been built, decisions, gotchas)
docs/QUESTIONS.md              # Decisions that need the owner, with the answer assumed meanwhile
docs/ANNY.md                   # Findings from the research into building the 3D avatar on Anny
tools/anny/                    # Python research and (later) export tooling for Anny; not shipped in the app
README.md
CLAUDE.md
```

- Single app target: `Fit Check` (iOS, deployment target 27.0, iPhone + iPad).
- Single test target: `Fit CheckTests` (Swift Testing, `TEST_HOST` = the app, can `@testable import Fit_Check`).
- The scheme is shared and committed — do not delete `xcshareddata/xcschemes/Fit Check.xcscheme`.

## Build and test commands

Build for simulator:

```sh
xcodebuild -project "Fit Check.xcodeproj" -scheme "Fit Check" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro Max" build
```

Run tests:

```sh
xcodebuild -project "Fit Check.xcodeproj" -scheme "Fit Check" \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro Max" test
```

`iPhone 18 Pro Max` is an iOS 27.0 simulator available on this machine (`xcrun simctl list devices available`). If it's missing on another machine, substitute any available iOS 27.0+ simulator name.

**Claude must run both the build and test commands after making changes, and fix any resulting errors, before considering a task finished.**

## Coding conventions

- SwiftUI only — conform views to `View`, build UI in `body`. No UIKit unless a SwiftUI gap requires it. The current exceptions are the front camera (`CameraPicker`, `CameraAccessLive`, `SelfieProcessor`) and turning stored photo data into an `Image` (`Image(imageData:)`).
- Use Swift concurrency (`async`/`await`, actors) for asynchronous work. Do not use Combine.
- The project uses Swift 5 language mode with approachable concurrency defaults: code is `MainActor`-isolated by default, so UI-facing types are main-actor-isolated unless stated otherwise. Mark non-UI work (networking, parsing, heavy computation) `nonisolated`, and use `@concurrent` on async functions that must run off the main actor. Never put slow work on the main thread.
- Naming: `PascalCase` for types, `camelCase` for properties/methods.
- `@State private var` for local SwiftUI state; `let` for constants; avoid force unwraps.
- 4-space indentation.
- Default to no comments; add one only when the *why* isn't obvious from the code itself.
- Unit tests use Swift Testing (`import Testing`, `@Test`, `#expect`), not XCTest.

## Architecture conventions

- Code is organised by feature folder (`Wardrobe/`, `Outfits/`, `Settings/`, …). Only create a folder when it gets its first file.
- SwiftData `@Model` types live in `Models/` and must be added to `AppSchema.models`, or they won't be in the store.
- Services (catalogue, image store, background removal, …) are protocols injected through `Environment`, with mock implementations for tests and Previews.
- Every view has a `#Preview(traits: .sampleData)`, which provides an in-memory container. Seed preview data in `Shared/SampleData.swift`.
- Tests that touch persistence use `AppSchema.makeContainer(inMemory: true)`.
- The test target is **not** MainActor-by-default. Mark test suites `@MainActor` when they touch main-actor APIs.
- Store measurements in centimetres and convert only for display. Store every garment or bra size together with its size system (UK/US/EU).
