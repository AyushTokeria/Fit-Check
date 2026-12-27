# Question bank

Questions that need your decision. While you were away I answered each one to the best of my understanding, built on that answer, and recorded it here. When you say "continue", I'll ask you these. If an answer differs from what I assumed, we go back and change the work.

Status: **Open** (assumed, waiting for you), **Confirmed** (you agreed) or **Changed** (you chose differently, so the work is being updated to match).

All 25 were asked and answered on 2026-10-06 after the overnight build. The "What I assumed" column is the original assumption; "Your answer" is the decision.

## Avatar setup (from the plan's open questions)

| # | Question | What I assumed | Where it shows up | Status | Your answer |
|---|---|---|---|---|---|
| 1 | Where does the avatar art come from (commissioned, licensed pack, or an avatar library or API)? | Nothing is licensed yet, so the avatar is **placeholder vector art drawn in SwiftUI**, clearly marked as temporary. It is built in layers (body, outfit, face parts, hair) that are recoloured by skin tone and colour choices, so real art can replace it piece by piece. | `Fit Check/Avatar/` | Confirmed | Keep the placeholder art and decide the real source later. |
| 2a | What exactly should the "ready" page say? | "Are you ready to see yourself dressed?" | Ready page | Changed | The ready page says **"Make your wardrobe come to life"**. |
| 2b | What should the "avatar face" option be called? | The face choice offers **"Use my own face"** (selfie) and **"Design a face"**. | Face choice page | Confirmed | "Design a face". |
| 3 | Should selfie users also pick a skin tone? | **Yes.** The body still needs a tone that matches the photo, so everyone sees the skin tone page. | Onboarding order | Confirmed | Yes, everyone chooses a skin tone. |
| 4 | Is Home a new first tab, and what do wardrobe-only users see? | **Yes**: Home, Wardrobe, Outfits, Settings. Someone who skipped the avatar sees a "Create your avatar" message with a button that takes them to Settings. | Tabs, Home | Confirmed | Home is the first tab, as built. |
| 5 | How does the selfie appear on the avatar? | **Cropped to a circle and shown as the head** of the avatar. | Avatar, selfie step | Changed | The selfie **only suggests skin tone and hair colour**. Both paths then go through the face customiser, with those suggestions pre-filled. The photo is **kept on the device** (deleted with "Delete all my data"), so it can be shown and re-analysed. |
| 6 | Which parts can the face customiser change? | Face shape, hair (style, colour), eyes (colour), eyebrows (style, position, colour), nose and ears. No facial hair or glasses yet. | Face customiser | Changed | Add **facial hair and glasses** to the customiser. |

## Other decisions I made while building

| # | Question | What I assumed | Where it shows up | Status | Your answer |
|---|---|---|---|---|---|
| 7 | Spelling in the app's text: UK or US? | **US spelling** to match what you typed ("personalization"), so "personalized", not "personalised". | Measurements page | Changed | **Match the user's region**: UK spelling for UK users and US spelling for US users. |
| 8 | Should the Man and Woman labels stay on the avatar choice cards now that there are placeholder avatars? | **Yes, kept for now**, under a grey silhouette. Remove them when the real unlabelled avatars arrive. | Avatar choice page | Confirmed | Keep the Man and Woman labels for now. |
| 9 | Should pages slide horizontally or scroll vertically? | **Horizontal slide**, as now. | Page transitions | Confirmed | Horizontal slide. |
| 10 | Which fade is best for text? | Unchanged: ease-in over 0.9 seconds, whole block at once. Easy to change in one place (`FadeStyle`). | Text pages | Changed | **Different for each slide.** I chose a style per page (see the development log) for you to approve. |
| 11 | What happens when the camera isn't available or permission is denied? | The selfie page explains and offers **"Design a face"** instead. The simulator has no camera, so the selfie can only be tested on a real iPhone. | Selfie page | Changed | When the camera isn't available or is denied, **let them pick a photo from the library instead**. |
| 12 | What is the base outfit? | A plain **grey t-shirt and dark trousers**, the same for everyone. | Avatar, finale | Changed | **White t-shirt and jeans.** |
| 13 | How many skin tones? | **Ten**, from very light to very deep. The list is one array and easy to change. | Skin tone page | Changed | **Twelve** skin tones. |
| 14 | How long is the walk-on? | About **4 seconds**, with the avatar scaling up toward the viewer, then the words fade as Home appears. | Finale | Confirmed | About four seconds. |
| 15 | Should the Profile code be renamed to Settings? | **Yes**, done: the folder and view are now named Settings. | Code | Confirmed | The Profile code is now Settings. |

| 16 | What if no face is found in the selfie? | The photo is cropped to a **centred square** instead, and the person can retake it. | Selfie | Changed | **Ask them to retake** until a face is found (no centred-crop fallback). |
| 17 | Switching from a selfie to a designed face: keep the photo? | **Delete it**, so no unused personal photo stays on the device. (Going back later means taking a new one.) | Settings, Face | Changed | No longer applies: the selfie is kept (see 5). |
| 18 | When does Home show the avatar? | Only when **all seven body measurements** are set. Anyone else sees "No avatar yet" with a button to Settings. | Home | Changed | **Always show an avatar** on Home, with default proportions if measurements are missing. |
| 19 | Can the walk-on be skipped by tapping? | **No.** It lasts about four seconds, has no Back button, and tapping does nothing. With Reduce Motion on the walk is skipped. | Finale | Confirmed | No skipping; the walk always plays. |
| 20 | Should the skin tone page start with a tone already chosen? | **Yes**, "Light medium" is preselected so Next is always available. | Skin tone | Changed | **Nothing preselected.** The avatar stays default grey until a tone is chosen, and Next waits for a choice. |
| 21 | Are the colours blue and pink acceptable hair colours? | **Yes**, alongside the natural ones, because people dye their hair. | Face customiser | Confirmed | Keep blue and pink. |
| 22 | Should the selfie also allow a photo from the library? | **No, camera only**, as you asked for a selfie. | Selfie | Changed | Camera only, **except** as a fallback when the camera isn't available (see 11). |
| 23 | Where do Avatar settings live? | A section called **Avatar settings** in Settings with Base avatar, Face and Skin tone. | Settings | Changed | The section is called **"Your avatar"**. |
| 24 | What is the placeholder avatar's base outfit colour? | A grey t-shirt and dark slate trousers with black shoes, whatever the skin tone. | Avatar | Changed | See 12: white t-shirt and jeans. |

| 25 | The simulator named in CLAUDE.md ("iPhone 18 Pro") no longer exists on this machine. Which simulator should the build and test commands use? | I used **iPhone 18 Pro Max** (the one that was booted) for everything and left CLAUDE.md unchanged. | CLAUDE.md | Confirmed | iPhone 18 Pro Max. |

(More questions will be added below as they come up.)

## New questions from the Anny spike

| # | Question | What I recommend | Where it shows up | Status |
|---|---|---|---|---|
| 26 | Anny's base mesh is a nude mannequin, including the child bodies. Should the avatar **always be rendered clothed**, with no way to remove the outfit and no screen, export or screenshot showing the bare mesh? | **Yes, always clothed**, stylised and non-detailed, and have the App Store guidelines on minors checked before real users see it. | 3D avatar | Open |
| 27 | Should the avatar's age range be limited (for example no babies), or kept as wide as Anny allows? | Keep the full range available in the model, and decide what the app offers after the policy above. | 3D avatar, onboarding | Open |
| 28 | Hair, eyes, eyebrows, facial hair and glasses are not part of Anny. Where should they come from? | A short sourcing step for CC0 assets that fit Anny's mesh (MakeHuman publishes some, each with its own licence), falling back to simple modelled pieces. | Face on 3D | Open |
| 29 | How should wardrobe photos appear on a 3D body: decals projected onto the body, a 2D overlay on a snapshot of the 3D pose, or real 3D garments later? | Decide before the outfit builder (M7). A 2D overlay on a snapshot is the simplest start; real 3D garments are the biggest job. | Outfit builder | Open |
| 30 | Is an app asset of roughly 10 to 25 MB for the body model acceptable? | Yes, within App Store limits, and it can be measured after the export step. | App size | Open |

Questions 26 to 28 and 30 no longer apply: Anny is not being used (2026-12-26). Question 29 is still open, though modelled 3D garments now work on the avatar.

## New questions from the height-only avatar

| # | Question | What I assumed | Where it shows up | Status |
|---|---|---|---|---|
| 31 | "Generic, only changing in height" removes body shape. Does it also remove the skin tone, face customiser and selfie? | Nothing removed. Those pages still work on the 2D placeholder, but the 3D avatar on Home ignores them for now. | Home, onboarding, Settings | Open |
| 32 | Should the masculine and feminine base avatars become the one generic avatar? | Kept in onboarding for now; Home shows one avatar for everyone. | Avatar choice page | Open |
