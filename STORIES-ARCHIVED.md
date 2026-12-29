> **Archive.** Stories are now managed in the Velocity story tracker. This
> file is kept for its build notes, decisions, test lists and iOS findings.
> Don't check stories off here or follow its "Up next" order.

# Velocity — Feature Stories (Phase 1)

Broken down from the design canvas and `Design/SPEC.md` (synced with rev. 68, 2026-12-29). Grouped by screen and feature, roughly in build order. Check a story off when it's done. Section references (§) point to `Design/SPEC.md`. Where the spec and the mockups disagree, **the spec wins** (changed 2026-12-28); tell the design chat, so the mockup can be fixed. Use the mockups for the look of anything the spec doesn't describe.

Story IDs are stable so they can be referenced in commits and PRs (e.g. `HOME-03`).

Some stories have a **Tests:** sub-list. These are test cases for model code that already exists, written and checked off together with the first feature that depends on it. A story isn't done until its tests pass.

**Sizes** use the app's own estimates, after each story title: `Q 1` Quick · `S 2` Short · `M 3` Medium · `L 4` Long (points). First pass 2026-12-23; adjust them as stories turn out bigger or smaller. A story bigger than Long is a sign to split it.

**Forecast** (update every couple of weeks):

| Date | Total | Done (incl. partly built) | Left | Pace (pts / week) | Forecast at that pace |
|---|---|---|---|---|---|
| 2026-12-23 | 270 | ~54 (20%) | ~216 | ~12.7 (since 2026-11-24) | late April 2027 (range late March – late June) |

2026-12-28: NEXT-07 (4) and NEXT-08 (3) were added from SPEC rev. 65, so the total is now 277. The forecast isn't recalculated yet.

"Done" counts checked stories in full and partly built ones by a rough fraction, so it needs a judgment call. **Priority: close out the stories already in progress** (FND-02…06, HOME-01, 03…06, 08, 10, 12…14, 16, 17, ROW-01, NEXT-05) before starting many new ones, so progress shows up as checked stories and the pace is easier to measure.

**Up next (decided 2026-12-23):** finish and reopen from the checkbox are built (HOME-06). Order from here:
1. **Finish the finish flow** while it's fresh: the `HomeSections` refactor (arrays computed once in `init`), then HOME-10 (finished rows wait `Motion.finishMoveDelay`, then move; un-finish; decision 91), then the polish: HOME-07 (check animation, haptic, sound). "Leaving the screen" means backgrounding and opening Finished for now; switching lists is hooked up with the side menu.
2. **Estimate menu** (ROW-02, decision 90): the `TaskStore` method first, then the menu.
3. **Side menu and the Next screen** (MENU-01…, NEXT-01…03).
4. **Editor** (EDIT-01, then ROW-04 for ⓘ).

---

## 0. Foundation

- [x] **FND-01 · Project setup** `S 2` — Create the SwiftUI app target for the latest iOS, iPhone only, with SwiftData. Light/dark appearance follows the system. (§11)
- [ ] **FND-02 · CloudKit-ready data model** `M 3` — Define `TaskItem`, `TaskStateChange`, `PomodoroSession`, `PomodoroInterval`, `ChecklistItem` and `Comment` following CloudKit rules from day one: every property optional or defaulted, no unique constraints, optional relationships with inverses. (§3.1, §11)
  - Tests:
    - [x] Schema smoke test: an in-memory `ModelContainer` with all six models builds, and a `TaskItem` can be inserted and fetched
- [ ] **FND-03 · Task fields** `S 2` — Title, description (property named `details`), estimate (1–4, default Quick), due date, optional due time, focus mode, frozen flag, sort index (`sortIndex`), created date. (§3.1)
- [ ] **FND-04 · State changes & history** `M 3` — Every lifecycle change (unstarted / started / finished) is recorded as an append-only `TaskStateChange` with a timestamp. Tasks can move freely between states. (§3.2)
  - **One exception to append-only** (rev. 42, 2026-12-17, decision 75): **Undo from a toast retracts the action.** It deletes the `TaskStateChange` the action created and restores the previous `sortIndex`, so history and time totals look as if the action never happened. Only if that entry is still the task's latest; otherwise Undo appends a reversing entry. Every other change, including Unstart from the row and status changes in the editor, stays append-only. See FND-11.
- [ ] **FND-05 · Derived list membership** `M 3` — Compute which list a task is in (Current, Next, Later, Done) from its state, frozen flag and finish date, never from a stored field. (§3.3)
  - Progress (`7a9e1e5`): `TaskList` (`inProgress`, `finished`, `next`, `later`) and `TaskItem.list`, computed from `state` and `isFrozen`. A `switch` on `state`, so a new state won't compile until it's mapped. Not `CaseIterable`: the case order means nothing, and each screen orders its own sections.
  - Where a task **belongs** (`list`) is separate from where it's **shown**. The view keeps tasks in their previous section for a while (HOME-10 finished rows, HOME-05 editing).
  - Not yet: **Done**. `.finished` covers every finished task for now. Splitting Done (finished in a past iteration) from Current's Finished needs the current iteration's start, which isn't a property of the task (FND-07).
  - Tests:
    - [x] All six `state` × `isFrozen` combinations (`TaskItemTests.taskBelongsToList`). For a frozen started or finished task (shouldn't happen: freezing unstarts, §3.4), the state wins. Mutation-checked: checking `isFrozen` first fails only those two rows.
    - [x] `TaskItem.finishedAt`: the latest finish time, `nil` unless the task is finished (`TaskItemTests.finishedAtIsTheLatestFinish`, 6 sequences incl. reopened, finished twice, sent back to Next). Needed again for Done and velocity (FND-08). Mutation-checked: removing the `state == .finished` guard fails the three "not finished" rows. (`332eefc`)
    - [ ] Done vs Finished by finish date and iteration start (with FND-07)
- [ ] **FND-06 · Sort keys for ordering** `S 2` — Use fractional / lexicographic sort keys so reordering works without renumbering and won't conflict across devices. (§11)
- [ ] **FND-07 · Iterations** `L 4` — Weekly iterations, Sunday 00:00 → Saturday 23:59 local time, computed from the calendar. Rollover runs on launch / foreground and catches up on missed weeks. (§4)
- [ ] **FND-08 · Velocity calculation** `M 3` — Average points finished over the last 3 completed iterations (default 10 until there's history; first partial week excluded). A task counts in the iteration it was *most recently* finished. (§5.1–5.2)
  - Rev. 50 (2026-12-23, §5.1, decision 81): **reset after inactivity.** After 3 completed iterations in a row with zero points, velocity goes back to the default (10) and stays there until an iteration with finished points completes; averaging restarts from that iteration and the idle ones no longer count. Keep 3 as a named constant next to the default (a setting later, SET-01).
    - *Proposed, not final:* round to the nearest whole point, never below 1.
- [ ] **FND-09 · Time tracking** `M 3` — Total task time is the sum of every period spent in the started state, derived from state history. Pomodoro sessions don't affect it. (§6)
  - Rev. 50 (2026-12-23, §6, decision 80): **elapsed time, no pause.** Time runs from start to finish, including nights and breaks; it isn't hours of work. A user who can't continue un-starts the task, which stops the clock. Several started tasks each count their own time.
    - *Proposed format:* "42m" · "3h 05m" · "2d 1h" from 24 hours.
    - **"Show time spent" setting** (on by default, SET-01): off hides task time everywhere in the UI (rows, the editor's Status header, History totals, Done group totals, the time parts of Stats, and their VoiceOver text). Time is still recorded. The Focus timer isn't affected.
    - Open question in SPEC: do testers understand it as time since starting, and do they un-start tasks?
- [x] **FND-10 · Design tokens** `M 3` — Semantic colors (action blue, finished green, focus indigo, due-soon orange, danger red) with light/dark variants in the asset catalog (FND-12), plus SF Pro type styles, corner radii, spacing, sizes and motion in `DesignTokens.swift`. Views use these tokens, never literal values; that applies to every UI story as it's built. (§8.1–8.5)
  - Remaining:
    - [x] Type styles scale with Dynamic Type: screen titles `.largeTitle.weight(.heavy)` (removed in rev. 49: screen titles are now the system navigation title, HOME-01), section titles `.title3.weight(.heavy)`, row titles `.body.weight(.semibold)`, meta `.footnote`, editor headers `.caption.weight(.semibold)` uppercase. No fixed point sizes. The timer's capped scaling is built with FOC-02. (§8.3 rev. 18, X-03)
    - [x] Semantic color sets checked against §8.2: Action, Success, Focus, DueSoon and Danger reference system colors; only the Component sets use fixed values (§8.2, rev. 17)
    - [x] §8.3 weights reconciled with the mockups: screen and section titles heavy, row titles semibold, body and meta regular, editor headers semibold; matches `DesignTokens.swift` (§8.3, rev. 17)
- [ ] **FND-11 · Undo** `L 4` — A shared undo mechanism plus a toast ("Moved to Later · Undo", 4 s) for every move, state change and delete. No confirmation dialogs. (§1, §3.4)
  - Rev. 42 (2026-12-17, §3.2, §6, §11, decision 75): **Undo of a state change retracts it.** Applies to every state-changing toast: Start, Finish, Unstart, Reopen, Freeze, Thaw.
    - The toast's undo closure keeps the **ID of the `TaskStateChange` the action created** and the **previous `sortIndex`**, and restores exactly those: delete that entry, put the key back. Syncs as an ordinary CloudKit delete.
    - Safety condition: delete only if that entry is still the task's latest history entry. Otherwise append a reversing entry.
    - Undoing a Finish takes the points back off the velocity ring; the one-time celebration doesn't replay for the same crossing. Undoing an Unstart restores one continuous started period.
    - Each new toast replaces the previous one; Undo reverses only the latest (HOME-09).
    - Rev. 51 (decision 89): **"Reopened · Undo"** after every reopen, from the Finished group or Done. Undo deletes the reopen's history entry, which brings back the original finish time (`finishedAt` comes from history), and restores the old key, so the task returns to its place, including in a past week's Done group and that week's points.
    - Tests: retracting removes exactly the created entry and restores state and key; the reversing entry is appended when the entry is no longer the latest; time totals unchanged after a retracted Start.
- [x] **FND-12 · Asset catalog & app icon** `M 3` — Colors, illustrations, the app icon (light, dark and tinted, from `Design/icon-source-svg`), the side-menu mark and the sounds, all imported into `Assets.xcassets`. (§8.1, `Design/README.md`)
  - Rev. 59 (2026-12-25, decision 44): indigo was compared with green and kept. No asset changes.
- [x] **FND-13 · Launch screen** `Q 1` — `UILaunchScreen` in `Info.plist` using the `LaunchBackground` color and `LaunchMark` image, verified in light and dark mode. (§9.10, `Design/README.md`)
- [x] **FND-14 · Rebalance sort keys** `M 3` — When there's no room left between two `sortIndex` values, renumber the tasks 0…n in their current order, then insert. On demand only, never at launch (FND-06). Midpoint inserts halve the gap each time, so about 50 inserts in the same spot (Return or paste mid-list, HOME-12; drag and drop, NEXT-05) leave no room: `SortKey.between` throws `noRoom`. Rebalancing restores the gaps, unlike falling back to the end of the list, which would send every later insert in that spot to the bottom. Deferred from HOME-12 (2026-12-12); done 2026-12-16, before NEXT-05.
  - Built (2026-12-16): `TaskStore.keys(count:between:)` is the only place that catches `noRoom`. It reads the bounds (a closure, so they can be read twice), asks `SortKey.between`, and on `noRoom` calls `rebalance()`, reads the bounds **again** (renumbering changes them) and asks once more. A second `noRoom` isn't caught: after a rebalance neighbours are 1 apart, so it would be a bug, and it reaches the caller, which logs it. No loop, no retry in the view: callers change nothing before their keys exist (see `applyLineBreaks`), so only the key calculation is repeated. Used by `createTasks` (Return and paste); NEXT-05's move uses the same helper with its own bounds.
  - Order is `sortIndex`, then `createdAt` for ties (duplicates from older builds), in both `rebalance()` and `HomeView`'s `@Query`, so a rebalance never visibly swaps rows. Sorted in memory after an unlimited fetch, which includes unsaved inserts and skips pending deletes (as in `nextSortIndex()`).
  - Decided (were open questions):
    - Renumber every task, not one list: `sortIndex` is global until lists exist (FND-05). Even a few thousand tasks take milliseconds. Revisit with per-list ordering.
    - Don't save: renumbered tasks are pending changes like everything else `TaskStore` changes; `saveOrDiscard` or autosave writes them. Only tasks whose index changes are written. (Exception since 2026-12-16: a drag-and-drop move saves, rebalanced keys included; see NEXT-05.)
  - Still open: CloudKit: two devices rebalancing at the same time could write conflicting numbers. Check once sync is on (REL-01).
  - Not tested any more: "a throw leaves the edited title unchanged". The ordering is still in `applyLineBreaks` (commented), but `noRoom` can no longer be forced in a test; it still matters for fetch errors.
  - Tests:
    - [x] Two tasks with no room between them (`1.0` and `1.0.nextUp`): inserting between them renumbers first; the new task lands between them and the order is otherwise unchanged (`insertingWithNoRoomRenumbersThenInsertsBetween`)
    - [x] Inserting where there's room doesn't renumber anything (`insertingWithRoomDoesNotRenumber`)
    - [x] Tied indexes keep their `createdAt` order (`rebalanceKeepsTiedTasksInCreationOrder`)
    - [x] Unsaved tasks are renumbered; pending deletes take no slot (`rebalanceIncludesUnsavedTasksAndSkipsDeletedOnes`)
    - [x] A paste into a full gap succeeds after rebalancing (`pasteRebalancesWhenNoRoomBelow`, replaces `pasteLeavesTitleUnchangedWhenNoRoomBelow`)
    - Each test was checked to fail with the matching part broken (no rebalance, always rebalance, no tie-breaker).

---

## 1. Home screen (Current + Next)

### Layout
- [ ] **HOME-01 · Home screen shell** `S 2` — Large bold "Current" title, week subtitle ("Week of Nov 22 – 28"), ☰ menu button. One scrolling screen. (§9.1, §9.3) Rev. 32 (2026-12-14): the list screens (Current/Home, Next, Later, Done) use a `NavigationStack` with a standard navigation bar; ☰ is the leading toolbar item; "Current" and the subtitle stay in the content, and the bar has no title for now (navigation title still open). Built first for Home as part of HOME-12's Done button.
  - **Rev. 49 (2026-12-23, §9.1, decision 86): system titles.** Replaces "stay in the content" above. Every page opened from the side menu uses `.navigationTitle`, `.navigationSubtitle` and `.toolbarTitleDisplayMode(.large)`; the large title collapses into the bar on scroll (system behavior).
    - Subtitles: Current "Week of Nov 22 – 28" (still a placeholder until iterations, FND-07); Next "Planned by your velocity of 14 pts / week". Later, Done, Stats and Settings have none.
    - The title and subtitle come out of the list content. The first row is the velocity card on Current (HOME-02) and the first group on Next.
    - **Don't style the bar:** no `UINavigationBarAppearance`, no `.largeTitle` or `.principal` toolbar items, no custom scroll animation. So the title is the system's bold, not heavy. `Typography.screenTitle` and `screenSubtitle` are removed.
    - Pages pushed inside a stack (e.g. Settings › Focus Sessions) use an inline title and the system back button.
    - To check on a device, and report to the design chat: the title collapses smoothly with Home's `List`; ☰, the title and the Done checkmark fit together while editing; large text sizes and VoiceOver.
    - The UI test `testNewUserHomeScreen` looks for "Current" and the week as static texts; check it still finds them in the navigation bar.
    - Decided (2026-12-23, user): the title stays bold (no heavy through `UINavigationBarAppearance`). Section titles stay `title3` heavy for now, although they now look heavier than the bold screen title. The title stays the screen name while scrolling (it doesn't follow the sections). Sticky section headers are deferred; revisit on the Next screen if long lists lose context.
    - Progress (2026-12-23): Home uses the three modifiers; the title `VStack` is gone. Device check: the title collapses smoothly with the `List`; ☰, the title and Done fit while editing. Not yet checked: large text sizes, VoiceOver. Mockup: "Home · scrolled (title in the navigation bar)"; SPEC says the system behavior wins over the mockups' approximate fade.
    - The taller bar moved the full-screen empty state down until its caption touched the ⊕ arrow. Fixed by centering the empty state on the whole screen again (full-size frame, then `.ignoresSafeArea(.container)`), as HOME-14 mocks it: ~64 pt between caption and arrow on an iPhone 18 Pro, similar on an iPhone 17e.
- [x] **HOME-15 · Floating add button** `S 2` — Blue ⊕ at the window's bottom-trailing corner (safe area, not the content column; §9.11). Fixed 58 pt circle with a fixed-size glyph at every text size (`Tokens.Size.addButton`, `Tokens.Icon`); touch target ≥ 44 pt; VoiceOver label "Add task"; supports the Large Content Viewer at accessibility text sizes. (§9.3) *Sharing it with Next and Later moves to NEXT-01; bottom padding for lists moves to HOME-12.*
  - **Rev. 67 (2026-12-29, §9.3, §9.11, decisions 103, 104), built:** matches Reminders. 48 pt circle (was 58), 28 pt from the **window's** trailing and bottom edges instead of 16 pt inside the safe area, and lists end 12 pt above it (`addButtonListGap`), 88 pt from the window's bottom edge. This replaces the 58 pt and "safe area" above. The safe area is measured without the keyboard; a trailing safe area deeper than 28 pt moves ⊕ in. Measured in the simulator beside Reminders: same center, same size; plus 18 pt.
    - Tests: `AddTaskTests.testAddButtonSitsInTheWindowCorner`, `testAddButtonDoesNotCoverLastTask`.
- [ ] **HOME-02 · Velocity header** `L 4` — Card with a green ring (points finished / velocity), "Velocity 14", "N points to go", days left. The ring animates as tasks are finished. (§5.4)
  - Rev. 47 (2026-12-18, decision 79 updated): the card is a **row in Home's `List`** with a **26 pt continuous** radius (`Radius.headerCard` = 26, the same as `Radius.card`), so Home has one corner size. When it's built, measure the corners and tell the design chat if `List` clips them to anything other than ~26 pt.
  - Ring (SPEC rev. 38, 2026-12-16: §5.4, §8.5, §8.7, §10, decision 73; replaces rev. 37's gradient ring). Mockups: "Velocity ring · past 100%" (dark and light) at 71/100/121/171/214%.
    - **Colour:** flat `Success` green, no gradient (the `VelocityRingStart`/`VelocityRingEnd` colour sets are gone). Track: `ControlTrack`. Stroke `Tokens.Size.velocityRingStroke` (7), round caps, rotated −90°; size `Tokens.Size.velocityRing` (64).
    - **Past 100%, no cap:** below 100%, `Circle().trim(from: 0, to: p)`. From 100% on, a full circle plus the current lap, `trim(from: 0, to: p.truncatingRemainder(dividingBy: 1))`, drawn on top. Only the current lap is drawn.
    - **End cap** when `p >= 1`: a separate `Circle` at the end angle with a forward `.shadow` (about half strength in light mode). At exactly 100%, 200%, 300% it sits at 12 o'clock and marks where the ring closed. Below 100%: no shadow.
    - **Center:** finished points (~17 pt, heavy) plus "/velocity" (caption, secondary). Keeps counting past velocity ("30 / 14").
    - **Text:** first line "N points to go", "Velocity reached!" at exactly 100%, then "N point(s) over". Second line: days left ("2 days left", "Last day"); past 100% only, it adds " · 121%" (secondary style).
    - **VoiceOver:** "17 of 14 points finished, 3 over, 121 percent of velocity".
    - **Motion** (unchanged from rev. 37): the stroke animates to its new length (~0.5 s) and can wind back below 100%. Reduce Motion: a short fade. A one-time celebration at 100% (`checkPop`, haptic, finish sound), once per iteration.
    - Rev. 65 (2026-12-28, §5.4, §7.1, §8.5): the number in the middle and the "points to go" line switch straight to the new value; they don't count through the values in between. Decision 101 confirms the cap shadow at exactly 100% (no change). After a finish from the Focus screen or the editor, Home already shows the new ring, number and text when it's revealed: no ring animation and no celebration.
    - Rev. 51 (decision 89): a reopen winds the ring back by the task's points; crossing 100% again in the same week doesn't replay the celebration.
  - Tests:
    - [ ] Ring geometry is a pure function of `p`: below 1 (`trim` to `p`, no full circle, no cap shadow), exactly 1, 2 and 3 (full circle, current lap 0, cap at 12 o'clock), and past (e.g. 1.21, 2.14)
    - [ ] The text lines and the VoiceOver label for to go, exactly reached, and over (singular "1 point over"; the percentage only past 100%)
    - [ ] The celebration fires only once per iteration: not again if the ring winds back below 100% and passes it a second time
- [ ] **HOME-03 · In progress section** `M 3` — Started tasks in manual order, with a header showing task count and points. Drag to reorder. (§3.3)
  - Rev. 34 (2026-12-16): no dragging between sections. Reorder only within In progress and within Next; Finished rows can't be dragged. Start and Unstart are the only ways to move between sections (as in Pivotal Tracker, where unstarted stories can't go above started ones). One `.reorderable(collectionID:)` per section.
  - Device findings (2026-12-17), iOS 27 API:
    - **Without a guard,** a cross-section drop "works". Drag the last In progress row into Next, and it gets a key between two Next rows, snaps back into In progress (still started), and lands at a **new position** (often the top), because keys are global.
    - **One container per `Section`** (instead of on the `List`) **turns drag off entirely**: rows don't respond to a long press. The container has to be on the `List`.
    - iOS has no way to keep a drag within its collection. `DropConfiguration(operation:destination:)` is macOS-only. So the gap still opens in Next while dragging an In progress row; the drop handler has to reject it (`source.list != destination.collectionID` → return; nothing saved).
    - **Rejecting in the drop handler isn't enough:** the list has already moved the row on screen, and since nothing changes in `@Query`, SwiftUI never moves it back. The row stays in the wrong section until something else re-renders.
    - **`.dropConfiguration` returning `.forbidden` doesn't help:** its closure never runs for `reorderContainer` drops (it only configures `.dropDestination`).
    - **Chosen (2026-12-17):** reject the drop and rebuild the two reorderable sections (`rejectedDropCount` in their `.id`, bumped in a deferred `Task`). On a device the row returns quickly; the other rows' gap animation looks a little odd, but the user learns rows can't cross. FYI to the design chat (2026-12-17).
    - **Haptic on rejection (2026-12-17, suggested by the design chat, approved after a device test):** `.sensoryFeedback(.warning, trigger: rejectedDropCount)` on the `List`. Reads as "no, no". A soft impact (`intensity: 0.5`) was too subtle to notice as the finger lifts. On the `List`, not the sections: their identity changes with the count, so a modifier there never sees a change.
    - **Rev. 44 (2026-12-17, §9.3, decision 77):** the bounce-back and the `.warning` haptic are in SPEC as a known iOS 27 limitation. **Not to build:** Home as a ScrollView with one stack per section (might allow real per-section drags). Deferred; revisit only if user testing finds the bounce-back confusing (SPEC "Still open").
  - Progress (`332eefc`, 2026-12-17): Home shows In progress, Finished and Next as `List` sections, split by `HomeSections` (`Views/`, no SwiftUI). One `@Query` sorted by `HomeSections.order` (key, then `createdAt`), shared with the tests so the order is defined once; `HomeSections` keeps that order for In progress and Next, and sorts Finished by `finishedAt`, newest first (§3.3). Built per render as a computed property, not stored. In progress and Next are reorder collections (`TaskList` as `collectionID`); cross-section drops are rejected as above.
    - Not yet: holds (HOME-10, "nothing leaves Home while editing").
  - Rev. 45 (2026-12-17, shown in the mockups): when In progress is empty, its header shows the title only, with no "x tasks · y pts".
  - Progress (2026-12-17, `9101b77`, `8754b0d`, `e58e87f`):
    - Header: "In progress" plus "N tasks · N pts" (inflected), title only when In progress is empty. `SectionHeader` (private to `HomeView`) puts its text 4 pt in from the card edge (`Spacing.sectionHeaderInset`), not where `List` puts headers (in line with the row text).
    - Rows are **separate cards** with the gray circle (the checkbox look; tapping it is HOME-06). Each card draws its own background and padding (`Spacing.cardPaddingHorizontal` = 20, the same inset `List` gives grouped rows, so the circles line up with Finished and Next). The row modifiers (insets, clear background, hidden separator) go on the `ForEach`, after `.reorderable`; inside the row they're ignored.
    - **Card radius 26 pt, not the mockup's 16** (decided 2026-12-17, `Radius.card`): `List` clips inset-grouped sections to ~26 pt continuous corners on iOS 26+, so any other value gives cards with two corner sizes. `ConcentricRectangle` didn't help (square corners inside rows). Accepted in SPEC rev. 46 (2026-12-18, §8, §9.9, decision 79) for every card on Home and the Next screen, including the dashed card (its light-mode outline stays as is). Anything inset inside a card uses a concentric radius, 26 − inset.
    - **Spacing:** one list-wide `.listSectionSpacing(Spacing.rowGap)`, because a section's spacing applies on both sides of it, so per-section values can't keep Finished close above and separated below. Titled sections further down ("This week", "Next") add `Spacing.homeSectionGap` (12) above their title through `SectionHeader.topInset`: ~25 pt from the card above, as mocked. `defaultMinListRowHeight` is 0, so single-line rows ("Nothing up next.") can be shorter than 44 pt. Known: with Finished hidden, "Next" sits ~5 pt lower than mocked (the last In progress card's own inset); left as is.
    - Device check (2026-12-17): light and dark look right; drag to reorder works. Accessibility sizes don't (see X-03).
  - Tests (`HomeSectionsTests`):
    - [x] Each task lands in one section, in key order; Later is left out. Inserted out of key order and fetched with `HomeSections.order`, like `@Query`.
    - [x] Tied keys are ordered by `createdAt`. Checked with an in-memory stable sort: without the `createdAt` descriptor, the store returns ties in an order that changes between runs, so a fetch-based check passed by chance in one mutation run. Mutation-checked.
    - [x] Finished is most recently finished first, with keys and finish times disagreeing (watched fail first).
    - [x] Header totals: `PointsSummary` (`Models/`, count + points, shared later by Next's and Done's groups) sums estimates (`PointsSummaryTests`); `inProgressSummary` and `finishedSummary` count only their own section (`summariesCountOnlyTheirOwnSection`, mutation-checked). `finishedSummary` counts every finished task until iterations exist (FND-05).
  - **Clean row transitions (2026-12-28):** rows moving between In progress, Finished and Next showed square corners, a stray separator and a small jump on landing. While a row glides to another section, `List` keeps its old background, old layout and the values its old section passed in. Fixed in `RowCard` (`Views/`): every Home row draws its own card, with the same padding in every section, and gets its card's shape from data it observes itself (task state, `HomeCards`). Several rows finishing together stay rounded cards while they glide and join Finished as they land (`Motion.cardMergeDelay`). On Start, the pill, circle and title switch at once and only the card glides: animated, "Start" showed through the circle and the title slid sideways. A row leaving a group also gets its final card shape before it moves, so its corners and height don't change on the way. This replaces "Each card draws its own background and padding" above. Grouped rows are ~2 pt taller than before (71 pt), so all rows match. Also: section titles are opaque, so a passing row goes behind them, and a lifted row is a rounded card. Checked in the simulator (iOS 27.2, light and dark, frame by frame) and on a device.
    - [x] Tests: `HomeCardsTests` (which rows share a card, and each row's place in it). Mutation-checked. The drawing and the animation timing are only checked by eye.
    - [ ] Known, there before this change: after a drop, the row's place shows the wrong task or stays empty for about half a second, then corrects itself (seen in In progress). May be related to the NEXT-05 reorder bug.
  - [ ] Wording: the headers say "1 pts"; it should be "1 pt" (In progress and Finished). `testInProgressHeaderShowsCountAndPoints` accepts both.
- [ ] **HOME-04 · Finished group (collapsible)** `M 3` — Single row "Finished · N tasks · N pts" that expands to list this week's finished tasks. (§9.3)
  - Progress (`5b72981`, 2026-12-17): a card with "Finished", the summary ("N tasks · N pts", `finishedSummary`) and a chevron that turns (`rotationEffect`, `Motion.quick`). It's a row, not a section header: as a header it got no card and the wrong insets. Expanded, the rows are a **second section** below it, so the card keeps its own corners as in the mockup "Home · Finished section expanded" (in one section they merged into one card). Collapsed by default (`@State`, not saved). Hidden when Finished is empty (HOME-14). VoiceOver reads it as a button with the value "Expanded" / "Collapsed".
    - Rows fade in and out on expand; a vertical slide was tried and skipped for now (`List` controls row insert animations, `.transition` is mostly ignored).
    - Not yet: the expanded row style from "Home · Finished section expanded" (green check, dimmed title, "N pts" instead of pips, no ⓘ); "this week's" only (needs iterations, FND-05/07); opening Finished moves waiting finished rows at once (HOME-10).
  - Rev. 51 (decision 89): the group **stays open after a reopen**, and is hidden once it's empty (already true: hidden when Finished is empty).
- [ ] **HOME-05 · Next section on home** `M 3` — Next section under Current, showing upcoming tasks with "See all" opening the full Next list. (§9.3)
  - Progress (`9101b77`, `e58e87f`, 2026-12-17): the Next section with a **placeholder** header, "This week · 8 / 14 pts" (marked `// PLACEHOLDER (HOME-05)` in `HomeView`). When Next is empty: "Next" plus "Nothing up next." (HOME-14).
    - Not yet: grouping into This week / Next week, real totals (velocity and capacity, FND-08), week strips (NEXT-03), "See all (N more)", "This week is full", holds while editing.
  - Rev. 34 (2026-12-16, decisions 64–69): grouping on Home is **no longer on hold**. Two iterations using the §5.3 grouping: "This week · x / y" and "Next week · x / y" headers, each with a week strip (NEXT-03, rev. 36), then "See all (N more)", right-aligned at the bottom of the section. With no capacity left this week, that group shows one gray line, "This week is full". Needs velocity and capacity (§5.3).
  - Nothing leaves Home while a row is being edited: rows already shown stay, new rows are added. ~~Header points update live;~~ (replaced by decision 94, below) group boundaries and the "See all" cut-off are recalculated only when editing ends, with the normal reorder animation. (Same on the full Next screen, NEXT-02.)
  - Rev. 50 (2026-12-23, §9.3, decision 83, updates decision 70): Home's first group is **"Up next this week"**, and group headers show **planned points only** ("2 pts"), not "x / y pts". The week strip shows the spare capacity instead (NEXT-03).
    - The code's placeholder header ("This week" · "8 / 14 pts", `// PLACEHOLDER (HOME-05)`) is out of date: change it to "Up next this week" · "N pts" the next time `HomeView` is touched.
    - "This week is full" is now only for zero capacity left. When there's room but the next task is too big (NEXT-02), the group is empty with one gray line, "The next task doesn't fit this week" *(copy proposed)*.
  - **Rev. 65 (2026-12-28, §9.1, decisions 94, 95):**
    - **While a row is being edited, nothing around it updates.** The row shows its own new title and points at once; week totals, strips, group boundaries and "See all" change together, once, when editing ends (NEXT-07).
    - **Reflow never makes a task leave Home while the user is on it.** The two-week cut-off is applied only when Home is refreshed: on launch, on returning to the foreground, and on coming back from another screen in the side menu. The editor and the Focus screen don't count.
    - Until the refresh, a task pushed past Next week stays visible under its own week header (e.g. "Week of Dec 6") below Next week, with points and a strip. "See all (N more)" counts only tasks that aren't shown. *(How it's displayed is proposed.)*
    - Tasks that now fit in Next week slide in right away. Start, Delete and Move to Later still remove the row at once.
    - "This week is full" sits under a strip that shows this week's finished and in-progress blocks (NEXT-08), not an empty track.
  - Tests:
    - [ ] After a reflow, a task pushed past Next week is still shown under its own week and isn't counted in "See all"; after a refresh it's gone and counted
    - [ ] A task that now fits in Next week shows without a refresh

### Task row
- [ ] **ROW-01 · Task row layout** `M 3` — Card row: leading control, title (max 2 lines then "…"), meta line underneath, trailing ⓘ. Controls align with the first title line. (§9.3)
  - Progress (`8754b0d`, `212d5d0`, `91f2442`, 2026-12-17), `TaskTitleRow`:
    - Leading control by list: Start pill (Next), gray circle (In progress), green `checkmark.circle.fill` (Finished), none (Later). The circles are resized symbols (`Size.checkbox`, 26 pt, `@ScaledMetric`) centered on the title's first line with an alignment guide (`titleMidline`); a font size or `.imageScale` sat too high or too small.
    - `HStack(alignment: .firstTextBaseline)`. The Start pill and ⓘ keep 44 pt tap areas, but those reach 10 pt above and below the row (`Spacing.tapAreaOverhang`, negative padding on the `Button`, outside its label) instead of making rows ~10 pt taller than mocked.
    - An empty vertical `TextField` reports no usable baseline, so the new-task row's pill sat a line above "New task". Fixed with an explicit guide (`titleFirstBaseline`). Device check: nothing moves while typing.
    - Previews: "States" (one row per leading control, a cut-off two-line title, an untitled new task) and "Editing".
    - Checkbox tap area (2026-12-23, with HOME-06): the circle's tap area is padded to 44 pt inside the label (`checkboxTapInset`, 0 once Dynamic Type makes the circle 44 pt) and taken back off outside the `Button` on the top, bottom and leading edges only. The trailing side stays in the layout, so the row's explicit gap (`Spacing.rowItemGap`, 8 pt, the old system default) leaves a strip where taps do nothing between the checkbox and the title. Without it, the tap areas overlapped and taps near the circle started editing. Current titles now start ~17 pt after the circle (was ~8); Next rows and ⓘ are unchanged. Sent to the design chat to confirm and add to SPEC §9.3.
- [ ] **ROW-02 · Meta line** `L 4` — Estimate pips (1–4), due date, live elapsed time when started, Focus capsule. No checklist count. (§9.3)
  - Rev. 45 (2026-12-17, decision 78): the **new-task editing row** (HOME-12) shows the meta line from the start, with the estimate pips at the default (Quick ●○○○). The other meta items appear once they're set.
  - Progress (`212d5d0`, 2026-12-17): estimate pips, 4 circles, filled up to the task's points (`estimatePipOn` / `estimatePipOff`, `Size.estimatePip` 6 pt scaled with `.footnote`, `Spacing.estimatePipGap` 3 pt). Shown on every row, including the new-task row.
    - Not yet: due date (ROW-03), elapsed time, Focus capsule (HOME-11), a VoiceOver value for the estimate (X-02).
  - **Estimate menu** (SPEC §9.3, decision 84; mockups "Estimate menu · In progress row" and "· Next row"): tapping the pips opens a system menu, Quick · Short · Medium · Long, each with its pips on the right and a checkmark on the current one. Picking one saves at once (no editor, no toast).
    - On In progress, Next and Later rows, and on the new-task row while typing. Finished rows have no menu.
    - Tap area at least 44 pt tall around the pips, without covering the title or the Focus capsule.
    - While a row is being edited, the row's own points update at once; week totals, strips and regrouping wait until editing ends (§9.1, decision 94). Otherwise a new estimate reflows the weeks at once (NEXT-07).
    - VoiceOver: custom action "Change Estimate".
    - Rev. 56 (decision 91): menus don't hold the finish wait, so a row can move while a menu is open. The menu captures the task (or its ID), never a row index. Device check (from HOME-10): finish a task, open the estimate menu on another row and wait past the move; the menu stays open and changes the right task.
    - Open question in SPEC: do people find it by tapping the pips? Check in user testing.
    - **Build (agreed with the design chat, 2026-12-23):** a `Menu` with an inline `Picker` (the checkmark comes free); the tap area reaches past the pips like the Start pill and ⓘ (`tapAreaOverhang`); the change is saved through a `TaskStore` method.
      - **Images:** a system menu item shows text plus one image, so each estimate gets a **custom symbol** (4 in the asset catalog): filled dots for the estimate, hollow for the rest, so they work in one color. iOS places the image; pips on the right as mocked aren't required.
      - **Spike first:** try it with placeholder images and send the design chat screenshots, at the default and at a large text size. If four dots are too small or iOS shrinks them, fall back to **text only**: "Quick · 1 pt", "Short · 2 pts", "Medium · 3 pts", "Long · 4 pts".
      - **VoiceOver** reads the name and points ("Quick, 1 point"), not the symbol's name.
      - **Spike result (2026-12-23, iPhone 18 Pro simulator, iOS 27.2; placeholder bitmap dots, spike code deleted):**
        - Default size: the dots show on the **leading** side, before the name (●○○○ Quick), with the checkmark further left. About 37 × 7 pt: readable, but small.
        - AX3: iOS **hides the images**; the items show only the names.
        - VoiceOver: dot items read only the name ("Quick"). `.accessibilityLabel` on the `Label` had no effect. The text-only items ("Quick · 1 pt") read "Quick, 1 point" at both sizes, with no truncation.
        - Screenshots sent to the design chat for the decision.
      - **Rev. 52 (2026-12-23, §9.3, decision 90): text plus dots.**
        - Labels: "Quick · 1 pt", "Short · 2 pts", "Medium · 3 pts", "Long · 4 pts".
        - Images: `EstimateMenuQuick`, `…Short`, `…Medium`, `…Long` (asset catalog, Images / Estimates; single-color template SVGs, 37 × 7, filled and hollow dots). Only the menu uses them; task rows keep their two-gray pips.
        - iOS hides the images at accessibility sizes: no custom handling.
        - No custom accessibility labels: VoiceOver reads "Quick, 1 point" from the text.
        - Check text and dots together: default size, the largest standard size (xxxLarge, where the dots may still show), AX3, and VoiceOver. If "Medium · 3 pts" wraps or is cut off while the dots show, tell the design chat: they'd drop the dots before shortening the text.
- [ ] **ROW-03 · Due-date indicator** `M 3` — Gray normally; orange + clock icon when due today/tomorrow; red + "!" icon when overdue. Formats: "Today", "Today 4 PM", "Dec 1, 4 PM", "Overdue · Nov 25". (§9.3) Applies to Next rows too, including the red overdue state, not only orange due-soon (rev. 36: the mockups were missing it). The week strip's segment colours follow the same three states (NEXT-03), so share one due-state function.
- [ ] **ROW-04 · ⓘ details button** `Q 1` — Opens the task editor sheet. (§9.5)

### Actions
- [ ] **HOME-06 · Done checkbox (Current rows)** `S 2` — Gray circle; tap to finish, tap the green check to un-finish. On/off only. (§9.3)
  - **Rev. 51 (2026-12-23, §3.4, §8.5, decision 89): finish and reopen.** Home's order stays velocity card → In progress → Finished → Up next this week.
    - **Finish:** ~~the row stays in place until the user leaves the screen or opens the Finished group~~ (replaced by rev. 53, decision 91: the row moves after a short wait, HOME-10). Tapping the check again before it moves **un-finishes in place**: no move, no toast.
    - **Reopen from the Finished group:** the task goes to the **bottom of In progress**, with Start's motion, never scrolling (HOME-09); Reduce Motion fades. Toast **"Reopened · Undo"** every time (FND-11).
    - **Keep the landing position in one place for Start and Reopen**, since both may move to the top after user testing: one private `TaskStore` function that both call (today `nextSortIndex()`), tested through both.
    - The Finished group stays open after a reopen, and is hidden when empty (HOME-04). The velocity ring winds back (HOME-02).
    - Progress (2026-12-23): `TaskStore.finish` with tests (committed). `TaskStore.reopen` with tests. Start and Reopen share one private `inProgressLandingKey()` (decision 89: one place to change if both move to the top). Built in this slice: the checkbox finishes, and the green check in the Finished group reopens; rows move at once for now. Not in this slice: holding rows in place and un-finish (HOME-10), motion and sound (HOME-07, HOME-09), the toast and Undo (FND-11).
      - Wiring: `TaskTitleRow` reports taps through `onFinish` / `onReopen`, like `onStart`; `HomeView.finishTask` / `reopenTask` call `TaskStore` through `Logger.persistence.attempt`, inside `withAnimation`. The row picks the look from the task's state.
      - Device check (2026-12-23): finish moves the task into Finished; reopen puts it at the bottom of In progress and looks good; the section headers' counts update both ways. Finishing shows the card sliding down with its rounded corners, then blending into the grouped Finished rows: an In progress card draws its own background, Finished rows use the list's. Left as is, since HOME-10 makes finished rows stay in place.
      - Reopening the last finished task hides Finished; finishing a task again brings it back.
      - Still to check: VoiceOver reads "Finish" / "Reopen".
  - Tests:
    - [x] Finish then un-finish records two `TaskStateChange` entries, and `state` still equals the latest entry's `to` (covered by `unfinishPutsTaskBackWhereItWas`, HOME-10)
    - [x] `finish` keeps the key, records started → finished at the given time, and saves (`finishKeepsKeyAndRecordsTheFinish`); finishing a finished task does nothing (`finishOnAFinishedTaskDoesNothing`)
    - [x] `reopen` lands at the bottom of In progress, including from a key between started tasks; keys stay unique; three history entries, the last finished → started; saved (`reopenPutsTaskAtBottomOfInProgress`, 4 cases). Mutation-checked: without the landing key, the "between" and "above" cases fail.
    - [x] `reopen` on an unstarted or started task does nothing: same key and state, no entry, no save (`reopenOnATaskThatIsNotFinishedDoesNothing`). The history count is compared with its value before the call, since an unstarted task has none. Mutation-checked: without the guard, the `.unstarted` case fails.
    - Design chat's device checks: reopen the last finished task (Finished disappears); reopen with In progress scrolled off screen (no scroll); reopen from a past week, then Undo, and that week's points come back (with DONE-01 and FND-11).
- [ ] **HOME-07 · Finish animation, haptic & sound** `M 3` — Check pops in green and draws, success haptic, short click sound. ~~The row stays in place until the user leaves the screen.~~ (§8.5, §8.6)
  - Rev. 53 (2026-12-23, decision 91): everything on the tap happens **at once** (the saved state change, check, title, haptic, sound, velocity ring); only the row's move waits (HOME-10).
  - Rev. 65 (2026-12-28, §7.1, §8.5, §9.5, decision 98): the check and ring animate only for a tap on the row. After a finish from the Focus screen or the editor, Home shows the row already checked and dimmed. The sound and haptic play on "Finish task" (FOC-03) or on the editor's Done (EDIT-04).
- [ ] **HOME-08 · Start pill (Next rows)** `M 3` — Blue "Start" text pill at the start of Next rows; tap starts the task. (§9.3) A started task lands at the **bottom of In progress** (§3.4). Built in the order in "Up next": the model first, then the sections, then the pill.
  - Tests:
    - [x] `transition(to:at:)` records one `TaskStateChange` with the right `from`, `to` and the injected `changedAt` (`TaskItemTests.transitionRecordsOneStateChange`; also checks the change is in the context, though `transition` never calls `insert`). Mutation-checked (2026-12-16): swapping `from` and `to` fails it.
    - [x] Transitioning to the current state does nothing (no new history entry) (`TaskItemTests.transitionToCurrentStateDoesNothing`). Mutation-checked: removing the `guard` fails it.
    - [x] Invariant: after a sequence of transitions, `state` equals the latest history entry's `to` (`TaskItemTests.stateMatchesLatestHistoryEntry`, 6 sequences incl. Reopen, Unstart and repeated states; checks the whole history through `orderedStateChanges`, not times). Mutation-checked: setting `state` before creating the entry (wrong `from`) is caught by `transitionRecordsOneStateChange`, not by this test.
    - [x] `TaskStore.start` lands the task at the bottom of In progress (`TaskStoreTests.startPutsTaskAtBottomOfInProgress`, 5 cases incl. an unstarted task between started ones), and keys stay unique across **all** tasks: sections are filters over one global key order, so a duplicate would resurface later (e.g. Unstart puts both tasks back in Next). The key comes from `nextSortIndex()`, not bounds. Mutation-checked: the earlier bounds version gave C the same key as B and failed the uniqueness check. The save is unconditional on purpose: past the guard, `transition` always changes `state`.
    - [x] Starting an already-started task does nothing: same key, no history entry, no save (`TaskStoreTests.startOnAStartedTaskDoesNothing`). Mutation-checked: removing the guard changes the key and saves a pending change.
  - Progress: step 1 (the model) done (`1bb3679`). Step 2, the sections: split and wired up (`332eefc`, see HOME-03). The Start pill already calls `TaskStore.start` (ends editing first, shown only on unstarted rows); its look and the Start animation are still step 3 and HOME-09. Note for step 2: Unstart, ⊕ on Home, and line breaks in In progress/Finished rows all land at the **top of Next** (SPEC §3.4, decisions 2, 64, 65).
- [ ] **HOME-09 · Start animation** `L 4` — The started row lifts, glides from Next to the bottom of In progress (~0.5 s), and neighbors slide to fill the gap. Respects Reduce Motion. (§8.5)
  - Rev. 41 (2026-12-17, §3.4, §8.5, decision 74): **Start never scrolls the view.**
    - Home, In progress visible: the row glides to the bottom of In progress; no toast.
    - Home, In progress off screen: the row lifts and glides up past the top edge; the view stays put. Toast "Started · Undo" (~4 s, `Tokens.Motion.undoToastSeconds`).
    - Next screen: the same lift, then the row slides up a short way and fades out (~0.4 s) while the rows below close the gap. The week strip and group headers update. Toast every time.
    - Toast: each Start replaces the previous toast; Undo reverses only the latest. Undo returns the task to its **old position** in Next (Home: glides back down into view; Next screen: fades back in), so Undo isn't Unstart (which goes to the top of Next): the old key has to be kept. Undo also deletes the `started` history entry (rev. 42, FND-11).
    - Mis-tap guard: taps on Start pills are ignored while rows move after a Start (~0.4 s).
    - Reduce Motion: fade out of Next instead of the glide or slide; same toast rules.
    - VoiceOver: always post "Started. Moved to In progress." (`AccessibilityNotification.Announcement`).
    - To check in user testing: whether tasks leaving the screen on Start feel disorienting.
  - Device check (2026-12-17, the pill wired early, before step 3): the row animates into In progress and the view stays put, so a low row glides out of view. Matches rev. 41; the toast isn't built yet.
- [ ] **HOME-10 · Settle finished tasks** `L 4` — A finished row waits a few seconds in place, then moves into the Finished group. (§8.5)
  - Rev. 51 (decision 89): before the row settles, tapping the check again un-finishes it in place (`TaskStore.unfinish`, keeps the key): no move, no toast. After it settles, the check in the Finished group reopens it (HOME-06). Start here by making `HomeSections` compute its arrays once in `init` (it gains the held tasks as a second input).
  - `HomeView` maps `onReopen` on a held row to `unfinish`; the row keeps only `onFinish` / `onReopen` (HOME-06).
  - **Rev. 53 (2026-12-23, §8.5, decision 91): rows move after a delay.** Replaces "stays in place until the user leaves the screen".
    - Wait: `Tokens.Motion.finishMoveDelay` (3 s to start; 2.5 s after device testing, rev. 55; may change after user testing). The state change is saved on the tap; only the move waits.
    - Un-finish during the wait: the row stays in place and never moves.
    - Finishing another task restarts the wait for **every** waiting row; they move together.
    - The wait is **held** while the user touches or scrolls the list, drags, edits a row, or has a menu open; the full wait starts again when they stop. (Menus: see rev. 54.)
    - Rows move **at once** when the user leaves the screen, backgrounds the app, or opens the Finished group.
    - VoiceOver or Switch Control on: no timer; rows move only on those triggers (the rev. 51 rule).
    - Not stored: after a relaunch, finished tasks are simply in Finished.
    - The move: the row glides down with `Motion.startGlide` to the **top** of Finished when the group is open (Finished is already newest first, HOME-03), or fades into its header when closed. Both headers' counts update when the row moves, not on the tap. Never scrolls, no toast. Reduce Motion: fade.
  - **Rev. 54 (2026-12-23, decision 91): menus and build steps.**
    - Menus: SwiftUI doesn't report an open menu, so the timer keeps running while one is open. Instead, a **touch on the list restarts the wait**, so a menu opened by touch gets the full delay. Try `onScrollPhaseChange` first (`.tracking` may report a finger down before scrolling starts); skip touch detection if it interferes with taps or scrolling.
    - A menu action applies to the task it was opened on: capture the task or its ID, never a row index.
    - Device check: a row moving while a menu is open is fine if the menu stays open and acts on the right task. If it closes, jumps or flickers, send it back to the design chat.
    - Build steps:
      1. `HomeSections` refactor: arrays computed once in `init`, plus the set of waiting task IDs. The set only changes which section a row appears in. The velocity ring uses the real state (updates on the tap); section header counts follow the rows.
      2. `TaskStore.unfinish` with tests: keeps the key (that's what separates it from Reopen, which lands at the bottom of In progress).
      3. The timer in `HomeView`: restarted by every finish. Un-finishing a task removes only that task from the waiting set; the others keep their timer. Empty set: cancel the timer.
      4. Move at once on: opening Finished; the app going to `.background` (not `.inactive`, so Control Center doesn't move rows); leaving Home for another screen (side menu, "See all"), once those exist.
      5. Holds: editing and scroll phase first, then dragging. Nothing extra for menus. (Built 2026-12-24 with changes: see Progress.)
      6. VoiceOver / Switch Control: no timer. Reduce Motion: fade.
    - Tuning (decided 2026-12-23): a `#if DEBUG` launch argument, `-finishMoveDelay <seconds>`, read through `UserDefaults` in one `HomeView` property, falls back to the token. Compare 1.5–4 s on the device, then set the token to the chosen value and **remove the override**.
      - 2026-12-23: tried 1.5, 2.5 and 3 s on the device; the token is now **2.5 s** (SPEC rev. 55). The launch-argument override and its scheme arguments were **removed**; `HomeView` reads the token directly. Further tuning happens by editing the token (add the override back if side-by-side comparisons are needed). Tests must read the token, never a hard-coded wait (rev. 55).
  - Tests:
    - [x] Two waiting tasks, one un-finished: it's back in In progress (same key) and the other still waits; when the wait ends only the other moves (`unfinishingOneOfTwoWaitingTasksKeepsTheOtherWaiting`).
    - [x] `unfinish` keeps the key, so the task goes back where it was (between or above started tasks, unlike `reopen`); history finished → started, `finishedAt` nil, saved (`unfinishPutsTaskBackWhereItWas`, 4 cases). Unfinishing a task that isn't finished does nothing, no save (`unfinishOnATaskThatIsNotFinishedDoesNothing`).
    - Mutation-checked (2026-12-23): giving `unfinish` the landing key fails all four `unfinishPutsTaskBackWhereItWas` cases and the two-waiting test; removing the guard fails both `…DoesNothing` cases (after fixing the `.started` case, which saved before the call and so couldn't see a save).
    - [x] A waiting task that's also the last one in progress: it still shows in In progress until the move; no dashed card, Finished stays hidden (`waitingTaskThatIsLastInProgressKeepsTheSectionShowing`).
    - [x] A waiting task stays in In progress at its key, between started tasks; Finished and the summaries leave it out (`waitingTaskStaysInProgressAtItsKey`).
    - [x] Waiting IDs only affect finished tasks: a Next, started or Later task in the set is shown once, or not at all for Later (`waitingIDsOnlyAffectFinishedTasks`, 3 cases).
    - Mutation-checked (2026-12-23): `inProgress` without the finished check fails the Next and Later cases; without `isWaiting` it fails the first two tests; `finished` without `!isWaiting` puts W in both sections and fails them too.
  - Device checks: finish three tasks quickly; finish one, then scroll or start editing within 3 s; un-finish just before the move; finish the first task of the week (no Finished group yet); finish the last task in progress; background the app during the wait.
  - Progress (2026-12-24): steps 1–4 built.
    - Steps 1–3 (`8838364`, `d5d4372`, `ecd636c`): `HomeSections` takes `waitingIDs`; `TaskStore.unfinish`; `HomeView` keeps the waiting set, a `.task(id: finishGeneration)` wait (every finish restarts it), and maps the check on a waiting row to un-finish.
    - Step 4: `moveWaitingRows()` is the one place that ends the wait (empties the set with `startGlide`; returns early when nothing waits). Called by the wait, `scenePhase` → `.background` (not `.inactive`), opening the Finished group (`toggleFinishedGroup()`), and `onDisappear` (leaving Home; the side menu and "See all" will rely on it).
    - Device checks passed: finish one (moves after the delay), finish three quickly (move together), un-finish before the move (stays, others move); background mid-wait (rows already in Finished on return), open Finished mid-wait (rows move in), Control Center mid-wait (nothing moves early).
    - Step 5 (2026-12-24): holds.
      - Editing: holds as specified (`isHoldingWait` is `editingTaskID != nil`; `.onChange` restarts the wait when it changes).
      - Scrolling: `onScrollPhaseChange` **doesn't fire** for this `List` (iOS 27.2), so a finger resting on the list can't be seen. Instead, `onScrollGeometryChange` (content offset) stamps the time of the last movement, and the wait is a loop that sleeps until a full delay after the last activity (finish, hold change or scroll). Rows move 2.5 s after scrolling stops.
      - The scroll time lives in `WaitActivity`, a plain (not `@Observable`) class held in `@State`. A first version called `restartWait()` (a `@State` write) on every scroll frame: it redrew Home each frame and made scrolling jitter on the device.
      - Dragging a row: **not detectable**. `onDragSessionUpdated` doesn't fire for `List` reorder drags, and the reorder API only reports the drop. A waiting row can move while another is dragged (seen on the device; nothing broke). Sent to the design chat, suggesting it's accepted.
      - Device checks passed: scrolling smooth with rows waiting; continuous scrolling delays the move until 2.5 s after it stops; no scrolling moves after 2.5 s; editing holds; un-finish, background and opening Finished still work.
  - **Rev. 56 (2026-12-24, §8.5, decision 91): holds are scrolling and editing only.** Dragging, a finger resting on the list and open menus don't hold the move (accepted in the spec). No restart on drop.
    - Rules that matter more now that rows can move mid-drag: a drop places the task relative to its neighbouring tasks (by ID, never a row index captured earlier); a menu action applies to the task it was opened on.
    - Device checks:
      - [x] Finish the top task, drag a lower one and hold it until the finished row leaves; drop it between two tasks: it lands exactly there, and is still there after a relaunch. (Passed 2026-12-24.)
      - [ ] Finish a task, then drag that same row and hold it past 2.5 s: it doesn't jump out from under the finger, get stuck or appear twice. If it misbehaves: make waiting rows non-draggable (their order no longer matters).
        - Failed (2026-12-24): the row below slid into the dragged row's spot, then disappeared when the wait ended; the dragged row stayed under the finger until the drop, then disappeared and the row below came back. The drop would be rejected anyway: the task is already `.finished`, so the cross-section guard turns it down. Fix: make waiting rows non-draggable.
        - Tried (2026-12-24), both failed on the device (the waiting row still lifts): `.moveDisabled` on the row (for the old `onMove`; `.reorderable` ignores it), and a `dragContainer` returning an empty payload for waiting rows (the documented per-item opt-out; needed a `Transferable` stand-in, as `TaskItem` isn't one). iOS 27.2's `reorderable` / `reorderContainer` have no per-item switch; only `reorderContainer(isEnabled:)` for the whole list. Both removed.
        - **Rev. 57 (2026-12-24): accepted as a known issue.** Reordering stays on during the wait; rejecting a waiting row's drop is correct (finished tasks have no user-set order). Code comment at the reorder guard records iOS 27.2 and what was tried; re-check in later releases. Fallback if testers hit it: `reorderContainer(isEnabled:)` off during the **timed** wait only (not the VoiceOver / Switch Control wait, which lasts until the user leaves the screen).
      - [ ] Finish a task, open the estimate menu on another row and wait: the menu stays open and changes the right task. Needs the estimate menu (ROW-02); run it there.
  - **Step 6 rules (2026-12-24, from the design chat):**
    - VoiceOver / Switch Control: read `accessibilityVoiceOverEnabled` and `accessibilitySwitchControlEnabled` from the environment. Turned on during a wait: cancel the timer, rows stay. Turned off while rows wait: start a normal wait.
    - Finishing doesn't move VoiceOver focus; the row reads as finished, and activating the check again un-finishes it in place. After opening Finished moves the rows, focus stays on the Finished header (doesn't jump to the top).
    - Reduce Motion: the row fades out of In progress and into Finished, no glide. Neighbours still close the gap; if `List` won't fade that, a plain quick reposition is fine.
    - Device checks:
      - [ ] VoiceOver on: finish two tasks, wait 10 s; nothing moves.
      - [ ] Then open Finished: both tasks are there, focus still on the header.
      - [ ] VoiceOver on: finish a task, then un-finish it; it keeps its place.
      - [ ] Turn VoiceOver on during a wait (side-button shortcut); the row stays.
      - [ ] Reduce Motion on: finish a task with Finished closed, then with it open; fades, no glide.
    - Early menu check: no long-press menu exists yet (none in the code), so check 3 stays with ROW-02.
    - Left: rev. 56 device checks; step 6 (VoiceOver / Switch Control: no timer; Reduce Motion: fade). Then check HOME-06 and HOME-10 off.
  - **Rev. 65 (2026-12-28, §7.1, §8.5, decisions 98, 100).** Mockup: "First finish of the week · the Finished header opens first".
    - [ ] **First finish of the week** (no Finished group yet): after the wait, the Finished header opens first (~0.25 s, `Motion.quick`), with no count. Then the row glides down **behind** the header, which stays still, fading as it goes, and both counts change; then the gap closes. The row's text never shows through the header. Reduce Motion: fade. Today `moveWaitingRows()` does it all in one animation, so the task seems to turn into the header. Confirmed frame by frame (2026-12-28) with three tasks finished together: the fading rows' text shows through the new header.
    - Section counts always match the rows shown under them, wherever the task was finished from (already true for finishes on Home: the summaries follow `waitingIDs`).
    - Opening or closing the Focus screen or the editor isn't leaving Home, so it must not move waiting rows. `HomeView`'s `onDisappear` calls `moveWaitingRows()` today.
      - [ ] Check with FOC-01 and EDIT-01 whether presenting either one triggers it. If it does, move rows from what really counts as leaving instead: going to another screen in the side menu (MENU-03) or to the full Next list with "See all" (HOME-05), and the app going to the background (already built). Don't rely on Home disappearing.
    - A task finished on the Focus screen waits like any other, with the delay counted from that tap (FOC-03).
    - **Agreed with the design chat (2026-12-28):** try the glide behind a still header with what `List` offers; **no custom overlay**. `List` mostly ignored `.transition` for the Finished rows (HOME-04), so it may not work. If it doesn't, two things matter most: the header opens before the row leaves, and the row's text never shows over the header. A plain fade in the second step meets both.
      - [ ] Send a screen recording of the best version before going further; the design chat chooses from it.
      - [ ] Also record the finished row's card changing as it joins Finished (HOME-06 device check), so they can judge whether it needs work.
    - Started, finished and reopened rows keep their glide.
- [ ] **HOME-11 · Focus capsule** `M 3` — On focus tasks in Current: idle shows icon + "Focus", running shows pulsing dot + "Focus 2 of 4". Tap opens the Focus screen. Tap target ≥ 44 pt, press haptic. (§7.1)

### Quick add
- [ ] **HOME-12 · Inline quick add** `L 4` — ⊕ creates an empty task as an inline row with the keyboard up; Return keeps it and creates another; tapping away keeps it and closes; a row that loses focus with an empty title is discarded. Defaults: Quick, unstarted, no due date. (§9.4) The first list on home: give it bottom padding so ⊕ never covers the last row (HOME-15).
  - Rev. 46 (2026-12-18, decision 79): the editing row's blue outline sits 4 pt inside the card, so its radius is 22 (26 − 4, concentric). Not built yet.
  - Tests:
    - [x] A new `TaskItem` defaults to unstarted, Quick, not frozen, no due date (`hasDueTime` false) (`TaskItemTests.hasDefaults`)
    - [x] Empty-title rule: an empty or whitespace-only title is discarded on losing focus; a non-empty title is kept (`StringBlankTests`, `TaskStoreTests`)
    - [x] Splitting text into trimmed lines is a pure function (`StringTrimmedLinesTests`)
    - [x] Return (one line break typed into the existing title, at the start, middle or end of "Buy milk") keeps the title unchanged and adds one empty task; Return on an empty row adds nothing (`TaskStoreTests.appliesLineBreaks`)
    - [x] A multi-line paste makes one task per non-blank line; blank and whitespace-only lines are dropped, including leading and trailing ones (`"\nMilk"` → "Milk" only; `"1\n3\n "` → "1", "3") (`TaskStoreTests.appliesLineBreaks`)
    - [x] New tasks come after the edited task, in order (`sortIndex` increasing) (`TaskStoreTests.appliesLineBreaks`)
    - [x] Return or paste in a middle row inserts the new tasks directly below it, in order, before the task that followed it; in the last row they go at the end. ⊕ still adds at the bottom (HOME-13)
      - Device check (2026-12-14): Return at the start, middle and end of a middle row creates the new row directly below it; a 3-line paste into an empty middle row fills it and adds the rest below, in order; Return in the last row adds at the bottom; ⊕ on a long list still adds at the bottom.
      - [x] **Scroll on Return mid-list:** the list used to scroll the new row down to the keyboard even when it was already visible. Now it scrolls only if the row is covered (`EditingRowVisibility`, 2026-12-29).
      - [x] Pure sort-key function `SortKey.between(_:and:count:)`: `count` keys evenly spaced strictly between two keys; throws `noRoom` (rebalance, FND-14) or `invalidArguments` (bounds swapped). Shared later by to-dos (EDIT-10) and drag and drop (NEXT-05). (`SortKeyTests`, 2026-12-13)
      - [x] Use it in `TaskStore` for a middle row: find the task below (no limited fetch: see `nextSortIndex()`), fall back to `nextSortIndex()` in the last row, decide what `noRoom` does before FND-14. Done 2026-12-13: `sortIndexUpperBound(after:)` + `createTasks(with:after:)`, shared by Return and paste. `noRoom` reaches the caller (logged, nothing added) and leaves the edited task unchanged: its title is set only after the new tasks exist. Since FND-14 (2026-12-16), `noRoom` triggers a rebalance and one retry instead. (`returnInMiddleRowInsertsDirectlyBelow`, `pasteInMiddleRowInsertsDirectlyBelowInOrder`, `returnInsertsDirectlyBelowWhenNextRowIsDeleted`, `returnOnBlankRowEndsAddingEvenWithNoRoomBelow`, `pasteLeavesTitleUnchangedWhenNoRoomBelow`, `returnInLastRowAddsAfterEveryTask`)
      - [ ] **Paste into a titled row leaves the title unchanged** (decided 2026-12-13; SPEC rev. 30, §9.4 item 4, decision 56). **Deferred (2026-12-14)** to give the design more thought. Until then the app splits the text like a text editor (`"Foo bar"` + `1⏎2⏎3` mid-title → "Foo 1", "2", "3 bar"). The spec's test cases are parked in `TaskStoreTests.pasteIntoTitledRowFollowsSpec` (disabled); when enabling it, delete the "Buy " row from `appliesLineBreaks`. Worth revisiting with X-08: its text view reports exactly what was inserted, which removes the hardest part (inferring the pasted text from `text` and `task.title`: shared prefix, then a suffix limited to what's left, so the two can't overlap). A paste with **two or more** non-blank lines: every pasted non-blank line becomes a new task directly below; the first line only goes into the row when the row is empty. Same principle as Return: line breaks never change an existing title.
        - **At most one non-blank line is an ordinary paste** (rev. 30): inserted at the cursor, each *run* of line breaks becomes one space, no task is created. `milk⏎` at `Buy |bread` → "Buy milk bread". A paste that's only line breaks or whitespace inserts nothing (`⏎⏎` into "Buy milk" → unchanged). Applies to to-dos too (EDIT-10). Here the merged text is enough (no need for the pasted part), except for the whitespace-only paste: mid-title it would otherwise leave an extra space.
        - Trimming on losing focus (rev. 30) is already done: `saveOrDiscard` trims, and a whitespace-only title is discarded (`savesTrimmedTitle`, `discardsTaskWithoutTitle`). Found on a device: pasting `1⏎2⏎3` mid-title into "Foo bar" gave "Foo 1", "2", "3 bar" (the title was split). Reminders isn't consistent here: mid-title it keeps the row and adds 3 rows; at the start or end, "1" joins the title. Chosen over text-editor splitting because a mistaken paste then costs only deleting the new rows, never repairing an existing task. Needs the pasted part of the text: `applyLineBreaks` only gets the field's full text, so recover it from `text` and `task.title` (what they share at the start and end; a replaced selection mustn't break it). Test first: change the `("Buy ", "Buy milk\nEggs", …)` row; add mid-title, start, end and replaced-selection cases.
    - [x] UI tests: Return creates a new row with focus; Return on an empty row ends adding (`AddSeveralTasksTests.testReturnAddsTaskBelow`)
  - Progress:
    - [x] ⊕ adds an editable inline row; keyboard up; ⊕ stays under the keyboard; new row scrolls into view. Reopened and fixed 2026-12-13: on a list longer than the screen the new row wasn't scrolled to (see "New row behind the keyboard" below); checked on a device
    - [x] Losing focus discards a blank task, keeps a titled one (`TaskStore.saveOrDiscard`)
    - [x] Return keeps the task and creates the next one. The title field wraps (`axis: .vertical`), so Return arrives as a newline in the text: detect it, remove it, and create the next task (titles never contain newlines). Like Reminders, Return never splits the title, wherever the cursor is: "Buy milk" stays whole and an empty row is added below. Tell Return from a paste by comparing the field's text with the current title.
    - [x] Pasting multi-line text creates one task per non-blank line, like Reminders (blank lines dropped, no trailing empty row); the last task created gets focus (and is scrolled to). In an unstarted row (Next or Later) the new tasks go directly below it, in the same list. (§9.4 "Line breaks in titles", decisions 54–59, rev. 29.) The rules for started or finished rows in Current moved to HOME-13 (2026-12-14). Titled-row paste (rev. 30) is deferred, see above.
    - [ ] One shared **paste function** (pasted text → first title + extra titles, blank and whitespace-only lines dropped) serves task rows and to-do rows (EDIT-10). It's pure: no `TaskItem` or `ModelContext`. (§9.4 build note, rev. 29)
    - [x] Return on an empty row ends adding (no new row)
    - [x] Checked on a device (2026-12-12): Return at the start, middle and end of a title leaves the title unchanged and adds a new row below; the Reminders paste examples behave as intended. Fixed along the way: a duplicate row from a second line-break report while the row left editing (guard: only the editing row can change tasks), and the keyboard dropping between rows (the old row keeps its field until focus moves).
    - [x] Return on an empty row ends editing, dismisses the keyboard and removes the task (2026-12-13)
    - [x] **Ending editing with Done (SPEC rev. 32: §9.1, §9.4, decision 61).** Today editing only ends by Return on an empty row or by tapping another row. Decided 2026-12-14: no tap-away (Reminders has none either; checked on a device). A checkmark in the navigation bar ends editing, which keeps a titled task and discards a blank one (the existing `onChange(of: focusedTaskID)` path). In order:
      - [x] **1. Layout for a `NavigationStack`** (see HOME-01): Home moves into a `NavigationStack` with a standard navigation bar; ☰ becomes the leading toolbar item. "Current" and the week subtitle stay in the content, as mocked; the bar has no title for now (navigation title still open: mark it so it's easy to switch). No behaviour change. Recheck on a device: ⊕ stays put with the keyboard up, Return just above the keyboard, ⊕ on a long list.
      - [x] **2. Done appears while editing:** trailing `ToolbarItem(placement: .confirmationAction)`, SF Symbol `checkmark`, VoiceOver label "Done", identifier `doneEditingButton`. Shown while a row's field has focus, including an empty row. Decided 2026-12-14: visibility follows `focusedTaskID`, not `editingTaskID`, so Done only shows when tapping it works; tapping just clears focus and the existing `onChange` keeps or discards the row (one place where editing ends). Cost: for a new row that's off screen, Done appears once the row has scrolled in and taken focus, not at the ⊕ tap.
      - [x] **3. Done hides when editing ends,** however it ends (Done, Return on an empty row). Moving to another row keeps it steady: focus goes straight from field to field. `.hidden` removes the item from the accessibility tree (confirmed by the UI tests).
      - [x] UI tests: `AddSeveralTasksTests.testDoneEndsEditing`, `AddTaskTests.testBlankTaskIsDiscarded` (Done appears, is removed after tapping, the field and keyboard go away, the task is kept or discarded). Checked on a device (2026-12-14): Done on ⊕ and after tapping it, repeated Return (no flicker), Return on an empty row, ⊕ with the keyboard up, Return just above the keyboard, ⊕ on a long list, Done's colour.
    - [ ] Not scheduled yet (rev. 31, unchanged in rev. 32): **Escape** on a hardware keyboard ends editing. **Ordinary scrolling doesn't end editing:** check on a device whether the `List` dismisses the keyboard on scroll by default; if it does, see `scrollDismissesKeyboard`. A reorder drag ends editing on drop (rev. 33, built in NEXT-05).
    - [x] **Fix the functional bug below now, without X-08 (decided 2026-12-13; done the same day):**
      - [x] **A.** `isReturn` tolerates whitespace, so Return after picking a suggestion (title `"The most "`, text `"The most\n"`) is a Return and creates the new row. Test first: add the case to `appliesLineBreaks` (Return leaves the title as it is, so the expected title keeps its trailing space). Accepted side effect: a pasted `" \n"` at the end of a title also counts as Return (tested). Checked on a device (2026-12-13): Return after suggestions creates the new row.
      - [x] Titles are trimmed (leading and trailing whitespace, like Reminders; spaces inside the title are kept as typed) by `saveOrDiscard` when editing ends, not while typing. The title is only assigned when trimming changes it, so an unchanged task doesn't trigger a save. Tested by `savesTrimmedTitle` and the whitespace-only case of `discardsTaskWithoutTitle`.
      - [x] **B.** The field edits local `@State` text and corrects it in `onChange` after a line break is reported. A stored-then-corrected value is a real change, so SwiftUI pushes it back into the text view, unlike a rejected value. This heals any field/model disagreement, whatever triggered it. The text is loaded from `task.title` when the field appears and copied back on every edit without a line break (only when it differs); after a line break it's reset to `task.title`, even if the parent ignored the report. No model-to-field sync while editing yet: nothing else changes the title then (revisit with sync). Checked on a device (2026-12-13): fast suggestion picks, picks then Return, Return at start/middle/end, paste on the last row, Return on an empty row.
      - [ ] Re-check whether the editing-row guard in `handleLineBreak` is still needed now that the field can't keep a line break. Keep it until a device test shows the second report no longer happens.
      - The flash (the line break drawn for ~100 ms) stays until X-08.
    - [x] **Bug (reproduced 2026-12-13, simulator recording; root cause confirmed; fixed by A + B above, checked on a device; prevented entirely by X-08):** pick a word from the suggestion bar ("The" → "most"), press Return: no new row, and the field looks **empty** while the Start pill stays active (the model still has "The most"). Text typed next ("Common") doesn't end up in that row. Earlier rows were left with only their first word ("The", "I'm"). Not every attempt reproduces it. Likely chain: (1) the suggestion adds a trailing space and Return removes it in the same edit, so `isReturn` fails and the paste path runs with no new rows; (2) the text view keeps the rejected line break, so the field shows its empty second line, with the title scrolled out of view inside the field; (3) every later keystroke contains that line break, so each one goes through the paste path and **splits off new tasks**, which may be below the visible part of the list. Next: after reproducing, scroll the list and count the tasks; log `(newValue, task.title)` in the binding's `set` with an auto-continue breakpoint; check on a device.
    - [x] **New row behind the keyboard (found on a device, 2026-12-13, after A; fixed the same day).** Picking suggestions quickly, then Return: `isReturn` passes and the new row is created, but it's behind the keyboard. `List` is lazy, so its `TextField` isn't created and its `onAppear` (which sets focus) doesn't run. Focus stays on the old row, which keeps its field and the rejected line break, so it looks like the multi-line bug. Scrolling up brings the new row on screen: it takes focus, and editing ends on the old row. **Position, not speed:** typing slowly in a row just above the keyboard, then Return, fails the same way (confirmed on a device). **Diagnosed (2026-12-13):** `onChange(of: scrollTarget)` runs and calls `scrollTo`, but `tasks` doesn't contain the new task yet (printed `false`), so there's nothing to scroll to. Not the anchor: ⊕ fails the same way before the keyboard is up. **Fix:** one `onChange(of: isScrollTargetListed)`, which becomes `true` once `scrollTargetID` is set *and* the task is in `tasks`, whichever happens last. It scrolls, then clears the target so later list changes don't scroll back. Pass `scrollTo` an unwrapped `UUID`: a `UUID?` compiles but matches no row (`AnyHashable(Optional(id)) != AnyHashable(id)`). Focus can't come before the scroll: a row `List` hasn't created has no field to focus. Checked on a device: ⊕ on a long list, Return just above the keyboard, a 10-line paste at the bottom (scrolls to the last row), and discarding a blank row while scrolled up (no jump).
    - [x] **Bug (device, 2026-12-13, after B; fixed the same day):** sometimes Return puts the new task at the **top** of the list (and scrolls to it); usually it goes to the bottom. **Diagnosed (2026-12-13, reproduced in an in-memory store):** `nextSortIndex()` returns `0` when the saved task with the highest `sortIndex` has a pending (unsaved) delete. The `fetchLimit = 1` fetch gets that task from the store, drops it because it's deleted, and comes back empty. Happens when the bottom row is discarded (e.g. Return on an empty row) and a task is added before autosave runs. The next task then gets `1`. Unsaved inserts alone are fine. Test first: save tasks, delete the highest without saving, `addTask()` must sort after every remaining task. **Fix:** `nextSortIndex()` (now private) fetches every task's `sortIndex` without a limit and takes the maximum; the doc comment explains why `fetchLimit` must not come back. First task still gets `0` (tested in `addTask()`). Tested by `addsAfterRemainingTasksWhenLastIsDeleted`. Checked on a device: Return on an empty bottom row, then Return or ⊕ straight away, adds at the bottom. Tasks already on the phone with duplicate `0`/`1` indexes stay out of order until rebalanced (FND-14).
    - [x] Picking suggestions quickly corrupts the text: an extra space after each pick (`"The  most"`) and a word added twice (`"first first"`) (device log, 2026-12-13). Waiting a few seconds between picks avoids it. Hypothesis: every keystroke goes through the model and a re-render before it reaches the text view again, so a fast pick lands on text that is about to be replaced. Fixed by B (checked on a device, 2026-12-13).
    - [x] `onSubmit` on the vertical `TextField` doesn't fire on Return (2026-12-13: nothing printed) and doesn't stop the line break, so it can't replace the binding approach
    - [ ] Jump when Return moves editing to the new row. **Diagnosed (2026-12-13, simulator recording at 20 fps):** for about 2 frames (~100 ms) the old row's text view shows the line break the binding rejected: the row grows to two lines and the title shifts up, then the new row appears and the old row snaps back. The keyboard stays up throughout (the focus fix works). Same root cause as the blank-paste item below: the text view and the model disagree. Fix by stopping Return from inserting the line break at all (try `onSubmit` on the vertical field first; otherwise a `UITextView` wrapper with `shouldChangeTextIn`).
    - [ ] Paste only blank lines at the end of a titled row ("Buy milk" + two blank lines), then type a letter: does a stray task appear? (The text view keeps line breaks the model rejected; the editing-row guard doesn't cover a row that's still being edited.) **Rule settled (SPEC rev. 30):** a paste of only line breaks or whitespace inserts nothing; the title is unchanged. Implemented with the titled-row paste item above; still check on a device that the field shows no stray line and the next letter creates no task (the `@State` reset from fix B should cover it).
    - [ ] Kill the app while editing a new empty row, then relaunch: does an empty task survive? (Autosave and `saveOrDiscard` can write unsaved empty rows.) Decide if it needs handling.
    - [x] **⊕ covered the last row's ⓘ** at the end of a long list: the list's bottom `.contentMargins` had no effect without `for: .scrollContent`. Fixed with the rev. 67 button change (HOME-15). Test: `AddTaskTests.testAddButtonDoesNotCoverLastTask`.
    - [x] **The row being edited stays fully visible** (SPEC rev. 68, 2026-12-29, §9.4, decision 105): its bottom edge stops 12 pt above the keyboard with its suggestion bar, or above ⊕ with a hardware keyboard. After ⊕, Return, a paste or a tap on a title, and when the title wraps or the keyboard changes height. Scrolls only if needed, and doesn't pull the user back until they type.
      - `EditingRowVisibility` decides (unit tests), `HomeView.revealEditingRow` scrolls. The bottom space is `.safeAreaPadding`, not a content margin, because `scrollTo` ignores margins. `List` doesn't report row positions while it scrolls, so the row is tracked through the scroll offset.
      - A row too tall to fit (very large text) shows its **end**, where the cursor normally is.
      - [x] Typing further up in a title that's too tall to fit no longer jumps to its end: the list then follows only edits at the end of the title (design chat, 2026-12-29).
      - [ ] **Known issue, fix before 1.0** (SPEC §9.4): in a title that's too tall to fit, the list doesn't move at all while the user edits further up, so the cursor's line can end up out of view. The spec stays as it is: keep the cursor's line visible.
      - The blue outline isn't built yet; it's inside the row, so it will be covered. When it's built, check that all of it shows above the keyboard and ⊕, including the bottom edge.
      - Tests: `EditingRowVisibilityTests`, `AddTaskTests.testEditedRowStaysVisible` (both kinds of keyboard).
    - [ ] With a hardware keyboard, Return in a row near the top moves the whole list down, past its own top, although the new row is already visible (simulator, 2026-12-29). iOS does this itself when the focus moves: it also happens with our scrolling removed. Check with a real keyboard: the list shouldn't move when the new row is already visible (§9.4). It moves ~190 pt in the simulator. **If it also happens with a real keyboard: fix before 1.0.** If it's only the simulator, note that and check this off (design chat, 2026-12-29).
    - [ ] **Bug (simulator, 2026-12-28): Done ignores the first tap** within about a second after a paste (5 of 6 tries). Logged: the button's action never runs, so it isn't the focus code. Cause unknown; check on a device. `HomeApp.finishEditingAfterPaste` taps again so the other tests don't fail; remove that once it's fixed.
- [ ] **HOME-13 · Quick add destination** `S 2` — Where ⊕ and line breaks put new tasks once Home has sections. (§9.4; SPEC rev. 34, decision 11 superseded, decision 58 revised)
  - ⊕ on **Home**: the inline row is created at the **top of Home's Next section**, in its first group, editing, scrolled into view if needed. Return adds the next task directly below it. No toast. ⊕ on the **Next screen** adds to the bottom; **Later** is unchanged (bottom).
  - While typing, rows stay where they are. When editing ends, the week regroups, and tasks that no longer fit move to next week (the hold from HOME-05).
  - Design notes (2026-12-25, §9.4, decision 64): confirmed the rule above. Not built yet: `addTask()` still uses `nextSortIndex()`, so ⊕ on Home adds at the bottom.
  - Return or a multi-line paste in an **In progress or Finished** row: the new tasks go to the **top of Home's Next section**. Focus goes to the new row, or to the last pasted task. Replaces "Return ends editing" and the "Added N to Next · Show" toast (rev. 30). Every pasted line becomes a task, since Current rows always have a title.
  - Unchanged: Return or paste in a **Next** row adds directly below it; Return on an empty row ends adding.
  - `applyLineBreaks` needs to know the edited row's list: today it always inserts below.

### Empty states
- [ ] **HOME-14 · Home empty states** `M 3` — Brand new (no velocity card, illustration + "Let's get moving"), first week ("Your first week" velocity card), and planned-but-nothing-started (dashed prompt). Brand new uses the **ring** illustration (`EmptyCurrent`); the cards illustration stays on Next (decided 2026-11-29, may be revisited). At normal text sizes the content is centered on the whole screen, as mocked (an overlay). The arrow is HOME-17; the accessibility-size layout is HOME-16. *Waiting on design:* whether there's an "all done" state (§12). (§9.9; mockups "Home · empty and first-week states" in `Design/Velocity-Design-Mockups.pdf`)
  - Rev. 34 (2026-12-16), with sections: the full-screen empty state is only for **no tasks at all**. In progress empty but Next has tasks: a dashed card, "Nothing in progress · Tap Start on a task below". Next empty: keep the header plus a gray "Nothing up next." line. Finished is hidden when empty.
  - Rev. 45 (2026-12-17): §9.9 now matches decision 68. The full-screen state shows only when **In progress, Finished and Next are all empty**. Later tasks don't count, so a Home with only frozen tasks shows the full-screen state (today's `tasks.isEmpty` check gets this wrong).
    - *Waiting on design (proposal, not final):* when only Finished has tasks, show In progress with a gray "Nothing in progress." line (no dashed card), Finished expanded, and Next with "Nothing up next." Mockup: "Home · only Finished has tasks (proposal)".
  - Progress (`c5cd228`, `2616386`, `e58e87f`, 2026-12-17): the full-screen state now comes from `HomeSections.showsEmptyScreen` (fixes the `tasks.isEmpty` bug above). The section states, as mocked ("Home · planned, nothing started", "Home · in progress, Next empty"):
    - **Nothing in progress:** a dashed card (`checkboxBorder`, 1 pt, dash 4/3, `Radius.card`) with an arrow, "Nothing in progress" and "Tap Start on a task below."
    - **Nothing up next:** the header reads "Next" (no totals) with a gray "Nothing up next." row under it. A row, not part of the header: in the header it had the wrong inset and gray.
    - Previews in `HomeView`: "Empty", "Only frozen", "Busy", "Nothing in progress", "Next empty", "Only finished".
    - Not yet: the first-week velocity card (with HOME-02); the only-Finished proposal above.
  - Tests:
    - [x] A pure function picks the empty state from the task counts; one parameterized case per state (`HomeSectionsTests.emptyStatesFollowSectionCounts`: `showsEmptyScreen`, `showsNothingInProgress`, `showsNothingUpNext`; every row checks all three flags; includes only-Later and only-Finished, the latter marked to revisit with the rev. 45 proposal). Mutation-checked: section flags without `!showsEmptyScreen` fail the empty rows.
- [ ] **HOME-16 · Empty state at accessibility sizes** `S 2` — At accessibility text sizes, the home empty state sits directly below the title, top-aligned with normal section spacing, and scrolls if needed (the arrow is already hidden at these sizes). (§9.9, decision 53)
- [ ] **HOME-17 · Empty-state arrow** `M 3` — Dotted arrow anchored to the ⊕ circle, tip just outside its top-leading corner (§9.9, decision 52). Shown only when all hold (§9.11 rev. 20, decision 53):
  - the space `HomeView` measures is ≤ ~640 pt wide and ≥ ~500 pt tall (measured sizes, not size classes; a regular iPhone in portrait shows it)
  - the text size isn't an accessibility size
  - safeguard: the arrow's top is at least ~16 pt below the caption's bottom (calculated from the container and content heights)
  - Fades in and out (~0.25 s opacity) when its visibility changes (§8.5, decision 51). Decorative: hidden from VoiceOver, not tappable.
  - Known bugs to fix:
    - [ ] Hidden in previews: the size comes from an app-level `GeometryReader` (`mainWindowSize` defaults to `.zero`); measure inside `HomeView` instead
    - [x] The arrow dims when ⊕ is pressed: the overlay is inside the button's label; attach it to the `Button`, before `.padding()`
    - [x] The arrow enlarged ⊕'s accessibility frame (189 × 219 pt), so taps at its center, from UI tests and VoiceOver, missed the button: accessibility modifiers now go on the `Button` before the arrow overlay. Caught by `AddTaskTests`
    - [ ] No fade yet: the visibility change isn't animated
    - [ ] Overlaps the caption at large text sizes and on small phones (fixed by the rule above)
  - Tests:
    - [ ] The visibility rule is a pure function of size, content height and text size; parameterized cases at and around 640 pt wide and 500 pt tall, an accessibility text size, and gaps of exactly 16, 15.9 and 16.1 pt

---

## 2. Next list (full backlog)

- [ ] **NEXT-01 · Next screen** `M 3` — Large "Next" title, subtitle with velocity ("Planned by your velocity of 14 pts / week"), ⊕ add button. The second screen to use ⊕: extract it from `HomeView` into a shared view here (also used by Later). (§9.3)
  - Rev. 49 (decision 86): the title and subtitle are the system navigation title and subtitle, as on Home (HOME-01); the first group is the first row. Later has a title and no subtitle.
- [ ] **NEXT-02 · Iteration groups** `L 4` — Split Next into "This week", "Next week", "Week of Dec 6"… using velocity capacity. Order is never changed automatically. (§5.3) Rev. 34: while a row is being edited, group boundaries stay put (~~header points update live~~: they wait too, decision 94); they're recalculated when editing ends, with the normal reorder animation.
  - Rev. 50 (2026-12-23, §5.3, decision 82): **a task bigger than velocity takes a whole iteration by itself.** It goes into the next iteration with its full capacity free, and the tasks after it continue in the following one. It can be in This week only if Current has no points yet. When This week has room but the next task doesn't fit, This week is empty with "The next task doesn't fit this week" *(copy proposed)*; "This week is full" only means zero capacity left.
    - Tests to add with the grouping: a task bigger than velocity alone in its iteration; the task after it in the following one; a big task in This week only when Current has no points.
  - Rev. 65 (2026-12-28, §5.3, decision 96): **gaps are left alone.** If a week has room but the next task is too big, a smaller task further down is never pulled forward. How the list moves when groups are recalculated is NEXT-07.
    - [ ] Test: with room left and a next task that's too big, the week keeps its gap and the smaller task stays where it is
- [ ] **NEXT-03 · Group headers & week strip** `L 4` — Each group shows its date range and "x / y pts" (right-aligned; the Next screen drops "left"), with a **week strip** under the header, on Home (HOME-05) and the Next screen. Replaces the thin blue capacity bar (SPEC rev. 36: §5.3 item 6, §8.5, §10; decisions 71–72). Tokens: `Tokens.Size.weekStripHeight` (4), `Tokens.Spacing.weekStripGap` (3).
  - **Segments:** one per task, in list order, width proportional to its points, separated by the gap, rounded ends. Spare capacity adds a final `ControlTrack` segment for the unplanned points. An empty group (e.g. "This week is full") is a single `ControlTrack` segment.
  - **Widths** (SPEC rev. 39, §5.3 item 6 build note): the strip's width stands for the group's capacity. `available = width − gap × (n − 1)`; each segment is `available × points / max(capacity, planned)`; the spare segment is `capacity − planned`, only if above 0. Crowded weeks, in order: gap = `clamp(available / n × 0.3, weekStripGapMin…weekStripGap)` (1…3); minimum segment `weekStripMinSegment` (3); if segments are still too small, merge adjacent gray segments (never red or orange). Widths snap to `1 / displayScale`, leftover pixels to the largest segments.
    - Rev. 40: **merging:** the first segment of a gray run gets the run's combined width; the others get width 0 and no gap, placed at the run's start. Gaps only between visible segments (`n` = visible segments). Every task keeps its own keyed view. **Overflow** (practically unreachable): never clip; drop the 3 pt minimum and shrink all segments equally, then the gaps down to 0. Red and orange always stay visible. **Spare segment:** counts in `n`, gets a gap and the 3 pt minimum (when above 0), keyed `"spare"`, never merges with gray task segments.
  - **Build:** a custom `Layout` (`WeekStripLayout`) that reads each segment's points as a layout value; `Capsule()` segments keyed by `task.id`, so the animations below work.
  - **Colour** follows the row's due indicator (ROW-03): `Danger` if overdue, `DueSoon` if due today or tomorrow, otherwise `Color(.systemGray)`. Never `Action` blue.
  - **Animation:** segments keyed by `TaskItem.id`. When the grouped data changes, animate with `Tokens.Motion.quick` (`startGlide` when the change comes from Start). Within a strip, position and width animate. A task moving between strips shrinks to 0 width in one and grows from 0 in the other at the same time (no `matchedGeometryEffect`). A due-colour change cross-fades over ~0.25 s. Updates on drop, not during a drag. While a row is being edited, moves between strips wait until editing ends (like group boundaries). Reduce Motion: cross-fade instead.
  - **Accessibility:** the strip is hidden (`.accessibilityHidden(true)`); the group header's label carries the summary, e.g. "This week, 12 of 12 points, 1 overdue, 3 due soon", leaving out zero counts.
  - Rev. 50 (2026-12-23, §5.3 item 4, §10, decision 83): **headers show planned points only**, e.g. "Next week · Nov 29 – Dec 5" with "8 pts" on the right, on Home and the Next screen; this replaces "x / y pts" above. Next to the ring's "finished / velocity", a fraction read as progress. The strip alone shows spare capacity.
    - New VoiceOver wording: "Up next this week, 12 points planned, 1 overdue, 3 due soon"; zero counts left out, plus the spare room when there is some: "Next week, 13 points planned, room for 1 more".
    - Open in SPEC: the strip relies on color for overdue and due soon (red and gray are almost equally bright). Idea: taller segments. No change for now.
  - Tests:
    - [ ] Segments are a pure function of the group's tasks and capacity: widths by points, the spare-capacity segment, the empty-group segment, colour by due state
    - [ ] The width calculation is a pure function, separate from `WeekStripLayout` (so it's testable without a view): proportional widths; over capacity (`max(capacity, planned)`); the gap shrinking to 1 in a crowded week; the 3 pt minimum; merging adjacent gray segments but never red or orange (merged ones get width 0 and no gap); the spare segment (in `n`, 3 pt minimum, never merged); overflow (minimum dropped, then gaps to 0, red and orange still visible); snapped widths that add up exactly to the strip width at 2× and 3×
    - [ ] The header's accessibility summary leaves out zero counts
  - Rev. 65 (2026-12-28, decision 99): this story covers the strip for **later weeks**. This week's strip also shows finished and in-progress work and is its own story, NEXT-08. For this week, that replaces the "empty group is a single `ControlTrack` segment" rule above. While a row is being edited, strips don't change at all (decision 94).
- [ ] **NEXT-04 · Next rows** `S 2` — Start pill on the left, title, meta line (pips, Focus tag, due date), ⓘ. (§9.3)
- [ ] **NEXT-05 · Drag to reorder** `L 4` — Reprioritize by drag and drop; groups recompute live. (§3.3) A reorder drag ends inline editing **on drop** (SPEC rev. 33, decision 63 revised; was "on drag start" in rev. 31/32). New keys come from `SortKey.between` (HOME-12), with FND-14's rebalance.
  - [x] Home's flat list (2026-12-16): native iOS 27 reordering, `.reorderable()` on the `ForEach` and `.reorderContainer(for: TaskItem.self)` on the `List` (not `onMove`). The view moves only when `sources` has exactly one task (no multi-row drags), and logs a failed move (task ID and error code only).
    - `TaskStore.move(_:before:)`: before `target`, the key goes between `target` and the task above it (`sortIndexLowerBound(before:)`; `target - 1` in the first row); `nil` moves to the end (`nextSortIndex()`). Through `keys(count:between:)`, so a full gap rebalances; the closure re-reads the lower bound for the retry.
    - No-op drops change nothing and don't save: before itself, already directly above `target`, already last at the end. A duplicate highest key (older builds) counts as "already last".
    - **Saves**, unlike `TaskStore`'s other changes: without it `@Query` doesn't re-sort until autosave, and the dropped row sits on top of its target for about a second. The save writes every pending change, including renumbered keys and an unsaved blank row being edited (discarded right after, when editing ends).
    - Editing ends on drop (`doneEditing()` in the drop closure). iOS 27 doesn't report the start of a `.reorderable()` drag; a custom `dragContainer` + `onDragSessionUpdated` does, but loses the native gap animation between rows, even with `DragConfiguration(allowMove:)` (simulator, 2026-12-16). The design chat chose drop over drag start (rev. 33). Revisit only if the keyboard gets in the way of drags.
    - Tests: `moveReordersAndSaves` (down, up, to the top, to the end), `moveThatKeepsTheOrderChangesNothing` (the three no-ops: key unchanged, nothing saved), `moveWithNoRoomRenumbersThenMovesBetween`. Each guard, the save and the stale-lower-bound bug mutation-checked.
    - [x] Device check (2026-12-16): drop while a blank row is being edited. Dragging a different row, and dragging the blank row itself: in both cases the blank task is deleted and leaves the list once the drop ends.
  - [ ] **Bug (device, reported 2026-12-25): a drop's order is lost.** Drag the fourth In progress row above the first: it lands correctly, but after going to the Home Screen and back (~2 s) the old order returns. So the drop closure didn't change the key; `List` only moved the row on screen. `move`'s "to the top" case is tested, so the likely cause is an unexpected `destination.position` (`.before` the dragged row itself, or `.end`) hitting one of the no-op guards. Not confirmed: log `difference` and each guard, then reproduce.
    - [ ] Test drops at the top, middle and bottom, in In progress and in Next; check each after backgrounding and after a relaunch.
    - [ ] Also seen: no gap opens under the finger during the drag. Re-check after the fix.
  - [ ] Next list: groups recompute live (NEXT-02), once the Next screen exists.
  - [ ] **Dragging between weeks** (rev. 65, §8.5, §9.3, decision 93): within Next, a row can be dragged from one week to another, on Home too, where each week is its own section. In progress ↔ Next stays rejected.
    - Dropped at the **bottom** of a week it doesn't fit: it goes to the top of the next week. Dropped at the **top or in the middle**: it takes that spot and the tasks behind it reflow (NEXT-07). Neither needs special code: the drop sets the order and the grouping does the rest.
    - Two places in `HomeView`'s drop handler assume one Next section: the guard compares the task's `list` with the `collectionID`, and `.end` calls `move(_:before: nil)`, which is the end of the whole list. With one section per week, `.end` has to mean "right after the last task shown in that week" (confirmed by the design chat, 2026-12-28). The grouping then decides the week, so in a full week it becomes the first task of the next one.
    - Not a bug yet: Home has one Next section today, where `.end` is right. Build it with the week sections (HOME-05, NEXT-02).
    - Tests:
      - [ ] Dropped at the end of a week: its key is between that week's last task and the task after it
      - [ ] Dropped at the end of the last week shown on Home: it lands before the tasks hidden behind "See all"
      - [ ] The week's last task dropped at the end of its own week: nothing changes, nothing is saved
- [ ] **NEXT-06 · Empty state** `S 2` — "What's coming up?" / "Add tasks here and drag them into the order you'll tackle them." with a simple illustration and dotted arrow toward ⊕. (§9.9)
- [ ] **NEXT-07 · Reflow** `L 4` — How the list moves when tasks change weeks because the groups were recalculated, on Home and the Next screen. (SPEC rev. 65, §8.5 "Reflow", decisions 93–97) Needs NEXT-02; the strips join in with NEXT-03 and NEXT-08.
  - **Triggers:** dropping a task, changing an estimate, adding, starting, un-starting, deleting, moving to or from Later, reopening from Done, and undoing any of these. While a row is being edited nothing reflows; it happens once, when editing ends. During a drag nothing recalculates; it happens once, on the drop.
  - **One update:** rows, week headers, totals, strips and "See all" change together with `Motion.quick`, not staggered. A reflow caused by Start uses `startGlide`; this week's strip uses its own timing and starts at the same moment (NEXT-08).
  - **Rows never pass each other** (except the one the user moved): only the week headers change place. The view never scrolls.
  - Several quick changes each animate from where the list is at that moment; nothing queues.
  - Totals switch straight to the new value with a short cross-fade.
  - A new week's header fades in with its first task. An emptied week shows its gray line, or is removed if it's the last one.
  - No toast or message about tasks that moved automatically, including overdue or due-soon ones (decision 97). Toasts for the user's own action stay.
  - Reduce Motion: rows, headers and strips cross-fade to their new places.
  - VoiceOver: one announcement, only when a task changed weeks: "Moved to this week. 9 points planned. 1 task moved to next week."
  - *Watch in testing (SPEC):* do people notice an overdue or due-soon task being pushed to a later week? When sizing tasks quickly, does the next row jump away from the finger?
  - Tests:
    - [ ] The spec's reflow table (§12, "Reflow test cases") as parameterized cases of the grouping function: velocity 18 with 9 points in Current, so This week holds 9. Includes the gap of 1, and dropping D at the bottom and at the top
    - [ ] Starting a task from This week moves no other task: This week's capacity drops by exactly its points. Starting one from a later week can push This week's last tasks into Next week
    - [ ] The announcement is a pure function of the groups before and after: none when no task changed weeks
  - [ ] Device check to report to the design chat: do rows and week headers move together when a task changes sections in a `List`? Anything `List` can't do goes back to them.
  - *Proposed, check with the design chat before building:* how tasks past Next week look on Home before it refreshes (HOME-05).
- [ ] **NEXT-08 · This week's strip** `M 3` — On "Up next this week" (Home) and "This week" (Next screen), the strip shows the whole week: finished → in progress → up next → spare. (SPEC rev. 65, §5.3 item 6, §8.2, §8.5, §10, decision 99) Extends NEXT-03. Mockup: "Week bar · how it changes when a task is started and finished".
  - **Blocks:** finished is one `Success` block and in progress one teal `InProgress` block, then one segment per task up next, then spare. A block with 0 points isn't drawn and takes no gap. Fixed IDs `"finished"` and `"inProgress"`; both count in `n`, get the 3 pt minimum and never merge with task segments.
  - **Width** stands for the full velocity; planned = finished + in progress + up next. Over velocity, the strip scales to the total, so it's exactly full.
  - The header's points still count only the tasks listed under it.
  - A started task is teal whatever its due date. A checked task counts as finished **at once**, like the ring: use the task's real state, not the `HomeSections` sections, which keep waiting rows in In progress.
  - "Finished" means finished this week, so it needs iterations (FND-07).
  - **To add:** the `InProgress` color set (`systemTealColor`, set up like `Success`, used only here) and `static let weekStrip = Animation.timingCurve(0.25, 0.9, 0.3, 1, duration: 0.6)` in `Tokens.Motion`. Neither is in the project yet.
  - **Motion** (`weekStrip` for Start, Finish and their undos, starting together with the row and the ring; other changes, such as a reorder, use `quick` as in NEXT-03):
    - Start: the task's segment slides left to the end of the teal block, turns teal and merges. If it's the first one, it becomes the block. A task started from a later week has no segment here, so the teal block grows from its right edge while the other strip's segment shrinks to 0.
    - Finish: the green block's right edge moves right over the teal by the task's points; nothing else moves.
    - Undo, un-finish, reopen and un-start: the same in reverse.
    - **How the prototype merges** (`Design/Week-Bar-Prototype.html`): the task's segment slides to the teal block's right end while the block widens underneath it to its new width. The segment stays on top until the slide ends, then fades out (~0.25 s) and is removed. Un-start begins with the segment on the block's right end. So for a moment the strip draws one more segment than its data has; plan for that in the `Layout`. The prototype has a Slow motion button.
    - Reduce Motion: cross-fade.
  - **VoiceOver** (group header; order *proposed*): "Up next this week, 9 points planned, 6 finished, 3 in progress, 1 overdue, 3 due soon", leaving out zero counts.
  - *Watch in testing (SPEC):* too many colors; teal mistaken for a tappable blue; people expecting the strip to cover only the points in the header; green and teal for blue-yellow color blindness.
  - Tests:
    - [ ] Segments for this week: both blocks, only one, none; the spare segment; the week over velocity; everything finished (one full green block)
    - [ ] A finished task that's still waiting (HOME-10) counts in the finished block
    - [ ] The header's summary includes finished and in-progress points and leaves out zeros
  - [ ] Device check to report to the design chat: how the 0.6 s animation feels.

---

## 3. Side menu

- [ ] **MENU-01 · Slide-out menu** `L 4` — Opens from ☰ or an edge swipe; tapping the dimmed area closes it. No tab bar. (§9.1)
- [ ] **MENU-02 · Menu header** `S 2` — App name and mark, "This week · 7 of 14 points" with a green progress bar, current velocity. (§9.2)
- [ ] **MENU-03 · List navigation** `M 3` — Current, Next, Later, Done with live counts; the current list is highlighted. (§9.2)
- [ ] **MENU-04 · Stats & Settings links** `Q 1` — Below a divider; week label at the bottom. (§9.2)

---

## 4. Task editor

### Structure
- [ ] **EDIT-01 · Editor sheet** `M 3` — Opens as a sheet with Cancel / "Details" / Done, inside a `NavigationStack` so pages can be pushed within it. (§9.5)
- [ ] **EDIT-15 · Draft editing** `L 4` — The editor works on a draft: Done saves, Cancel discards. Cancel or swipe-down with unsaved changes asks "Discard Changes?". Comments and Delete task apply immediately. (§9.5)
- [ ] **EDIT-02 · Section header rule** `Q 1` — Uppercase gray headers outside cards with any count/status right-aligned; self-labeling rows have no header; ~20 pt between sections. (§9.5)
- [ ] **EDIT-03 · Title** `S 2` — Title in its own card at the top. Done is disabled while the title is empty. (§9.5)
  - Newlines (§9.5 item 1, decision 60): Return ends editing. A multi-line paste becomes one title: lines joined with a single space, blank lines skipped, whitespace trimmed and collapsed; nothing dropped, no tasks created (differs from the inline row, HOME-12).
  - Shake to undo returns the title to its pre-paste value in one step. If the joining happens after the paste (e.g. in onChange), verify undo doesn't stop at an in-between state or lose the stack.
  - Tests:
    - [ ] Joining pasted text into one title is a pure function; parameterized cases: two lines, blank lines, extra spaces and tabs, a single line unchanged

### Sections
- [ ] **EDIT-04 · Status control** `M 3` — Segmented "Not started · In progress · Finished"; one tap jumps to any state and moves the task accordingly when the editor is saved. The state change is timestamped when the user taps the segment. Header shows time ("1h 12m · since Wed 9:02 AM"). (§9.5)
  - Rev. 65 (2026-12-28, §9.5, decision 98): setting Finished and tapping Done works like "Finish task" on the Focus screen: the list is already up to date when the sheet closes. The finish sound and haptic play on Done, when the change is saved.
- [ ] **EDIT-05 · Estimate control** `S 2` — Segmented Quick · Short · Medium · Long; header shows points. (§9.5)
- [ ] **EDIT-06 · Due date row** `M 3` — "Add" → today's date as a compact date chip + ⓧ. Chip opens the system calendar popover. Clearing the date also clears the time. (§9.5) Rev. 50 (decision 85): no due date or time reminders in Phase 1; they come later (§2), since people coming from Reminders will expect an alert at the time they set.
- [ ] **EDIT-07 · Due time row** `S 2` — Appears only once a date is set. "Add" → next whole hour as a compact time chip + ⓧ. (§9.5)
- [ ] **EDIT-08 · Focus card** `S 2` — Focus mode switch; when on, a "Focus history" row appears under it ("No sessions yet" / "5 sessions"). (§9.5) Rev. 50 (decision 87): the switch is indigo (`focus`) when on; Settings switches are blue.
- [ ] **EDIT-09 · Description preview** `S 2` — Read-only preview up to ~4 lines that fades out, with ›; "Add a description" when empty. Tap pushes the Description page. (§9.5)
- [ ] **EDIT-10 · Checklist** `L 4` — Check off, reorder, swipe to delete. **"Add to-do"** is a blue button (filled ⊕ the size of the checkboxes, then "Add to-do" in blue), not a text field. Tapping it inserts an empty to-do row above it with the cursor in the title; Return inserts the next; empty rows are discarded on losing focus. Changes are part of the editor draft. Uses the shared checklist row (EDIT-16). Header shows "2 of 4". (§9.5) Give `ChecklistItem` a stable `id: UUID` (default value, no unique constraint) for row identity and focus, as `TaskItem` has: items are created in the editor's draft context and stay unsaved until Done. Newlines work as for tasks (HOME-12, §9.5 item 7): Return anywhere in a to-do keeps it unchanged and adds one empty to-do directly below; Return on an empty to-do ends adding; a multi-line paste adds one per non-blank line (no trailing empty row) and focus goes to the last one. Reuse the shared paste function from HOME-12.
  - Open (§12):
    - "Checklist" vs. "To-Dos": should the header (and the Focus tab, FOC-04) say "To-Dos" to match the button? The model stays `ChecklistItem`.
    - Build the editor as a grouped `Form` / `List` (native swipe-to-delete and reordering) with an **Edit** button in the header (red ⊖ and drag handles)? *(Proposed.)*
  - Tests:
    - [ ] `orderedChecklist` sorts by `sortIndex`; equal `sortIndex` falls back to `createdAt`
- [ ] **EDIT-16 · Checklist row component** `M 3` — One reusable row (checkbox, editable title, swipe to delete) shared by the editor and the Focus screen. (§7.2, §9.5)
  - Rev. 59 (2026-12-25, §8.6, decision 92): checking **or unchecking** a to-do plays a **light haptic and no sound**: `.sensoryFeedback(.impact(weight: .light), trigger:)`. In this shared row, so the editor and the Focus screen match. Fires only on a user tap, not when a list loads or an edit is canceled. The Sounds setting doesn't affect it (SET-02); finishing a task keeps its own success haptic and sound (HOME-07).
    - *Still open (SPEC):* if the haptic alone feels flat once to-dos are in the app, try a much softer, shorter tick, clearly quieter than the finish sound.
- [ ] **EDIT-11 · Comments** `M 3` — Inline list, oldest first, each with a timestamp ("Today · 9:40 AM", "Wed, Nov 25 · 4:10 PM"); "Add a comment" field with a send button (disabled until text). The comment is created on Send with the typed text, and saves immediately; swipe to delete a comment. (§9.5)
  - Open (§12):
    - Does Return insert a new line, with only ↑ posting? Unsent comment text on Done or Cancel: post on Done, ask on Cancel? *(Proposed.)*
  - Tests:
    - [ ] `orderedComments` returns oldest first
- [ ] **EDIT-12 · History** `M 3` — Row that pushes a page of state changes, started periods and total time ("Created just now" for new tasks). (§9.5)
  - Tests:
    - [ ] `orderedStateChanges` is ordered by `changedAt`, with a deterministic order for equal timestamps
- [ ] **EDIT-13 · Focus history page** `S 2` — Pushed page listing focus sessions and breaks for the task. (§9.5)
- [ ] **EDIT-14 · Actions card** `S 2` — Move to Later (or Move to Next when frozen) and Delete task (red, with undo). (§9.5)
  - Tests:
    - [ ] Deleting a task also deletes its checklist items, comments, state changes and pomodoro sessions (cascade), and each session's intervals

---

## 5. Description page

- [ ] **DESC-01 · Pushed Description page** `S 2` — Full-height page inside the editor sheet: "‹ Details" back and "Description" title only (no Done). Task title as a small caption. (§9.5)
- [ ] **DESC-02 · Text editor** `Q 1` — Full `TextEditor` (17 pt, comfortable line height), plain text. (§9.5)
- [ ] **DESC-03 · Part of the editor draft** `S 2` — Edits update the draft; Back returns with the text kept. Saved by the editor's Done, discarded by its Cancel. No "Saved" indicator. (§9.5)
- [ ] **DESC-04 · Empty state** `Q 1` — Keyboard opens immediately with a prompt placeholder; leaving it empty saves nothing. (§9.5)

---

## 6. Focus (pomodoro)

- [ ] **FOC-01 · Focus screen** `M 3` — Full-screen popover: "FOCUS" label, ✕ top right, task title, "Focus 2 of 4" chip. (§7.2)
  - Short windows (below ~500 pt of height): two columns, with title, chip and ring on the left and progress dots, Pause / Finish task and the Checklist | Sessions card on the right; ✕ stays top-right (§9.11; mock "Focus · short window").
- [ ] **FOC-02 · Progress ring** `M 3` — Indigo ring that fills from empty to closed as the session progresses; large monospaced time remaining and phase label in the center. (§7.2)
  - Dynamic Type (§8.3 rev. 18): digits 52 pt light, monospaced, scaled relative to `.largeTitle` and capped at about 68 pt (≈1.3×); the ring's diameter scales by the same factor, capped to the screen width minus margins; `.minimumScaleFactor` so "25:00" never clips. Phase label `.subheadline`, scales freely.
  - VoiceOver: one spoken label for time and phase, e.g. "14 minutes 32 seconds left, focus 2 of 4", not the raw digits (§10).
- [ ] **FOC-03 · Controls** `S 2` — Equal-width Pause/Resume (indigo) and **"Finish task"** (green, check on the right; label changed from "Finish" in rev. 65, decision 102); session progress dots. (§7.2)
  - **Rev. 65 (2026-12-28, §7.1, decision 98): "Finish task" closes the screen at once.** The tap saves the task as finished, ends the session, plays the finish sound and success haptic, and starts the system dismissal, all together. No confirmation, delay or extra animation.
    - Home is already up to date when it's revealed: row checked and dimmed, ring, number and "points to go" at their new values. Nothing animates to catch up, including the celebration.
    - The In progress and Finished counts change only when the row moves, `finishMoveDelay` after the tap. Tapping the check before that un-finishes it. So the finish has to reach Home's waiting rows (`waitingIDs` and the wait's start time, HOME-10), which are private to `HomeView` today.
    - Device check: finish from the Focus screen; Home never shows the task unchecked, and the row moves 2.5 s after the tap.
- [ ] **FOC-04 · Checklist / Sessions tabs** `M 3` — Segmented card: the task's checklist (tickable and swipe-to-delete while working, using the shared checklist row, EDIT-16; saves immediately) and today's sessions and breaks. (§7.2)
  - Open (§12):
    - Tab label "Checklist" vs. "To-Dos", decided together with EDIT-10.
- [ ] **FOC-05 · Pomodoro cycle** `S 2` — 25 min focus · 5 min short break · 15 min long break after 4 focus blocks. (§7.1)
- [ ] **FOC-06 · Phase changes** `S 2` — Breaks start automatically after a focus block; the next focus block waits for the user to tap Start. *(Proposed — confirm.)* (§7.4)
- [ ] **FOC-07 · One session at a time** `S 2` — Starting a session on another task asks to end the current one first. (§7.1)
- [ ] **FOC-08 · Background survival** `L 4` — Session state stored as timestamps; correct after backgrounding, locking or termination. (§7.4)
- [ ] **FOC-09 · Dismiss behavior** `M 3` — Closing the screen keeps the session running (live in the row capsule), with an explicit End session. *(Proposed — confirm.)* (§7.1)
- [ ] **FOC-10 · Pomodoro history** `M 3` — Record each session (`PomodoroSession`) and its focus blocks and breaks (`PomodoroInterval`) per task for review; never affects task time or velocity. (§7.3)
- [ ] **FOC-13 · Timer engine** `L 4` — Pure value type that derives current phase, time remaining, cycle position and catch-up intervals from a session's timestamps and an injected `now`. Unit-tested without SwiftData or real time. (§7.3, §7.4)
  - Tests:
    - [ ] `orderedPomodoroSessions` and `orderedIntervals` are ordered by `startedAt`
    - [ ] An interval's `endedAt` and `outcome` are always both nil or both set
- [ ] **FOC-11 · Local notifications** `L 4` — Focus block complete, break over, long break over; scheduled on-device, rescheduled on pause/resume/end. (§7.4)
- [ ] **FOC-12 · Notification permission** `S 2` — Ask the first time a focus session starts, with a short explanation; sessions still work if declined. (§7.4)

---

## 7. Settings

- [ ] **SET-01 · Settings screen** `M 3` — Appearance (System / Light / Dark), iteration display ("Weekly, Sunday – Saturday"), About / version. (§9.8)
  - Rev. 50 (2026-12-23, §9.8, decisions 87–88; Settings mocks):
    - **Which settings ship in Phase 1 is still to be decided** (SPEC "Still open"). The §9.8 list is a starting point, not a commitment.
    - **Build behavior first, with its default in one place** (as `PomodoroSettings` does), so a setting can take it over later. A setting that isn't straightforward moves out of Phase 1, and the app uses the default.
    - **Switches are blue** (`action`), not the iOS green: green means finished.
    - Candidates added: **Show time spent** (on / off, default on; FND-09). *Later:* **Velocity reset**, idle iterations before velocity resets (default 3; FND-08).
    - Pushed pages (e.g. Settings › Focus Sessions) use an inline title and the system back button (decision 86).
- [ ] **SET-02 · Sounds toggle** `S 2` — On by default; haptics still play when off. (§8.6, §9.8) The to-do haptic (EDIT-16, decision 92) has no sound, so the toggle doesn't affect it.
- [ ] **SET-03 · Focus notification settings** `M 3` — Toggles for Focus block complete, Break over, Long break over, and Notification sound; shows when iOS notifications are off. (§7.4, §9.8)

---

## 8. Lists not yet mocked

- [ ] **LATER-01 · Later list** `M 3` — Unprioritized frozen tasks; no leading control; manual reorder allowed; new items at the bottom. (§3.3, §9.3)
- [ ] **DONE-01 · Done list** `L 4` — Finished tasks grouped by iteration, newest first, with points finished and total time per group; tap the check to reopen. (§3.3, §9.3)
  - Rev. 51 (decision 89): reopen from Done lands at the bottom of In progress, like reopen from Finished (one landing function, HOME-06). The row slides up and fades out, as Start does on the Next screen; toast "Reopened · Undo"; Undo brings back the finish time, position and that week's points (FND-11).
- [ ] **STATS-01 · Stats screen** `L 4` — Velocity history bar chart with average line, this iteration's totals, tasks ranked by time spent, focus sessions completed. Swift Charts. (§9.6)

---

## 9. Cross-cutting

- [ ] **X-01 · Light & dark mode** `S 2` — Every screen in both appearances using semantic tokens. (§8.2)
- [ ] **X-02 · VoiceOver** `L 4` — Labels for every row and control, including due status and elapsed time; swipe and menu actions exposed as custom actions. (§10)
  - Rev. 65 (2026-12-28): one announcement when a reflow moves tasks between weeks (NEXT-07); this week's group header also reads finished and in-progress points (NEXT-08).
- [ ] **X-03 · Dynamic Type** `L 4` — All text scales; titles allow ~4 lines at accessibility sizes. (§10)
  - 2026-12-17: Home doesn't look right at AX 3 (seen after the In progress cards and circles were added). Decided to fix it in a dedicated Dynamic Type pass, not slice by slice. Check with the "Busy" (`HomeView`) and "States" (`TaskTitleRow`) previews.
- [ ] **X-04 · Reduce Motion** `M 3` — Glides and pulses replaced by cross-fades or static states. (§8.5, §10)
- [ ] **X-05 · Long-press menu** `L 4` — Mirrors the row's swipe actions: Edit Details… · Start / Return to Focus Session (Current focus tasks) · Move to Later (Move to Next in Later) · Delete (red, own section). Actions only, no preview. (§9.3)
  - Rev. 43 (2026-12-17, decision 76): **In progress rows only** get **"Move Back to Next"** (`arrow.uturn.backward`). Order there: Edit Details… · Start / Return to Focus Session (focus tasks) · Move Back to Next · Move to Later · Delete (red, own section).
    - Behaviour = Unstart: the task goes to the **top of Next** with the reverse of the Start glide (HOME-09). Toast "Moved to Next · Undo"; Undo retracts the history entry and restores the key (FND-11, decision 75).
    - Also a VoiceOver custom action on In progress rows (X-02).
    - Unchanged: swipes, Finished rows, and the editor's Status control (still the other way to Unstart).
    - Needs a `TaskStore.unstart` that lands the task at the top of Next, shared with Unstart from the editor.
- [ ] **X-06 · Swipe actions** `L 4` — Swipe left reveals, outermost first: Delete (red) · Move to Later / Move to Next (gray; not on finished rows) · Focus (indigo; Current focus tasks only) · Edit (blue ⓘ). No swipe-right actions; full swipe off; moves and deletes show the undo toast. (§9.3)
- [ ] **X-07 · Adaptive layout (landscape & iPhone Duo)** `L 4` — Every screen adapts to its window size, never to a device or orientation check, including windows that change size while the app runs (folding, unfolding). (§9.11, decisions 47–50)
  - Wide windows: content sits in a centered column, max ~640 pt; narrower windows use full width with 16 pt margins. ⊕ stays in the window's bottom-trailing corner (28 pt from its edges, rev. 67), not the column's. Side menu stays slide-over in Phase 1. (Mock: "Home · iPhone Duo unfolded, landscape")
  - Short windows: regular iPhones are portrait-only in Phase 1, but every screen must handle short heights because of the Duo. Scrolling screens need nothing extra; Focus switches to two columns below ~500 pt of height (FOC-01).
  - Target: iPhone only (`TARGETED_DEVICE_FAMILY` = 1), portrait on iPhone. iPad is out of Phase 1 and runs the app in iPhone compatibility mode (§2, §11).
- [ ] **X-08 · Title field** `L 4` — *Deferred to polish (2026-12-13): likely more than a day of work (sizing, focus and Dynamic Type in a `List` row).* One shared title input whose text can never contain a line break, so the field and the model always agree. A SwiftUI `TextField` can't do this: it inserts and draws a line break before the binding sees it, the text view keeps it after the model rejects it, and it doesn't report whether an edit was Return or a paste. Confirmed 2026-12-13: after a rejected Return the field held a multi-line string (copied out with Select All), which caused the row flash, a duplicate report while leaving editing, a hidden second line, and later keystrokes splitting off fragment tasks (HOME-12). `onSubmit` doesn't fire for a vertical `TextField`, so it can't replace this.
  - Wrap a `UITextView` in a `UIViewRepresentable`. Its delegate's `textView(_:shouldChangeTextIn:replacementText:)` sees exactly what's being inserted, before it's inserted:
    - exactly `"\n"` → **Return**: insert nothing, report Return
    - any other text containing a line break (paste, dictation) → **multi-line insert**: insert nothing, report the inserted text itself (HOME-12 decided 2026-12-13 that a paste never changes a titled row, so callers need the pasted lines, not the merged text; this replaces the `text`/`task.title` heuristic)
    - anything else → a normal edit, through the binding
  - Behaves like the current field: wraps and grows with its content inside a `List` row, no scrolling, "New task" placeholder, row-title type style that scales with Dynamic Type (X-03), accessibility identifier, and focus that works with the existing `FocusState`-driven flow (moving focus to a new row without the keyboard dropping).
  - Used by: inline task rows (HOME-12), to-do rows (EDIT-10), the editor's title card (EDIT-03: Return ends editing, a multi-line paste is joined into one line). Each caller decides what Return and a multi-line insert do.
  - Lets HOME-12 delete the `TaskStore.isReturn` heuristic (Return is known exactly). Re-check whether the editing-row guard is still needed once the field can't hold stale text.
  - Open questions:
    - Focus: does `.focused(_:equals:)` work on a representable, or does focus have to be bridged with `becomeFirstResponder()` / `resignFirstResponder()`? Research before designing the API.
    - Sizing: how the representable reports its height to SwiftUI (e.g. `sizeThatFits(_:uiView:context:)`), and keeping it in sync as the text wraps.
    - Undo: does rejecting an insert in the delegate keep the undo stack sane (EDIT-03 needs single-step undo for a joined paste)?
  - Tests:
    - [ ] Classifying an edit is a pure function: replacement `"\n"` → Return; replacement containing a line break → multi-line insert (with the resulting text); anything else → edit. Parameterized cases include `"\r\n"`, a paste of `"Milk\nEggs"` into the middle of a title, and a single character.
    - [ ] UI test: type a title, press Return; a new empty row gets focus and the first row's title is unchanged

---

## 10. Before TestFlight

- [ ] **BETA-01 · Analytics** `M 3` — Choose an analytics framework and add it before the first TestFlight build. *Plan to be worked out:* the questions analytics must answer, the events that answer them, the vendor, and privacy (no personal data such as task titles; App Privacy labels; the SDK's privacy manifest). Wrap the vendor behind the app's own protocol so it can be swapped and stays silent in tests and previews.

---

## 11. Before App Store release

- [ ] **REL-01 · iCloud sync** `L 4` — Enable CloudKit sync for the SwiftData store; verify ordering, state history and active sessions merge correctly across devices. (§11)
- [ ] **REL-02 · Single-device notifications** `S 2` — Only the device that started a focus session schedules its notifications. (§7.4)
