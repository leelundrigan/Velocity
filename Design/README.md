# Velocity — design assets

Everything from the design canvas that can live in Xcode. Drop `Assets.xcassets` into the project, replacing the default catalog (or merge its folders). Every color and image has light and dark versions where the design differs.

Preview sheets: `icon-preview.png`, `colors-preview.png`, `images-preview.png`.

## What's in the catalog

### App icon
- **AppIcon**: closed indigo ring (option 1), 1024 × 1024 universal for iPhone and iPad, with default, dark and tinted versions. For iOS 26's layered "glass" icons, rebuild it in Icon Composer from `icon-source-svg/`.

### Colors
Xcode 15+ generates Swift names for every color set, e.g. `Color(.action)`, `.foregroundStyle(.dueSoonText)`.

**AccentColor** (catalog root): the app-wide tint, using iOS system blue.

**Colors / Semantic**: the design's color meanings (SPEC §8.2). Each uses the matching iOS system color, so it adapts to dark mode and Increase Contrast automatically.

| Color set | iOS color | Meaning |
|---|---|---|
| `Action` | system blue | Actions: add, Start, buttons, links |
| `Success` | system green | Finished: checkbox, velocity ring, finish swipe |
| `Focus` | system indigo | Focus mode: Focus ring, focus icon |
| `DueSoon` | system orange | Due today or tomorrow (icons, fills) |
| `Danger` | system red | Delete, overdue (icons, fills) |

**Colors / Surfaces**: backgrounds and structure, using iOS system colors.

| Color set | iOS color | Used for |
|---|---|---|
| `AppBackground` | grouped background | Screen background (light gray / black) |
| `CardBackground` | secondary grouped background | Task rows, cards, sheet |
| `ControlTrack` | system gray 5 | Segmented control track, ring track, capacity bar |
| `RowSeparator` | opaque separator | Lines between rows |
| `CheckboxBorder` | system gray | Empty checkbox outline |

**Colors / Components**: custom values from the mockups, where a system color isn't readable enough or a tint is needed.

| Color set | Light | Dark | Used for |
|---|---|---|---|
| `DueSoonText` | #C93400 | #FF9F0A | "Today" / "Tomorrow" date text |
| `OverdueText` | #D70015 | #FF453A | "Overdue · Nov 25" text |
| `FocusText` | #5856D6 | #A5A3FF | Focus capsule text |
| `FocusFill` | #5856D6 @ 14% | #5E5CE6 @ 22% | Focus capsule background |
| `StartPillText` | #0062CC | #4DA3FF | Start pill label |
| `StartPillFill` | #007AFF @ 12% | #0A84FF @ 20% | Start pill background |
| `EstimatePipOn` | #6C6C70 | #AEAEB2 | Filled estimate dots |
| `EstimatePipOff` | #D1D1D6 | #48484A | Empty estimate dots |
| `UndoToastBackground` | #E5E5EA | #2C2C2E | Undo toast |

**Colors / Brand**

| Color set | Light | Dark | Used for |
|---|---|---|---|
| `BrandBackground` | #0E0E1C | #0E0E1C | Behind the icon and side-menu mark |
| `LaunchBackground` | #F2F2F7 | #000000 | Launch screen background |

### Images (all vector; they stay sharp at any size)
**Images / Brand**
- `VelocityMark`: full-color rounded mark for the side menu. `Image(.velocityMark).resizable().frame(width: 34, height: 34)`
- `VelocityGlyph`: ring + check only, single color (template), for tinting anywhere.
- `LaunchMark`: ring + check for the launch screen (black check in light, white in dark).

**Images / Illustrations**
- `EmptyCurrent`: partly filled green ring with a check (Home, brand new).
- `EmptyNext`: stack of task cards (Next empty state; also the alternative Home illustration).
- `EmptyStateArrow`: dotted curved arrow pointing at ⊕. Template image, so tint it: `.foregroundStyle(.action)`.

## Not in the catalog (and why)
- **Sounds**: `.caf` files in `Velocity/Sounds`, because `AudioServicesPlaySystemSound` needs a file in the app bundle (SPEC §8.6).
  - `FinishPop`: the finish click (≈110 ms), the "Pop" candidate from the mockup. Played by `FinishSound.play()`.
  - `UnfinishTick`: a softer, falling tick for un-finishing. Not used yet: un-finishing is silent unless testers miss a sound.
  - They mix with the user's music and follow the ringer volume, not the media volume. The Ring/Silent switch mutes them; Do Not Disturb doesn't.
- **Launch screen**: configured in `Velocity/Info.plist` under the `UILaunchScreen` dictionary: `UIColorName` = `LaunchBackground`, `UIImageName` = `LaunchMark`, `UIImageRespectsSafeAreaInsets` = `YES`. Add these keys directly inside the existing Launch Screen entry; don't add a second `UILaunchScreen` key inside it, or iOS ignores the settings. The simulator caches launch screens, so delete the app before checking a change.
- **Spacing, corner radii, sizes, motion and type styles**: these can't be stored in an asset catalog. They're in `DesignTokens.swift`, taken from the mockups.
- **Icons**: every icon in the mockups is a built-in SF Symbol. See `SYMBOLS.md`.
- **Font**: SF Pro is built into iOS.
- **Later and Done empty-state illustrations**: designed, but not added yet. The files are on stories S205 (`EmptyLater`) and S206 (`EmptyDone`).
