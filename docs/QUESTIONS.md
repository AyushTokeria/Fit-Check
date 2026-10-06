# Question bank

Questions that need your decision. While you were away I answered each one to the best of my understanding, built on that answer, and recorded it here. When you say "continue", I'll ask you these. If an answer differs from what I assumed, we go back and change the work.

Status: **Open** (assumed, waiting for you), **Confirmed** (you agreed) or **Changed** (you chose differently and the work was updated).

## Avatar setup (from the plan's open questions)

| # | Question | What I assumed | Where it shows up | Status |
|---|---|---|---|---|
| 1 | Where does the avatar art come from (commissioned, licensed pack, or an avatar library or API)? | Nothing is licensed yet, so the avatar is **placeholder vector art drawn in SwiftUI**, clearly marked as temporary. It is built in layers (body, outfit, face parts, hair) that are recoloured by skin tone and colour choices, so real art can replace it piece by piece. | `Fit Check/Avatar/` | Open |
| 2a | What exactly should the "ready" page say? | "Are you ready to see yourself dressed?" | Ready page | Open |
| 2b | What should the "avatar face" option be called? | The face choice offers **"Use my own face"** (selfie) and **"Design a face"**. | Face choice page | Open |
| 3 | Should selfie users also pick a skin tone? | **Yes.** The body still needs a tone that matches the photo, so everyone sees the skin tone page. | Onboarding order | Open |
| 4 | Is Home a new first tab, and what do wardrobe-only users see? | **Yes**: Home, Wardrobe, Outfits, Settings. Someone who skipped the avatar sees a "Create your avatar" message with a button that takes them to Settings. | Tabs, Home | Open |
| 5 | How does the selfie appear on the avatar? | **Cropped to a circle and shown as the head** of the avatar. | Avatar, selfie step | Open |
| 6 | Which parts can the face customiser change? | Face shape, hair (style, colour), eyes (colour), eyebrows (style, position, colour), nose and ears. No facial hair or glasses yet. | Face customiser | Open |

## Other decisions I made while building

| # | Question | What I assumed | Where it shows up | Status |
|---|---|---|---|---|
| 7 | Spelling in the app's text: UK or US? | **US spelling** to match what you typed ("personalization"), so "personalized", not "personalised". | Measurements page | Open |
| 8 | Should the Man and Woman labels stay on the avatar choice cards now that there are placeholder avatars? | **Yes, kept for now**, under a grey silhouette. Remove them when the real unlabelled avatars arrive. | Avatar choice page | Open |
| 9 | Should pages slide horizontally or scroll vertically? | **Horizontal slide**, as now. | Page transitions | Open |
| 10 | Which fade is best for text? | Unchanged: ease-in over 0.9 seconds, whole block at once. Easy to change in one place (`FadeStyle`). | Text pages | Open |
| 11 | What happens when the camera isn't available or permission is denied? | The selfie page explains and offers **"Design a face"** instead. The simulator has no camera, so the selfie can only be tested on a real iPhone. | Selfie page | Open |
| 12 | What is the base outfit? | A plain **grey t-shirt and dark trousers**, the same for everyone. | Avatar, finale | Open |
| 13 | How many skin tones? | **Ten**, from very light to very deep. The list is one array and easy to change. | Skin tone page | Open |
| 14 | How long is the walk-on? | About **4 seconds**, with the avatar scaling up toward the viewer, then the words fade as Home appears. | Finale | Open |
| 15 | Should the Profile code be renamed to Settings? | **Yes**, done: the folder and view are now named Settings. | Code | Open |

| 16 | What if no face is found in the selfie? | The photo is cropped to a **centred square** instead, and the person can retake it. | Selfie | Open |
| 17 | Switching from a selfie to a designed face: keep the photo? | **Delete it**, so no unused personal photo stays on the device. (Going back later means taking a new one.) | Settings, Face | Open |
| 18 | When does Home show the avatar? | Only when **all seven body measurements** are set. Anyone else sees "No avatar yet" with a button to Settings. | Home | Open |
| 19 | Can the walk-on be skipped by tapping? | **No.** It lasts about four seconds, has no Back button, and tapping does nothing. With Reduce Motion on the walk is skipped. | Finale | Open |
| 20 | Should the skin tone page start with a tone already chosen? | **Yes**, "Light medium" is preselected so Next is always available. | Skin tone | Open |
| 21 | Are the colours blue and pink acceptable hair colours? | **Yes**, alongside the natural ones, because people dye their hair. | Face customiser | Open |
| 22 | Should the selfie also allow a photo from the library? | **No, camera only**, as you asked for a selfie. | Selfie | Open |
| 23 | Where do Avatar settings live? | A section called **Avatar settings** in Settings with Base avatar, Face and Skin tone. | Settings | Open |
| 24 | What is the placeholder avatar's base outfit colour? | A grey t-shirt and dark slate trousers with black shoes, whatever the skin tone. | Avatar | Open |

| 25 | The simulator named in CLAUDE.md ("iPhone 18 Pro") no longer exists on this machine. Which simulator should the build and test commands use? | I used **iPhone 18 Pro Max** (the one that was booted) for everything and left CLAUDE.md unchanged. | CLAUDE.md | Open |

(More questions will be added below as they come up.)
