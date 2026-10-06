# Fit Check: Development Log

This file records what has actually been built: how the code is organised, what each piece does, the decisions made along the way, and anything surprising. [PLAN.md](PLAN.md) describes what we intend to build; this file describes what exists. Update it at the end of every milestone.

## Status

| Milestone | Status | Date |
|---|---|---|
| M0 Foundation | Done | 2026-10-06 |
| M1 Body profile + onboarding up to fit preference, and Settings | Done (apart from the avatar setup below) | 2026-10-06 |
| M1b Avatar art and renderer | Planned (waiting on the art source decision) | |
| M1c Face setup (selfie, face customiser, skin tone, Avatar settings) | Planned | |
| M1d Finale and Home | Planned | |
| M2 Wardrobe core | Not started | |
| M3 Filters + colour | Not started | |
| M4 Background removal | Not started | |
| M5 Catalogue matching | Not started | |
| M6 Avatar from measurements | Not started | |
| M7 Outfit builder | Not started | |
| M8 v1 launch readiness | Not started | |

## Future modifications

Things we have agreed to come back to. Add to this list as new ideas come up.

- **Avatar setup and finale (designed, not built):** face choice (own face by front-camera selfie, or an avatar face from a tabbed customiser), skin tone, a "ready" page, then the avatar walks on in a base outfit in front of the words, the words fade out and Home appears with the avatar standing. The full design, the new milestones (M1b to M1d), the risks and six open questions are in [PLAN.md](PLAN.md). Nothing is built yet, and it is waiting on the decision about where the avatar art comes from.
- **Avatar face name and wording:** decide the name for the "avatar face" option and the exact text of the "ready" page ("Are you ready to see yourself dressed?" is the working version).
- **Fade style for text:** decide what type of fade is best. Today every text page fades in as a whole with an ease-in over 0.9 s (`FadeStyle` in `Shared/FadeIn.swift`, with per-element delays). Options to try: line by line, word by word, a slight upward drift plus fade, or a slower fade for the intro pages than for setup pages.
- **Base avatars:** replace the Man and Woman cards on the avatar choice page with two greyscale base avatars, one with a more masculine body and one with a more feminine body, with no text labels. This is now milestone M1b in [PLAN.md](PLAN.md). The page is already laid out for them, so only the card contents change. Add accessibility descriptions for each avatar when the labels go.
- **More inclusive body choice:** replace the masc/fem `BodyType` (and the Man/Woman wording) with a more inclusive model behind the two avatars.
- **Bra size and the avatar:** bra size is entered in Settings (under Additional personalization), not in onboarding. When the avatar is built (M6), use it, when set, to shape the bust.
- **Page transition:** pages currently slide horizontally. Decide whether a vertical scroll, a fade or something else suits the intro better.
- **More Settings sections:** the Avatar settings section (base avatar, selfie or face customiser, skin tone) is planned in M1c. Still to come after that: favourite brands, and extending "Delete all my data" to cover the selfie and other saved images.
- **Wheel tuning:** row height, number size and fade strength of the height and weight wheels, once tried by hand.
- **Imperial height display:** show feet and inches in the profile editor, and consider typed input as an alternative to the wheels.

## Codebase map

### App target (`Fit Check/`)

| File | Purpose |
|---|---|
| `Fit_CheckApp.swift` | `@main` entry point. Shows `RootTabView` and attaches the on-disk SwiftData container from `AppSchema.makeContainer()`. |
| `AppRootView.swift` | First-launch gating. Queries `BodyProfile`: with none it shows `OnboardingView`, otherwise `RootTabView`. Has "First launch" and "Returning user" Previews. |
| `Onboarding/OnboardingStep.swift` | Pure, `nonisolated` onboarding steps and flow. `OnboardingStep` lists every page (welcome, tagline, avatar choice, personalise, region, units, height, weight, measurements, fit preference, face choice, selfie, face customiser, skin tone, ready, finale) with a title and a `navigation` style (`tapAnywhere`, `selection`, `buttons`, or `automatic` for the finale). `OnboardingFlow` gives the order for the chosen face path: the selfie path or the design path, which then share skin tone, ready and finale. It provides `next(after:)`, `previous(before:)` (so Back follows the path taken) and `progress(for:)` (nothing during the intro and the ending, then rising across nine steps to 1 at skin tone, with both paths showing the same progress at their own step). Until a face is chosen the flow stops at the face choice. Only measurements can be skipped, and skipping it ends onboarding. |
| `Onboarding/OnboardingView.swift` | The onboarding container. Shows the current step's page, a progress bar (hidden on the intro and ending pages), and a bottom bar with a faint Back button (every page except the first) and Skip/Next on button pages. Text pages advance when you tap anywhere; the avatar choice and face choice advance when an option is picked, so none of those have a Next button. Next and Back come from `draft.flow`. Pages change with a horizontal slide (opacity only with Reduce Motion). Takes an `initialStep` for Previews. Finishing saves the user's own `BodyProfile` from `OnboardingDraft.makeProfile()`; skipping measurements finishes straight away with `makeProfile(skippingMeasurements: true)`. |
| `Onboarding/OnboardingDraft.swift` | `@Observable` draft of the answers so far: region, body type, fit preference, units, height and weight (stored as cm and kg, with whole-number accessors for the wheels) and the raw text of each remaining measurement. Nothing is saved until the flow finishes. Units follow the region until the user picks one, and switching units converts what's already typed. `canAdvance(from:)` says whether a step's required answers are valid, and `makeProfile(skippingMeasurements:selfiePhotoID:)` builds the final `BodyProfile` (measurements in cm). It returns nil if region or body type is missing, or, unless skipping, if any measurement is missing. When skipping, the seven body measurements are left empty and anything already typed is ignored. The draft also holds the face choice, the face customisation, the skin tone and the selfie data, and exposes `flow`. A designed face, or a selfie photo id, is saved with the skin tone; skipping measurements saves none of them. |
| `Onboarding/OptionList.swift` | Reusable single-choice list (tappable rows with a checkmark and a VoiceOver selected trait), used by the region and body type steps. |
| `Onboarding/RegionStepView.swift` | Region step: United Kingdom or United States. |
| `Onboarding/UnitsStepView.swift` | Units step: "Metric (cm, kg)" or "Imperial (feet and inches, lbs)". Preselected from the region and changeable. |
| `Onboarding/HeightStepView.swift` | Height step: a title, a hint and `HeightWheels`. |
| `Onboarding/WeightStepView.swift` | Weight step: a title, a hint and `WeightWheels`. |
| `Onboarding/FitPreferenceStepView.swift` | Fit preference step on its own page: Slim, Regular (preselected) or Relaxed. |
| `Onboarding/WelcomeStepView.swift` | Welcome page: "Welcome to Fit Check" fades in, then a light "tap screen to go to the next page" hint fades in below. |
| `Onboarding/TaglineStepView.swift` | "This app will change the way you dress, forever." |
| `Onboarding/AvatarChoiceStepView.swift` | "Let's first select your avatar" fades in centred, then moves up as two tall cards fade in side by side. Each card shows the grey placeholder figure for that body with a Man or Woman label under it (remove the labels when the real unlabelled avatars arrive, see Future modifications). Tapping one saves the choice and moves on. |
| `Onboarding/FaceChoiceStepView.swift` | "Now, your face": two cards, "Use my own face" (selfie) and "Design a face". Tapping one saves the choice and moves on along that path. |
| `Onboarding/FaceCustomiserStepView.swift` | The "Design a face" page: a title and hint above the face customiser. |
| `Onboarding/SelfieStepView.swift` | The selfie page: a circular preview of the photo (or a placeholder), a Take selfie / Retake button that opens the front camera full screen, and a "Design a face instead" link that switches path. If the device has no front camera (the simulator) or camera access is off, it says so instead (with an Open Settings button when access is off), and it re-checks when the app returns to the foreground. Next stays disabled until there is a photo. |
| `Onboarding/ReadyStepView.swift` | "Are you ready to see yourself dressed?" Tap anywhere to continue. |
| `Onboarding/SkinToneStepView.swift` | The skin tone page: a full-figure preview that updates as you choose (showing the selfie as the head on the selfie path) above the skin tone picker. |
| `Onboarding/PersonaliseStepView.swift` | "But an avatar is not enough. Let's make it more personal. Let's make the avatar *you*." with *you* in bold italics. |
| `Shared/FadeIn.swift` | The `.fadeIn(delay:)` modifier used for text that fades in when its page appears (instant with Reduce Motion), and `FadeStyle`, the single place that sets the fade's duration and curve. |
| `Shared/ImageFromData.swift` | `Image(imageData:)`, which makes a SwiftUI image from stored photo data (a small use of UIKit, since SwiftUI cannot do this itself). |
| `Onboarding/MeasurementsStepView.swift` | Measurements step: one `MeasurementField` per remaining measurement (everything except height). Units come from the Units step and fit preference has its own step. The text explains that Skip continues without an avatar and measurements can be added later. Bra size is not here yet. |
| `RootTabView.swift` | Root `TabView` with three tabs: Wardrobe, Outfits and Settings. Each tab has its own `NavigationStack`, so navigation history is kept per tab. |
| `Models/AppSchema.swift` | The single registry of SwiftData models (`AppSchema.models`) and the factory for the `ModelContainer`. Pass `inMemory: true` for tests and Previews. If the store can't be created, it crashes with `fatalError`, because the app can't work without it. `deleteAllData(in:)` deletes every record of every registered model, so "Delete all my data" automatically covers new models once they are registered. |
| `Models/ProfileTypes.swift` | Small enums used by the profile: `Region` (UK/US, with `displayName` and `defaultUnits`), `BodyType` (masc/fem; `displayName` is Man/Woman, used only by the placeholder avatar cards), `FitPreference` (slim/regular/relaxed) and `MeasurementUnits` (metric/imperial, with a display name and symbol). `FitPreference` also has display names. `Region.braSystem` maps UK to the UK bra system and US to the US one |
| `Models/Measurement.swift` | Pure, `nonisolated` helpers. `MeasurementKind` lists the eight body measurements with a display name, their plausible range in cm, an `isValid(cm:)` check, the range in display units, and `parse(_:units:)`, which turns typed text (commas allowed) into cm or a `MeasurementInputError` (empty, not a number, out of range). `LengthConversion` converts between cm and inches and between stored cm and a display value in the user's units. `bodyKinds` lists the seven measurements other than height, `message(for:units:)` gives the error text and `inputText(cm:units:)` gives the text shown in a field (at most one decimal) |
| `Models/BraSize.swift` | `BraSystem` (UK/US) and `BraSize` (band, cup, system, stored as the user entered it). Cup letters convert through an explicit lookup table, never string math. `converted(to:)` returns nil for an invalid size. Valid bands are 28-48. `displayText` gives e.g. `34DD (UK)`. |
| `Models/SkinTone.swift` | The ten skin tones (id, name, colour), from porcelain to deep, plus lookup by id and the default. Stored on the profile as the tone's id only. |
| `Models/FaceOptions.swift` | The face customiser's option lists, each a string-backed enum with a display name and a fallback: face shape, hair style, hair colour, eye colour, eyebrow style, eyebrow position, nose and ears (colour options carry their colour). Also `FaceSource` (selfie or custom). |
| `Models/FaceCustomisation.swift` | One chosen option for every part (eyebrow colour uses the hair colours). Decoding is tolerant: a missing or unknown saved value becomes the fallback instead of failing, so removing an option later cannot break a saved profile. |
| `Avatar/AvatarAppearance.swift` | What the avatar looks like: body type, skin tone and face customisation. `BodyProfile.avatarAppearance` builds it from the saved profile. |
| `Avatar/AvatarLayout.swift` | Pure, `nonisolated` geometry: where every part of the figure sits for a given frame size and body type (head, neck, shoulders, waist, hem, hips, feet, arm and leg joints), the body's half-width at any height, and the head width for each face shape. The masculine body has broader shoulders and the feminine body wider hips. |
| `Avatar/AvatarPose.swift` | Pure, `nonisolated` pose maths: standing, or walking at a given phase of the cycle (leg swing up to 18 degrees, arms swinging the opposite way up to 14 degrees, and a small body bob). |
| `Avatar/AvatarView.swift` | **Placeholder art.** Draws the whole figure in layers from `AvatarLayout`: tapered trouser legs with shoes, pelvis, neck, grey t-shirt, arms with sleeves, then the head. A `neutral` style draws a faceless grey figure for the avatar choice. It takes a pose, and an optional selfie to show as the head. Replace the drawing with real art without changing how it is used. |
| `Avatar/AvatarHead.swift` | **Placeholder art.** The head: five face shapes, eyes, three kinds of eyebrow at three heights, four noses, three ear sizes, a mouth, and eight hairstyles in the chosen colour. With a selfie it shows the photo cropped to a circle instead. |
| `Avatar/ColorHex.swift` | `Color(hex:)`, used to turn the palette values into colours. |
| `Avatar/AvatarBust.swift` | The avatar's head and upper body only (the top third of the figure, clipped), for previews where the face matters. |
| `Avatar/SkinTonePicker.swift` | The ten skin tone swatches in a grid with a selection ring and the chosen tone's name. Used by onboarding and, later, Settings. |
| `Avatar/FaceCustomiserTab.swift` | Pure, `nonisolated` description of the customiser: `FaceControl` (the nine things that can be changed, each with a title) and `FaceCustomiserTab` (Face, Hair, Eyes, Brows, Nose, Ears) with the controls on each tab. Every control sits on exactly one tab. |
| `Avatar/OptionChips.swift` | `OptionChips` (a wrapping grid of labelled choices for any face option) and `ColourSwatches` (a wrapping grid of colour circles for the hair and eye colours), both with a selection ring and VoiceOver selection. |
| `Avatar/FaceCustomiserView.swift` | The reusable face customiser: a live head-and-shoulders preview, a scrolling tab bar and the controls for the selected tab, bound to a `FaceCustomisation`. Used by onboarding and, later, Settings. |
| `Avatar/AvatarGallery.swift` | Previews only: bodies and skin tones, and a walk cycle. |
| `Services/ImageStore.swift` | Where photos live. The `ImageStoring` protocol saves image data and returns a new id, loads, deletes by id, and deletes everything. `FileImageStore` keeps files in Application Support/FitCheck/Images (protected until first unlock), and `InMemoryImageStore` is for tests and Previews. The current store is available through the `imageStore` environment value. Models store only the ids. |
| `Selfie/CameraAccess.swift` | Pure, `nonisolated` rule for whether a selfie can be taken: no front camera means unavailable, an authorised or not-yet-asked camera is available, and a denied or restricted camera is denied. |
| `Selfie/CameraAccessLive.swift` | Reads the real camera hardware and permission and applies that rule. |
| `Selfie/CameraPicker.swift` | A small UIKit wrapper around the system camera (front camera, still photos), because SwiftUI has no camera view. One of the two documented UIKit exceptions. |
| `Selfie/FaceCrop.swift` | Pure geometry for cropping a selfie: a square about 1.9 times the detected face, nudged slightly up to include hair, always inside the image, and a centred square when no face is found. |
| `Selfie/SelfieProcessor.swift` | Turns a captured photo into the stored selfie, off the main thread: straightens it, finds the largest face with Vision, crops with `FaceCrop` and saves a 512 by 512 JPEG. |
| `Models/BodyFormat.swift` | Pure, `nonisolated` display text for the Settings screen: height (whole cm, or feet and inches), weight (kg or lbs) and lengths (at most one decimal, locale-aware, cm or in). |
| `Models/Dimensions.swift` | Pure, `nonisolated` logic behind the height and weight wheels. `HeightWheel`: whole-cm range (70-250), feet range (2-8), inches range that depends on the feet (2 ft starts at 4 in, 8 ft ends at 2 in), cm to feet/inches and back, all clamped into the valid height range. `WeightWheel`: kg range (5-250), pounds range (12-551) and conversions. `WeightConversion` holds the kg/lb factor. `HeightWheel.cm(settingFeet:in:)` and `cm(settingInches:in:)` change one part of a height and keep the other, clamping so the result is always valid. |
| `Models/MeasurementEdit.swift` | Pure, `nonisolated` model of an edit in progress: the typed text for each measurement, per-field error messages, `isValid` and `resolved()` (centimetres for every filled-in valid field, or nil if any is invalid). Fields the user hasn't changed keep their exact stored value, so pressing Done without editing never re-rounds anything. |
| `Models/BraSizeEdit.swift` | Pure, `nonisolated` state of a bra size being edited: band, cup (kept as an index into the current system's cup list, clamped) and the system. Switching UK/US converts the cup through the `BraSize` table, so the same size stays selected (34 FF UK becomes 34 H US and back). |
| `Models/BodyProfile.swift` | The SwiftData model for the user's body: region, body type, units, fit preference, optional face photo ID and eight measurements, all stored in cm. Units default from the region unless set explicitly. The seven body measurements (shoulders, chest, waist, hips, torso length, inseam, thigh) are optional so a user can use the wardrobe without an avatar; `hasBodyMeasurements` says whether all seven are present (the avatar will need that). Height is always required. Also holds an optional `weightKg` (optional so profiles saved before weight existed still load) and an optional `braSize` (not asked in onboarding; to be set later in Settings). Has a `sample(...)` helper for Previews and tests. `cm(for:)` returns the stored value for any `MeasurementKind`. `updateHeight(cm:)` and `updateWeight(kg:)` store a value and bump `updatedAt`. `typedMeasurements`, `setCm(_:for:)` and `setMeasurements(_:)` read and write the seven body measurements (a missing value clears it, and height is never cleared) `updateBraSize(_:)` stores or clears the bra size and bumps `updatedAt` It also holds the face: `faceSource`, `faceCustomisation` and `skinToneID` (all optional), with `skinTone` (falls back to the default), `updateSkinTone`, `updateFaceCustomisation` and `updateSelfie(photoID:)`. |
| `Wardrobe/WardrobeView.swift` | Placeholder empty state. It becomes the garment grid in M2. |
| `Outfits/OutfitsView.swift` | Placeholder empty state. It becomes the saved-outfits list in M7. |
| `Settings/SettingsView.swift` | The Settings screen. Reads the saved `BodyProfile` and shows three sections: Preferences (editable region, units and fit preference, saved straight away, bumping `updatedAt`), Body (every row is tappable: height and weight open a wheel sheet, each of the seven measurements opens the Measurements editor; values are shown in the chosen units, with "Not set" where empty) and Additional personalization (bra size, which opens the bra size sheet). A "Delete all my data" button asks for confirmation, then calls `AppSchema.deleteAllData`; with no profile left, `AppRootView` returns to onboarding. Previews: full profile and no profile. |
| `Settings/EditSheet.swift` | `EditSheet`, a half-height sheet with a title, Cancel and Done that only applies the change on Done, plus `HeightEditSheet` and `WeightEditSheet`, which hold a local copy of the value, show the scroll wheels in the profile's units, and call `BodyProfile.updateHeight` / `updateWeight` on Done. An unset weight starts the wheel at 70 kg. `EditSheet` takes the sheet sizes it can be dragged between (half height by default) |
| `Settings/MeasurementsEditSheet.swift` | The large Measurements editor opened from any of the seven measurement rows in Settings. One `MeasurementField` per measurement in the profile's units, with the range error shown inline. Done is disabled while any filled-in field is invalid, and saves through `BodyProfile.setMeasurements`. Empty fields mean not set, so a skipper can fill in some now and the rest later. |
| `Settings/BraSizeEditSheet.swift` | The bra size sheet: a UK/US switch, a band wheel (28-48) and a cup wheel showing letters, with larger cups above smaller ones. Starts at 34B in the region's system when nothing is set. Done saves, and a red "Remove bra size" button (shown only when a size is set) clears it. |
| `Shared/WheelPicker.swift` | Reusable vertical wheel over a list of whole numbers (with an optional label closure, so the bra cup wheel can show letters), shown with the highest number at the top and the lowest at the bottom. It is a `ScrollView` that snaps to rows, with the selection bound to the scroll position. At rest only the selected number is bright, with a faint number above and below. While touched or coasting, two numbers each side become visible and brighter; on release they fade back. Gives selection haptics and VoiceOver adjustable actions. |
| `Shared/HeightWheels.swift` | The height wheels for either unit system (one cm wheel, or feet and inches wheels), driven by a `Binding<Double>` in cm. Used by the onboarding height step and the Settings height sheet. |
| `Shared/MeasurementField.swift` | One measurement row: a label, a decimal-pad field, the unit and an optional error line. Used by the onboarding Measurements step and the Settings editor. |
| `Shared/WeightWheels.swift` | The weight wheel (kg or lbs), driven by a `Binding<Double>` in kg. Used by the onboarding weight step and the Settings weight sheet. |
| `Shared/WheelAppearance.swift` | Pure `nonisolated` rules for the wheel: the display order (highest first) and opacity and scale as a function of distance from the centre and whether the wheel is being touched. |
| `Shared/SampleData.swift` | A `PreviewModifier` that gives every Preview a shared in-memory container, used as `#Preview(traits: .sampleData)`. Preview data gets seeded here once models exist. A second trait, `.sampleProfile`, seeds one `BodyProfile.sample()` for screens that need a saved profile. |

### Test target (`Fit CheckTests/`)

| File | What it covers |
|---|---|
| `OnboardingDraftTests.swift` | Region, avatar choice and measurements steps only advance once validly answered, units follow the region until chosen, switching units converts entries and leaves invalid text alone, `makeProfile()` needs every answer and stores cm, skipping measurements keeps everything else and leaves the body measurements empty, and display names are non-empty and unique. |
| `DimensionsTests.swift` | Height and weight wheel ranges, inches range per feet, every selectable feet/inches combination being a valid height that round-trips, clamping, and kg/lb conversion round trips. Setting feet or inches keeps the other part, clamps when it no longer fits, and always gives a valid height. |
| `WheelAppearanceTests.swift` | The wheel's display order (higher numbers above lower ones, whatever the input order) and fade rules: selected number always full, neighbours faint at rest, two numbers each side visible while touched, touching is never dimmer, opacity never rises with distance, symmetry above and below. |
| `OnboardingStepTests.swift` | The intro and setup order, both face paths and the order after them, the flow stopping at the face choice until one is made, every step appearing once per flow, next and previous being inverses and Back following the path taken, only the first page lacking Back and only the finale lacking a next step, which pages advance by tap, selection, buttons or automatically, only measurements being skippable, progress being hidden at the start and end and rising to 1, equal progress on both paths, and distinct titles. |
| `BraSizeTests.swift` | UK to US and US to UK cup conversion, round trip for every cup, same-system no-op, band unchanged, invalid sizes rejected, label, and `braSize` persisting on a profile. |
| `BraSizeEditTests.swift` | Starting at 34B in the region's system, starting from an existing size, an invalid existing size falling back, switching systems converting the size (and every cup surviving a round trip), same-system no-op, band kept, cup index clamping, every wheel combination being a valid size, and the region to bra system mapping. |
| `AvatarLookTests.swift` | Skin tones (ten, unique, ordered light to deep, lookup), every face option list (unique ids and names, valid fallback, valid colours), customisation encoding and decoding, unknown and missing saved values falling back, and the face fields saving and reloading on a profile. |
| `AvatarLayoutTests.swift` | Parts run top to bottom in order, everything fits inside the frame, the body outline at each key height, the waist being narrower than shoulders and hips on both bodies, broader masculine shoulders and wider feminine hips, the outline being smooth, distinct face widths, and scaling with the frame. Also the walking pose: no swing standing or at the start and middle of a step, swing within its limits, arms opposite legs, the cycle repeating, and the bob. |
| `FaceCustomiserTabTests.swift` | Every control lives on exactly one tab, every tab has controls, titles are non-empty and unique, the tabs are Face, Hair, Eyes, Brows, Nose and Ears with the expected controls, and the colour options expose their colours. |
| `ImageStoreTests.swift` | Saving and loading back, unique ids, unknown ids, deleting one image, deleting something that isn't there, delete-all being repeatable, the in-memory version behaving the same, and the default folder location. |
| `SelfieTests.swift` | The camera availability rules, and the face crop: a square around a centred face, bigger than the face, containing a face away from the edges, nudged up, clamped at every edge, never bigger than the image, valid for every position and size in both orientations, and the fallback crop. |
| `MeasurementTests.swift` | Text parsing (metric, imperial, commas, whitespace, empty, non-numeric, nan/inf, out of range), display ranges, range sanity, inclusive bounds, rejection of zero, negative, huge and NaN values, cm/inch conversion in both directions, round trip, and display values per unit system. Error messages, input text and its round trip, and the list of body kinds |
| `MeasurementEditTests.swift` | Starting values as text, missing values starting empty, unchanged values keeping their exact stored value, edits parsed into cm (metric and imperial), clearing and filling fields, invalid text blocking saving with the right message, and one bad field not hiding other edits. |
| `BodyProfileTests.swift` | `hasBodyMeasurements` (full, one missing), a profile without measurements saving and reloading, units default from region, an explicit units choice overrides the default, and a profile survives a save and fetch round trip. `cm(for:)` matches each stored measurement and is nil for missing ones. Updating height and weight stores them, bumps the timestamp, sets a previously unset weight and persists. `setCm` writes the right field, `setMeasurements` replaces all seven and bumps the timestamp, and `typedMeasurements` Updating and removing the bra size |
| `BodyFormatTests.swift` | Height, weight and length display text in both unit systems, the one-decimal rule, locale decimal separators, and the bra size display text. |
| `AppSchemaTests.swift` | An in-memory container can be created and saved. The container's schema has exactly as many entities as `AppSchema.models`, which catches a model being left out of the registry. Delete-all-data removes every profile and is fine on an empty store. |

### Docs

| File | Purpose |
|---|---|
| `docs/PLAN.md` | Product scope, data model, architecture and milestone plan. |
| `docs/DEVELOPMENT.md` | This file. |
| `CLAUDE.md` | Build and test commands, plus coding and architecture conventions for Claude Code. |
| `README.md` | Short project description and setup steps. |

## How things fit together

- **Persistence:** the app has one `ModelContainer`, created at app launch and injected into the SwiftUI environment with `.modelContainer(...)`. Views read and write through `@Query` and `@Environment(\.modelContext)`. To add a model, create the `@Model` in `Models/` and append it to `AppSchema.models`.
- **Previews:** wrap any view in `#Preview(traits: .sampleData)`. The container is in-memory and shared across Previews, so they never touch real data.
- **Concurrency:** the app target defaults to `MainActor` isolation, but the test target does **not**. See the gotchas below.

## Decisions

| Date | Decision | Why |
|---|---|---|
| 2026-10-06 | Create feature folders only when they get their first file. | Git doesn't track empty folders. The full planned list is in PLAN.md. |
| 2026-10-06 | Create the SwiftData container in M0 with an empty schema. | It lets every later milestone just register its models. An empty `Schema` works without problems (verified by tests). |
| 2026-10-06 | Measurement ranges cover children as well as adults (height 70-250 cm, etc.). | The app can be used by children. Validation is only a typo guard, not a judgement on body size. |
| 2026-10-06 | Skipping the Measurements step finishes onboarding and saves a profile without the seven body measurements. | People who only want the wardrobe shouldn't have to go through avatar setup. Height and weight are kept because they were already asked. The avatar (M6) will need `hasBodyMeasurements` and can prompt for the missing measurements later. |
| 2026-10-06 | The avatar choice page replaces the Body type page, and shows Man and Woman cards as stand-ins for two base avatars. | The final design is two unlabelled avatars to pick from. The page is laid out for them now, and the saved value is still `BodyType` (masc/fem) until the more inclusive model is designed. |
| 2026-10-06 | Pages with only text advance when tapped anywhere. Every page except the first has a faint Back button at the bottom left. | Matches the intended feel of the intro. |
| 2026-10-06 | The third tab is called Settings (gear icon). | The onboarding text points people to Settings, and it will hold profile editing, preferences and data deletion. |
| 2026-10-06 | "Delete all my data" deletes every record of every registered model, then the app falls back to onboarding. | Keeps deletion in step with `AppSchema.models` without extra work per model. |
| 2026-10-06 | Edits made in a Settings sheet only apply when Done is tapped. | Cancel throws the change away, and an unset weight can be edited without being saved until confirmed. |
| 2026-10-06 | Bra size sits in its own "Additional personalization" section of Settings. | It is optional and not tied to the avatar choice. |
| 2026-10-06 | All seven measurements are edited together in one sheet, and blank fields are allowed. | Quicker for someone filling in several after skipping, and it lets them add some now and the rest later. The avatar still needs all seven (`hasBodyMeasurements`). |
| 2026-10-06 | The bra cup wheel is an index into the current system's cup list, and switching UK/US converts the size. | The UK and US cup letters differ above D, so keeping the same letter would change the size. Converting keeps the same real size selected. |
| 2026-10-06 | Planned (not built): the avatar setup flow. Face from a front-camera selfie or a face customiser, then skin tone, a "ready" page, a walk-on finale and a Home screen with the standing avatar. All of it can be changed later in Settings → Avatar settings. | Gives people a way to make the avatar look like them without a detailed 3D scan, and gives the app a strong first impression. Walking is the only animation. |
| 2026-10-06 | The Profile folder and view were renamed to Settings, and UI text uses US spelling ("personalized"). | The tab and screen are called Settings, and the owner's own wording uses the US spelling. Both are in the question bank to confirm. |
| 2026-10-06 | Removed the template `ContentView.swift` and `Fit_CheckTests.swift`. | They were replaced by `RootTabView` and `AppSchemaTests`. |

## Gotchas

- **The selfie page's hint inherited the title's font:** on the selfie page the paragraph under the title rendered as large bold text until it was given an explicit `.font(.body)`. The same pattern works on every other page, and the cause wasn't found.
- **The simulator has no camera:** the selfie page shows its "can't take a selfie" state there, so the real capture, crop and save can only be tried on a physical iPhone. The pure parts (availability rules and crop geometry) are unit tested.

- **SwiftData decodes stored structs with its own decoder:** a `Codable` struct stored on a model (like `FaceCustomisation`) is decoded by SwiftData, which already holds the typed values. Custom decoding that reads an enum as a raw `String` crashes with a failed cast, taking the test host down and making every test that touches a model fail. Decode each field as its own type (`decodeIfPresent(T.self)`) and use `try?` plus a fallback.

- **Wheel start position near the top of the list:** with `scrollPosition(id:)` alone, a wheel whose starting value is one of the first three items (for example 11, 10 or 9 on a list that runs 11 down to 0) stayed on the first item. `WheelPicker` now also calls `ScrollViewReader.scrollTo` when it appears. This was found with a side-by-side test of the options; the other starting values were never affected.
- **Buttons in a Form take the tint colour:** the tappable Height and Weight rows use `.buttonStyle(.plain)` so they keep the normal text colours, with a `contentShape` so the whole row is tappable.

- **Page transition direction:** a removed view keeps the transition it had when it was last drawn, so changing direction and page in the same update makes the outgoing page slide the wrong way. `OnboardingView.go(to:backwards:)` sets the direction first and changes the page in a separate `Task`, so the direction is already applied when the page changes.
- **Tap-anywhere pages:** the tap gesture is on the whole onboarding screen and ignored on other pages; buttons, wheels and the form handle their own taps first. Because a tap isn't available to VoiceOver, those pages also have an invisible Continue button in the bottom bar.

- **Wheel behaviour is mostly untested by machine:** the fade rules are unit tested and the resting layout was checked in the simulator (metric and imperial), but the scrolling, snapping and touch behaviour of `WheelPicker` can only be checked by hand.
- **Scroll view coordinate space and content margins:** `WheelPicker` pads its content with `contentMargins` so the first and last rows can reach the centre. SwiftUI's `.scrollView` coordinate space (and the `scrollPosition` anchor) starts *below* that margin, not at the top of the view. So the position anchor is `.top` and the fade measures distance from half a row (`rowHeight / 2`), not from the view's centre. Using `.center` put the selected number two rows too low.

- **Unit switch rounding:** switching units rewrites typed values to one decimal place (178 cm becomes 70.1 in), so a round trip can shift a value by a few millimetres. Imperial height is a plain inch count, not feet and inches.

- **Bra cup table:** the UK/US mapping follows the common chart (UK E = US DDD, UK F = US G, UK FF = US H, UK G = US I, UK GG = US J, UK H = US K). PLAN.md's example said UK FF is roughly US G, which is one step off most charts. Charts vary by brand, so check the table against a source you trust before launch. The table is a single array in `BraSize.swift`.

- **Test target isolation:** `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` applies only to the app target. Test suites that touch main-actor APIs (such as `ModelContainer.mainContext` or anything in the app module) must be marked `@MainActor`. Without it, the build fails with "main actor-isolated property … can not be referenced from a nonisolated context".
- **Synchronized folders:** both targets use Xcode's file-system-synchronized groups, so any file or subfolder added under `Fit Check/` or `Fit CheckTests/` is compiled automatically. Never hand-edit `project.pbxproj` to add files.

## Milestone log

### M1: Body profile + onboarding (in progress)
- Added the profile enums and the `BodyProfile` model, registered in `AppSchema`. Tests pass.
- Added `MeasurementKind` (valid ranges, validation) and `LengthConversion` (cm and inches). Tests pass. Ranges are deliberately wide so children (from about 70 cm tall) and larger adults are accepted; they only reject obviously impossible input.
- Added `BraSize` with the UK/US cup table and the optional `braSize` on `BodyProfile`. Tests pass.
- Added first-launch gating (`AppRootView`) and a placeholder onboarding flow with tested step ordering. Finishing the placeholder saves a sample profile, which is temporary.
- Added the real Region and Body type screens, an `OnboardingDraft` for the answers, and a reusable `OptionList`. Next is disabled until a choice is made. Tests pass.
- Added the Measurements screen: unit switch, validated fields, fit preference. Finishing onboarding now saves the user's own profile instead of a sample. Tests pass.
- Added Units, Height and Weight steps. Height and weight use a vertical wheel (two wheels for feet and inches) instead of typed fields. `BodyProfile` gained an optional `weightKg`. Weight and height are no longer typed. Tests pass. The wheel's touch behaviour needs checking by hand.
- Moved fit preference to its own step after Measurements, and flipped the wheels so higher numbers are above and lower numbers below (checked in the simulator). Tests pass.
- Added Skip on the Measurements step for wardrobe-only users. It finishes onboarding with a profile that has no body measurements, so those fields on `BodyProfile` are now optional. Tests pass.
- Bra size is no longer asked in onboarding: the Measurements page ends with a faint line pointing to Settings, and the plan was updated to match. Added the intro pages (welcome, tagline, avatar choice, personalise) with fading text and tap-to-continue. The Body type page became the avatar choice (Man/Woman cards for now). Added a faint Back button on every page but the first, a slide transition between pages, and a Future modifications section. Looked at the new pages in the simulator. Not checked by hand: the tap, slide and back transitions.
- Added the Settings screen: editable region, units and fit preference, a read-only Body section, and "Delete all my data". The third tab was renamed Settings. Checked in the simulator with a seeded profile. Not checked by hand: the pickers and the delete confirmation.
- Moved bra size into an "Additional personalization" section of Settings, and made height and weight editable there with the scroll wheels in a Cancel/Done sheet (the wheel views are shared with onboarding). Fixed a wheel bug where a starting value near the top of the list was shown one row off. Checked in the simulator: the Settings layout, the height sheet and the wheel start positions. Not checked by hand: tapping the rows and saving.
- Added editing of the seven measurements from Settings (one large sheet, Cancel/Done, inline range errors, blank means not set, untouched values stay exact). The onboarding Measurements page and the editor now share `MeasurementField`. Checked in the simulator: the Settings list and the editor with and without values. Not checked by hand: typing, the errors appearing and saving.
- Added bra size editing in Settings: a sheet with a UK/US switch and band and cup wheels, converting the size when the system changes, and a Remove button. Checked in the simulator with a size set and not set. Not checked by hand: switching systems and saving. Everything in Settings is now editable.
- Planning only, no code: designed the avatar setup and finale (face choice, selfie, face customiser, skin tone, "ready" page, walk-on, Home) and wrote it into [PLAN.md](PLAN.md) as milestones M1b to M1d, with new risks and open questions. The face photo and avatar preview steps in the current onboarding are placeholders that M1c and M1d will replace.
- Working through the avatar setup (M1b to M1d) on assumed answers, listed in [QUESTIONS.md](QUESTIONS.md). Added the data for it: ten skin tones, the face option lists, a tolerant `FaceCustomisation`, and the face fields on `BodyProfile`. Tests pass.
- Drew the placeholder avatar: a layered figure with two body shapes, ten skin tones, the base outfit, a head with customisable face parts and hair, and standing and walking poses. Looked at it in the simulator and tuned the proportions. Tests pass.
- Added the image store (files by id in Application Support, plus an in-memory version), ready for the selfie. Tests pass.
- Reworked the onboarding steps for the face paths (`OnboardingFlow`), added the face choice and ready pages, and the face fields on the draft and saved profile. The finale page is still a placeholder (title only). Tests pass.
- Added the skin tone page and the reusable skin tone picker and head-and-shoulders preview. Looked at it in the simulator.
- Added the face customiser (live preview, tabs, chips and swatches), reusable for Settings. Looked at it in the simulator and fixed the eyebrows being hidden under the hair (they are now drawn on top).
- Added the selfie: front-camera capture, face detection and crop, saving through the image store, and the camera permission text in the project settings. Looked at the page in the simulator (which has no camera, so the unavailable state). A selfie that can't be stored falls back to a designed face. Not testable here: taking a real selfie, which needs a physical iPhone.
- Still to do: the finale page, the selfie, the finale and Home, and Avatar settings.

### M0: Foundation (2026-10-06)
- Moved the product plan to `docs/PLAN.md`. Filled in the Purpose section, project structure and architecture conventions in `CLAUDE.md`, and added a description to `README.md`.
- Added `AppSchema` (model registry and container factory) and wired the container into the app.
- Replaced the template view with a three-tab shell (Wardrobe, Outfits, Profile), each tab showing a placeholder empty state.
- Added the `SampleData` preview modifier and the `.sampleData` preview trait.
- Tests: `AppSchemaTests` (2 tests) pass. Build passes.
- Simulator check: the app launches to the Wardrobe tab with all three tabs visible on iPhone 18 Pro (iOS 27).
