# Velocity — Product & Design Spec

**Personal productivity tracker for iOS**
Version: Phase 1 (MVP) · Status: Draft · Last updated: 2026-12-31 (rev. 83)

> Velocity is a modern, personal take on Pivotal Tracker. It helps busy people — students and professionals — keep their life moving: capture tasks quickly, prioritize what's next, track where time goes, and learn how much they can realistically get done in a day, week or month.

## Ready for engineering — summary
**Settled enough to build:** task model and lifecycle (§3), lists and moves (§3.3–3.4), iterations and velocity (§4–5), time tracking (§6), focus sessions incl. background behavior and local notifications (§7), visual language, motion and sound (§8), home, Next, menu, editor and Description screens (§9), accessibility (§10), CloudKit-ready data model (§11).

**Focus feature:** nothing left to confirm; see decisions 109 and 112.

**Decide during the build (UI-level, cheap to change):** Focus capsule discoverability aids; gamification beyond the velocity ring; final finish sound.

**Specified but not yet mocked:** Focus history (its page in the editor); empty Description page; light version of the editor.

---

## 1. Goals & principles

**Who it's for:** busy people who want their life organized and moving — students, professionals, anyone juggling work, school and home. Not aimed at software teams in this version.

**Product goals**
1. **Capture is effortless.** Adding a task is as fast as the Reminders app.
2. **Prioritizing is obvious.** One ordered list of what's next, grouped into upcoming iterations.
3. **Velocity tells you your capacity.** A personal metric that shows how much you finish per iteration, so you plan realistically.
4. **Time is visible.** Every task records how long it took; focus tasks keep a pomodoro history.

**Design principles**
- **Low friction over safety prompts.** Prefer undo to confirmation dialogs. Any state change is reversible.
- **Color has meaning.** Each color is used for one purpose, consistently (see §8.2).
- **Focus first.** Focus mode takes over the screen and removes everything else.
- **Subtle motion.** Animations are quick and a little fun, never a distraction.

**Vocabulary.** Velocity uses plain words, not Pivotal Tracker jargon:

| In Velocity | Pivotal Tracker equivalent | Meaning |
|---|---|---|
| Task | Story | A thing to do |
| Current | Current iteration (in progress) | Tasks in motion this iteration: started and finished |
| Next | Backlog | Prioritized list of what's coming up, grouped by iteration |
| Later | Icebox | Unprioritized ideas and tasks for someday |
| Done | Done / accepted | Archive of finished tasks, grouped by iteration |
| Estimate (Quick / Short / Medium / Long) | Points | Size of a task: 1 / 2 / 3 / 4 points |
| Iteration | Iteration | The user's planning cycle (default: one week, Sun–Sat) |
| Velocity | Velocity | Average points finished per iteration |

---

## 2. Scope by phase

| Feature | Phase 1 (MVP, free) | Later |
|---|---|---|
| Four lists: Current, Next, Later, Done | ✅ | Multiple projects/lists, epics |
| Inline quick-add + full task editor | ✅ | |
| Estimates 1–4 (Quick/Short/Medium/Long) | ✅ | Configurable scales |
| States unstarted / started / finished, freely reversible, with history | ✅ | |
| Time tracking from state-change timestamps | ✅ | Edit timestamps after the fact |
| Due-date indicator (approaching / overdue) | ✅ | "May be late" flag in Next iteration groups |
| Focus mode (pomodoro) per task, with session history | ✅ defaults: 4 focus blocks of 25 min with 5 min short breaks, then a 15 min long break | Configurable focus, short break and long break lengths, and focus blocks per cycle (§9.8) |
| Velocity metric + Next grouped into iterations | ✅ | |
| Weekly iterations, Sunday → Saturday | ✅ | Daily / 2-week / 4-week, configurable start day |
| Checklist (subtasks), description, comments, due date | ✅ | |
| Stats screen (velocity history, time per task) | ✅ | Richer breakdowns (by label) |
| Light & dark mode, VoiceOver, Dynamic Type | ✅ | |
| Finish animation + haptic, velocity progress ring | ✅ | Fuller gamification |
| Categories / labels | ❌ | Labels or user-configurable categories |
| Local notifications for focus sessions (focus block done, break over), user-configurable | ✅ | Broader strategy (forgotten timers, due dates, reminders) |
| **iCloud sync** | Data model CloudKit-ready from day one; sync **required before App Store release** | — |
| Adaptive layout for iPhone Duo (wide windows, Split View) and short windows (§9.11) | ✅ | Persistent sidebar on wide windows |
| iPad | ❌ (iPhone-only target; runs in iPhone compatibility mode on iPad) | Native iPad layout, building on §9.11 |
| Widgets, Live Activities, Watch | ❌ | Candidates (a Live Activity suits the running timer) |
| Backend / accounts | ❌ | — (local-only app) |

---

## 3. Core concepts

### 3.1 Task

| Field | Type | Notes |
|---|---|---|
| Title | String | Required. Single line in list, wraps in editor. |
| Description | Text | Optional, can be long. Shown to users as **Description** (never "Notes"). In code, name the property `details` or `taskDescription`; `description` clashes with Swift's `CustomStringConvertible`. |
| Estimate | 1 Quick · 2 Short · 3 Medium · 4 Long | Defaults to **Quick (1)**. There are no unestimated tasks. |
| Due date | `dueDate: Date?` + `hasDueTime: Bool` | Optional. A Swift `Date` always carries a time, so `hasDueTime` says whether that time is meaningful: **false** → only the day counts (due by the end of that day); **true** → due at that exact time. Clearing the date clears the time (`hasDueTime` → false). |
| Checklist | [ChecklistItem] | Ordered subtasks: title + done. Shown to users as **To-dos** (decision 107). Progress ("2 of 4") shows in the editor's To-dos header, not in the row (decision 28). |
| Comments | [Comment] | Timestamped entries added over time (a log, distinct from the description). |
| Focus mode | Bool | Off by default. When on, the task's Current row shows the Focus capsule. The timer is **never** opened by starting the task; only by the Focus capsule, the row's Focus swipe action, or its long-press menu (§7.1, §9.3). |
| State | unstarted · started · finished | See §3.2. |
| Frozen | Bool | True when the task is in **Later**. |
| State history | [TaskStateChange] | Every state change with a timestamp. Total task time is derived from this (§6). |
| Pomodoro history | [PomodoroSession] (each with its [PomodoroInterval]; §7.3) | Focus sessions and breaks (focus tasks only). For the user's reference only; doesn't affect task time or velocity. |
| Sort index | Number | Position within its list (`sortIndex`, a fractional key; §11). |
| Created at | Date | |

### 3.2 Lifecycle

```
unstarted ──Start──▶ started ──Finish──▶ finished
    ▲                  │  ▲                   │
    └────Unstart───────┘  └──────Reopen───────┘
```

- A task can move freely between any states. Every change is recorded in **state history** with a timestamp. Users can change their minds (un-start something they're not ready for, reopen something that wasn't really done) without friction; the app deals with the consequences when computing velocity (§5).
- **State change vs. undo.** A state change is something the user meant to do, so it's always **appended** to history (Unstart twenty minutes after Start records both, and the time between is real). **Undo from a toast is a correction** ("I didn't mean that"): it **retracts** the action. It deletes the state-history entry that action created and restores the task's previous position, as if the action never happened. This is the one exception to append-only history.
  - Applies to every undo toast that changes state: **Start, Finish, Unstart, Reopen, Freeze, Thaw**. Undoing a Finish takes the points back off the velocity ring (no second celebration later in the iteration for the same crossing; the one-time rule in §8.7 still holds). Undoing an Unstart restores one continuous started period, as if the clock never stopped.
  - **Safety condition:** undo deletes the entry only if it's still the task's **latest** state-history entry. If anything else changed the task's state in between, undo appends a reversing entry instead.
  - Editor status changes are drafts (decision 32): Cancel means they're never recorded, so they need no retraction.
- There are exactly **three lifecycle states**. There is no "paused" task state. **Paused** exists only as a state of the pomodoro timer (§7).
- **Starting is always an explicit user action.** Nothing is started automatically, not even a task just added. Users plan and prioritize first, then start tasks in the order that suits their workflow.
- Multiple tasks can be started at the same time.

### 3.3 Lists

Which list a task lives in is **derived from its state**, so a task can never be in an inconsistent place:

| List | Contains | Order |
|---|---|---|
| **Current** | Started tasks, plus tasks finished in the current iteration | "In progress" section (drag to reorder), then "Finished" section (most recently finished first) |
| **Next** | Unstarted, not frozen | Prioritized by drag-and-drop; grouped into iterations by velocity (§5.3) |
| **Later** | Frozen (unstarted) | Not prioritized; new items added at the bottom; manual reorder allowed |
| **Done** | Finished in a past iteration | Grouped by iteration, newest first; each group shows points finished |

### 3.4 Moving between lists

| Action | From → To | Where it lands |
|---|---|---|
| Start | Next → Current | Bottom of "In progress" |
| Unstart | Current → Next | **Top** of Next (it was clearly a priority) *(default)* |
| Finish | Current "In progress" → Current "Finished" | Waits in place about 2.5 s, then moves to the top of "Finished" (§8.5); stays in Current until the iteration ends |
| Reopen | Current "Finished" → "In progress" | Bottom of "In progress" |
| Reopen from Done | Done → Current | Becomes started; bottom of "In progress" |
| Freeze | Next or Current → Later | Bottom of Later; a started task becomes unstarted (its time history is kept) |
| Thaw | Later → Next | **Bottom** of Next |
| Iteration ends | Current "Finished" → Done | Grouped under the iteration just ended |

Every move shows an **undo toast** ("Moved to Later · Undo") for about 4 seconds. No confirmation dialogs. Its look is in §8.5, Undo message. **Exception, Finish** (tapping the check on a row): no toast, since the row waits in place before it moves (§8.5). **Exception, Start** (the most frequent move): the toast **"Started · Undo"** appears only when the user can't see where the task landed: on Home when In progress is scrolled off screen, and always on the Next screen (§8.5). When the landing spot is visible, the glide is the confirmation; a mistaken Start is reversed with Move Back to Next in the long-press menu (§9.3) or the editor's Status control (§9.5).

---

## 4. Iterations

- **Phase 1:** weekly iterations, **Sunday 00:00 → Saturday 23:59**, in the device's local time.
- **At the end of an iteration:**
  - Finished tasks in Current move to **Done**, grouped under that iteration.
  - Started-but-unfinished tasks **stay in Current** and carry into the new iteration.
  - The iteration's points are recorded and velocity is recalculated.
- **Engineering note:** iOS gives no guaranteed background execution at midnight Saturday, so rollover runs whenever the app launches or comes to the foreground and catches up on any iterations that ended since (including empty ones).
- **Later:** iteration length (daily, 2 weeks, 4 weeks) and start day become settings.

---

## 5. Velocity

### 5.1 Definition
**Velocity = the average number of points finished per iteration, over the last 3 completed iterations.**

- **Initial default: 10 points**, used until the user has completed an iteration. *(default — tune after real use)*
- With 1–2 completed iterations, average those.
- The user's **first, partial iteration** (they installed the app mid-week) is excluded from the average.
- Iterations with zero points finished **do** count (a week off is real data), except the first partial one.
- **Reset after inactivity:** after **3 completed iterations in a row with zero points**, velocity goes back to the initial default (10). It stays there until an iteration with finished points completes; averaging then starts again from that iteration, and the idle ones no longer count. The number 3 is a named constant next to the initial default (e.g. `idleIterationsBeforeReset`), so it can become a setting later (§9.8).
- **Rounding** *(proposed)*: to the nearest whole point, never below 1.

### 5.2 Which iteration gets the points (handling state flips)
Because tasks can move freely between states, velocity is **computed from state history, not stored as running totals**:

> A task's points count toward the iteration in which it was **most recently finished**, as long as it is still finished.

- Finished Tuesday, reopened Wednesday, finished again Friday → counts once, in that week.
- Finished last week, reopened from Done this week → removed from last week's total. If finished again, it counts this week.
- Finished, then un-started → counts nowhere until finished again.

Done groups use the same rule, so the Done list and the velocity numbers always agree.

### 5.3 Grouping Next into iterations
Like Pivotal Tracker, **Next** is divided into upcoming iterations using velocity:

1. **"This week"** — capacity = velocity − points already in Current this iteration (started + finished), minimum 0.
2. **"Next week"**, **"Week of Dec 6"**, … — capacity = velocity each.
3. Tasks fill groups in priority order. When the next task doesn't fit the remaining capacity, a new group starts. Order is never changed automatically, so **gaps are left alone**: if a week has room but the next task is too big for it, a smaller task further down is never pulled forward to fill it (decision 96). How the list moves when groups are recalculated: **Reflow**, §8.5.
   - **A task bigger than velocity** (e.g. Long, 4 points, at velocity 3) **takes a whole iteration by itself**: it goes into the next iteration that has its full capacity free, and the tasks after it continue in the following iteration. It can be in This week only if Current has no points yet. Without this rule it would never fit and grouping would never finish; add unit tests for velocity 1–3.
   - **This week has room but the next task is too big for it:** the group is empty and shows one gray line, **"The next task doesn't fit this week"** *(copy proposed)*. "This week is full" is only for zero capacity left.
4. Each group header shows the date range and the **points planned**, e.g. `Next week · Nov 29 – Dec 5` with `8 pts` on the right, and the **week strip** underneath (item 6), which shows the spare capacity. No "planned / capacity" fraction: next to the ring's "finished / velocity" it read as progress. An empty group shows no points.
5. *Later:* a "may be late" flag when a task's due date falls before the end of the iteration group it's planned in.

6. **Week strip** (under every group header, on the Next screen and on Home). A thin bar split into **one segment per task, in list order**, so it reads as a mini-map of the group:
   - **This week's strip covers the whole week** (decision 99). It starts with two blocks for work already under way, then the tasks still up next: **finished** (one green block) → **in progress** (one teal block) → **up next** (one segment per task) → **spare**. Its full width stands for the week's velocity, so the user can see how the 9 points up next fit with the rest of an 18-point week. Example, velocity 18: 6 finished, 3 in progress, 9 up next.
     - Finished tasks are **merged into one block**, and so are tasks in progress; no gaps inside a block. A block with 0 points isn't drawn and takes no gap.
     - The points on the right of the header still count **only the tasks listed under it** ("9 pts").
     - A task turns teal when it's started, whatever its due date. Its due date stays visible on its row in In progress.
     - A checked task counts as finished **at once**, like the ring; it doesn't wait for the row to move.
     - Applies to "Up next this week" on Home and "This week" on the Next screen. Other weeks have nothing finished or in progress, so their strips are unchanged.
   - **Width:** each segment's width is proportional to the task's points; if the group has spare capacity, a final segment for the unplanned points is drawn in the track color. Segments are separated by small gaps. Height 4 pt, rounded ends (`Tokens.Size.weekStripHeight`, `Tokens.Spacing.weekStripGap`).
   - **Color, same meanings as the row's due-date indicator (§9.3):** **red** (`Danger`) if the task is overdue, **orange** (`DueSoon`) if it's due today or tomorrow, otherwise neutral gray (`systemGray`). Spare capacity: `ControlTrack`. This week's blocks: finished `Success`, in progress `InProgress` (teal). So an overdue or due-soon task planned in a later week stands out before the user scrolls to it.
   - **No blue:** blue means "tappable" (§8.2), and the strip is not interactive.
   - **Decorative for VoiceOver:** the strip is hidden; its information goes in the group header's label (§10).
   - **Motion (§8.5):** segments are keyed by task, so the strip changes with the list. See "Week strip" in §8.5.
   - **Segment widths** (build note):
     - The full strip width always stands for the group's **capacity**, so a point has the same width within a strip. **For this week, capacity here means the full velocity**, and planned means finished + in progress + up next. Segments: for this week, the finished and in-progress blocks; then the group's tasks in list order, plus one **spare** segment of `capacity − planned` points if that's above 0.
     - `available = stripWidth − gap × (n − 1)` (n = number of segments); `width = available × points / max(capacity, planned)`.
     - Example: strip ≈ 350 pt, 13 tasks + spare, 30 of 32 points planned → available 311 pt, ≈ 9.7 pt per point; a 4-pt task ≈ 39 pt.
     - **Crowded weeks**, applied in order and only when needed: (1) **shrink the gap**: `gap = clamp(available / n × 0.3, 1…3)` (`Tokens.Spacing.weekStripGap` is the maximum, `weekStripGapMin` the minimum); (2) **minimum segment width** `Tokens.Size.weekStripMinSegment` (3 pt); (3) if segments would still fall below it, **merge runs of adjacent gray segments** into one; red and orange segments are never merged, so warnings always survive.
       - **How a merged run is drawn:** every task keeps its own view (keyed by `task.id`). The **first** segment of the run gets the run's combined width; the others get **width 0 and no gap**, placed at the run's start, so they take no space. Merging and unmerging then animate as ordinary width changes. (Gaps are counted only between visible segments: n in the formula = visible segments.)
       - **The spare segment** is a segment like the others: it counts in n, gets a gap before it, gets the 3 pt minimum when it's above 0 points, and is keyed by a fixed ID (e.g. `"spare"`). It **never merges** with gray task segments: different meaning (unplanned room, not tasks) and different color (`ControlTrack`).
       - **The finished and in-progress blocks** are also segments with fixed IDs (`"finished"`, `"inProgress"`). They count in n, get the 3 pt minimum, and never merge with task segments.
       - **Last resort** (red/orange segments alone don't fit at 3 pt with 1 pt gaps, roughly 85+ overdue or due-soon tasks in one week, so practically unreachable): don't clip. Drop the minimum and shrink all segments equally, then the gaps to 0 if needed. Every warning stays visible, just thinner.
     - **More work than velocity** (e.g. 22 points finished at velocity 18): the strip is scaled to the total, so it's always exactly full and never overflows. The ring shows by how much.
     - **Pixel snapping:** round widths to `1 / displayScale` and give leftover pixels to the largest segments first, so gaps stay even (also during animations).
     - **SwiftUI:** a small custom `Layout` (`WeekStripLayout`) that reads each segment's points as a layout value and does the math above in `placeSubviews` with the proposed width; each segment a `Capsule()` with `.id(task.id)` so the §8.5 animations come for free. (`HStack` can't distribute by weight; a `GeometryReader` with precomputed widths also works but animates less cleanly.)
   - *Why:* a plain planned/capacity bar was mocked first and dropped; grouping fills each week by definition, so it was nearly always full and looked like progress (which the Current ring already shows).

Current is **not** split into groups.

### 5.4 Where velocity shows up
- **Current header:** a progress ring showing points finished this iteration against velocity (e.g. `7 / 10`).
  - **One continuous ring that keeps winding past 100%, with no cap:** it starts at 12 o'clock and runs clockwise; past velocity it carries on round, lap after lap. The number in the middle keeps counting (`30 / 14`).
  - **Flat `Success` green**, no gradient. (A gradient along the stroke was mocked and dropped: together with the winding it looked too much like Apple's Activity rings, which Apple's HIG says not to replicate for other purposes.)
  - **Drawing:** below 100%, one arc `0…p`. From 100% on, a full green circle plus the **current lap** `0…(p mod 1)` drawn on top. Laps beyond that look identical in a flat color, so only the current one is drawn. At exact multiples (200%, 300%) the tip sits at 12 o'clock as at 100%; the center number tells them apart.
  - **Leading end:** a round cap with a small soft shadow cast forward onto the lap underneath, **from 100% on**: at exactly 100% the tip sits on the start at 12 o'clock and its shadow shows where the ring closed, so a reached ring doesn't look like a plain full circle; past 100% it's the only cue that the ring is winding over itself. Below 100% there's nothing beneath, so no shadow. Shadow strength about half in light mode.
  - **Track:** `ControlTrack`. Size `Tokens.Size.velocityRing` (64) / `velocityRingStroke` (7).
  - **Center:** finished points (~17 pt heavy) + "/velocity" (caption, secondary); sized so two-digit numbers clear the ring.
  - **Text beside it:** main line "N points to go" → **"Velocity reached!"** at exactly 100% → **"N points over"** past it. Secondary line: days left ("2 days left", "Last day"); **past 100% only**, the percentage follows it: **"2 days left · 121%"**. Kept subtle on purpose: velocity is a planning tool, not a target to beat.
  - Build note: lap one `Circle().trim(from: 0, to: min(p, 1))`; from 100%, a second `Circle().trim(from: 0, to: p.truncatingRemainder(dividingBy: 1))` on top; the tip cap is a separate `Circle` at the end angle with `.shadow`, shown when `p >= 1`. All `.stroke(Color(.success), lineWidth: 7)` with round caps, rotated −90°.
- **Side menu header:** velocity number.
- **Stats screen:** velocity history (§9.6).

---

## 6. Time tracking

- **Every task** records time with timestamps. No mode switch is needed; quick chores and long study sessions work the same way.
- **Total task time = the sum of every period the task spent in the *started* state**, derived from its state history. A period runs from a Start or Reopen to the next Finish, Unstart or Freeze. Actions undone from a toast leave no entries (§3.2), so a mis-tapped Start adds no time.
- Shown live in the row while started, and in the editor. **This is elapsed time from start to finish, including nights and breaks, not hours of work.** There is no pause: a user who can't continue un-starts the task, which stops the clock. Several started tasks each count their own time.
- **Format** *(proposed)*: "42m" · "3h 05m" · "2d 1h" from 24 hours.
- **Setting "Show elapsed time"** (§9.8, on by default). Off hides task time everywhere in the UI: rows, the editor's Status header, History totals, and the time parts of Stats, plus their VoiceOver text. Time is still recorded, so turning it back on shows everything. The Focus timer isn't affected.
- **Pomodoro sessions and breaks have no effect on total task time or velocity.** Dismissing or pausing the pomodoro timer doesn't stop the task's clock; the task stays started until the user finishes, un-starts or freezes it.
- **Not in Phase 1:** editing timestamps after the fact (Phase 2), alerts for forgotten running timers (part of the future notifications strategy).

---

## 7. Focus mode (pomodoro)

**Purpose:** for tasks that need deep work — studying, writing a paper, a project. Toggle **Focus mode** in the task editor.

### 7.1 Behavior
- **Opening the timer is always an explicit user action, separate from starting a task.** Starting a task (Start pill, Status control) never opens the Focus screen. It is opened from the task's Current row in one of three ways: tapping the **Focus capsule**, the **Focus** swipe action, or **Start / Return to Focus Session** in the long-press menu (§9.3).
- **Focus capsule:** on Current rows of focus tasks that aren't finished, the "Focus" text in the meta line is a tappable capsule (faint indigo fill). Tapping it opens the Focus screen.
  - **Idle** (no session running): target icon + "Focus".
  - **Running:** pulsing indigo dot + "Focus 2 of 4" (place in the 4-session cycle).
  - Tap area: as wide as the capsule and about 30 pt tall, the space under the title (decision 119, §9.3). Slight darken + light haptic on press.
  - Not shown on Next or Later rows (the task must be started), nor on finished rows (plain text there).
  - The capsule is intentionally subtle; discoverability is a known risk to check in UX testing (§12).
- **One focus session at a time.** You can't focus on two things at once. Starting a session on another task while one is running asks to end the current one first. (Multiple tasks can still be *started*; only the pomodoro is exclusive.)
  - **If two devices each started a session while offline** (decision 116), the one **started last keeps running** once they sync. The older one ends:
    - **Every focus block that was completed still counts,** even if it finished after the newer session started. If both devices changed the same block, the last change to sync wins (§11).
    - A block or break still running gets `endedEarly`, with its end set to when the newer session started (or to its own start, if that's later). Its focus time up to then counts, as with any block that ended early (§9.6).
    - The older session's `endedAt` is when the newer one started or when its last completed block ended, whichever is later.
    - The older session then looks like any ended session, with no message. Each device cancels the older session's remaining alerts once it has synced, so a phone that is still offline may show one more. That's accepted.
- The Focus screen is a full-screen popover.
- **Defaults (Phase 1):** 25 min focus · 5 min short break · 15 min long break after 4 focus sessions. All four values become user settings in a later phase (§9.8); the defaults stay the same.
- A new pomodoro cycle starts when the user opens a new session (not when the task is started).
- **Timer states:** running · paused (the user tapped Pause) · ended. These are pomodoro states only, not task states.
- **Dismissing** (✕ or swipe down) never finishes the task, and the task stays started. **Dismissing hides the screen and the session keeps running** (decision 109), shown live in the row's Focus capsule; tapping the capsule returns to the session exactly where it was. The screen has an explicit **End session** action for stopping. It's a plain gray text button under the two main buttons, at least 44 pt tall, and stops the session at once, with no question.
- **Returning** to a task whose session was ended (not paused) offers **Start new session**. The old "Continue / Start new" prompt isn't needed.
- **Finish task** is available on the Focus screen, and from the task row or editor.
  - **On the Focus screen, "Finish task" also closes the screen, immediately** (decision 98). The tap saves the task as finished, ends the session, plays the finish sound and success haptic, and starts the system dismissal, all at once. No confirmation, delay or extra animation first.
  - **Home is already up to date when it's revealed:** the row is checked with its title dimmed, and the velocity ring, its number and "points to go" show their new values. **The In progress and Finished counts don't change yet:** they always match the rows shown under them, so they change when the row moves (§8.5). Nothing on Home animates to catch up, including the ring's one-time celebration (§8.7).
  - The row then behaves like any finished row: it moves to Finished after `finishMoveDelay`, counted from the tap, and tapping its check before that un-finishes it (§8.5).
- A break does not end the work; the user decides when to finish the task or dismiss and come back another day.
- **Pomodoro history is for the user only.** Focus sessions and breaks are recorded so the user can review them (e.g. how many sessions a paper took). They never change total task time (§6) or velocity (§5).

### 7.2 Focus screen layout
- Task title (top, bold)
- **Animated progress ring that fills up as the session progresses**: empty at the start, **closed (100%) when the session completes**. Finishing a pomodoro is an accomplishment, and a closed ring represents it (like closing an Activity ring). Time remaining shown in the centre (large, monospaced digits), with the phase label underneath: *Focus 2 of 4* / *Short break* / *Long break*
- Controls: **Pause / Resume** (indigo) and **"Finish task"** (green text, check icon to the right of the label; decision 102), side by side at **equal width**. Neither dominates
- Secondary, as text buttons under the controls: **Skip break** (indigo, during breaks only) and **End session** (gray, always)
- **During a break:** the ring is a lighter indigo (`FocusText`; half-strength `Focus` in light mode), the label says "Short break" or "Long break", and the text under the time names what's next ("Focus 3 of 4 next"). Mockup: "Focus · short break"
- **Waiting for Start:** full time ("25:00"), empty ring, "Ready when you are", and **Start** in place of Pause. Mockup: "Focus · waiting for Start"
- **To-dos | Sessions** (segmented control in a card under the controls):
  - **To-dos** (default tab, shown when the task has items): the task's to-dos with tappable checkboxes, so items can be checked off while working. Items can also be deleted (swipe), using the same checklist row component as the editor. Changes here save immediately (the Focus screen has no draft); deleting shows the undo toast. Tab label shows progress, e.g. "To-dos 2/4".
  - **Sessions:** today's focus sessions and breaks for this task (time, length, completed or interrupted). Progress dots above the controls show the place in the 4-session cycle.
- Dismiss: ✕ at the **top right** (same side as Done in the editor) + swipe down. It's an ✕, not a "Done" label, so it can't be read as "finish the task"

### 7.3 Pomodoro data model
UI copy uses "session" loosely ("Focus 2 of 4", "End session"). In the data model the terms are precise:

| Term | Meaning |
|---|---|
| **Interval** | One timed block: a focus block, a short break or a long break |
| **Cycle** | N focus intervals (default 4) with short breaks between them, then a long break. Position in the cycle ("Focus 2 of 4") is **derived** by counting the session's completed focus intervals, never stored |
| **Session** | One sitting, from opening a new session on the Focus screen until **End session**. Can span several cycles. "Start new session" creates a new session, which restarts the cycle |

Two models, both append-only:
- **`PomodoroSession`** — `task`, `startedAt`, `endedAt?`, `focusIntervalsPerCycle` (copied from settings when the session starts), `intervals`. The **active session** is the one with no `endedAt`; at most one exists app-wide (§7.1).
- **`PomodoroInterval`** — `session`, `kind (focus | shortBreak | longBreak)`, `startedAt`, `endedAt?`, `plannedDuration`, `pausedAt?`, `totalPausedDuration`, `outcome? (completed | skipped | endedEarly)`, `nil` while running.
  - `plannedDuration` is stored per interval so history stays accurate when lengths become adjustable (§2).
- **When settings change during a session:** new focus and break lengths apply from the **next interval that starts**; the running interval keeps its `plannedDuration`, so the ring never jumps. A new focus-blocks-per-cycle value applies from the **next session**; the running session keeps its stored `focusIntervalsPerCycle`, so "Focus 2 of 4" stays consistent.
  - Pause state lives on the running interval. Remaining time = `plannedDuration − (now − startedAt − totalPausedDuration − current pause)`.
  - Skip break → the break gets `skipped`. End session mid-interval → the interval gets `endedEarly` and the session gets `endedAt`.
- **Timer engine:** a plain value type (no SwiftData, no `Timer`) that takes a session's intervals, a `PomodoroSettings` value (focus, short break and long break lengths, focus blocks per cycle) and `now`, and returns the current phase, time remaining, cycle position and any intervals that should have started while the app was away (auto-started breaks, §7.4). Fully unit-testable with injected dates.

---


### 7.4 Background, phase changes & notifications
- **The session survives backgrounding, locking and app termination.** Its state is stored as timestamps on `PomodoroSession` and `PomodoroInterval` (start, paused-at, total paused, interval kind; cycle position is derived), never as an in-memory countdown (§7.3), so the correct time is recomputed whenever the app returns.
- **Phase changes** (decision 112). Two switches in Settings › Focus Sessions decide what starts by itself:
  - **Start breaks automatically** (on by default): when a focus block ends, the break starts. Off: the break waits for Start.
  - **Start focus automatically** (off by default): when a break ends, the next focus block waits for the user to tap Start. On: it starts by itself, **except after a long break**, where the timer always waits, so a forgotten session doesn't count for hours.
  - A phase that starts by itself starts at the moment the last one ended, even if the app was closed. Time spent waiting belongs to neither focus nor break.
  - **A break that waits** uses the same screen as a waiting focus block: "Ready when you are", with the chip "Short break" or "Long break", its full countdown and Start.
  - Changing a switch during a session applies from the next phase: the running one isn't interrupted, and one that's already waiting keeps waiting for Start. The alert for the end of the running phase is updated to match. Build note: both values belong in `PomodoroSettings`.
  - The "Break over" and "Long break over" notifications have a **"Start Focus"** button when focus is waiting, so the next block can start from the Lock Screen.
    - **After a restart, before the phone has been unlocked once,** a tap does nothing, because the saved data can't be read yet. The break is still waiting when the user opens the app. No message is shown.
  - When focus starts by itself, the "Break over" notification has no button and says so: "Break's over. Focus 3 of 4 has started."
- **Local notifications** (scheduled on-device with `UNUserNotificationCenter`; no server). Scheduled when a phase starts, cancelled/rescheduled on pause, resume, skip, or end.

  | Notification | Example | Default |
  |---|---|---|
  | Focus block complete | "Focus 2 of 4 done · Write chapter 3 summary. Take a 5-minute break." | **On** |
  | Break over | "Break's over. Ready for focus 3 of 4?" | **On** |
  | Long break over | "Long break's over. Start a new cycle?" | **On** |

- **Settings → Notifications → Focus sessions** (§9.8): a toggle per notification above, plus **Notification sound** (on/off). Users who find break alerts too much can switch just those off.
- **Permission is requested the first time the user starts a focus session**, with a one-line explanation, never at first launch. If declined, sessions still work in-app; Settings shows that notifications are off with a link to iOS Settings.
- **Interruption level:** `.active` by default. *Later:* an opt-in "Break through iOS Focus" (`.timeSensitive`, requires the Time Sensitive Notifications capability).
- **Multiple devices (once sync ships):** only the device where the session was started schedules its notifications, to avoid duplicate alerts on iPhone and iPad.
- No other notifications in Phase 1. **Due date and time reminders are planned for later** (§2): people coming from Reminders will expect an alert at the time they set.
## 8. Visual design

### 8.1 References
- **Color & surfaces:** the dark dashboard concept the owner shared. Near-black background, rounded cards, one saturated blue accent, small pill tags, thin progress bars. Adapted so the palette works in light mode too.
- **Navigation:** Proton Mail's left side menu.
- **Quick add & editing:** Apple Reminders. Blue + button bottom-right, inline new rows, ⓘ button on each row opens the editor.
- **App icon (chosen 2026-11-28):** a closed **indigo ring around a white check** on near-black (`#0E0E1C`), round-2 option 1. It shows what the app is for (finish tasks, close rings) and matches the Focus ring. Shipped as `AppIcon` (default, dark and tinted) plus `VelocityMark` (side menu) and `VelocityGlyph` (single-color). For iOS 26 layered icons, rebuild in Icon Composer from the source SVGs.
- **Assets:** colors, illustrations and brand marks live in the app's asset catalog (`Assets.xcassets`); sounds are `.caf` files in `Velocity/Sounds` (§8.6); spacing, radii, sizes, motion and type styles in `DesignTokens.swift`. Asset names avoid clashing with built-in iOS color names (e.g. `RowSeparator`, not `Separator`).

### 8.2 Color (semantic — each color has one job)
Use iOS system colors so light and dark mode adapt automatically. **The semantic tokens are system colors, not fixed values:** the mockups' values are exactly iOS's own (dark: blue `#0A84FF`, green `#30D158`, indigo `#5E5CE6`, orange `#FF9F0A`, red `#FF453A`), and the asset catalog's `Action`, `Success`, `Focus`, `DueSoon` and `Danger` reference the system colors so they also adapt to Increase Contrast. Fixed values exist only in the **Component** color sets, where a system color isn't readable enough as text on white or a tint is needed (e.g. `DueSoonText`, `FocusFill`).

| Token | Color | Used for — and only for |
|---|---|---|
| `accent` / action | Blue (`systemBlue`) | Actions: Add button, Start pill, primary buttons, links, selection, Settings switches |
| `success` | Green (`systemGreen`) | Finished state: check, finish swipe, finish animation, finished points in the ring and the week strip |
| `inProgress` | Teal (`systemTeal`) | Work in progress in the week strip, and nothing else (decision 99). Not tappable, so it never appears on a control |
| `focus` | Indigo (`systemIndigo`) | Focus mode: the Focus screen, pomodoro ring, focus icon, running-pomodoro indicator |
| `dueSoon` | Orange (`systemOrange`) | A due date that's approaching (today or tomorrow) |
| `danger` | Red (`systemRed`) | Delete, overdue (past due date) |
| Surfaces | Black / white + system grays | Backgrounds and cards: dark = black base, `#1C1C1E` cards; light = `#F2F2F7` base, white cards |
| Text | Label colors | Primary / secondary / tertiary text |

Rules:
- Color is **never the only signal**. Every state also has a distinct shape or icon (VoiceOver and color-blind users).
- No two meanings share a color. Priority is shown by position in the list, never by color. (This differs from the reference image, where green/orange/red mean priority.)

### 8.3 Typography
- **Typeface:** SF Pro (system font).
- **Weights (match the mockups and `DesignTokens.swift`):**
  - Screen titles ("Current", "Next") and their subtitles: the **system navigation title and subtitle, unstyled** (§9.1). iOS sets the size and weight: bold large title, semibold inline title. No custom font, weight or width.
  - Section titles ("In progress", "Next"): `.title3` (20 pt default) **heavy**.
  - Task-row titles: `.body` (17 pt default) **semibold**, standard width. Finished rows: **medium** (§9.3). (The mockups show 16 pt; `.body` is used so rows scale correctly.)
  - Meta line: `.footnote` (13 pt) regular. Editor section headers: `.caption` (12 pt) semibold, uppercase. Body and descriptions: `.body` regular.
  - **Every text style is a built-in iOS text style, so it scales with Dynamic Type.** No fixed point sizes in views. The point sizes above are the defaults at the standard text setting and match the mockups.
  - **Focus timer digits:** 52 pt light, monospaced digits, scaled with `@ScaledMetric(relativeTo: .largeTitle)` but **capped at ~1.3× (~68 pt)**; the ring diameter scales by the same factor, capped to the screen width minus margins, so the digits always fit inside the ring. `.minimumScaleFactor` as a safety net. VoiceOver reads a spoken label ("14 minutes 32 seconds left, focus 2 of 4"), not the raw digits. The phase label uses `.subheadline` and scales freely.
- **Timers & numbers:** monospaced digits (`.monospacedDigit()`) so they don't jitter.
- Supports **Dynamic Type** throughout.

### 8.4 Shape & layout
- Task rows are rounded cards with comfortable spacing, as in the reference. **Card corner radius: 26 pt, continuous** (`Tokens.Radius.card`), on Home and the Next screen: the **velocity card** (`Radius.headerCard`, same value), In progress cards, the Finished header and card, Next group cards, and the dashed "Nothing in progress" card. **Platform-driven:** on iOS 26+, `List` clips inset-grouped sections to ~26 pt continuous corners (and clips the outer corners of hand-drawn cards placed in it), so any other value gives cards with two corner sizes. **Re-measure if a future iOS changes List's corners.** An element inset inside a card uses a concentric radius (26 − inset; e.g. the editing row's blue outline, inset 4 → 22). Mockups approximate continuous corners with plain rounded ones.
- Estimate shown as **1–4 small pips** (●●○○) in the row's meta line.
- Week strips under iteration group headers (§5.3 item 6).

### 8.5 Motion
- **Quick and subtle:** 0.2–0.35 s springs; nothing loops except running indicators.
- **Finish:** the checkbox pops in green, the checkmark draws in, a success haptic plays and the title dims. The state change is saved and the velocity ring updates **immediately**; only the row's move waits. **After a short delay the row moves into Finished by itself**, as in Reminders (decision 91):
  - **Delay:** `Tokens.Motion.finishMoveDelay`, **2.5 seconds for now**, chosen after trying 1.5, 2.5 and 3 on a device; to be confirmed in user testing.
  - **Changing your mind:** tapping the check again during the wait un-finishes the task in place. The row never moves. **It also restarts the full wait for the other waiting rows** (decision 117), so the list doesn't move right after a tap.
  - **Finishing another task restarts the wait** for all waiting rows, so they move together and nothing shifts under the user's finger.
  - **Held while the user is scrolling the list, editing a row** (§9.1) **or dragging another task**, so nothing moves away in the middle of a drag. The full wait starts again when they stop.
  - **Not held (accepted):** a finger resting on the list, or an open menu. `List` doesn't report these (tested on iOS 27.2), and they're rare within the wait. A waiting row may move while they happen, so:
    - a drop is always placed relative to the **neighbouring tasks**, never a row index captured earlier;
    - a menu's action always applies to the task it was opened on.
  - **A waiting row can't be dragged.** Un-finishing it makes it draggable again right away, and the other In progress tasks can still be dragged, including past it.
  - **The move:** the row glides down into Finished (`startGlide`) and neighbours close the gap. It lands at the top of the group if it's open; if closed, the row fades into the group's header. The counts in both section headers change when the row moves, never before, wherever the task was finished from: a header always counts the rows shown under it. **If there's no Finished group yet** (the first finish of the week), the **Finished header opens first** (~0.25 s, `Tokens.Motion.quick`), right after the wait and without a count; then **the row fades out where it is (~0.1 s) while the header moves up over it to close the gap**, and the counts change. The row's text never shows through the header, or below it (decision 100). If several tasks are waiting, they all fade at the same time. If the finished task was the only one in progress, the "Nothing in progress" card fades in where the row was. The view never scrolls. Reduce Motion: fade; on the first finish the header still opens first, and the rows below may still slide up to close the gap.
  - **Moves at once, without waiting,** when the user leaves the screen, backgrounds the app, or opens the Finished group. (Opening or closing the Focus screen or the editor doesn't count as leaving Home.)
  - **Finished from the Focus screen or the editor:** Home shows the result already in place; the check and the ring don't animate (§7.1, §9.5).
  - **With VoiceOver or Switch Control on,** there's no timed move: rows wait until the user leaves the screen or opens the Finished group, so nothing moves while they navigate.
  - **No toast:** the wait is the undo window. Later, the task can be reopened from Finished (below).
  - The wait is display-only and never stored; after a relaunch, finished tasks are simply in Finished.
- **Reopen** (tapping the green check on a row inside the Finished group): the row returns to the **bottom of In progress**, just above Finished (decision 89). *Details proposed, confirm while building:*
  - Same motion as Start: small lift, a short glide up, neighbours slide to make room. The view never scrolls. Reduce Motion: fade.
  - Toast **"Reopened · Undo"** every time, even when the landing spot is visible. Undo is the only way to get the original finish time back; tapping the circle again would finish the task *now*, which can move its points to another week.
  - The Finished group stays open. If that was its last task, the group disappears.
  - The ring winds back by the task's points.
  - From the **Done** screen, the row slides up and fades as Start does on the Next screen, with the same toast.
- **Start:** the row lifts slightly (small scale-up, shadow, thin blue outline), **glides from Next to the bottom of In progress** (~0.5 s), and the outline fades when it lands. Neighbouring rows slide to close and open the gap; nothing disappears and reappears. Undo plays the same motion in reverse.
  - **The view never scrolls for a Start.** People often start several tasks in a row from Next; following each one would pull them away from where they're working.
  - **Home, In progress off screen:** the row glides up past the top edge (the direction says where it went) and the view stays put. Toast **"Started · Undo"** (~4 s).
  - **Next screen:** In progress isn't there, so the row gives the same lift cue, then **slides up a short way and fades out** (~0.4 s) while the rows below close the gap. Toast **"Started · Undo"** every time. The week strip and group headers update as it leaves (§5.3 item 6).
  - **Toast rules:** each new Start replaces the previous toast; Undo reverses only the latest. Undo returns the task to its old position in Next: on Home it glides back down into view; on the Next screen it fades back in as the rows make room.
  - **Mis-tap guard:** while rows are moving after a Start (~0.4 s), taps on Start pills are ignored, so a quick second tap can't land on the row that just slid under the finger.
  - **Reduce Motion:** the row fades out of Next instead of gliding or sliding; same toast rules.
  - **VoiceOver:** always announce "Started. Moved to In progress." (it can't see the glide).
  - *Watch in testing:* whether starting tasks from off-screen positions or the Next screen feels disorienting.
- **Undo message** (decision 111; mockup "Undo message"):
  - A capsule, `UndoToastBackground`, 48 pt high, **level with the ⊕**: 28 pt from the left and bottom edges, ending 12 pt before the button. On screens without ⊕ it's 28 pt from both sides; in a wide window it's centered *(proposed)*. Text on the left, bold **"Undo"** (`StartPillText`) on the right, soft shadow, no icon.
  - With the keyboard up: 12 pt above it. At large text sizes: full width, two lines, 12 pt above the ⊕.
  - Slides up a little and fades in (`Tokens.Motion.quick`). A new message replaces the text in place.
  - Copy: "Started", "Moved to Next", "Moved to Later", "Reopened", "Deleted". No task name.
  - With VoiceOver, Switch Control or Voice Control on, it stays until the next action; 4 seconds is too short to reach it *(proposed)*.
- **Running pomodoro:** a slow, gentle pulsing indigo dot inside the row's Focus capsule.
- **Empty states:** the empty-state illustration, text and arrow **fade in and out** (opacity, ~0.25 s) rather than appearing or vanishing instantly: they fade out as the first task arrives (adding a task on an empty list), and fade back in when a list becomes empty. The arrow also fades in/out on its own when its visibility rule changes (§9.11), e.g. on rotation or a text-size change. An opacity fade is acceptable under Reduce Motion (no movement).
- **Pomodoro ring:** animates continuously and smoothly; a soft transition between focus and break.
- **Swipe actions:** buttons reveal behind the row in their semantic colors (red delete, gray move, indigo focus, blue edit; §9.3).
- **Week strip (§5.3 item 6):** segments are keyed by task ID and animate whenever the list changes, using the same spring as the rows (`Tokens.Motion.quick` for reorders; `startGlide` when a Start moves a task out of Next). **This week's strip uses `Tokens.Motion.weekStrip` (0.6 s, `.timingCurve(0.25, 0.9, 0.3, 1, duration: 0.6)`) for Start, Finish and their undos**, starting together with the row and the ring; slower on purpose, because at 0.4 s the merge was easy to miss (decision 99):
  - **Start:** the task's segment slides left to the end of the in-progress block, turns teal and **merges** into it (the gap closes). If it's the first task in progress, its segment becomes the block. A task started from a later week has no segment here, so the in-progress block grows from its right edge while the task's segment in the other strip shrinks to zero.
  - **Finish:** the finished block's right edge **moves right** over the in-progress block by the task's points. One clean edge moves; no segment crosses another and no dark gap opens. Nothing else in the strip moves.
  - **Undo, un-finish, reopen, un-start:** the same in reverse. Un-starting splits the task's segment off the teal block; it slides back to its place and takes its due color again.
  - Color changes cross-fade in ~0.25 s.
  - Interactive reference: `Week-Bar-Prototype.html`.
  - **Reorder within a group:** the segment slides to its new position; neighbours shift to make room (animate position and width together, like a `HStack` of keyed views).
  - **Task moves to another group** (dragged, or pushed over by the regrouping): its segment **shrinks to zero width** in the old strip while a segment **grows from zero** in the new one, at the same moment. No segment flies between strips.
  - **Task added / started (in a later week's strip) / deleted / frozen:** its segment grows from or shrinks to zero; the spare-capacity segment grows or shrinks to match.
  - **Due status changes** (e.g. a task becomes overdue at midnight, or its date is cleared): the color cross-fades (~0.25 s).
  - **Timing:** the strip updates when the list's data changes. Native list reordering reports only the drop (decision 63), so the strip doesn't move during a drag; it animates on drop, together with the rows settling. **While a row is being edited, the strips don't change**; they update once, when editing ends (§9.1).
- **Reflow** (decisions 93–97): what happens on screen when tasks move between weeks because the groups in §5.3 were recalculated. Applies to Home and the Next screen.
  - **What triggers it:** dropping a task, changing an estimate, adding, starting, un-starting, deleting, moving to or from Later, reopening from Done, and undoing any of these. **While a row is being edited, nothing reflows**; it happens once, when editing ends (§9.1).
  - **Dropping a task into a week:**
    - **At the bottom, and it doesn't fit:** the task goes to the **top of the next week**. The week header settles above it and the tasks after it reflow.
    - **At the top or in the middle:** the task takes that spot, and the tasks behind it reflow, in that week and the weeks after it.
    - The same applies to a week with some room left when the task is too big for the space.
    - Build note: neither case needs special code. The drop sets the task's place in the order and §5.3 grouping gives both results.
  - **One update:** rows, week headers, point totals, strips and "See all" change together with `Tokens.Motion.quick`. Nothing is staggered. **Exception:** a reflow caused by Start uses `startGlide`, so everything lands with the started row; this week's strip uses `weekStrip` and starts at the same moment.
  - **Rows never pass each other.** The order doesn't change (apart from the task the user moved), so only the week headers change place: a header slides to its new position and the rows beside it make room.
  - **The view never scrolls** for a reflow, as for Start and Finish.
  - **During a drag, nothing recalculates.** Everything updates once, on the drop.
  - **Several changes in a row** (sizing tasks quickly): each one animates from wherever the list is at that moment. Nothing queues.
  - **Point totals** switch straight to the new value with a short cross-fade; they never count through the values in between.
  - **Weeks that appear or empty:** a new week's header fades in with its first task. An emptied week shows its gray line (§5.3), or is removed if it's the last one.
  - **Home:** a task pushed past Next week stays on Home until the next refresh (§9.1).
  - **No message or toast** about tasks that moved automatically; the motion shows it. Toasts for the user's own action (§3.4) are unchanged.
  - **Reduce Motion:** rows, headers and strips cross-fade to their new places.
  - **VoiceOver:** one announcement, **only when a task changed weeks**: "Moved to this week. 9 points planned. 1 task moved to next week." (After a Move action, it's part of that action's announcement; §10.) Nothing extra appears on screen.
- **Velocity ring:** the stroke animates to its new length when points change (finish, un-finish, estimate change), ~0.5 s ease-out, the tip cap and shadow riding along; it can wind back below 100% (un-finish). The number in the middle and the "points to go" line switch straight to the new value; they don't count through the values in between. The one-time celebration at 100% is in §8.7.
- Respects **Reduce Motion**: cross-fades replace movement (the velocity ring jumps to its new length with a short fade; the week strip cross-fades to its new layout instead of sliding), and the breathing dot becomes static.

### 8.6 Sound
- **Finishing a task plays a short, satisfying click** (≈100 ms) together with the success haptic and the check animation. It's a reward cue, not an alert: soft, high and quick, never a chime that lingers.
- **Un-finishing** is silent for now. A quieter, falling tick (`UnfinishTick`) is ready if testers miss a sound.
- **Respects the silent switch and other audio:** played with `AudioServicesPlaySystemSound`, which mixes with the user's music and never interrupts or lowers it. The Ring/Silent switch mutes it. It follows the **ringer volume**, not the media volume, and still plays in Do Not Disturb, as is normal for sounds in an app that's in use.
- **Settings → Sounds** toggle, on by default (§9.8). The haptic still plays when sound is off.
- The sound is **"Pop"** (`FinishPop.caf`, < 50 KB), chosen from the mockup's three candidates ("Pop", "Click", "Chime"). Confirm it in user testing.
- **Checking or unchecking a to-do** (editor and Focus screen) plays a **light haptic and no sound** (decision 92). Not tied to the Sounds setting.
- No other in-app sounds in Phase 1. Sounds at the end of a focus block or break come from the local notifications (§7.4).

### 8.7 Gamification (Phase 1 = polish only)
- Velocity progress ring in the Current header, winding past 100% into a second lap (§5.4). **Reaching velocity** plays a one-time celebration: the ring pops slightly (`Tokens.Motion.checkPop`), a success haptic and the finish sound (§8.6). It plays once per iteration, not again for each point over.
- A satisfying finish animation + haptic.
- *Later:* iteration streaks (iterations in a row meeting velocity), a daily focus tally, more.

---

## 9. Screens

### 9.1 App structure
No tab bar. A **left side menu** (Proton Mail style) slides out from a ☰ button or an edge swipe. **Current** is the home screen.

**Navigation bar.** Each list screen (Current/Home, Next, Later, Done) sits in a `NavigationStack` with a **standard navigation bar**, pinned at the top below the status bar: **☰ as the leading toolbar item**, and the **Done checkmark** as the trailing `.confirmationAction` item while a row is being edited (§9.4). Content scrolls under the bar with the system scroll-edge effect.

**Screen title and subtitle.** Both belong to the navigation bar and use the **iOS defaults** (decision 86):
- `.navigationTitle` + `.navigationSubtitle` with `.toolbarTitleDisplayMode(.large)`. At the top of the list the large title sits below ☰ with the subtitle under it. As the user scrolls, both move into the bar, centered between ☰ and the Done checkmark.
- **Keep the system styling:** no `UINavigationBarAppearance`, no `.largeTitle` or `.principal` toolbar item, no custom scroll animation.
- **Nothing in the list repeats the title:** the first row is the velocity card on Current and the first group on Next.
- **Same on every page opened from the side menu.** Titles and subtitles: Current, "Week of Nov 22 – 28"; Next, "Planned by your velocity of 14 pts / week"; Later, Done, Stats and Settings, no subtitle.
- **Pages pushed inside a stack** (e.g. Settings › Focus Sessions) use an inline title with the system back button.
- When the new-task row or keyboard scrolls the list, the bar shows the collapsed title, with the Done checkmark beside it.
- Mock: "Home · scrolled (title in the navigation bar)"; the Home and Next mockups also scroll. The fade in the mockups is approximate; the system behavior wins.

**Home screen = Current with Next underneath.** One scrolling screen: velocity header → **In progress** (started) → **Finished** (collapsible; hidden when empty) → **Next** (unstarted). The user can start a prioritized task or add new ones without leaving home.
- **Home's Next section shows two iterations**, grouped as in §5.3, **as Home sections in their own right** (no separate "Next" title): **"Up next this week"** and **"Next week · Nov 29 – Dec 5"** are section titles in the same style as "In progress" (title3 heavy), each with the **points planned** ("2 pts") right-aligned and the **week strip** underneath (§5.3 item 6), then **"See all (N more)"**, right-aligned at the bottom of the section, which opens the full Next list (as does Next in the side menu). Its length scales with velocity, so Home shows about two weeks of planned work, enough to plan around without switching screens. If Current has already used this week's capacity, the "Up next this week" section shows one gray line, **"This week is full"** (the strip above it shows the finished and in-progress blocks that fill the week), and Next week follows. (On the Next screen the same group is titled "This week", since the screen title already says Next.) The **"Next"** title appears only when Next is empty (§9.9, "Nothing up next.").
- **Start is the only way into In progress, Unstart the only way back** (§3.4). Rows can't be dragged between sections (§9.3).
- **Nothing updates around a row while it's being edited.** Rows already shown stay shown and new rows are added. The row itself shows its new title and points at once, but **week totals, strips, group boundaries and "See all" are recalculated only when editing ends**, all in one reflow (§8.5). The same applies on the full Next screen. (Decision 94.)
- **Reflow never makes a task leave Home while the user is on it** (decision 95). The two-week cut-off is applied only when Home is **refreshed**: on launch, when the app returns to the foreground, and when the user comes back to Home from another screen in the side menu. The task editor and the Focus screen don't count, since the user returns to where they were.
  - **Until then**, a task pushed past Next week stays visible under its own week header (e.g. "Week of Dec 6"), below Next week, with its points and strip like the others. "See all (N more)" counts only the tasks not shown. *(How it's displayed is proposed.)*
  - **Tasks can still arrive at once:** if Next week gets room, the tasks that now belong there slide in right away.
  - The user's own actions (Start, Delete, Move to Later) still remove the row immediately.
  - Refresh happens out of sight, so the user never sees rows disappear.

### 9.2 Side menu
- **Header:** app name + velocity (e.g. "Velocity 11 · this week 7 / 11")
- **Lists:** Current · Next · Later · Done, each with a count
- Divider
- **Stats**
- **Settings**
- **At the bottom,** small and secondary: the current week, "Week 48 · Sun Nov 22 – Sat Nov 28"

### 9.3 List screen (shared by Current, Next, Later, Done)
- **Navigation bar:** ☰ menu, system large title and subtitle that collapse into the bar on scroll (§9.1)
- **Current header:** velocity ring (points finished / velocity)
- **Task row (Reminders-style):**
  - **Leading control — one meaning per list:**
    - **Current:** a **done checkbox**, a plain on/off. Empty gray circle → tap = **Finish** · green filled check → tap = **Un-finish** (back to in progress).
    - **Next:** **no circle.** A blue **"Start"** text pill (no icon) in the leading position; tap = **Start**. Starting is always this explicit action.
    - **Later:** no leading control. Thaw via swipe, the long-press menu or the editor.
    - **Done:** green check; tap = **Reopen** (task returns to Current as started).
  - **Title:** wraps to at most **2 lines**, then ends in "…" (up to ~4 lines at accessibility text sizes). The editor always shows the full title.
  - **Alignment:** the leading control and the ⓘ button align with the **first line of the title**, not the middle of the row, so they stay attached to the title when it wraps.
  - **Title offset:** the Start pill is wider than the checkbox, so Next titles start further right than Current titles. This is intentional; the sections are meant to look distinct.
  - **Meta line:** estimate pips · due date · live elapsed time if started · **Focus capsule** on focus tasks in Current (idle: icon + "Focus"; running: pulsing dot + "Focus 2 of 4"; tap = open the Focus screen, §7.1). The right edge of every row is the ⓘ button only; there is no separate focus icon button.
  - **Finished rows** (the Finished group and Done, always the same): title in **medium** weight and secondary gray, up to 2 lines, and the points ("3 pts") at the right edge instead of the dots and ⓘ. Tapping the title edits it, as on any other row. **While the row is being edited** (decision 118):
    - **ⓘ takes the place of the points** and opens the details. The title keeps the same width, so it doesn't wrap differently.
    - The title is in the normal text color and still medium, so it doesn't wrap differently. It turns gray again when editing ends.
    - Swipe and long press offer Edit as well. Mockup: "Home · editing a finished task".
  - **Due-date indicator:** neutral gray date normally · **orange** with a clock icon when **approaching** (due today or tomorrow) · **red** with an exclamation icon when **past due**. Finished tasks show no warning. Icons keep it readable without color.
    - **Formats:** "Today" / "Tomorrow" / "Dec 1" (date only) · "Today 4 PM" / "Tomorrow 9 AM" / "Dec 1, 4 PM" (with time) · "Overdue · Nov 25" once late.
    - **When it's overdue:** date only → after the end of that day (midnight); with a time → at that exact time.
  - **Estimate menu:** tapping the pips opens a small system menu (`Menu` with an inline `Picker`): **"Quick · 1 pt"**, **"Short · 2 pts"**, **"Medium · 3 pts"**, **"Long · 4 pts"**, each with its dots in front and a checkmark on the current one. **The text carries the meaning; the dots are decoration.** iOS places the image, and hides menu images at accessibility text sizes, which is fine because the points are in the text (decision 90). Dots are filled for the estimate and hollow for the rest, since a menu draws images in one color (`EstimateMenuQuick` etc. in the asset catalog). VoiceOver reads the text ("Quick, 1 point"). Picking one saves at once (no editor, no toast). Works on In progress, Next and Later rows and on the new-task row while typing; finished rows have no menu. **Tap area: about 43 pt wide and 30 pt tall, the same on every row** (decision 119). It covers the pips and the 10 pt gap after them, from the bottom of the title to the bottom of the row, whether or not something follows on the line. If a row is being edited, the row's points update at once; week totals and regrouping wait until editing ends (§9.1). VoiceOver: custom action "Change Estimate". Mockup: "Estimate menu".
  - **Tap areas on the line under the title** (decision 119, mockup "Tap areas under the title"):
    - The pips and the Focus capsule are the only buttons. Each one's area ends where the next item starts, so they never overlap.
    - Due dates and elapsed time aren't buttons. Tapping them does nothing.
    - Sizes are for the default text size and grow with it.
  - **Trailing ⓘ button** → opens the task editor
- **Row actions (Reminders-style).** Start, Finish and Reopen live only on the row's leading control. Swipes and the long-press menu cover four actions: **Edit, Delete, Focus, Move to Later / Next**, plus **Move Back to Next** (Unstart) in the long-press menu of In progress rows only. Everything else (status, estimate, reordering by position) is in the editor or by drag.
  - **Swipe left (trailing)** reveals buttons, outermost edge first:

    | List / section | Delete | Move | Focus | Edit |
    |---|---|---|---|---|
    | Current · In progress | ✓ | Move to Later | ✓ (focus tasks only) | ✓ |
    | Current · Finished | ✓ | — | — | ✓ |
    | Next | ✓ | Move to Later | — | ✓ |
    | Later | ✓ | Move to Next | — | ✓ |
    | Done | ✓ | — | — | ✓ |

    - Colors and icons: Delete red (trash) · Move gray (the Later / Next list icon from the side menu) · Focus indigo (focus target) · Edit blue (ⓘ).
    - **Full swipe is off**: every action needs a tap, so a stray swipe can't delete or move a task.
    - Finished rows have no move action (freezing applies only to unstarted and started tasks, §3.4).
    - Focus opens the Focus screen, or returns to the running session (§7.1).
  - **Swipe right (leading):** no actions.
  - **Long-press context menu:** the same actions as the swipe for that row, in this order: **Edit Details…** · **Start Focus Session** / **Return to Focus Session** (Current focus tasks only) · **Move Back to Next** (In progress rows only) · **Move to Later** / **Move to Next** · **Delete** (red, in its own section at the bottom). Actions only, no task preview.
    - **Move Back to Next** is Unstart, a quicker route than the editor's Status control: symbol `arrow.uturn.backward`; the task goes to the **top** of Next (decision 2) with the usual glide (reverse of Start, §8.5); undo toast **"Moved to Next · Undo"**, which retracts the history entry (decision 75). Also offered as a VoiceOver custom action on the row. Not added to swipes. Plain wording rather than "Unstart" (§1 principles).
  - The inline quick-add row has no swipe or menu while it's being edited.
  - Every move and delete shows the undo toast (§3.4).
- **Drag & drop** reordering in Next, Later and Current's "In progress". **Only within a list:** rows can't be dragged between In progress and Next (either way), and Finished rows can't be dragged. **Within Next, rows can be dragged from one week to another** (on Home too, where the weeks look like separate sections); where the task ends up is in §8.5, Reflow. Start and Unstart are the only ways to move between them, as in Pivotal Tracker.
  - **A drag that isn't allowed** (In progress to or from either week, or into Finished): **no gap opens** over the other section, and on release the row **glides back to its place**. Nothing is saved, and there's no haptic or message (decision 77).
  - **Without dragging:** the same moves are available as accessibility actions (§10).
  - **Build note (Home's weeks):** in a trial list, dragging between weeks worked both ways only when both weeks were one `List` section, with the week titles as fixed rows that can't be dragged. They must still **look** like separate sections as in the mockups, and VoiceOver must read the week titles as headings. Full weeks (decision 93) are not tested yet.
- **Next:** iteration group headers (§5.3).
- **Later:** one card with all tasks; no points total and no weeks, since nothing here is planned. Rows have no leading control, so titles start at the left edge. Mockup: "Later".
- **Done:** week headers like Next's ("Last week · Nov 15 – 21", then "Week of Nov 8"), newest first, with the points finished. No total time (decision 110). Rows look like the open Finished group; the latest finished comes first. Weeks with nothing finished are left out. No add button. Mockup: "Done".
- **Add button:** floating blue ⊕ bottom-right on Current, Next and Later: a **48 pt** circle, the same size as in Apple Reminders (`Tokens.Size.addButton`), with a plus about 18 pt across, sitting **28 pt from the right and bottom edges of the window** (the screen edges on iPhone, **not** the safe area; `Tokens.Spacing.addButtonInset`; never the system default `.padding()`), as in Reminders. If the safe area on the trailing side is deeper than 28 pt (e.g. landscape), the button moves in just enough to stay inside it. When scrolled to the end, the last row stops **12 pt above the button** (`Tokens.Spacing.addButtonListGap`), so it's never hidden behind it. That puts the end of the content 88 pt above the window's bottom edge (28 + 48 + 12). Build note: scroll content margins are added to the safe area, so subtract the bottom safe area from the 88.

### 9.4 Quick add
- Tapping ⊕ **creates an empty task** and shows it as an inline row with the keyboard up, ready for the title (like Reminders). Mockups: "New task row · empty" and "New task row · typing (multi-line)".
- **Line breaks in titles (rapid entry, like Reminders).** These rules apply to every inline title row, new or existing:
  *(Verified against Reminders on iOS, 2026-12-12.)*
  1. **Titles never contain line breaks.** The title still **wraps** onto several lines while typing; wrapping is display only.
  2. **Return never splits a title.** With the cursor anywhere in the title (start, middle or end), Return keeps the title unchanged and creates **one empty task directly below it**, with focus.
  3. **Return on an empty row ends adding:** no new row is created, and the empty row is discarded (see below).
  4. **Pasting multi-line text creates one task per non-blank line.** Blank and whitespace-only lines are dropped, including leading and trailing ones, and **no trailing empty row** is added.
     - **Into an empty row:** the first non-blank line fills the row; the rest become tasks below it. Example: pasting "1⏎3⏎ " gives "1" and "3".
     - **Into a row that already has a title:** the title is **left unchanged**, wherever the cursor is, and **every** non-blank line becomes a new task directly below it. Example: pasting "1⏎2⏎3" into "Foo bar" gives "Foo bar", "1", "2", "3". Same principle as item 2: line breaks never change an existing title. A mistaken paste only costs deleting the new rows, never a task broken in two. *(Reminders is inconsistent here, depending on where the cursor is, so we don't copy it.)*
     - **At most one non-blank line** (for example, "milk⏎", or only line breaks): it's an **ordinary paste** at the cursor, and no task is created. **Each run of line breaks becomes a single space**, so words never get glued together: "milk⏎" pasted at "Buy |bread" gives "Buy milk bread". A paste of only line breaks or whitespace inserts nothing, so the title is unchanged. At worst a double space can appear (cursor next to an existing space); that's harmless.
  - **Titles are trimmed on save:** leading and trailing whitespace is removed when the row loses focus. A title that's only whitespace counts as empty, so the row is discarded (see below).
  5. *(Removed: splitting at the cursor. Reminders doesn't do it.)*
  6. **Focus:** after Return, the new empty row; after a paste, the last task created ("3" in the example). The list scrolls to it (see "Keeping the edited row visible" below).
  7. **Placement:** in an unstarted row (Next, or a frozen task in Later), new tasks go **directly below that row**, in the same list.
  8. **In a started or finished row on Home** (In progress or Finished), new tasks can't stay in Current (they're unstarted, and nothing is started automatically, §3.2). They go to the **top of Home's Next section**, right below, so the screen barely moves and no toast is needed:
     - **Return** creates one empty row at the top of Next, with focus; further Returns add rows below it (item 7).
     - **A multi-line paste** (a Current row always has a title, so every non-blank line becomes a task, item 4) adds the tasks at the top of Next, in order; focus goes to the last one (item 6).
     - Why the top: something thought of mid-work is usually near-term, and it matches Unstart (top of Next). If it's lower priority, it's one drag down.
- **Keeping the edited row visible.** The row being edited is always **fully visible** (title, size dots and blue outline), with its bottom edge at least **12 pt above whatever covers the bottom of the window** (`Tokens.Spacing.addButtonListGap`):
  - **On-screen keyboard:** above the top of the whole keyboard, including the suggestion bar.
  - **Hardware keyboard:** above the ⊕, so the row's ⓘ stays tappable.
  - **When it applies:** after ⊕, Return or a paste; when tapping an existing title to edit it; when the title wraps onto a new line; and when the keyboard or suggestion bar appears, disappears or changes height.
  - **Scroll only as far as needed.** If the row is already clear, the list doesn't move.
  - **If the user scrolls away while editing,** the list doesn't pull them back until they type again.
  - **If the row is taller than the space available** (very large text), keep the line with the cursor visible instead.
- **Ending inline editing** (checked against Reminders, 2026-12-14). Ending editing keeps a titled task and discards an empty one (see below). It ends when the user:
  - taps the **Done checkmark** in the **navigation bar** (§9.1): a `ToolbarItem(placement: .confirmationAction)` with the `checkmark` symbol, which iOS 26 draws as the prominent blue glass button, as in Reminders. It appears **as soon as editing begins, including on an empty row**, and goes away when editing ends. Standard toolbar sizing and accessibility; VoiceOver label **"Done"**. Same on every list screen.
  - presses **Return on an empty row** (item 3).
  - presses **Escape** on a hardware keyboard.
  - **drops a row after a reorder drag** (any row, including the one being edited): the row lands in place, then editing ends and the keyboard is dismissed; an empty row being edited is discarded. While dragging, the keyboard stays up. *(The ideal is ending editing when the drag starts, but iOS 27's built-in list reordering only reports the drop; a custom drag source would lose the native animation where rows slide apart. Revisit if testing shows the keyboard gets in the way of drags.)*
  - taps another row's title (editing moves to that row), or triggers a row action that leaves the row: Start, ⓘ / opening the editor, Focus. Each ends editing first, then does its action.
  - **Not** by tapping empty space (Reminders doesn't, and it can't be reached with VoiceOver or Switch Control), and **not** by ordinary scrolling, so users can scroll to check the list while adding.
  - Mockups: "New task row · just created (empty)" and "New task row · typing (multi-line)" show the checkmark in the bar.
  - Build note: one shared paste function (pasted text → first title + extra titles, blank and whitespace-only lines dropped) serves task rows and to-do rows (§9.5 item 7).
- **Empty rows are discarded:** if the row loses focus with an empty title, the task is deleted (no undo toast; nothing was entered). Checklist items in the editor follow the same rule (§9.5 item 7).
- Defaults: estimate Quick, no due date, focus off, **unstarted**. New tasks are never started automatically.
- **The editing row shows its meta line from the start**, with the **estimate pips at the default (Quick, ●○○○)**, so a new row looks like every other row and the estimate is visible before it's saved. Other meta items (due date, Focus) appear once set (via ⓘ).
- **Where ⊕ adds:**
  - On **Home:** the new row goes to the **top of Home's Next section** (top of This week), editing, scrolled into view if needed (only when In progress is long). No toast: the row is on screen. Current only holds tasks the user has started.
  - On **Next:** bottom of Next (the backlog-planning screen), scrolled into view.
  - On **Later:** bottom of Later.
- **Home vs. the Next screen:**

  | | Home | Next screen |
  |---|---|---|
  | ⊕ | New row at the **top** of Next | New row at the **bottom** of Next |
  | Return in a Next row | New row directly below | Same |
  | Return in an In progress / Finished row | New row at the top of Next | — |
  | Return on an empty row | Ends adding | Same |
  | Multi-line paste | Item 4; from In progress / Finished, to the top of Next | Item 4 |
- The inline row has an ⓘ to jump into the full editor.

### 9.5 Task editor
A sheet (popover, like Reminders' detail view).

**Editing is a draft.** Changes made anywhere in the editor (including the Description page) update the task locally but are only saved when the user taps **Done**. **Cancel** discards them. If there are unsaved changes, Cancel and swipe-down ask "Discard Changes?" first; this is the one confirmation prompt in the app, because lost edits can't be undone. Exceptions that apply immediately: **posting a comment** (item 8) and **Delete task** (item 10).

**Layout rule — section headers outside, content inside** (iOS grouped-list style, as in Settings):
- A section that needs a name gets a **header above its card or control**: uppercase, 12 pt semibold, secondary gray. Any count or status sits **right-aligned in the header** in normal case ("1h 12m · since Wed 9:02 AM", "2 of 4", "2").
- The **content** goes in the rounded card (or the segmented control) below. Segmented controls are not wrapped in a card; they already have their own track.
- **Self-labeling rows** (Due date, Focus mode, Focus history, History, Move to Later / Delete) sit in cards **without a header**.
- **~20 pt between sections**, ~6 pt between a header and its content. No section titles inside cards.

Sections, top to bottom (Pivotal Tracker's order: controls → description → steps):
1. **Title** — its own card at the top, no header.
   - The editor edits one task, so the §9.4 line-break rules don't apply here. **Return ends editing** the title. **A multi-line paste becomes one title:** lines are joined with a single space, blank lines are skipped, and whitespace is trimmed and collapsed ("Buy milk⏎⏎Call mom" → "Buy milk Call mom"). Nothing is dropped and no tasks are created.
   - **Shake to undo** (and the system undo gestures) reverts the paste in one step, back to the title before the paste. Build note: if the joining is done after the paste (for example, in `onChange`), check that undo still restores the pre-paste title in one step instead of an in-between state.
2. **Status:** segmented control **Not started · In progress · Finished**. One tap jumps directly to any state (e.g. Finished → Not started) without cycling through the others.
   - The selected segment uses the same neutral highlight as the Estimate picker (no state color); the Finished segment shows a small green check when selected.
   - The header's right side shows the time for the current state: "1h 12m · since Wed 9:02 AM" (in progress), "Finished 2:32 PM · 1h 12m", "1h 12m tracked" (not started). The full breakdown is in History (item 9).
   - Changing status moves the task per §3.4 (Not started → top of Next; In progress → bottom of Current's In progress; Finished → Current's Finished group), is recorded in state history, and shows an undo toast. The move and toast happen when the editor is saved with Done, but the `TaskStateChange` timestamp (`changedAt`) is the moment the user changed the status.
   - Finishing a task that was never started is allowed: it counts toward velocity and records 0 minutes.
   - **Finished, then Done:** as on the Focus screen (§7.1), the list is already up to date when the sheet closes. The finish sound and haptic play on Done, when the change is saved.
   - Later is a list, not a status, so "Move to Later" stays a separate action (item 10).
3. **Estimate:** segmented control Quick · Short · Medium · Long; header shows the points.
4. **Due date & time** — one card, no header, two self-labeling rows. No switch: a due date is a value that's set or empty, not on/off.
   - **Due date** row: empty → blue **Add** on the right. Set → a **compact date chip** ("Tue, Dec 1") + **ⓧ**. The chip uses the due-soon/overdue colors.
   - **Time** row: **appears only once a date is set.** Empty → **Add**; set → compact time chip ("4:00 PM") + ⓧ.
   - Chips are SwiftUI `DatePicker` in `.compact` style: tapping opens the system calendar / time wheel in a popover, dismissed by tapping outside. **No inline pickers** expanding inside the card.
   - **Defaults:** Add date → **today** (no time). Add time → the **next whole hour**.
   - **ⓧ on the date clears both date and time**; adding a date again starts with no time. ⓧ on the time clears only the time. Both show an undo toast; undoing a date clear restores the date *and* time together.
   - Build note: `DatePicker` can't bind an optional date, so the row owns the optional (`Date?`) and only shows the picker when a value exists.
5. **Focus** — its own card, no header.
   - **Focus mode** switch (the only switch in the editor; it's a true on/off setting), indigo (`focus`) when on.
   - **Focus history** row (pomodoro sessions and breaks; pushes a detail page) **appears under the switch only when Focus mode is on**; "No sessions yet" before the first session. For reference only; not counted in total time.
6. **Description** — the task's details, which can run long.
   - **In the editor: read-only preview**, up to ~4 lines, fading out at the bottom, with a › in the card. Empty: "Add a description" placeholder.
   - **Tapping the card pushes a full-height Description page** within the editor sheet's `NavigationStack` (back button "‹ Details", title "Description"; no Done button). The sheet expands to its large detent. Never a second sheet on top of the first.
   - The page is a full `TextEditor` (17 pt, comfortable line height), the task title as a small caption above it. No "Saved" indicator.
   - **Edits are part of the editor's draft**: Back returns to the editor with the text kept; it's saved by the editor's Done and discarded by its Cancel.
   - Plain text in Phase 1; Markdown / tappable links later.
   - **Description vs. comments:** the description is the task's living explanation, edited over time; comments are a timestamped log that's added to. ("Description", not "Notes", avoids confusing the two.)
7. **To-dos** (header "TO-DOS"; `ChecklistItem` in code): check off, reorder (drag), delete (swipe) items. Header shows "2 of 4".
   - **Adding works like quick add and Reminders (§9.4):** the **"Add to-do"** row is a **button**, not a text field: a blue filled ⊕ (same size as the checkboxes) followed by "Add to-do" in blue, matching the app's other blue actions. Tapping it inserts a new empty to-do row **above** it, with an empty checkbox and the cursor in its title. A row that loses focus with an empty title is discarded.
   - **Line breaks follow the task-title rules (§9.4 items 1–6):** Return anywhere in a to-do keeps it unchanged and adds one empty to-do directly below; Return on an empty to-do ends adding; a multi-line paste adds one to-do per non-blank line, with no trailing empty row, and focus goes to the last one created. All of it is part of the draft.
   - Checklist changes (add, check, reorder, delete) are part of the editor's draft.
8. **Comments (inline):** listed in the editor, oldest first, with an **"Add a comment"** field and send button at the bottom of the card. Header shows the count.
   - **Posting saves immediately**, independent of the editor's Done/Cancel. Comments can be deleted later (swipe on the comment).
   - **Every comment shows a timestamp** above its text, small and secondary: "Today · 9:40 AM", "Yesterday · 4:10 PM", "Wed, Nov 25 · 4:10 PM" within the current year, "Nov 25, 2025 · 4:10 PM" for older years. Times follow the device's 12/24-hour setting.
   - **Return adds a new line; only the send button posts** (decision 108). **Done** posts an unsent comment. **Cancel** treats an unsent comment as an unsaved change, so "Discard Changes?" appears first.
   - **A comment is created only when posted.** The user types the full message in the field, and Send creates the comment with that text. Comments are an append-only log, so there are no empty comments and no inline editing of a posted comment.
   - The checklist's "Add to-do" button and the comment field behave differently: checklist items are created empty and filled in (rapid entry, Return adds another); a comment is composed first and created by the send button.
9. **History** — a row that pushes a detail page: **Total time** on top, then the changes, newest first ("Finished", "Started again", "Moved back to Next", "Moved to Later", "Started", "Created"), each with its date and time; each started period's length is on the right of its "Started" row, and the total always equals their sum. Read-only in Phase 1. Mockup: "Task history". A new task shows "Created just now".
10. **Actions** (one card, no header): **Move to Later** (or Move to Next when frozen) · **Delete** (red, with undo toast). The focus timer opens from the row's Focus capsule (§7.1). State changes live in the Status control (item 2).

### 9.6 Stats
Each section answers one question about planning (decision 114). No streaks, scores or comparisons with others. Mockup: "Stats".
- **Your weeks** (how much can I plan?): the velocity as a big number, then one bar per week for the last 8 full weeks (`Success`, points inside the bar) and this week at half strength, labeled "Now". A thin dashed line marks the velocity. Below: "**9 to 16 points** a week over the last 8 weeks". With fewer weeks, show the ones there are; before the first full week: "Your stats start with your first full week."
- **How long tasks take** (am I choosing the right size?): the **median** time from start to finish for Quick, Short, Medium and Long, over the last 12 weeks, with the note "Typical time from start to finish, nights included." A size with fewer than 3 finished tasks shows a gray "Not enough yet". Tasks finished without being started don't count. Hidden when "Show elapsed time" is off.
- **Focus time** (how much real focused work?): "3h 20m this week" and "8 focus blocks". Time in focus blocks only, without breaks or pauses, including blocks that ended early; the count is completed blocks only. Hidden if the user has never used Focus. Unlike task time, this can be added up.
- *Later:* time by label, once labels exist.
- **VoiceOver:** one element per bar ("Week of November 8, 13 points").
- Built with Swift Charts.

### 9.7 Focus screen
See §7.2.

### 9.8 Settings
**Which settings ship in 1.0 is not decided yet** (decision 113). The product owner will review them one by one. Until then, the list below is a proposal: don't build a setting from it. The two Focus timer switches are decided (decision 112). Build the behavior first with its default value, kept in one place (as `PomodoroSettings` does, §11), where the setting can take it over. If one turns out not to be straightforward, ask before moving it out.

- **Switches are blue** (`action`), not the iOS default green, because green means finished (§8.2).
- Appearance: System / Light / Dark
- Sounds: on / off (finish click, §8.6)
- **Focus Sessions → Timer** (§7.4): Start breaks automatically (default on) · Start focus automatically (default off)
- **Focus Sessions → Notify me when** (§7.4): Focus block complete · Break over · Long break over (each on/off, default on) · Notification sound (on/off)
- **Show elapsed time:** on / off, default on (§6). Text below: "Time is still recorded when this is off."
- Iteration: shows "Weekly, Sunday – Saturday" (not editable in Phase 1)
- About / version
- *Later:* **Velocity reset** — how many idle iterations before velocity goes back to the default (§5.1; default 3).
- *Later:* **Focus timer** — focus length, short break length, long break length, and focus blocks before a long break, as in standard pomodoro apps. Defaults 25 min / 5 min / 15 min / 4. Users choose what suits their workflow (e.g. fewer, longer focus blocks). Suggested ranges *(proposed)*: focus 5–90 min, short break 1–30 min, long break 5–60 min, focus blocks 1–10.

### 9.9 Empty states
Like Reminders: a clean empty list with a **simple, playful illustration and an arrow pointing to the ⊕ button**.
- **Layout:**
  - **Normal text sizes:** the illustration and text are **centered on the whole screen** (as in the mockup), text max ~270 pt wide.
  - **Accessibility text sizes:** the content sits **directly below the screen title**, top-aligned with normal section spacing, and scrolls if needed, so it never runs into the header. (The arrow is hidden at these sizes, §9.11.)
  - **The arrow never overlaps the text:** if its top would come within ~16 pt of the caption's bottom at a normal text size (e.g. the smallest iPhones), the arrow is hidden. The **arrow is anchored to the ⊕ button, not to the text**: its tip sits just outside the button's top-leading corner, so it always lands on ⊕ whatever the screen size. Build note: overlay the arrow **on the button, outside its label** (`.overlay(alignment: .topLeading)` on the `Button`, never inside the label), so it isn't part of the button's tap target, pressed state, shadow or accessibility content. Offset it by the artwork's tip point plus a small gap (`Tokens.EmptyState.arrowTip`, `arrowGap`), plus any padding between the overlay's frame and the circle, so only the artwork's own geometry is a fixed number. (Alignment guides were tried and didn't position it reliably; putting the overlay inside the label caused a bug.)
- The arrow is decorative: hidden from VoiceOver, not tappable, and only shown when §9.11's arrow rule allows.
- Empty states fade in and out (§8.5).

**Home with sections** (the full-screen empty state is only for "no tasks at all"):
- **No tasks at all** (In progress, Finished and Next all empty): the full-screen empty state above (velocity card per the first-run variants). Finished tasks count: if there are any, Home shows its sections.
- **Only Finished has tasks** (everything this iteration is done, nothing planned) *(proposed)*: velocity card, **In progress** with one gray line **"Nothing in progress."** (no dashed card, since there's nothing below to start), **Finished expanded**, and **Next** with **"Nothing up next."** (§9.1). Mockup: "Home · only Finished has tasks (proposal)".
- **In progress empty, Next has tasks** (Finished may or may not have tasks): a dashed placeholder card (radius 26 pt like the cards; outline `CheckboxBorder`, 1 pt, dash 4/3, checked in light mode: readable, intentionally quiet) in the In progress section, **"Nothing in progress · Tap Start on a task below"** (as in the "nothing started" Home mockup). No arrow.
- **In progress has tasks, Next empty:** a **"Next"** section title (the only time it's shown) with one gray line **"Nothing up next."**, so ⊕ and Return have a visible place to add into.
- **Finished:** hidden when empty.

Short copy per list:
- Current: "Nothing in motion. Start something from Next or add a task."
- Next: **"What's coming up?"** (title) + "Add tasks here and drag them into the order you'll tackle them." (body)
- Later: **"Save it for later"** (title) + "Keep tasks and ideas here until you're ready to plan them." (body). Illustration `EmptyLater`, with the arrow.
- Done: **"Nothing here yet"** (title) + "Finished tasks land here at the end of each week." (body). Illustration `EmptyDone`, no arrow (there's no ⊕).

---

### 9.10 Launch screen
- The app's background color with the closed-ring mark centered, no text (Apple's guidance): light `#F2F2F7` with an indigo ring and black check; dark black with an indigo ring and white check. No icon tile behind the mark, so launch fades straight into Home.
- **Setup (Info.plist), exactly:** the target already has **one** `UILaunchScreen` dictionary (Info tab → "Launch Screen"). **Inside that existing dictionary**, add two keys as siblings: `UIColorName` = `LaunchBackground` and `UIImageName` = `LaunchMark`. Do **not** add a second `UILaunchScreen` key, and don't nest one inside the other; that breaks the launch screen. No storyboard (`UILaunchStoryboardName` must not be set; it would take priority).
- iOS caches launch screens; delete the app from the device or simulator before re-testing.

### 9.11 Adaptive layout
Velocity must work in any window iOS gives it: a regular iPhone in portrait, **iPhone Duo** (Apple's foldable, Oct 2026) folded or unfolded, in either orientation, and in Split View. Design for **window size**, not device.

- **Content column.** All list and screen content sits in one centered column, **max ~640 pt wide**; the app background fills the rest. Rows, the velocity card, section headers and empty states keep their phone proportions instead of stretching edge to edge. Narrower windows use the full width minus the standard 16 pt margins.
- **⊕ add button** stays in the **bottom-trailing corner of the window** (28 pt from its edges, §9.3), not the corner of the content column: that's where the right thumb rests at every size.
- **Side menu** stays a slide-over panel in Phase 1 at every width. *(Later: a persistent sidebar on wide windows.)*
- **Editor sheet and Description page:** their content follows the same max column width.
- **Focus screen:** ring, controls and the To-dos | Sessions card are centered within the column width. In a **short window** (roughly < 500 pt tall, e.g. iPhone Duo's outer screen or any phone landscape), it switches to **two columns**: title, chip and ring on the left; progress dots, Pause / Finish task and the To-dos | Sessions card on the right. ✕ stays top-right. (Mock: "Focus · short window".)
- **Short windows elsewhere:** every other screen already scrolls, so short heights simply show less; no separate layout.
- **Orientation:** regular iPhones are **portrait-only in Phase 1**. iPhone Duo can't be locked the same way (its window changes when it folds and unfolds), so every screen must still lay out correctly at short heights and wide widths.
- **Empty-state arrow:** shown **only** when the layout matches the mockup, i.e. all three hold:
  - the window is **no wider than the content column (~640 pt)**, so the content fills the window and ⊕ sits just below the text (every iPhone in portrait, and iPhone Duo unfolded in portrait);
  - the window is **at least ~500 pt tall** (not a short window);
  - the text size is **not an accessibility size**.

  Otherwise it's hidden; the illustration and text stand on their own. *(These are measured window sizes, not Apple's size classes: a regular iPhone in portrait is "compact width" and must still show the arrow.)*
- Mock: "Home · iPhone Duo unfolded, landscape" (dashed lines mark the 640 pt column; they aren't part of the UI).

---

## 10. Accessibility
- **VoiceOver: a task row is one element** (decision 115). One swipe moves from task to task, and each action is offered once.
  - **It reads:** title, state, estimate, due date (including "due soon" / "overdue"), elapsed time: "Write chapter 3 summary, in progress, Short, 2 points, due tomorrow, 42 minutes since started".
  - **Double-tap does what the row's leading control does:** Finish in In progress, Start in Next, Reopen on finished rows. Later has no leading control, so it opens the details. A hint says which: "Double tap to finish."
  - **Everything else is a custom action:** Edit Title, Edit Details, Change Estimate, Focus, Move Back to Next, Move to Later / Next, Move Up, Move Down, Move to Top, Delete (only those that apply to the row, §9.3).
  - **A row being edited** is the exception: its text field, dots and ⓘ are separate elements until editing ends.
  - **Voice Control, Switch Control and Full Keyboard Access** keep the row's controls separate, so a visible "Start" can be said or selected directly. There, the custom actions sit on the title only, except the swipe actions: SwiftUI also offers those on the row's other controls with Switch Control, which is fine, since nothing is read out twice.
  - The Focus timer ring announces time remaining and phase.
- **Moving a task without dragging** (decision 106): rows in In progress, Next and Later also have the custom actions **"Move Up"**, **"Move Down"** and **"Move to Top"**, in that order, before the other actions (if iOS decides the order, any order is fine). They work with VoiceOver, Switch Control, Voice Control and Full Keyboard Access. Same limits as dragging (§9.3).
  - **Move Up / Move Down** move the task one place in the list's order, past one neighbour. In Next this can take it into the week before or after; weeks then reflow as for a drop (§8.5).
  - **Move to Top** goes to the top of In progress, Later, or the whole Next list (which is the top of this week).
  - **Leave out an action that would do nothing:** no Move Up or Move to Top on the first row, no Move Down on the last row **shown on that screen** (on Home, that's before "See all"). A list with one task has none of them.
  - **Finished rows,** and finished rows waiting to move, never have them.
  - **Focus stays on the moved task,** so the action can be repeated. If the task lands off screen, the list scrolls just enough to show it.
  - **One announcement after each move,** saying where the task landed: "Moved above Clean the kitchen", "Moved below Clean the kitchen", "Moved to top", or "Moved to bottom" when it's now last. If it changed weeks, that comes next: "Moved above Clean the kitchen, to this week. 9 points planned. 1 task moved to next week." If only other tasks changed weeks: "Moved above Clean the kitchen. 1 task moved to next week."
- **Velocity ring:** one element, read as "7 of 14 points finished" / "17 of 14 points finished, 3 over, 121 percent of velocity".
- **Week strip:** hidden from VoiceOver; the **group header's label summarizes it**: "Up next this week, 9 points planned, 6 finished, 3 in progress, 1 overdue, 3 due soon" *(order proposed)* (omit the counts that are zero: "Next week, 13 points planned, room for 1 more").
- **Dynamic Type** up to accessibility sizes; rows wrap rather than truncate at large sizes.
- **Reduce Motion** honored (§8.5).
- **Contrast:** system colors on system backgrounds; state never depends on color alone.
- Minimum 44×44 pt touch targets. **Exception:** the pips and the Focus capsule under a task's title are about 30 pt tall (decision 119). That's above Apple's minimum of 28×28 pt for iOS. Every size can also be changed in the editor and with a VoiceOver action.

---

## 11. Technical notes
- **Platform:** latest iOS release. **iPhone-only target** (device family iPhone; iPad runs it in iPhone compatibility mode). Supported orientations on iPhone: portrait. Layouts adapt to window size for iPhone Duo and Split View (§9.11). SwiftUI + SwiftData. No backend.
- **iCloud sync is a planned, required feature before App Store release.** Build the SwiftData model **CloudKit-compatible from day one** so enabling sync needs no migration:
  - every stored property optional or with a default value; no `@Attribute(.unique)` constraints
  - all relationships optional, with explicit inverses
  - prefer append-only records where possible (state history, pomodoro sessions, comments) — they merge cleanly. **Exception:** undo from a toast deletes the `TaskStateChange` its action created (§3.2). The toast's undo closure keeps that entry's ID and the task's previous `sortIndex` and restores exactly those; it syncs as an ordinary CloudKit delete.
  - **ordering:** use fractional/lexicographic sort keys (e.g. LexoRank-style) for list position rather than contiguous integers, so reorders on two devices don't fight
  - derived data (velocity, iterations, list membership, Done groups) stays computed, never stored, so it can't diverge across devices
  - conflict policy: CloudKit's last-writer-wins per record is acceptable for Phase 1 fields
- **Active focus session** is app-wide state (one at a time), persisted in the model so it survives termination and, later, syncs.
- **Pomodoro settings** live in one `PomodoroSettings` value type (defaults 25 / 5 / 15 min, 4 focus blocks) passed to the timer engine. No durations are hard-coded anywhere else (views, notification text, previews). Phase 1 always uses the defaults; the later Settings screen stores the user's values (`@AppStorage` behind a small settings type, so it can move to `NSUbiquitousKeyValueStore` when sync ships).
- **Proposed model (SwiftData):**
  - `TaskItem` (shown to users as "Task") — fields from §3.1; `state`, `isFrozen`, `isFocusMode`, `sortIndex` (`Double`); due date as `dueDate: Date?` + `hasDueTime: Bool`; **`id: UUID`** with a default value (no unique constraint, per the CloudKit rules), used for row identity, focus and scrolling, because SwiftData's `persistentModelID` changes when a new model is first saved
  - `TaskStateChange` — task, from, to, changedAt. Created only through `TaskItem.transition(to:at:)`, which also updates the task's cached `state` (`private(set)`). The single source for task time (§6), velocity and Done grouping (§5.2)
  - `PomodoroSession` — task, startedAt, endedAt?, intervals (§7.3)
  - `PomodoroInterval` — session, kind, startedAt, endedAt?, plannedDuration, pausedAt?, totalPausedDuration, outcome? (§7.3)
  - Delete rules: every relationship from `TaskItem` to its children, and from `PomodoroSession` to its intervals, is `.cascade`.
  - `ChecklistItem` — task, title, isDone, sortIndex; **`id: UUID`** with a default value (no unique constraint), used for row identity and focus. To-dos are created in the editor's draft context and stay unsaved until Done, so their SwiftData ID is temporary for the whole editing session
  - `Comment` — task, text, createdAt
  - Iterations are **computed** from the week calendar plus state history, not stored. Velocity and Done groups are always derived (§5.2), so state flips can't corrupt them. Cache if performance needs it.
- **List membership** is derived from `state` + `isFrozen` + finish date vs. current iteration start (§3.3).
- **Rollover** runs on launch/foreground (§4).
- **Clock changes:** use timestamps in UTC; compute iteration boundaries in the current local time zone.
- **Timers survive app termination:** elapsed time for started tasks is always computed from timestamps, so nothing is lost. An open pomodoro session (no `endedAt`) is restored on relaunch from its intervals' timestamps.

---

## 12. Decisions log & open questions

### Decided (2026-11-27)
1. **No "paused" task state.** Paused is a pomodoro timer state only. Tasks are unstarted → started → finished.
2. **Unstart** sends a task to the **top** of Next; **Thaw** sends it to the **bottom** of Next.
3. **Later** is unprioritized, but drag to reorder is allowed.
4. **Starting is always explicit.** New tasks are never auto-started; starting from Next moves a task into Current.
5. **Initial velocity = 10** points per week.
6. **Pomodoro history is for the user only.** It doesn't affect velocity or total task time.
7. **"May be late" flag deferred.** Phase 1 shows a due-date indicator instead: approaching (orange) and past due (red).
8. **Freezing a started task** makes it unstarted (its time history is kept).
9. **Leading controls (UX review, 2026-11-27):** Current rows use a done checkbox (finish / un-finish); Next rows use a "Start" text pill at the row start with no circle. A three-state circle, a trailing Start pill and a ▶ circle were explored and rejected (▶ reads as media).
10. ~~**Notifications:** none in Phase 1.~~ *Superseded by decision 26* (local notifications for focus sessions are in Phase 1; the broader strategy is still later).

11. ~~**⊕ on Current** adds to the bottom of Next with an "Added to Next · Show" toast.~~ *Superseded by decision 64* (⊕ on Home adds an inline row at the top of Home's Next section).
12. **"Approaching"** = due today or tomorrow, based only on the due date (not the iteration).
13. **Focus color = indigo; due soon = orange.** No color has two meanings.
    - *Why indigo:* research links blue with a calm, "approach" state that helps creative and harder thinking tasks, while red helps simple detail tasks but signals danger and raises stress (Mehta & Zhu, *Science* 2009; follow-up work in *Frontiers in Psychology* 2016). Blue is already the action color, so the next-best choice is its cool neighbor, indigo. It keeps blue's calm without being mistaken for a button, and iOS itself shows an active Focus in purple. A pomodoro-red tomato would clash with `danger`.
    - *Why orange for due soon:* it's the natural warning step before red, so the date reads as gray → orange → red as it gets closer and then passes.
    - *Watch in testing:* indigo and blue can look alike at small sizes. The focus icon always appears with the indigo, and `systemPurple` is the fallback if they blur together.

14. **Long titles** wrap to 2 lines, then "…" (more at accessibility sizes); row controls align with the first title line.
15. **Editor layout:** every section header sits outside its card (uppercase, gray, detail right-aligned); self-labeling rows have no header.
16. **Editor status** is a 3-way segmented control (Not started / In progress / Finished) for jumping directly to any state; the old status circle + Finish button is removed.

17. **Description** (not "Notes") is previewed in the editor and edited on a full-height page pushed inside the editor sheet. Editor order: Title → Status → Estimate → Due date/Time → Focus (switch + Focus history) → Description → Checklist → Comments → History → Actions.

18. **Due date & time:** two rows with Add / compact chip / ⓧ; time optional and only after a date; no switch; no inline pickers. Defaults: today, next whole hour. Clearing the date clears the time.
19. **Focus card:** Focus mode switch and Focus history live together in their own card, separate from due date.
20. **Empty task editor:** Done is disabled until there's a title; the comment send button is disabled until text is typed; Status header reads "Not tracked yet"; Focus history is hidden while Focus mode is off.

21. **Focus timer is opened explicitly**, never by starting a task. **One focus session at a time.** Focus screen: equal-width Pause and Finish; ✕ top right.

22. **Opening the Focus timer:** a tappable **Focus capsule** in the row's meta line (idle: icon + "Focus"; running: pulsing dot + "Focus 2 of 4"). A separate focus icon button next to ⓘ was mocked and rejected (looked out of place, broke the row's right edge).

23. **Finish sound:** a short click with the haptic when a task is finished; respects the silent switch; Settings toggle. Exact sound chosen from the mockup's candidates.

24. **Pomodoro ring fills (0 → 100%)** as the session counts down, closing on completion, rather than emptying.

25. **Focus sessions survive backgrounding and app termination** (timestamp-based state).
26. **Local notifications for focus-session phase changes are in Phase 1**, each user-configurable (focus complete, break over, long break over; sound on/off). Permission asked on first focus session.
27. **iCloud sync is required before App Store release**; the SwiftData model is CloudKit-compatible from day one.
28. **Row meta line has no checklist count** (avoids clutter); progress is shown in the editor's Checklist header.

### Decided (2026-11-27, editor saving)
29. **The editor edits a draft.** Done saves, Cancel discards. Cancel or swipe-down with unsaved changes asks "Discard Changes?" (the one allowed confirmation prompt).
30. **Description page has only a back button**, no Done and no "Saved" indicator; its edits belong to the editor's draft. *(Replaces the autosave behavior in decision 17.)*
31. **Comments post immediately** as an exception to the draft, and can be deleted later.
32. **Status changes in the editor** are timestamped when the user changes the status; the list move and undo toast happen on Done.
33. **Cancel on a newly quick-added task** keeps the task (quick add already saved it) and discards only the editor changes. To remove it, use Delete task or swipe to delete. **Empty title: works exactly like Reminders.** If the editor is opened from a quick-add row whose title is still empty and then cancelled, the user returns to the empty row; if the title is still empty when the row loses focus, the task is discarded (§9.4). *(Verify against Reminders on device during implementation.)*

### Decided (2026-11-27, row actions)
34. **Swipes are Reminders-style.** Swipe left reveals Delete · Move to Later (Move to Next in Later) · Focus (Current focus tasks) · Edit; no swipe-right actions; full swipe off. Start, Finish and Reopen stay on the row's leading control only (§9.3).
35. **The long-press menu mirrors the swipe actions** (Edit Details… · Focus · Move · Delete), actions only, no preview.

### Decided (2026-11-28, adding items)
36. **Tasks and checklist items are added the same way, like Reminders:** an empty item is created with the cursor in it; Return creates the next one; an item that loses focus with an empty title is discarded.
37. **Comments are composed first and created on Send** (append-only log); never empty.
38. **Checklist rows are one shared component**, used in the editor and on the Focus screen, with swipe to delete in both. In the editor changes belong to the draft; on the Focus screen they save immediately.

### Decided (2026-11-28, data model)
39. **The task model type is `TaskItem`** (users still see "Task"). A model named `Task` would shadow Swift Concurrency's `Task` throughout the module, forcing `_Concurrency.Task { }` everywhere. Related types: `TaskState`, `TaskEstimate`, `TaskStateChange`, `ChecklistItem`, `Comment`, `PomodoroSession`, `PomodoroInterval`. State history is `TaskStateChange` rather than `StateChange`: more specific, and it leaves room for other state-change models later. Instances are named `task` / `tasks` in code.
40. **List position is `sortIndex: Double`** on `TaskItem` and `ChecklistItem`: a fractional key, so a move rewrites only the moved item. Rebalancing runs on demand when a gap is exhausted, never at launch.
41. **Due time is `dueDate: Date?` + `hasDueTime: Bool`.** Clearing the date clears the time; when `hasDueTime` is false, only the day of `dueDate` is meaningful.
42. **Pomodoro is modeled in two levels** (§7.3): `PomodoroSession` (one sitting, the active one has no `endedAt`) containing `PomodoroInterval`s (focus / short break / long break, with timestamps, pause state, planned duration and outcome). Cycle position and time remaining are derived by a testable timer engine, never stored. No UX change.
43. **Pomodoro lengths and focus blocks per cycle will be user settings** (later phase), with defaults 25 / 5 / 15 min and 4 blocks. Built now as a `PomodoroSettings` value passed to the timer engine. Length changes apply from the next interval; a cycle-count change applies from the next session.

### Decided (2026-11-28/29, brand & checklist)
44. **App icon:** closed indigo ring with a white check (round-2 option 1). Blue and green variants and the "two-tone finish" were considered. *Reviewed against green and confirmed 2026-12-25:* indigo is more distinctive on a home screen (a green check is the most common to-do symbol), and its calm suits a busy app. Green matches the velocity ring and the "finished" meaning, but the color rules (§8.2) apply inside the app, not to the icon.
45. **Checklist add button** reads **"Add to-do"** and is styled as a blue button (⊕ + label), not a text field.
46. **Launch screen:** background color + centered mark, light and dark (§9.10).

### Decided (2026-11-29, adaptive layout)
47. **Wide windows:** content in a centered column, max ~640 pt; ⊕ at the window's bottom-trailing corner; side menu stays slide-over in Phase 1.
48. **Short windows:** regular iPhones portrait-only in Phase 1; all screens still handle short heights (iPhone Duo); Focus gets a two-column short layout.
49. **Empty-state arrow** only when the window is ≤ ~640 pt wide and ≥ ~500 pt tall, at non-accessibility text sizes (measured sizes, not size classes).
50. **iPad out of Phase 1:** iPhone-only target; native iPad later, building on §9.11.

### Decided (2026-11-29, empty-state polish)
51. **Empty-state content and arrow fade in/out** (~0.25 s opacity) as lists become empty or get their first task, and when the arrow's visibility rule changes.
52. **The empty-state arrow is anchored to the ⊕ button** (tip at the button's top-leading corner); the illustration and text are centered independently.

53. **Empty-state placement:** centered on the whole screen at normal text sizes; directly below the title at accessibility sizes; the arrow hides if it would come within ~16 pt of the caption.

### Decided (2026-12-11, line breaks in titles)
54. **Titles never contain line breaks; a line break starts a new task** (like Reminders). Titles wrap while typing; wrapping is display only. *(Refines decision 36.)*
55. **Return never splits a title** *(revised 2026-12-12 after testing Reminders; the earlier split-at-cursor rule is dropped)*. With the cursor anywhere in the title, Return keeps it unchanged and creates one empty task directly below; on an empty row, Return ends adding and discards the row.
56. **Multi-line paste** creates one task per non-blank line; blank and whitespace-only lines are dropped (leading and trailing too), with no trailing empty row. Into an **empty row**, the first line fills the row and the rest go below. Into a **titled row**, the title is left unchanged and every line becomes a new task below it *(revised 2026-12-13: a device test showed text-editor splitting, "Foo 1" / "2" / "3 bar"; Reminders is inconsistent)*. A paste with at most one non-blank line is an ordinary paste: each run of line breaks becomes one space, a whitespace-only paste inserts nothing, and titles are trimmed on save *(2026-12-13)*. Focus goes to the last task created and the list scrolls to it.
57. **Placement:** from an unstarted row (Next, or Later), new tasks go directly below that row in the same list.
58. **From a started or finished row on Home**, new tasks go to the **top of Home's Next section** *(revised 2026-12-16, decision 65; previously the bottom of Next with a toast, and Return ended editing)*. Creating them as started tasks in Current was rejected: it breaks decision 4 and would track time the user never started.
59. **To-dos follow the same rules** in the editor's checklist, using the same paste function.
60. **Editor Title card:** Return ends editing; a multi-line paste is joined into one title with spaces (blank lines skipped, whitespace trimmed and collapsed). No tasks are created from inside the editor's draft. Reminders keeps only the first line, which silently loses text, so we don't copy it. Shake to undo restores the title as it was before the paste. *(A little unusual for users; observe in testing.)*

### Decided (2026-12-14, ending inline editing)
61. **A Done checkmark in the navigation bar ends inline editing** (`.confirmationAction`, as in Reminders; needed for VoiceOver and Switch Control). It shows from the moment editing begins, empty row included. List screens move to a `NavigationStack` with a standard bar (☰ leading). A floating corner button (no bar) and a "Done" bar above the keyboard were mocked and rejected: Apple uses the keyboard bar mainly where there's no Return key or no bar of its own. Escape on a hardware keyboard also ends editing.
62. **No tap-away to end editing** (Reminders doesn't have it). Removed from §9.4.
63. **A reorder drag ends editing when the row is dropped** *(revised 2026-12-16)*: native list reordering only reports the drop, and keeping its row-sliding animation matters more than freeing the screen during the drag. Ending at drag start (custom drag source) and blocking drags while editing were considered. Revisit if the keyboard gets in the way in testing. **Ordinary scrolling does not** end editing.

### Decided (2026-12-16, Home sections)
64. **⊕ on Home** creates the inline row at the **top of Home's Next section**, with no toast; **⊕ on the Next screen** still adds to the bottom. Home is for what's next now; the Next screen is for planning the backlog.
65. **Return or a multi-line paste in an In progress / Finished row** creates tasks at the top of Home's Next section, right below, instead of ending editing. New tasks thus jump ahead of planned work by default, like Unstart; one drag fixes it. Making Return end editing there was rejected (inconsistent with every other row).
66. **Home's Next section shows two iterations** (This week, Next week, §5.3 grouping) with "See all (N more)"; "This week is full" when there's no capacity left. A fixed count (5 tasks) was considered and rejected as too little for planning.
67. **Nothing leaves Home while editing:** shown rows stay, groups and the "See all" cut-off are recalculated when editing ends. *(Extended by decisions 94 and 95.)*
68. **Home empty states by section:** full-screen state only when there are no tasks at all (Finished tasks count; §9.9 fixed in rev. 45 to match); dashed "Nothing in progress" card; "Nothing up next." line; Finished hidden when empty.
69. **No dragging between sections:** reorder only within In progress and within Next; Finished rows aren't draggable; Start / Unstart move between them.

### Decided (2026-12-16, Home headers)
70. **Home's week groups are section titles** ("This week", "Next week · dates", same style as "In progress") with "x / y pts" (capacity bar replaced by the week strip, decision 71); there's no "Next" title above them (it only appears when Next is empty). A "Next" title over 17 pt group headers was mocked and rejected: the two levels were too close in size. Smaller gray uppercase group headers were the other option considered.

### Decided (2026-12-16, week strip)
71. **Week strip under every group header** (Home and Next screen): one segment per task in list order, width by points, red overdue / orange due soon / gray otherwise, spare capacity in the track color. Replaces the planned/capacity bar (nearly always full, read as progress, and used blue on a non-interactive element). A pip-per-point strip and a plain segmented strip were mocked; the colored one was chosen because it flags what's coming up at a glance. Animates with the list (keyed by task; shrink/grow between strips); VoiceOver reads a summary in the header.
72. **"See all (N more)" sits at the bottom right** of Home's Next sections. A top-right "See all" next to "This week" was rejected as confusing (it isn't about this week only). May be revisited.

### Decided (2026-12-16, velocity ring)
73. **The velocity ring keeps winding past 100%, with no cap**: one flat `Success` green ring, current lap drawn over a full circle, round leading end with a forward shadow from 100% on; center keeps counting; "N points over" plus a subtle "· 121%" after the days left. Rejected: a separate brighter ring drawn over the first (read as a second ring); a gradient along the stroke (too close to Apple's Activity rings, which the HIG says not to replicate); a two-lap cap (unnecessary with a flat color); "121% of your velocity" (the card already says velocity). Stopping at full was the other alternative. One-time celebration at 100%.

### Decided (2026-12-17, Start off screen)
74. **Starting a task never scrolls the view.** When the landing spot is off screen (Home with In progress scrolled away, or the Next screen), the row leaves upward and a **"Started · Undo"** toast confirms it; when it's visible, no toast. Rejected: scrolling to the task after it lands, and scrolling with it during the glide (both pull the user away when starting several tasks; the latter also moves screen and row at once). Taps on Start are ignored briefly while rows move. **To be checked with users:** whether this is disorienting.

### Decided (2026-12-17, undo and state history)
75. **Undo from a toast retracts the action:** the state-history entry it created is deleted and the task's position restored, so history and time totals stay clean (no seconds of fake work per mis-tap, no brief velocity bump from a mistaken Finish). Real changes (Unstart later, editor status) are always appended. Deletes only if the entry is still the task's latest, otherwise appends a reversing entry. Applies to Start, Finish, Unstart, Reopen, Freeze, Thaw. Rejected: appending a reversing entry for every undo (strict append-only but records mis-taps as work).

### Decided (2026-12-17, Unstart in the menu)
76. **"Move Back to Next" in the long-press menu of In progress rows** (Unstart): a faster route than opening the editor; top of Next, undo toast "Moved to Next · Undo"; VoiceOver custom action. Swipes unchanged; Finished rows unchanged.

### Decided (2026-12-17, cross-section drop)
77. **A drag into another Home section opens no gap, and the row glides back when released, with no haptic** (§9.3). *(Revised 2026-12-30. Before, the gap could open in the other section, so the drop was rejected with a bounce-back and a `.warning` haptic.)* *Why:* with no gap, nothing suggests the drop will work, so gliding back is enough. Dragging between the two weeks is still allowed.

### Decided (2026-12-17, new-task row)
78. **The new-task editing row shows the estimate pips (default Quick) from the start**, like any other row.

### Decided (2026-12-18, card radius)
79. **Card corner radius 26 pt, continuous** (was ~16 pt), to match iOS 26+ `List`'s inset-grouped clipping so Home's List sections and hand-drawn cards share one corner size. Platform-driven; re-measure on future iOS. `ConcentricRectangle` was tried and didn't help (square inner corners). The velocity card moves to 26 too (rev. 47): it's a row in the same `List`; to be confirmed by measuring when HOME-02 is built.

### Decided (2026-12-23, design review)
80. **Task time stays elapsed time, with no pause.** Un-start stops the clock. A **"Show elapsed time"** setting (default on; called "Show time spent" until 2026-12-30) hides time in the UI; it's still recorded. A tap-to-pause clock was proposed and rejected. *(Gather feedback in testing.)*
81. **Velocity goes back to the initial default after 3 idle iterations in a row** (zero points each); configurable later.
82. **A task bigger than velocity takes a whole iteration by itself;** later tasks move on to the next one.
83. **Group headers show planned points only** ("2 pts"), and Home's first group is **"Up next this week"**. Replaces "x / y pts" (updates decision 70).
84. **Tapping the estimate pips opens a menu** to change the estimate without the editor.
85. **Due reminders come after Phase 1.**

### Decided (2026-12-23, screen titles)
86. **Screen titles and subtitles use the iOS defaults:** a system large title (bold) with a subtitle, both collapsing into the navigation bar on scroll, on every page opened from the side menu. *Why:* the user always sees which list they're in, and Dynamic Type, VoiceOver and the scroll animation come for free. Section titles and the velocity card keep the heavy weight. Rejected: a heavy large title (needs custom bar styling, which has been unreliable on iOS 26); a title that stays in the content (nothing names the screen once scrolled); a small inline title only (loses the strong page header).

### Decided (2026-12-23, Settings)
87. **Switches in Settings are blue** (`action`), since green means finished. The editor's Focus mode switch stays indigo (`focus`), as mocked.
88. **Settings only expose values the app already uses.** Behavior ships with its default; a setting that isn't straightforward to add moves out of Phase 1. The Phase 1 list itself is still to be decided.

### Decided (2026-12-23, reopening)
89. **Finished stays below In progress, and reopened tasks go to the bottom of In progress.** Reviewed before building and confirmed. *Why:* Current is about active work, and the velocity ring already shows progress at the top; the user sets the order, so the app doesn't claim a reopened task is the most important; it matches Start (anything entering In progress joins at the bottom); and the landing spot is right above Finished, so the move is easy to see. Considered: Finished above In progress; the top of In progress; the task's old position (the list has usually changed since).

### Decided (2026-12-23, estimate menu)
90. **Estimate menu items are text with points ("Quick · 1 pt") plus a dots image.** *Why:* tested on iOS 27.2 (ROW-02 spike): iOS hides menu images at large accessibility sizes and VoiceOver ignores a custom label on an item, so the points must be in the text. Dots may drop at large sizes. Rejected: dots with names only (no points at large sizes or in VoiceOver); text only (loses the visual link to the row's pips).

### Decided (2026-12-23, finishing)
91. **Finished rows move to Finished by themselves after a short delay** (2.5 s for now). Replaces "stay in place until the user leaves the screen". *Why:* the user sees where the task went, In progress only shows active work, it matches Start's glide, and people know it from Reminders. The delay restarts with each finish and holds during scrolling and editing, so rows rarely move under the user's finger. *(Revised 2026-12-24: resting touches and open menus don't hold it, because `List` doesn't report them. Revised 2026-12-30: dragging another task does hold it, and a waiting row can't be dragged.)* Rejected: waiting until the user leaves (the later move is unexplained); moving immediately (no time to correct a mis-tap); a toast after every finish (tiring).

### Decided (2026-12-25, to-dos)
92. **Checking a to-do gives a light haptic with no sound**, both ways (check and uncheck), in the editor and on the Focus screen. *Why:* the finish sound stays the reward for a whole task, focus sessions stay quiet, and the tap still gets a response. Rejected: the same sound as finishing (several pops before the real finish would weaken it).

### Decided (2026-12-28, finishing from Focus)
98. **Finish on the Focus screen closes it immediately, and Home is already updated** (§7.1). *Why:* Finish is both an action and a dismissal, so the app should respond at once and never show the task as unfinished afterwards. *Rejected:* the row appearing unchecked and then checking itself (reads as a bug); a short confirmation on the Finish button before closing (delays the response); the ring animating after Home appears (Home should already be up to date).

### Decided (2026-12-28, week strip)
99. **This week's strip shows the whole week:** finished (green), in progress (teal), up next, spare (§5.3 item 6). *Why:* with 9 points up next and a velocity of 18, nothing on Home showed how the week adds up. *(Extends decision 71.)* Teal because green then means only "finished", and it reads as a step: tap the blue Start button, the segment turns teal, finish and it turns green. *Rejected:* a "full" label or a "planned" line in the velocity card (confusing); a second color in the ring; dim green (reads as reversed, and flips between light and dark mode), pale green (brighter than finished in dark mode) and a green outline (too thin to read); a wider gap between the parts.
100. **On the first finish of the week, the Finished header opens before the row moves** (§8.5). *Why:* when both happened at once, the task seemed to turn into the header. *(Updated 2026-12-29: the row fades in place while the header moves up over it, instead of gliding down behind a still header. It uses only what `List` offers, takes ~0.6 s in all, and still shows where the task went.)*
101. **The ring keeps its shadow at exactly 100%** (§5.4, unchanged). *Why:* the ring should behave the same way from 100% on; an exception for one value would be inconsistent and harder to build.

### Decided (2026-12-28, design review)
102. **The Focus screen's button says "Finish task", not "Finish"** (§7.2). *Why:* the screen also has a timer, and the tap finishes the task and closes the screen at once (decision 98), so the label should say what is being finished. Other places keep "Finish".

### Decided (2026-12-29, add button)
103. **The ⊕ add button is 48 pt, down from 58 pt** (§9.3). *Why:* it matches the button in Apple Reminders (measured from a screenshot: 144 px at 3×), which quick add is modeled on, and it covers less of the list. Its color and glow stay the same.
104. **The ⊕ sits 28 pt from the screen's right and bottom edges, and lists end 12 pt above it** (§9.3). It was 16 pt inside the safe area (about 50 pt from the bottom), with an 8 pt gap. *Why:* it matches Apple Reminders (measured from screenshots) and, being lower, covers less of the list.
105. **The row being edited always stays fully visible, 12 pt above the keyboard or the ⊕** (§9.4). *Why:* on long lists, a new row's size dots were hidden behind the suggestion bar, and with a hardware keyboard the ⊕ covered its ⓘ. The spec only said the list scrolls to the row, not how far.

### Decided (2026-12-30, moving without dragging)
106. **Rows have "Move Up", "Move Down" and "Move to Top" accessibility actions** (§10). *Why:* ordering tasks is the core of the app and must not depend on dragging. Each move says where the task landed, because without that VoiceOver users have to search the list to find it. *Rejected:* "Move to Bottom" (unclear on Home, which shows only part of Next, and "Move to Later" already covers putting a task off; revisit if testers ask).

### Decided (2026-12-30, backlog review)
107. **"To-dos", not "Checklist"**, everywhere the user reads it (§7.2, §9.5): editor header, Focus tab, and the "Add to-do" button. *Why:* the button already said it, and one thing should have one name. The code keeps `ChecklistItem`.
108. **In a comment, Return adds a line and only the send button posts** (§9.5 item 8). Done posts an unsent comment; Cancel counts it as an unsaved change.
109. **Closing the Focus screen keeps the session running** (§7.1). "End session" stops it. *Why:* people close the screen to look at something else and shouldn't lose their session.
110. **No summed task time per week**, in Done or in Stats (§9.3, §9.6). *Why:* several tasks run at once and nights count, so a week could show more hours than it has. A single task's own time stays.
111. **Later, Done, the undo message, swipe actions, long-press menu, task history and the two empty-list pictures are approved** (mockups, last section of the PDF). iOS draws the swipe buttons and the menu, so its shape and size win.
112. **Breaks start automatically, focus waits for a tap, and Settings has a switch for each** (§7.4). *Why:* other timers disagree on this and most offer a choice; people who dislike automatic changes mostly dislike work starting without them. Even when fully automatic, the timer waits after a long break. *Rejected:* one switch for both (the two moments bother different people).
113. **PENDING: which settings ship in 1.0** (§9.8). Reopened 2026-12-30 for a proper review, with a decision on each. *Proposed:* appearance, sounds, show elapsed time, Focus alerts, the week (read only) and the version; focus lengths and velocity reset later. The name "Show elapsed time" (was "Show time spent", changed because it includes nights and breaks) is part of that review.
114. **Stats has three sections: your weeks, how long tasks take, focus time** (§9.6). *Why:* each helps with planning. The ranking of tasks by time spent was dropped: elapsed time isn't hours of work, and a ranking gives nothing to act on.
115. **A task row is one VoiceOver element; double-tap does the row's main action** (§10). *Why:* people hear each task and each action once, and it works the way Apple Reminders does. A mistaken finish is easy to undo: double-tap again, and nothing moves on a timer with VoiceOver on. *Rejected:* a separate button for Finish or Start (twice the swipes, and actions offered twice).
116. **When two devices each have a running focus session, the one started last keeps running, and completed blocks in the older one still count** (§7.1). If both devices changed the same block, the last change to sync wins. *Why:* each device can work it out from the start times alone, so both reach the same answer, and nobody loses focus time they really did. *Accepted:* if both sessions really overlapped, both count; and a block ended on one device but finished on an offline one may be saved as ended. Both are rare. *Rejected:* letting "completed" always win (needs an extra saved record, for very little).
117. **Un-finishing a task during the wait restarts the wait for the other finished rows,** as finishing one already does (§8.5). *Why:* in a recording of S32, the other rows left about 0.1 s after a task was un-finished. The list jumped right after a tap, which felt jarring and could lead to tapping the wrong task.
118. **Finished rows are edited like any other row, and ⓘ takes the place of the points while editing** (§9.3). *Why:* people may come back to a finished task to look up its description, comments or to-dos, and swipe and long press are both hidden. *Rejected:* points and ⓘ side by side (too cluttered); a tap that opens the details (rows would work in two ways). We don't match Reminders here: it keeps the same row design for finished items and shows when each was completed. Looking into finished tasks is probably rare, so this is something to watch in user testing (below).
119. **Buttons on the line under a task's title are about 30 pt tall, and the pips' area is 43 pt wide on every row** (§7.1, §9.3; was "at least 44 pt"). *Why:* 44 pt doesn't fit between the title and the bottom of the row. On the phone, the maintainer missed 1 of 10 quick changes with the thumb (with an area 53 pt wide). *Rejected:* rows 14 pt taller (about two fewer tasks on a screen); covering part of the title (opens the menu when people want to edit); a wider area when nothing follows the pips (it would change from row to row, and people can't see why). *If a quick change for the due date is ever added,* look at the row height again first: that could put three small buttons side by side.

### Decided (2026-12-28, reflow)
93. **Dropping into a full week:** at the bottom, the task goes to the top of the next week; at the top or in the middle, it takes that spot and the tasks behind it reflow. No message in either case (§8.5).
94. **Reflow and updates wait until editing ends:** week totals, strips, group boundaries and "See all" change together, once. *(Revises decision 67, where header totals updated live.)*
95. **Reflow doesn't remove tasks from Home while the user is on it.** The two-week cut-off is applied on launch, on returning to the app and on returning to Home (§9.1). Finished rows keep their own timing (decision 91).
96. **Gaps are left alone.** The app never pulls a smaller task forward to fill a week; the user owns the order. *Why:* people re-plan several times a week as things come up, get missed or are forgotten, so they fill gaps themselves, and unexpected work often will too.
97. **No alert when an overdue or due-soon task is pushed to a later week,** for now. Any alert belongs to the notifications plan.

**Reflow test cases** (velocity 18, 9 points already in Current, so This week holds 9). Next week also contains four other tasks of 3, 1, 3 and 3 points (= 10).

| Step | This week | Next week |
|---|---|---|
| Start | A3, B2, C1, D1, E1, F1 = **9** | the four = **10** |
| Add G (4) at the top | G, A, B = **9** | C, D, E, F + 10 = **14** |
| Drag F to the top | F, G, A = **8** (gap of 1: B doesn't fit) | B, C, D, E + 10 = **15** |
| Drag E to second | F, E, G, A = **9** | B, C, D + 10 = **14** |
| From there, drop D at the **bottom** of This week | unchanged = **9** | D, B, C + 10 = **14** |
| Or instead, drop D at the **top** of This week | D, F, E, G = **7** | A, B, C + 10 = **16** |

### Still open
- **Reflow (decisions 93–97), watch in testing:** do people notice when an overdue or due-soon task is pushed to a later week, especially once it's past Next week and only reachable through "See all"? When sizing tasks quickly, does the next row jump away from the finger as a week boundary moves?
- **To-do feedback (decision 92):** revisit once to-dos are in the app. If the haptic alone feels flat, try a much softer, shorter tick, clearly quieter than the finish sound.
- **Finish delay (decision 91):** 2.5 s for now. On a device, 1.5 s felt too quick; 2.5 and 3 both worked. Confirm in everyday use and user testing: go up to 3 if rows leave before a mis-tap can be corrected. If the move itself feels abrupt, slow the glide before adding delay.
- **Finished row moving while a menu is open (decision 91):** check on a device. It's fine if the menu stays open and acts on the right task. If the menu closes, jumps or flickers, look for a way to hold the move until it closes.
- **Where started and reopened tasks land (decision 89):** watch in user testing whether people drag a task up right after starting or reopening it. If most do, switch both to the top of In progress.
- **Week strip colors (decision 99):** watch whether the number of colors is distracting. If it is, make the segments still up next gray and move due status to small dots. Also check that teal isn't mistaken for the blue of something tappable, and that people notice the merge.
- **What the week strip covers (decision 99):** the strip shows the whole week, but the header above it says "Up next this week" and "9 pts". Watch whether people expect the strip to show only those 9 points. Ask them what the green and teal parts mean before explaining.
- **Green and teal for color-blind users (decision 99):** in a simulation, the two stay clearly different for red-green color blindness but look close for the rarer blue-yellow type. Finished always comes first, with a gap before in progress, so color isn't the only cue. Check with color-blind testers if possible.
- **Week strip relies on color for overdue / due soon:** red and gray are almost equally bright, so color-blind users may miss it before reaching the row. Idea: make those segments taller. No change for now.
- **Elapsed time (decision 80):** check in testing whether people understand it as time since starting, and whether they un-start tasks.
- **Estimate menu discoverability:** do people find it by tapping the pips?
- **Tap areas under the title (decision 119), watch in user testing:** do people miss the pips and start editing the title instead? Once Focus is built, do they open the Focus screen when they want the size menu? If so, try taller rows.
- **Home when only Finished has tasks** (proposed in §9.9): "Nothing in progress." line, Finished expanded, "Nothing up next." Confirm, or decide whether this should become a celebratory "all done" state (see Home empty-state choices).
- **Start without scrolling (decision 74):** gather feedback in testing on whether tasks leaving the screen on Start is disorienting.
- **Finished rows (decision 118), watch in user testing:** do people go back to finished tasks, and what for? Do they find the details (by tapping the title, swiping or a long press)? Do they miss anything on the row, such as when the task was finished, which Reminders shows?
- **Focus timer defaults (decision 112):** watch whether testers forget to start the next block, or want to keep working when a break starts.
- **Stats (decision 114):** ask testers which section they use, and whether "typical time" changes how they size tasks.
- **Focus capsule discoverability:** do testers find the capsule unprompted? The swipe and long-press Focus actions (§9.3) are fallbacks. If that's not enough, candidates: a one-time hint the first time a focus task lands in Current; a note under the editor's Focus mode switch.
- **Gamification** beyond the velocity ring and finish animation.
- **Deleting to-dos visibly:** build the editor as a grouped `Form`/`List` (native swipe-to-delete and reordering) and add an **Edit** button in the header (red ⊖ + drag handles)? *(Proposed.)*
- **Home empty states** (mocked): brand new (no velocity card, illustration + "Let's get moving"), first week ("Your first week" velocity card), planned-but-nothing-started (dashed prompt). Ring or cards illustration for brand new? Add an "all done" state?
