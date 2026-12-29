# Velocity films: direction for Video chat

**From:** Marketing · **Version 9** · December 28, 2026 · App behavior checked by Design against SPEC.md rev. 65
**Replaces:** version 8 and every earlier direction file
**Working from:** the cut 8 films, Maya A (the date) and Dana
**What to change:** section 0 lists everything. The rest of the file is the full reference, already updated.

## 0. What changes in cut 9

**This cut fixes spacing only, in both films.** There's too much empty space above the captions, and the captions sit almost on top of the phone. Design has reviewed this and agrees. **Story, timing, words, music and sound stay the same.**

The cause was Marketing's rule about keeping captions inside the middle 1080×1350. That rule is gone. These films are made for GitHub, and maybe Reddit later. Make one version of each.

**1. Captions and the phone, every captioned scene**

| At 1080×1920 | Cut 8 | Cut 9 |
|---|---|---|
| Top of the frame to the top of the caption | 305 to 385 px | **96 px** |
| Last caption line to the top of the phone | 10 to 30 px | **64 px** |
| Top of the phone, one-line caption | About 460 px | **About 220 px** |
| Top of the phone, two lines, or a time label and one line | About 460 px | **About 290 px** |

- **How to measure:** the 96 px is from the top of the capital letters. The 64 px is from the baseline of the last line. Tails on letters like "y" and "g" don't count.
- **A time label counts as a caption,** even on its own, like "Tuesday, 5:50 PM."
- **If 96 and 64 can't both work, 64 wins.** In Dana's film, "Velocity knows how much I finish in a week" (two lines) becomes "Ella comes first." (one line). The phone stays at the two-line height, and the shorter caption sits 64 px above it.
- **Captions stay lined up with the frame,** 67 px from the left. Don't line them up with the phone.
- **Fill the space at the bottom** by showing more of the app, making the phone slightly larger, or both.
- **Keep at least 60 px on each side of the phone** whenever its whole width is showing. Dana's Tuesday, 5:50 PM scene has about 50 px now, so that phone gets slightly smaller.

**2. When the phone moves and when it stays**

- **Whole phone visible and no caption:** center it vertically. This covers the start of Maya's paste scene (8.7) and her Focus screen after the jump to 11:26 PM (about 48), which sits low now.
- **A caption fades out, or the same screen continues from the scene before:** the phone stays where it is. This covers Dana typing the board deck (8.5) and Maya's paused timer (43 to 47).
- **Maya's paused timer:** the top edge of the phone stays in the frame while Sam's message is showing.
- **Two places need a change of height. Do it inside a camera move that's already there, before the caption appears:**
  - Dana, about 11 to 12: the pull-back after she types. The phone goes from the one-line height to the two-line height.
  - Maya, about 49.5: the pull-back to Home. The phone lands at the one-line height for "Wednesday, 11:26 PM."

**3. Close views that are jammed against the top edge**

- **Dana's list, about 15 to 16 and about 25:** the first row is cut off at the top. Leave clear space above it, or start the view on the "Next week" header. At 15 to 16, the four tasks that moved must still be in view. At 25, "Gym: leg day" must be.
- **Both Focus screens, Dana about 46 to 48 and Maya about 48.5 to 49:** the close button is cut off at the top. Show all of it with clear space above. Keep the whole checklist in view.
- **Maya's task details, about 21:** the "Due date" row is cut in half while she types the to-do. Start the view between rows.

**4. End cards, both films:** the text starts 93 px from the left. Move everything on the card to **67 px,** to match the captions. The words don't change.

**5. Leave these alone:** the message scenes and "[applause]."

**Check before you send:** moving the phone changes what shows at the bottom. At the end of each film (Dana Thursday 4:35 PM, Maya Friday 3:40 PM), **the ring and the week bar must be in the frame together.** If a spacing rule makes that impossible anywhere, tell Marketing and don't choose for yourself.

## 1. How we work

- **All direction comes from Marketing, in this file.** Feedback from the product owner and Design chat reaches you here, already combined.
- **You don't need to track SPEC.md.** If the app changes, Marketing updates this file and lists what changed at the end.
- **If a behavior isn't covered, ask Marketing.** Don't invent it.
- **Send every cut to Marketing** through the product owner.

## 2. The idea

Not everything fits, something gets bumped, and what you decide in that moment is what matters. Each film has four steps: **plan, promise, work, kept.**

- **Maya** is a college junior with five courses and a job. She's exhausted. Planning gives her a way through.
- **Dana** runs a department and has two kids. She's just as exhausted, but knows not everything fits. Prioritizing makes room for her family.

She does the work and gets the credit. Velocity shows her what fits.

## 3. Look and sound

- **Show the whole phone** in a simple outline: status bar, navigation bar, list and + button. The status bar clock matches the scene.
- **Open each app scene on the whole phone for about a second, then push in slowly.** Anything the viewer must read happens in the close view. No cuts inside a scene, except the time cut in Maya's sizing scene.
- **Captions sit outside the phone,** never over the app.
- **Notifications drop from the top edge** and slide back up. Robert's is plain and cool. Ben's is warm, with his avatar.
- **Conversations** are full screen. Typing dots must not overlap the bubble above them.
- **No voice.** The films must work with the sound off.
- **Format:** 1080×1920, 30 fps, about 60 seconds (Maya 63, Dana 61.5). Captions start 96 px from the top and 67 px from the left, with 64 px between the last line and the phone (section 0). Social versions come after 1.0 as separate exports, with their own layout.

## 4. How the app behaves

**Everything inside the phone is real app behavior. Emotion comes from the camera, pauses, captions and sound.** If something is too quick to follow, hold before and after it.

**When the week is recalculated**

- It happens once, all together, in one quick spring: rows, headers, totals and bars.
- **Tasks don't fly from one week to the other.** They keep their order. The "Next week" header slides up or down the list and settles above the first task that no longer fits, while the rows shift together to make room.
- Keep the "Next week" header on screen whenever tasks change weeks. It shows viewers where they went.
- Totals switch straight to the new number. They never count through the ones in between.
- In the bars, a moved task's segment shrinks away in one while it grows in the other.
- The list never scrolls by itself. She scrolls it, or our camera moves outside the phone.

**While she's typing a task,** nothing around that row changes. Totals, bars and weeks update once, when she taps ✓.

**While she's dragging,** the row lifts and a gap opens, but no totals or bars change. They update once, on the drop.

**When she finishes a task on Home**

- Right away: the check lands, the finish sound plays, the ring's stroke animates, and its number and "points to go" switch to the new value.
- About 2.5 seconds later: the row moves into Finished, and only then do the In progress and Finished counts change. If Finished is closed, the row fades into its header.
- Finishing another task restarts the 2.5 seconds, so the rows move together.
- **On the first finish of the week,** there's no Finished section yet. After the 2.5 seconds, its header opens first (about 0.25 seconds, with no count). Then the header stays still while the task slides down behind it, and the counts change. None of the task's text ever shows over the header. The gap closes last.
- If a scene ends first, the counts don't change in that scene. In the next one, the tasks are already in Finished.

**When In progress is empty,** it shows a dashed card: "Nothing in progress. Tap Start on a task below." It appears once the last row has moved. No scene should reach it, so cut before that (see the timing notes for each film).

**When she starts a task,** the row joins In progress at the bottom.

**When she finishes a task on the Focus screen**

- The green button says "Finish task," with a checkmark.
- The sound plays on the tap and the screen closes at once.
- Home appears with the row already checked and the ring at its new value. Neither animates.
- The counts still wait for the row to move, about 2.5 seconds after the tap.

**The bar under "Up next this week"** shows her whole week. Its full width is her velocity. From left to right:

| Piece | Color |
|---|---|
| Finished | Green, one solid piece |
| In progress | Teal, one solid piece |
| Up next, one piece per task in list order | Red if overdue, orange if due today or tomorrow, gray otherwise |
| Free space | Dark |

- **Starting a task:** its piece slides left, turns teal and merges with the other teal.
- **Finishing a task on Home:** the green grows over the teal, at the same moment as the ring. It doesn't wait for the row to move.
- **Finishing on the Focus screen:** the bar is already updated when Home appears, like the ring.
- Starting or finishing a task takes about 0.6 seconds. Copy Week-Bar-Prototype.html.
- When tasks move between weeks, both bars use the same quick spring as the rows.
- While she's typing or dragging, the bar doesn't change until she taps ✓ or drops the task.
- The "9 pts" beside the header still counts only the tasks under it. When "This week is full" shows, there are no points beside the header at all, not "0 pts" (Dana on Thursday, Maya on Friday).

**The bar under "Next week"** hasn't changed: one piece per task, then free space.

**Never add:** the gray highlight on key rows, the dimming around them, the glow on the bar, and segments coloring one at a time.

**Due dates change as the week goes on.** Rows say "Today" or "Tomorrow" when that's true, and the bars use the same colors. Once a task is checked off, its row no longer shows a due date. The exact labels are in sections 5 and 6.

**Rows show no elapsed times.**

**Still being decided in the app:** how a row travels when a task is **started, finished or reopened.** It glides for now, but it may become a fade. This includes Maya starting the lab report. It doesn't affect tasks moving between weeks, which stays as movement. Animate the glide, and build it so it can be swapped for a fade without re-timing the scene. The 2.5-second wait and the totals stay the same either way.

**Font:** the stand-in font is fine for this cut. Keep text sizes, weights and line breaks as close to the app's as you can, and tell us which font you used.

## 5. Maya, version A, about 63 s

Velocity 14. Week of Apr 18–24, 2027.

| Time | On screen | Line |
|---|---|---|
| 0–5.2 | **Sunday, 11:48 PM.** **Sam asks** (see The messages, below). Maya's typing dots show for about 1.3 seconds, then stop. **She doesn't answer.** Hold on the silence for about 0.9 seconds. | (none) |
| 5.2–8.7 | Her "Due" list, inside the same phone outline. Eight assignments appear, and she copies them. | It's Sunday night, and everything is due. |
| 8.7–10.7 | Velocity. She taps +, pastes, and eight tasks land. The total stays at 2 pts until she taps ✓, then goes to 10. | (none) |
| 10.7–16.2 | She sizes the first two tasks using the menu: bio exam Long, lab report Medium. "Clean the apartment" moves to next week, and the "Next week" header fades in for the first time. Hold about 1 second on that move. Then a clear time cut to all eight sized, held for about 1.5 seconds. Keep both menus at their current speed. | Velocity knows how much I finish in a week. |
| 16.2–22.2 | Details for "Study for bio exam." Start close on the title. She sets the due date to Thu, Apr 22, closes the calendar by tapping the empty middle of the "ESTIMATE" line, turns on Focus mode, and adds "Redo the practice quiz." Done. Then a clear time cut. | (none) |
| 22.2–25.2 | Home, with the clock at 11:57 PM. She has set all five due dates, and the bar colors are in place. Hold. | So this is my week. |
| 25.2–29.2 | She drags "Write up lab report" to the top. The list is scrolled so In progress is in view, and she taps Start. The row glides in below "Swap Saturday shift." In the week bar, its red piece turns teal. It's already next to the teal, so it barely slides. No message appears. | I've got this. |
| 29.2–32.2 | **Sunday, 11:59 PM.** Sam's follow-up is already there. **Maya promises.** | (none) |
| 32.2–38 | **Monday, 7:30 AM.** Focus screen, lab report. She taps "Finish task." Home appears with the ring at 3. The Finished header opens, and the lab report slides into it. | One thing at a time. |
| 38–41 | **Monday, 10:35 PM.** Home. She checks off Stats problem set 6, Read history ch. 7–8 and Swap Saturday shift. | (line stays) |
| 41–49.5 | **Wednesday, 11:20 PM.** Focus screen, bio exam. **Pause.** Silence for a full second. Then **Sam's message** drops from the top, softly. Hold until it can be read. **Resume.** The message slides away by itself after that, not before. **Clear time cut to 11:26 PM,** with 0:45 left on the timer. She ticks the last to-do and taps "Finish task." | (line fades out at Pause) |
| 49.5–51.5 | **Wednesday, 11:26 PM.** Home appears with the ring at 12. | (none) |
| 51.5–55 | **Friday, 3:40 PM.** She checks off Econ reading response on Home. The ring closes with its small pop, and the week bar turns completely green. "Velocity reached! 1 day left." | (none) |
| 55–59 | **Friday, 6:12 PM.** **She shows up.** | (none) |
| 59–63 | End card | Do great work. Know when you're done. |

**The messages**

| Time | Messages |
|---|---|
| **0–5.2** · Sunday, 11:48 PM | Sam: "so, friday?" *typing, stops, typing* "like, a date?" Maya: *typing, stops* |
| **29.2–32.2** · Sunday, 11:59 PM | Sam, sent at 11:52: "no pressure" / Maya: "it's a date" |
| **Paused** · Wednesday, 11:20 PM | Sam: "is it friday yet?" |
| **55–59** · Friday, 6:12 PM | Sam: "i'm outside. sorry, i'm early" / Maya: "i'm ready" |

- **How Sam sounds:** nervous, a little excited, and not sure Maya will make time. The typing dots carry it: they start, stop and start again before "like, a date?"
- **Everything is lowercase, with real punctuation.** Question marks stay.
- **Never say or show whether Sam is a man or a woman.**
- **Maya's captions stay about her.** Her week is something she handles for herself, and Friday is how it ends.
- Earlier messages stay visible above the new ones, dimmed, as they are now.

**Pasted in this order:** Study for bio exam (4) · Write up lab report (3) · Stats problem set 6 (2) · Read history ch. 7–8 (2) · Econ reading response (2) · History essay outline (3) · Group project slides (3) · Stats problem set 7 (2). Each arrives as Quick, 1 point. "Clean the apartment" (2) is already in the list, and "Swap Saturday shift" (1) is In progress.

**Due dates from 22.2 s:** exam Apr 22 · lab report overdue Apr 16 · problem set 6 tomorrow · history tomorrow · econ Apr 23

**Due labels in the later scenes**

| Day | Rows show |
|---|---|
| Monday | Problem set 6 and history "Today" (orange) · exam "Apr 22" · econ "Apr 23" |
| Wednesday | Exam "Tomorrow" (orange) · econ "Apr 23" |
| Friday | Econ "Today" (orange) |

**Totals while planning**

| Moment | Up next this week | Next week |
|---|---|---|
| Pasted, after ✓ | 10 | No tasks, so no header |
| Exam sized Long | 13 | No tasks, so no header |
| Lab report sized Medium | 13 | 2. The header fades in |
| All eight sized | 13: exam, lab report, problem set 6, history, econ | 10: essay, slides, problem set 7, apartment |
| Lab report dragged to the top | 13 | 10 |
| Lab report started | 10 | 10 |

**Home in each later scene.** Next week stays at 10.

| When | Ring | In progress | Finished | Up next this week |
|---|---|---|---|---|
| Mon 7:30 AM, as Home appears | Already 3 | 2 tasks · 4 pts, then 1 · 1 when the row moves | Not shown, then 1 task · 3 pts | 10 |
| Mon 10:35 PM, on arrival | 3 → 5 → 7 → 8 | 3 tasks · 5 pts | 1 task · 3 pts | 6 |
| Wed 11:26 PM, as Home appears | Already 12 | 1 task · 4 pts | 4 tasks · 8 pts. Cut before the row moves | 2 |
| Fri 3:40 PM, on arrival | 12 → 14 | 1 task · 2 pts | 5 tasks · 12 pts. Cut before the row moves | "This week is full" |

**The "Up next this week" bar, in points.** Every row adds up to 14.

| Moment | Green | Teal | Up next | Free |
|---|---|---|---|---|
| Home opens | 0 | 1 | 2 | 11 |
| Pasted, after ✓ | 0 | 1 | 10 | 3 |
| Exam sized, and every step until she taps Start | 0 | 1 | 13 | 0 |
| Lab report started | 0 | 4 | 10 | 0 |
| Mon 7:30 AM, as Home appears | 3 | 1 | 10 | 0 |
| Mon 10:35 PM, on arrival | 3 | 5 | 6 | 0 |
| After problem set 6, history, shift | 5, 7, 8 | 3, 1, 0 | 6 | 0 |
| Wed 11:26 PM, as Home appears | 12 | 0 | 2 | 0 |
| Fri 3:40 PM, on arrival | 12 | 2 | 0 | 0 |
| Econ finished | **14** | 0 | 0 | 0 |

**Timing of each finish**

| Scene | Tap | What follows |
|---|---|---|
| Lab report, 32.2–38 | 34.5 | The Finished header opens at 37, and the row lands at about 37.75 |
| Three tasks, 38–41 | Last tap after 38.5, with no more than 2.5 seconds between taps | Cut before the rows move |
| Bio exam, 41–51.5 | 49.2, no earlier | Home for about 2 seconds, then cut at 51.5, before the row moves |
| Econ reading, 51.5–55 | 52.7, no earlier | The ring closes and the bar turns green. Cut at 55, before the row moves |

**Checklists.** Lab report: Clean up the data · Make the graphs · Write the discussion. Bio exam: Review lecture 9 · Diagram the cell cycle · Make flash cards · Redo the practice quiz.

**The moment that matters:** Pause, Sam's message, Resume, and the last 45 seconds. She nearly stops, and she keeps going. No caption, and she doesn't reply. Her answer is getting back to work. While Sam's message is showing, the Focus screen doesn't react: the timer stays dimmed and frozen, with "Paused" under the time and "Resume" on the button.

## 6. Dana, about 61.5 s

Velocity 18. Week of Apr 18–24, 2027.

| Time | On screen | Line |
|---|---|---|
| 0–3.5 | **Tuesday, 4:01 PM.** Ben: "Ella's recital is Thursday, 5:30." "She keeps asking if Mom's coming" | (none) |
| 3.5–8.5 | Home, her full week. Hold on the whole screen: 6 finished, 3 in progress, 9 up next, and a full bar. Then show Ella's two tasks, then Robert's notification: "Can you own the board deck? Need it Friday." | My week was already full. |
| 8.5–12 | She adds "Build the board deck" and picks Long. Totals don't change yet. | (none) |
| 12–16.5 | She taps ✓. The "Next week" header slides up past four tasks at once: Priya, camp, form and costume. Start wide enough to show both headers and all four tasks. Hold on both totals: 9 stays, 10 becomes 14. Then push in on the next week bar, where red and orange are sitting. Both are Ella's. | Velocity knows how much I finish in a week. |
| 16.5–21 | She drags the costume to the very top, slowly enough to follow, and it moves with her finger. On the drop, the "Next week" header settles above "Gym: leg day," which no longer fits. | Ella comes first. |
| 21–23.5 | She drags the field trip form to second. | (line stays) |
| 23.5–25.5 | Hold on the full week, then ease down to "Gym: leg day," first in next week. | (none) |
| 25.5–28.5 | "Tell her Mom's coming" | (none) |
| 28.5–34 | **Tuesday, 5:50 PM,** shown from the first frame. Home, Finished open. Start close on "Ella's recital costume." She checks it off. Hold. The row glides into Finished, then Ben's notification: "She won't take it off" | (none) |
| 34–37.5 | **Tuesday, 9:40 PM.** Home. Ella's field trip form, then Reply to school office. | Work gets my best. So does Ella. |
| 37.5–40.5 | **Wednesday, 6:15 AM.** Home. Review Q1 budget. | (line stays) |
| 40.5–43 | **Wednesday, 3:30 PM.** Home. Prep Thursday staff meeting. | (line stays) |
| 43–48 | **Wednesday, 10:40 PM.** Focus screen, board deck. She ticks "Build the slides" and keeps going. | (none) |
| 48–52.5 | **Thursday, 4:35 PM.** Home. She checks off the board deck. The ring closes with its small pop, and the week bar turns completely green. "Velocity reached! 2 days left." | And I finish my week. |
| 52.5–55.5 | **Thursday, 5:28 PM.** "Front row. Saved you a seat" / "Walking in now" | (none) |
| 55.5–57.5 | Dark screen | [applause] |
| 57.5–61.5 | End card | Do great work. Know when you're done. |

**Opening week, in order:** Review Q1 budget (3, tomorrow) · Gym: leg day (2) · Send Priya feedback (1) · Book summer camp (1) · Ella's field trip form (1, overdue Apr 19) · Ella's recital costume (1, tomorrow)
**Opening next week:** Plan team offsite (3) · Dentist for Leo (1) · Compare vendor contracts (3) · Update hiring plan (3)
**In progress at the start:** Reply to school office (1), Prep Thursday staff meeting (2). **Finished:** 3 tasks · 6 pts.

**Due labels in every scene**

| Day | Rows show |
|---|---|
| Tuesday | Costume and budget "Tomorrow" (orange) · form overdue (red) · deck "Apr 23" |
| Wednesday | Budget "Today" (orange) · deck "Apr 23" |
| Thursday | Deck "Tomorrow" (orange) |

The costume says "Tomorrow": she finishes it a day early. The deck has no due date in the 4:02 PM scenes. It shows "Apr 23" from 5:50 PM.

**Totals while planning.** Keep both headers in frame for each step.

| Moment | Up next this week | Next week |
|---|---|---|
| Start, and while she types | 9 | 10 |
| Deck added, after ✓ | 9: deck, budget, gym | 14: Priya, camp, form, costume, then the original four |
| Costume to the top | 8: costume, deck, budget | 15: gym, Priya, camp, form, then the original four |
| Form to second | 9: costume, form, deck, budget | 14: gym, Priya, camp, then the original four |

**Home in each later scene, on arrival.** Next week stays at 14, with every task still there.

| When | Ring | In progress | Finished | Up next this week |
|---|---|---|---|---|
| Tue 5:50 PM | 6 → 7 | 3 tasks · 4 pts | 3 tasks · 6 pts, then 4 · 7 when the row moves | 8: form, deck, budget |
| Tue 9:40 PM | 7 → 8 → 9 | 3 tasks · 4 pts | 4 tasks · 7 pts | 7: deck, budget |
| Wed 6:15 AM | 9 → 12 | 2 tasks · 5 pts | 6 tasks · 9 pts | 4: deck |
| Wed 3:30 PM | 12 → 14 | 1 task · 2 pts | 7 tasks · 12 pts | 4: deck |
| Thu 4:35 PM | 14 → 18 | 1 task · 4 pts, Focus capsule idle | 8 tasks · 14 pts. Cut before the row moves | "This week is full" |

**The "Up next this week" bar, in points.** Every row adds up to 18.

| Moment | Green | Teal | Up next | Free |
|---|---|---|---|---|
| Start, and after the deck is added | 6 | 3 | 9 | 0 |
| Costume to the top | 6 | 3 | 8 | 1 |
| Form to second | 6 | 3 | 9 | 0 |
| Tue 5:50 PM, before and after the costume | 6, 7 | 4, 3 | 8 | 0 |
| Tue 9:40 PM, on arrival | 7 | 4 | 7 | 0 |
| After the form, then school office | 8, 9 | 3, 2 | 7 | 0 |
| Wed 6:15 AM, before and after the budget | 9, 12 | 5, 2 | 4 | 0 |
| Wed 3:30 PM, before and after the staff meeting | 12, 14 | 2, 0 | 4 | 0 |
| Thu 4:35 PM, on arrival | 14 | 4 | 0 | 0 |
| Board deck finished | **18** | 0 | 0 | 0 |

**The payoff:** when each film's last task is finished, the bar turns completely green as the ring closes. Keep both in frame.

**Timing of each finish**

| Scene | Check lands | What follows |
|---|---|---|
| Costume, 28.5–34 | By 30 | The row moves at about 32.5, then Ben's notification, readable until 34 |
| Form and school office, 34–37.5 | Quick and steady | Cut before the rows move |
| Budget, 37.5–40.5 | About 38.5 | Cut before the row moves |
| Staff meeting, 40.5–43 | About 41.5 | Cut before the row moves |
| Board deck, 48–52.5 | About 50.2 | The ring closes and the bar turns green. Cut at 52.5, before the row moves |

**Board deck:** due Apr 23. Checklist: Pull Q1 numbers · Draft the story · Build the slides · Rehearse once.

**The moments that matter**

- **The trade.** Gym is 2 points, and Ella's costume and form are 1 point each. She gives up the one thing on the list that was for her. No caption points it out.
- **The costume.** Give it the warmest sound in the film.

## 7. Don't show or claim

Due-date reminders, widgets, iPad, Apple Watch, labels, shared lists, a calendar view, automatic scheduling or iCloud sync. Don't say "free forever" or "the only app."

## 8. Send back

**Stills first.** Don't render the full films until Marketing says the stills are approved.

1. A still of every captioned scene in both films
2. Stills of Maya's centered phones (about 9 and 48) and her paused timer with Sam's message
3. Stills of all five close views in section 0, part 3
4. Both end cards
5. Anything you changed, couldn't do or weren't sure about

**After approval,** for each film: the final at full quality, and a README copy under 8 MB. Use the same file names as before.

## Changes

| Version | Date | What changed |
|---|---|---|
| 9 | Dec 28, 2026 | Spacing in both films: captions, phone position, close views and end cards. No change to story, timing, words or sound. See section 0 |
| 8 | Dec 28, 2026 | Dana is final. Three timing changes for Maya A. See section 0 |
| 7 | Dec 28, 2026 | Direction for cut 7. See section 0 |
| 6 | Dec 28, 2026 | Direction for cut 6. See section 0 |
| 5 | Dec 28, 2026 | Maya's text to Sam is at 11:59 PM, and due labels are listed for each day (sections 4 to 6). Nothing else changed |
| 4 | Dec 28, 2026 | Fixes from Design's check: no empty "Next week" header, a time cut before Maya's due dates, In progress in view when she taps Start, and exact timing for every finish (sections 4 to 6). Story, captions and totals are unchanged |
| 3 | Dec 28, 2026 | How tasks move between weeks: the header slides, the tasks keep their order (sections 4 and 6). The possible fade is only for tasks being started, finished or reopened (section 4) |
| 2 | Dec 28, 2026 | Added Design's notes: rows may fade instead of glide (section 4), the stand-in font (section 4), and stills for the accuracy check (section 8). No change to the story, timing or totals |
| 1 | Dec 28, 2026 | First combined direction. Same content as cut 4, plus the full storyboards |
