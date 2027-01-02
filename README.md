# Velocity

**An iPhone task tracker, designed to learn how much you finish in a week, then plan the next one around it.**

Built with SwiftUI and SwiftData, with no third-party code. It's in development, and this repository holds the whole product: the code, the design spec and mockups, the tests, and the marketing.

<!-- TODO: add the website's addresses, then remove this comment.
**Prefer the story?** [The product case study](https://…) · [How it's built](https://…)
-->

https://github.com/user-attachments/assets/2ad5f0a5-ffdd-4207-ac3a-900dc04bfdd9

*A promo film showing the finished design. Some of what it shows isn't built yet: see [Project status](#project-status).*

## Where to look

| If you have | Look at |
|---|---|
| **2 minutes** | [Project status](#project-status) and [Architecture](#architecture), below |
| **10 minutes** | [`TaskStore.swift`](Velocity/Models/TaskStore.swift), where the rules for adding, starting, finishing and moving tasks live, and [its tests](VelocityTests/Models/TaskStoreTests.swift) |
| **An interest in debugging** | [Three bugs worth reading](#three-bugs-worth-reading) |
| **An interest in design** | [The spec](Design/SPEC.md) and [the mockups](Design/Velocity-Design-Mockups.pdf) |

## The idea

*This is how the finished app will work. Sizing works today; velocity and weekly planning aren't built yet.*

Most to-do lists let you add forever and never say you're full. Software teams solved this long ago: they measure how many points they finish each week, call it *velocity*, and plan from that number. Velocity brings that to work, school and home, in plain words.

1. **Size it.** Every task is Quick, Short, Medium or Long: one to four points.
2. **Finish it.** Your velocity is the average of up to your last three full weeks.
3. **Plan from it.** Tasks fill each week up to that number, and the rest waits.

## Project status

*As of January 1, 2027.*

| Works today | Designed, not built yet |
|---|---|
| Add, edit and paste tasks, one per line | The velocity number and its ring |
| Give a task a size | Planning by week |
| Start, finish, un-finish and reopen | The Focus timer |
| Drag tasks into order | The task details screen, due dates and to-dos |
| A Finished group that opens and closes | The Next, Later, Done, Stats and Settings screens |
| Sound and haptics, and a calmer finish animation with Reduce Motion | iCloud sync |

Some of what you'll see is a placeholder: the week in the title, "8 / 14 pts", and the menu and ⓘ buttons, which don't do anything yet.

Known accessibility gaps, all planned: reading each task as one item in VoiceOver, reordering with VoiceOver, and layouts at the largest text sizes. Next comes a TestFlight beta, then iCloud sync, then the App Store.

## Architecture

```mermaid
flowchart LR
    DB[(SwiftData)] -- "@Query" --> Home[HomeView]
    Home -- tasks --> Sections[HomeSections]
    Sections -- sections --> Rows[Task rows]
    Rows -- "start, finish, resize, drag" --> Home
    Home --> Store[TaskStore]
    Store -- changes --> DB
```

Data goes one way. Rows report what someone did, `TaskStore` makes the change, SwiftData saves it, and the screen follows. Typing a title is the exception: it edits the task directly.

| Decision | Why | Where |
|---|---|---|
| A task's list is worked out, never saved | It can't be in two lists, or in the wrong one | [`TaskItem.swift`](Velocity/Models/TaskItem.swift) |
| One method changes a task's state, and records it | History can't skip a step, so time and velocity can be trusted later | [`TaskItem.swift`](Velocity/Models/TaskItem.swift) |
| Order is a number between two neighbors | Moving one task saves one task, which also suits syncing | [`SortKey.swift`](Velocity/Models/SortKey.swift) |
| Sorting into sections is plain Swift, without SwiftUI | Tests can hand it an array | [`HomeSections.swift`](Velocity/Views/HomeSections.swift) |
| What changes on every frame isn't observed | Scrolling doesn't redraw the screen | [`EditingRowVisibility.swift`](Velocity/Views/EditingRowVisibility.swift) |
| Every field is optional or has a default | CloudKit asks for it, so sync shouldn't need a migration. Sync isn't built or tested yet | [`TaskItem.swift`](Velocity/Models/TaskItem.swift) |
| UIKit only where SwiftUI falls short | Each workaround says what's wrong and when to delete it | [`ListScroller.swift`](Velocity/Views/ListScroller.swift) |

### Three bugs worth reading

- **New tasks sometimes jumped to the top** ([`bf79360`](https://github.com/leelundrigan/Velocity/commit/bf79360)). A fetch limit was applied to what was on disk, before a pending delete was taken into account, so the result came back empty. Claude found the cause. I wrote a failing test, chose the fix, wrote it and checked it on my phone.
- **Scrolling froze for up to 405 ms** ([`4664201`](https://github.com/leelundrigan/Velocity/commit/4664201)). Sorting read every finished task's history about 14 times. Measured with Instruments on an iPhone 13 Pro Max with 100 finished tasks, the longest freeze is now 69 ms. Fixed with Claude.
- **The wrong task flashed after a drop** ([`5d1ac2f`](https://github.com/leelundrigan/Velocity/commit/5d1ac2f)). Early fixes didn't hold up on a real iPhone. Whether it happened depended on how many rows each section had. Fixed with Claude.

## Testing

About 80 unit tests check the rules: order, state, history and sections. About 35 UI tests use the app like a person would: tap, type, paste, drag and scroll.

A Git hook runs all of them in the background after a commit or push, on a separate copy of the code ([`ci.py`](.githooks/ci.py)). Turn it on once per clone:

```bash
git config core.hooksPath .githooks
python3 .githooks/ci.py status    # the latest result
```

Tests don't get the last word. I try features on my own iPhone too, and a story is done only when I accept it.

## Design

- **[Design spec](Design/SPEC.md):** every screen and rule, and a log of about 120 decisions with the reasons and the ideas that were rejected.
- **[Mockups](Design/Velocity-Design-Mockups.pdf):** 70 pages, light and dark.
- **[Design assets](Design/README.md):** colors, icon and images, and how they map to the code.
- **[Week bar prototype](Design/Week-Bar-Prototype.html):** download it and open it in a browser.
- **[Early stories](STORIES-ARCHIVED.md):** an archive of build notes and iOS findings from before the project moved to its own story tracker.

## Marketing

- **[Overview](Marketing/README.md):** the goals, and how we'll know they're met.
- **[Positioning](Marketing/Positioning.md):** who it's for, and how it differs from other apps.
- **[Brand spec](Marketing/brand-spec.md)** and **[launch plan](Marketing/launch-plan.md)**
- **Films:** [Dana, a working parent](Marketing/Promo/long/Velocity-Promo-Dana-Final.mp4) and [Maya, a student](Marketing/Promo/long/Velocity-Promo-Maya-Final.mp4), about a minute each.

## How it's made

I'm Lee Lundrigan, an iOS developer in San Francisco. Velocity was my idea, and I decide what gets built and why.

- **Code:** I wrote some of it, and Claude wrote some. Claude also guides me in places and reviews my code.
- **Design:** I worked out the spec with Claude, starting from references I chose. Claude generated the mockups, and I directed them in detail.
- **Planning and marketing:** AI agents help with both.

Work is split into small stories. I accept each one myself.

## Run it

You need an Xcode version with the iOS 27.2 SDK.

1. Clone the repository and open `Velocity.xcodeproj`.
2. Choose an iPhone simulator with iOS 27.2 and press Run.
3. To run it on your own iPhone, choose your team under Signing & Capabilities first.

## License

The source code is available to read, run and modify for noncommercial purposes under the [PolyForm Strict License 1.0.0](LICENSE), with an additional permission for private changes. It is **source-available, not open source**:

- **Allowed:** reading, running and changing the code for your own personal, noncommercial use.
- **Not allowed:** commercial use, or distributing this software or modified versions of it, including publishing it on the App Store or any other store.

The Velocity name, app icon and design assets are not licensed for reuse.

For any other use, contact the author.
