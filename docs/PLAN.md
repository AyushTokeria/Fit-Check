# Fit Check: Product and Build Plan (v1)

## Context

Fit Check is a startup / App Store app that turns a user's real wardrobe into outfits worn by a body-accurate avatar. Later, it becomes a shopping layer that already knows the user's size. The repo exists already: SwiftUI, iOS 27 target, Swift Testing, MainActor-by-default with approachable concurrency, shared scheme, and CLI build and test passing. Development happens in Claude Code (VS Code), with Xcode used for Previews, the simulator and signing.

This plan fixes v1 scope, screens, data model, architecture and a build order. Each milestone is one Claude Code session that ends with build and tests green.

### Decisions captured from the user
| Topic | Decision |
|---|---|
| v1 scope | Wardrobe + avatar + outfits. **No shop in v1.** |
| Launch regions | **UK and US** first. |
| Avatar | 2D first, 3D mannequin later. User picks a **masc or fem** body. Face from a **photo only** (no LiDAR or face scan). |
| Measurements | Height, shoulders, chest, waist, hips, torso length, leg length (inseam), other lower-body measurements, fit preference. **Bra size is an optional measurement added later in Settings** (not asked during onboarding, and not tied to the avatar choice); when set, it shapes the avatar's bust. |
| Bras | A wardrobe category of their own (under Underwear & lingerie). |
| Product data | Official APIs/feeds only, no scraping. "Only brands we have data for" is fine at launch. |
| Failed match | Show a list of similar candidates. A manual path is needed for unbranded or bespoke items. |
| Shop / money | Later stage. Affiliate links first. Auto-basket and direct purchase only after legal work and partnerships. |
| Sync | One device for v1. Cloud later, because a website is planned. |
| Backend | Undecided. See the brainstorm below. |
| Dev account | Free team for now. |

## v1 product scope

**In:** onboarding with measurements, an optional face photo, adding garments (photo → background removal → brand match or manual tags), wardrobe browsing with filters, a 2D avatar built from measurements, an outfit builder, saved outfits, editing your profile, and deleting all your data.

**Out (later):** shop feed, sizing engine, affiliate links, accounts and cloud sync, 3D avatar, website, auto-basket, subscriptions, and accessories such as bags and hats (v3).

## Screens and user flow

```
First launch → Welcome → Tagline → Avatar choice (two base avatars) → Personalise → Region (UK/US) → Units → Height → Weight → Measurements (skippable) → Fit preference → Face photo (optional, skippable) → Avatar preview → Tabs
Tabs: Wardrobe | Outfits | Profile        (Shop tab added in v2)
```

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
- **Profile:** edit region, body type, measurements, bra size and fit preference, replace or remove the face photo, favourite brands (stored now for the v2 shop), units, and "Delete all my data".

## Data model (SwiftData, local)

All IDs are client-generated `UUID`s, and every model has `createdAt`/`updatedAt`, so cloud sync can be added later without migrating identity.

- **BodyProfile** (single instance): measurements in cm (`Double`) for height, shoulders, chest, waist, hips, torso length, inseam and thigh. Also `fitPreference` (slim/regular/relaxed), `region` (UK/US), `preferredUnits` (defaults from region, switchable anywhere), an optional `facePhotoID`, `bodyType` (masc/fem), and an optional `braSize`.
- **BraSize** (value type, optional, set in Settings): `band` (number), `cup` (letter) and `system` (UK/US), **stored as the user entered it**. UK and US cup letters diverge above D (for example UK FF is roughly US G), so conversion is a tested lookup table, never string math.
- **Garment:** `category` (including **Underwear & lingerie**, with a **Bra** subcategory), `subcategory`, `brand?`, `productName`, `primaryColour` (hex plus a named bucket), `materials: [String]`, `seasons: Set<Season>`, `formality` (casual/smart-casual/business/formal), `sizeLabel?` with `sizeSystem` (UK/US/EU, since labels differ by region), `isBespoke`, `source` (catalogueMatch/manual/lookalike), `catalogueProductID?`, `productURL?`, `originalImageID`, `cutoutImageID?`, `notes`.
- **Outfit:** `name` and `occasion?`, with `items: [OutfitItem]`.
- **OutfitItem:** links an Outfit to a Garment, with `slot` and `layerOrder`. Slot rules (for example, full-body replaces top and bottom) live in pure, testable logic.
- **FavouriteBrand:** `name` and `origin` (manual/derived).
- **CatalogueProduct** is a DTO from the catalogue service and is **not persisted**. Garments snapshot the tags they need, so the wardrobe works offline and survives feed changes.

**Images:** an `ImageStore` service keeps files in Application Support, keyed by UUID (models store only IDs). This keeps the database small and makes a later upload to cloud storage straightforward.

## Architecture

- **SwiftUI + SwiftData + `@Observable`**, MainActor by default. `TabView` with a `NavigationStack` per tab. Sheets handle the add flow and onboarding.
- **Feature folders:** `Onboarding/`, `Wardrobe/`, `AddGarment/`, `Outfits/`, `Avatar/`, `Profile/`, `Services/`, `Models/`, `Shared/`.
- **Services are protocols injected through `Environment`.** This allows mocks in tests and Previews, and real implementations later:
  - `CatalogueService` takes a brand and query and returns ranked `[CatalogueProduct]`. v1 uses `BundledCatalogueService` (sample JSON shipped in the app). Later, `RemoteCatalogueService` will point at the backend.
  - `ImageStore`: save, load and delete by UUID.
  - `BackgroundRemover`: the Vision foreground-instance mask, run off the main actor as a nonisolated or `@concurrent` async function.
  - `ColourExtractor`: finds the dominant colour of the cutout.
  - `AvatarRenderer`: the v1 `Avatar2DView`, with a RealityKit 3D version later behind the same input.
- **Avatar geometry is a pure module.** `BodyProfile` goes in, and a proportioned silhouette comes out, with **anchor points** (neck, shoulder line, chest, waist, hips, knee, ankle). There is one base silhouette per body type; for fem bodies, bra size sets the bust depth and shape. Garment cutouts are scaled and placed by category onto those anchors. Because the module is pure, it is fully unit-testable and can be reused when moving to 3D.
- **Tests (Swift Testing):** measurement validation and unit conversion, UK↔US bra size conversion, avatar geometry, catalogue ranking, catalogue-to-garment tag mapping, filter logic, outfit slot rules, and persistence round-trips using an in-memory `ModelContainer`.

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
| M1 | **Body profile + onboarding:** model, region and body-type pickers, intro pages, avatar choice, units, height and weight wheels, measurement form (cm/in, validation ranges, skippable), fit preference, first-launch gating (bra size is entered later in Settings) | Profile persists across relaunch; validation, unit conversion and bra-size conversion are tested. |
| M2 | **Wardrobe core (manual path):** `Garment`, `ImageStore`, camera/PhotosUI, manual tag form, grid, detail, edit, delete | Can add, edit and delete items with photos; persistence is tested. |
| M3 | **Filters + colour:** filter bar, `ColourExtractor`, brand list | Filters combine correctly (tested); colours are auto-filled. |
| M4 | **Background removal:** Vision cutout in the add flow, with the original image as fallback | Cutouts appear in the grid; the UI stays responsive while processing. |
| M5 | **Catalogue matching (bundled):** `CatalogueService` protocol, about 50–100 sample products across 3–5 brands, ranked candidates, "None of these" / bespoke / "looks like" paths | Ranking and tag mapping are tested; all three paths save correctly. |
| M6 | **2D avatar:** geometry module, `Avatar2DView`, masc and fem silhouettes (bust from bra size), optional face-photo crop on the head | Avatar visibly changes with measurements; geometry is tested; previews cover several body profiles. |
| M7 | **Outfit builder:** slot carousels, garments drawn at anchor points, save and load outfits, outfits list | Can build, save and reopen outfits; slot rules are tested. |
| M8 | **v1 launch readiness:** empty states, Dynamic Type and VoiceOver, delete-all-data, privacy manifest and App Store privacy labels, app icon, onboarding copy. **Buy the paid developer account here**, then TestFlight. | TestFlight build installed by testers. |

**After v1 (roadmap, not yet planned in detail):**
- M9: backend and the first real affiliate feed.
- M10: accounts and cloud wardrobe sync.
- M11: 3D avatar (RealityKit).
- M12: shop feed, sizing engine (measurements → brand size charts) and affiliate links.
- v3 (after the shop): accessories as a wardrobe category and outfit slot, starting with bags and hats.
- Then: the website, a survey on LiDAR scanning, and the auto-basket service (after legal review).

## Risks to keep in view
- **Feed access is chicken-and-egg.** Affiliate networks approve publishers who already have a live app or site. That is why v1 runs on a bundled catalogue and a strong manual path, so launch never depends on feed approval.
- **Season and formality are rarely explicit in feeds.** Brands tag category and often material, but season and formality usually have to be derived. Plan for a mapping layer and user correction.
- **Free developer account limits:** it covers simulator and on-device testing (7-day profiles) through M7. TestFlight, App Store and later cloud services need the paid account.
- **Face photo, measurements and bra size are personal data.** They stay on-device in v1, can be deleted from Profile, and are declared in the privacy manifest.
- **Two regions means two size systems.** UK and US garment and bra labels differ, so every size is stored with its system. Affiliate networks also differ by region, which matters at M9.

## Verification
- After each milestone: run `xcodebuild build` and `xcodebuild test` with the shared scheme on an iOS 27 simulator. Both must pass before moving on.
- Previews: every new view gets a Preview using in-memory sample data and mock services.
- Manual simulator script per milestone (in the "Done when" column), e.g. M5: add an item from a bundled brand, add one with "None of these", add one marked bespoke, then confirm the tags and filters for each.
- End of v1 (M8): a full run-through on a physical iPhone. Onboard, add 10 items through mixed paths, build and save 3 outfits, relaunch, and confirm everything persists. Then delete all data and confirm the app returns to onboarding.

## Open questions
None. The website has no fixed timeline; it follows the app when it's ready.
