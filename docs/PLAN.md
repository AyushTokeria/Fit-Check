# Fit Check: Product and Build Plan (v1)

## Context

Fit Check is a startup / App Store app that turns a user's real wardrobe into outfits worn by a body-accurate avatar. Later, it becomes a shopping layer that already knows the user's size. The repo exists already: SwiftUI, iOS 27 target, Swift Testing, MainActor-by-default with approachable concurrency, shared scheme, and CLI build and test passing. Development happens in Claude Code (VS Code), with Xcode used for Previews, the simulator and signing.

This plan fixes v1 scope, screens, data model, architecture and a build order. Each milestone is one Claude Code session that ends with build and tests green.

### Decisions captured from the user
| Topic | Decision |
|---|---|
| v1 scope | Wardrobe + avatar + outfits. **No shop in v1.** |
| Launch regions | **UK and US** first. |
| Avatar body | **Real 3D, built on Anny** (decided 2026-10-06), NAVER LABS Europe's open human body model. It covers infants to elderly, has continuous age, gender, height, weight and muscle controls and a skeleton, and is licensed Apache 2.0 (code) and CC0 (MakeHuman body and face data). The optional SMPL-X topology is non-commercial and must not be used. The user picks one of **two base avatars** (masc and fem presets of Anny's gender control; a more inclusive slider can come later). No LiDAR or face scan. |
| Avatar face | **Two paths.** Either the user's own face, from a **selfie taken with the front camera** (camera only, no photo library), or an **avatar face** (name to be decided) built in a face customiser. Changeable any time in Settings under **Avatar settings**. |
| Face customiser | A page of tabs, **not overly detailed, but enough that someone looks at it and says "yes, that's me"**: face shape, hair (style, colour), eyes (colour), eyebrows (style, position, colour), nose, ears. Built from an existing asset library or API if one fits (see Open questions). |
| Skin tone | Chosen after the face, so the avatar's body and face match. Part of Avatar settings. |
| Finale and Home | After setup, a "ready" page. Tapping the screen makes the avatar **walk on in a base outfit, in front of the words**, then the words fade out as **Home** appears with the avatar standing in the middle. **Walking is the only animation**; the avatar on Home stands still. |
| Measurements | Height, shoulders, chest, waist, hips, torso length, leg length (inseam), other lower-body measurements, fit preference. **Bra size is an optional measurement added later in Settings** (not asked during onboarding, and not tied to the avatar choice); when set, it shapes the avatar's bust. |
| Bras | A wardrobe category of their own (under Underwear & lingerie). |
| Product data | Official APIs/feeds only, no scraping. "Only brands we have data for" is fine at launch. |
| Failed match | Show a list of similar candidates. A manual path is needed for unbranded or bespoke items. |
| Shop / money | Later stage. Affiliate links first. Auto-basket and direct purchase only after legal work and partnerships. |
| Sync | One device for v1. Cloud later, because a website is planned. |
| Backend | Undecided. See the brainstorm below. |
| Dev account | Free team for now. |

## v1 product scope

**In:** onboarding with measurements, avatar setup (base avatar, selfie or customised face, skin tone) and the walk-on finale, a Home screen showing the avatar, adding garments (photo → background removal → brand match or manual tags), wardrobe browsing with filters, a 2D avatar built from measurements, an outfit builder, saved outfits, editing your profile, and deleting all your data.

**Out (later):** shop feed, sizing engine, affiliate links, accounts and cloud sync, 3D avatar, website, auto-basket, subscriptions, and accessories such as bags and hats (v3).

## Screens and user flow

```
First launch → Welcome → Tagline → Avatar choice (two base avatars) → Personalise → Region (UK/US) → Units → Height → Weight → Measurements (skippable) → Fit preference → Face choice (own face / avatar face) → Selfie (front camera)  OR  Face customiser (tabs) → Skin tone → "Ready?" page → Avatar walks on (finale) → Home
Tabs: Home | Wardrobe | Outfits | Settings        (Shop tab added in v2)
```

Skipping Measurements ends onboarding straight away for people who only want the wardrobe. They get no avatar setup, and Home invites them to create one (it also lives in Settings).

### Avatar setup and finale (designed, not built yet)

1. **Face choice.** "Use your own face" or "Use an avatar face" (name to be decided). Two clear options.
2. **Selfie (own face).** The front camera only. The photo is stored on-device and shown on the avatar's head (cropped to the face). If the camera is unavailable or permission is denied, offer the avatar face instead.
3. **Face customiser (avatar face).** One page with tabs: face shape, hair (style and colour), eyes (colour), eyebrows (style, position and colour), nose, ears. A live preview of the avatar updates as options change. The first version is deliberately small and can grow.
4. **Skin tone.** A range of tones, chosen after the face. The body and face share it.
5. **"Ready?" page.** The words are "Make your wardrobe come to life". Tap the screen to continue.
6. **Finale.** The avatar, wearing a **base outfit** (a plain top and trousers), walks onto the screen toward the viewer in front of the words. As it arrives, the words fade out and **Home** comes up behind it.
7. **Home.** The avatar standing in the middle of the screen, still. This is the only place the avatar is shown on its own; the outfit builder reuses the same avatar in M7.

All of these can be changed later in **Settings → Avatar settings**: the base avatar, selfie or face customisation, skin tone, and (already built) measurements and bra size.

- **Wardrobe:** a grid of garment cutouts, a filter bar (category, season, fabric, formality, colour, brand) and a "+" button.
- **Add garment (sheet, multi-step):**
  1. Take or pick a photo (camera or PhotosUI).
  2. Background removal runs automatically, and the user can keep or retake.
  3. Enter the brand and a short description or name.
  4. Pick from ranked candidate matches. Choosing one copies its tags (season, fabric, formality, category, product link).
  5. If nothing fits, choose **"None of these"**. That opens a manual form with auto-extracted colour, pre-filled category, and fabric/season/formality pickers. An **"Unbranded / bespoke"** toggle is included. The user can optionally pick a "looks like" catalogue item, which borrows its tags without claiming the brand.
  6. Confirm, and the item is saved.
- **Garment detail:** photo, tags, size label, and the outfits that use it. Edit and delete live here.
- **Outfits:** a saved outfits list. Tapping one opens the **builder**: the avatar in the centre, with a swipeable carousel for each slot (outerwear, top, bottom or full-body, shoes; accessories come in v3). The carousels can be filtered by occasion or season. Saving asks for a name and occasion.
- **Settings:** edit region, units and fit preference, body details (height, weight, measurements) and bra size under Additional personalization (all built), **Avatar settings** (base avatar, selfie or face customiser, skin tone), favourite brands (stored now for the v2 shop), and "Delete all my data".
- **Home:** the avatar standing in the middle. For someone who skipped avatar setup, an invitation to create one.

### 3D avatar with Anny (decided 2026-10-06)

Anny is PyTorch and cannot run on an iPhone, so it is converted on the Mac and shaped and animated in Swift:

1. **Convert on the Mac (Python, in `tools/anny/`, not shipped).** Write one compact binary asset: the rest-pose mesh and UVs, the skeleton and skin weights, only the blendshape targets the app needs (as sparse deltas), a fitted mapping from body measurements to Anny's controls, and golden test bodies.
2. **Shape and pose in Swift.** Pure, tested code turns controls into blendshape weights, applies them and skins the mesh, matching Anny's own output on the golden bodies.
3. **Draw with RealityKit** behind the existing `AvatarView` API, so every screen switches over without being rewritten.
4. **Walk procedurally** from the existing walk-on timeline, so no motion-capture clip has to be licensed.
5. **Base outfit as a texture** (white t-shirt and jeans) painted on the body's UV map, so it fits every body shape.

The spike is done and the findings are in [ANNY.md](ANNY.md) (verdict: go, with conditions). Phases: tidy up, then a research spike (install Anny, read the real licence files, generate and measure bodies, try an export, show one static body in RealityKit, write `docs/ANNY.md`, then stop for review), then the export pipeline and Swift loader, the 3D avatar on screen, the face on 3D, and the walk-on and Home.

**Paused until Anny is in place** (from the question bank answers): twelve skin tones, a different fade per page, the "Your avatar" section name, Home always showing the avatar, no preselected skin tone (grey until chosen), facial hair and glasses, the white t-shirt and jeans outfit, and the selfie rework (suggest skin tone and hair colour, library fallback, retake when no face is found, keep the photo). The 2D-only versions of the outfit, facial hair and glasses are dropped.

**Open:** how wardrobe photos appear on a 3D body (decals projected onto the body, a 2D overlay on a snapshot of the 3D pose, or real 3D garments later) must be decided before the outfit builder (M7).

## Data model (SwiftData, local)

All IDs are client-generated `UUID`s, and every model has `createdAt`/`updatedAt`, so cloud sync can be added later without migrating identity.

- **BodyProfile** (single instance): measurements in cm (`Double`) for height, shoulders, chest, waist, hips, torso length, inseam and thigh. Also `fitPreference` (slim/regular/relaxed), `region` (UK/US), `preferredUnits` (defaults from region, switchable anywhere), an optional `facePhotoID` (the selfie), `bodyType` (masc/fem, behind the base avatar choice), an optional `braSize`, and, once avatar setup is built, `faceSource` (selfie or custom), an optional `faceCustomisation` and a `skinTone`.
- **FaceCustomisation** (value type, planned): the chosen option for each part, as IDs into a bundled asset catalogue plus a colour from a fixed palette: face shape, hair style and colour, eye colour, eyebrow style, position and colour, nose style, ear style. Stored as plain data so it survives asset changes (an unknown ID falls back to a default).
- **SkinTone** (planned): a value from a fixed palette, applied to the body and face art.
- **BraSize** (value type, optional, set in Settings): `band` (number), `cup` (letter) and `system` (UK/US), **stored as the user entered it**. UK and US cup letters diverge above D (for example UK FF is roughly US G), so conversion is a tested lookup table, never string math.
- **Garment:** `category` (including **Underwear & lingerie**, with a **Bra** subcategory), `subcategory`, `brand?`, `productName`, `primaryColour` (hex plus a named bucket), `materials: [String]`, `seasons: Set<Season>`, `formality` (casual/smart-casual/business/formal), `sizeLabel?` with `sizeSystem` (UK/US/EU, since labels differ by region), `isBespoke`, `source` (catalogueMatch/manual/lookalike), `catalogueProductID?`, `productURL?`, `originalImageID`, `cutoutImageID?`, `notes`.
- **Outfit:** `name` and `occasion?`, with `items: [OutfitItem]`.
- **OutfitItem:** links an Outfit to a Garment, with `slot` and `layerOrder`. Slot rules (for example, full-body replaces top and bottom) live in pure, testable logic.
- **FavouriteBrand:** `name` and `origin` (manual/derived).
- **CatalogueProduct** is a DTO from the catalogue service and is **not persisted**. Garments snapshot the tags they need, so the wardrobe works offline and survives feed changes.

**Images:** an `ImageStore` service keeps files in Application Support, keyed by UUID (models store only IDs). This keeps the database small and makes a later upload to cloud storage straightforward.

## Architecture

- **SwiftUI + SwiftData + `@Observable`**, MainActor by default. `TabView` with a `NavigationStack` per tab. Sheets handle the add flow and onboarding.
- **Feature folders:** `Onboarding/`, `Wardrobe/`, `AddGarment/`, `Outfits/`, `Avatar/`, `Settings/`, `Services/`, `Models/`, `Shared/`.
- **Services are protocols injected through `Environment`.** This allows mocks in tests and Previews, and real implementations later:
  - `CatalogueService` takes a brand and query and returns ranked `[CatalogueProduct]`. v1 uses `BundledCatalogueService` (sample JSON shipped in the app). Later, `RemoteCatalogueService` will point at the backend.
  - `ImageStore`: save, load and delete by UUID.
  - `BackgroundRemover`: the Vision foreground-instance mask, run off the main actor as a nonisolated or `@concurrent` async function.
  - `ColourExtractor`: finds the dominant colour of the cutout.
  - Avatar rendering: a RealityKit 3D view of the Anny body behind the existing `AvatarView` API (the 2D placeholder drawing is kept only as a fallback).
- **Avatar geometry is a pure module.** `BodyProfile` goes in, and a proportioned silhouette comes out, with **anchor points** (neck, shoulder line, chest, waist, hips, knee, ankle). There is one base silhouette per body type; for fem bodies, bra size sets the bust depth and shape. Garment cutouts are scaled and placed by category onto those anchors. Because the module is pure, it is fully unit-testable and can be reused when moving to 3D.
- **Avatar setup (planned).**
  - An **asset catalogue** (bundled data) lists every part option (face shapes, hair styles, noses and so on) and every palette colour. Avatar parts are drawn as stacked layers, so one piece of art can be recoloured (skin tone, hair colour, eye colour) instead of drawing every combination.
  - An `AvatarView` composes body, face, hair and the base outfit from the profile. The face customiser, Home, the finale and the outfit builder all use it.
  - A `FaceCaptureService` protocol wraps the front camera, with a mock for tests and Previews. Camera capture needs AVFoundation (or UIKit's camera) because SwiftUI has no camera view, which is the documented exception to the SwiftUI-only rule. It also needs a camera usage description, and the selfie goes through the `ImageStore`.
  - Cropping the selfie to the face is pure geometry on top of Vision's face rectangle, so it can be unit tested.
  - The walk-on animation is a single module that plays the walk cycle, scales the avatar toward the viewer and hands off to Home. It is the only animation of the avatar.
- **Tests (Swift Testing):** measurement validation and unit conversion, UK↔US bra size conversion, avatar geometry, catalogue ranking, catalogue-to-garment tag mapping, filter logic, outfit slot rules, face customisation validity (every chosen ID exists in the catalogue, unknown IDs fall back), catalogue integrity (every part and colour resolves), selfie crop geometry, and persistence round-trips using an in-memory `ModelContainer`.

## Backend brainstorm (decision needed before milestone 9, not now)

**Why a server is eventually unavoidable**
1. Affiliate feeds are large catalogue files, one per brand, refreshed daily. They have to be downloaded, normalised into one schema and made searchable.
2. Affiliate API keys must not ship inside the app.
3. Cloud wardrobes and the website need shared storage and accounts.

| Option | What it is | Fit for Fit Check |
|---|---|---|
| **Supabase** (recommended lean) | Hosted Postgres with auth, file storage and server functions | Strong. SQL search across the catalogue, `pgvector` for photo-similarity matching later, the same database serves the website, and Postgres is portable if you outgrow it. |
| Firebase | Google's mobile backend (document database) | Good mobile SDKs, but weak at catalogue search (needs a paid add-on like Algolia). |
| Own server (e.g. FastAPI or Vapor) | Your own API and database on a host | Most control, but the most operations work for a solo founder. |
| CloudKit | Apple's iCloud database | Free and private, but Apple-only. A poor fit for a website and for server-side feed ingestion. |

**Data pipeline (later):** affiliate feed → nightly ingestion job → normalise (map brand categories to Fit Check categories, then derive season and formality from category, material and name; LLM-assisted classification is an option) → Postgres → search endpoint → app.

**v1 needs none of this.** The bundled catalogue sits behind the same protocol, so the backend choice can wait until the app works end to end.

## Milestones (build order)

Every milestone ends with: build and tests passing from the CLI, Previews rendering, and a short simulator check.

| # | Milestone | Done when |
|---|---|---|
| M0 | **Foundation:** folder layout, `ModelContainer`, tab shell with placeholders, preview sample data, conventions added to CLAUDE.md, this plan committed as `docs/PLAN.md` | App launches to three tabs; an empty test suite runs. |
| M1 | **Body profile, onboarding and Settings (done):** model, intro pages, avatar choice (Man and Woman cards for now), units, height and weight wheels, measurement form (skippable), fit preference, first-launch gating, and a Settings screen where everything entered so far can be edited, plus delete-all-data. The avatar setup is in M1b to M1d below | Profile persists across relaunch; validation, unit conversion and bra-size conversion are tested. |
| M1b | **3D avatar with Anny** (replaces the 2D placeholder art; see "3D avatar with Anny" below): spike, export pipeline, Swift shaping and skinning, RealityKit view, face on 3D, procedural walk | Swift matches Anny's own output on golden test bodies; the avatar renders and walks in 3D on device at a smooth frame rate. |
| M1c | **Face setup (built):** face choice page, front-camera selfie with face crop and the camera-denied fallback, the tabbed face customiser, the skin tone page, and **Settings → Avatar settings** for changing any of it | Both face paths end with a saved face; every choice persists and can be changed in Settings; customisation and crop logic are tested. Selfie checked on a physical iPhone. |
| M1d | **Finale and Home (built):** the "ready" page, the walk-on animation in front of the words, the fade to Home, and the Home tab with the avatar standing | Tapping the screen plays the walk once and lands on Home; Home shows the standing avatar; wardrobe-only users see the invitation instead. |
| M2 | **Wardrobe core (manual path):** `Garment`, `ImageStore`, camera/PhotosUI, manual tag form, grid, detail, edit, delete | Can add, edit and delete items with photos; persistence is tested. |
| M3 | **Filters + colour:** filter bar, `ColourExtractor`, brand list | Filters combine correctly (tested); colours are auto-filled. |
| M4 | **Background removal:** Vision cutout in the add flow, with the original image as fallback | Cutouts appear in the grid; the UI stays responsive while processing. |
| M5 | **Catalogue matching (bundled):** `CatalogueService` protocol, about 50–100 sample products across 3–5 brands, ranked candidates, "None of these" / bespoke / "looks like" paths | Ranking and tag mapping are tested; all three paths save correctly. |
| M6 | **Avatar from measurements:** geometry module, bodies reshaped by measurements (bust from bra size when set), garment anchor points. The art and face come from M1b and M1c | Avatar visibly changes with measurements; geometry is tested; previews cover several body profiles. |
| M7 | **Outfit builder:** slot carousels, garments drawn at anchor points, save and load outfits, outfits list | Can build, save and reopen outfits; slot rules are tested. |
| M8 | **v1 launch readiness:** empty states, Dynamic Type and VoiceOver, delete-all-data, privacy manifest and App Store privacy labels, app icon, onboarding copy. **Buy the paid developer account here**, then TestFlight. | TestFlight build installed by testers. |

**After v1 (roadmap, not yet planned in detail):**
- M9: backend and the first real affiliate feed.
- M10: accounts and cloud wardrobe sync.
- M11: (moved forward) the 3D avatar is now M1b. M11 becomes real 3D garments for the outfit builder, if the decal approach is not enough.
- M12: shop feed, sizing engine (measurements → brand size charts) and affiliate links.
- v3 (after the shop): accessories as a wardrobe category and outfit slot, starting with bags and hats.
- Then: the website, a survey on LiDAR scanning, and the auto-basket service (after legal review).

## Risks to keep in view
- **Feed access is chicken-and-egg.** Affiliate networks approve publishers who already have a live app or site. That is why v1 runs on a bundled catalogue and a strong manual path, so launch never depends on feed approval.
- **Season and formality are rarely explicit in feeds.** Brands tag category and often material, but season and formality usually have to be derived. Plan for a mapping layer and user correction.
- **Free developer account limits:** it covers simulator and on-device testing (7-day profiles) through M7. TestFlight, App Store and later cloud services need the paid account.
- **Face photo, measurements and bra size are personal data.** They stay on-device in v1, can be deleted from Settings, and are declared in the privacy manifest. The selfie needs a camera permission with a clear reason, a graceful path if it is denied, and must be included in "Delete all my data".
- **Avatar art is the biggest risk to the schedule.** The avatar setup needs two base bodies, a base outfit, a walk cycle, and a wide, inclusive range of face shapes, hairstyles and hair textures, and skin tones, all in one consistent style. Any asset source (a commissioned illustrator, a licensed pack, or an avatar library or API) must be checked for commercial licence terms, editing rights, working offline, privacy, and cost. Layered, recolourable art keeps the number of pieces manageable; a walk cycle multiplies the work, so it should be planned with the artist from the start.
- **A real photo on a stylised body may look odd.** How the selfie is shown (cropped onto the head, versus only informing hair and skin tone) should be tried early with real art.
- **The simulator has no camera.** The selfie flow can only be checked on a physical iPhone, which the free developer account allows with a 7-day profile.
- **Two regions means two size systems.** UK and US garment and bra labels differ, so every size is stored with its system. Affiliate networks also differ by region, which matters at M9.

## Verification
- After each milestone: run `xcodebuild build` and `xcodebuild test` with the shared scheme on an iOS 27 simulator. Both must pass before moving on.
- Previews: every new view gets a Preview using in-memory sample data and mock services.
- Manual simulator script per milestone (in the "Done when" column), e.g. M5: add an item from a bundled brand, add one with "None of these", add one marked bespoke, then confirm the tags and filters for each.
- Avatar setup (M1c, M1d): take a selfie on a physical iPhone, deny the camera permission and confirm the fallback, build an avatar face, change the skin tone, watch the walk-on finale and land on Home, then change each choice again in Settings.
- End of v1 (M8): a full run-through on a physical iPhone. Onboard, add 10 items through mixed paths, build and save 3 outfits, relaunch, and confirm everything persists. Then delete all data and confirm the app returns to onboarding.

## Open questions

The avatar setup (M1b to M1d) has been built on assumed answers to these, with placeholder art. The assumptions are recorded in [QUESTIONS.md](QUESTIONS.md) and need confirming:

1. **Where does the art come from?** Commission an illustrator, license an asset pack, or use an avatar-building library or API. This needs a short research step first (licence, offline use, style, range of options, cost). Everything in M1b to M1d depends on it, including who makes the walk cycle.
2. **Wording.** The exact text of the "ready" page, and the name for the "avatar face" option.
3. **Skin tone for selfie users.** Assumed yes: the body still needs a tone that matches the photo. Confirm.
4. **Home as a new first tab.** Assumed yes (Home, Wardrobe, Outfits, Settings). Confirm, and decide what a wardrobe-only user sees there.
5. **How the selfie appears on the avatar.** Cropped onto the head, or only used to suggest hair and skin tone? Decide once real art exists.
6. **Part list for the face customiser.** Starting with face shape, hair, eyes, eyebrows, nose and ears. Anything to add or drop for a first version (for example facial hair or glasses)?

The website has no fixed timeline; it follows the app when it's ready.
