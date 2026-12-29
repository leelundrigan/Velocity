# Velocity: Stories (proposed)

> **Proposal, for the tracker import.** Generated from the story tracker on December 29, 2026, at commit `a6076b1` (SPEC rev. 68), then edited by hand the same day. Import this version: generating the file again from the old tracker data would lose the edits.
>
> **`STORIES.md` is the archive.** It keeps the build notes, decisions, test lists and iOS findings. The tracker must never write to it. Export to another file.

## How it works

- **A story is one small thing a person can see or do.** Each one is a `Feature`, a `Bug` or a `Chore` (work users don't see directly).
- **Every story has a size,** the same as in the app: `Q 1` Quick, `S 2` Short, `M 3` Medium, `L 4` Long.
- **States:** Icebox → Unstarted → Started → Finished → Delivered → Accepted, or Rejected with a note. The state is at the end of each story's first line.
  - **Delivered** means it's built and waiting for you to try it. This was "Built, needs review".
  - **Icebox** means it isn't planned yet, often because it needs a decision.
- **A story is checked off when it's accepted,** after trying it. Passing tests don't accept a story.
- **The backlog has one order,** in "Backlog order". Work from the top. The sections after it only group stories by screen.
- **S numbers never change,** so commits can use them. New stories get the next number, and a merged story's number isn't used again.
- **"Needs"** lists stories that have to be done first.
- **"From"** gives the story in `STORIES.md` that it came from, or the document if it's new.

## Where things stand

| | Stories | Points |
|---|---|---|
| Accepted | 15 | 27 |
| Delivered, waiting for you | 26 | 45 |
| Unstarted | 176 | 309 |
| Icebox | 5 | 8 |
| **Total** | **222** | **389** |

**Velocity: 4** points a week, the average of the last three full weeks (3, 10, 0). Points count in the week a story was built, once it's accepted. If all 26 delivered stories were accepted, it would be about 14 (3, 31, 7).

| Area | Accepted | Delivered | Unstarted | Icebox | Points |
|---|---|---|---|---|---|
| Home | 10 | 21 | 50 | 2 | 133 |
| Foundation | 5 | 5 | 4 | 0 | 30 |
| Next | 0 | 0 | 21 | 0 | 38 |
| Side menu | 0 | 0 | 6 | 0 | 10 |
| Task editor | 0 | 0 | 26 | 0 | 41 |
| Description | 0 | 0 | 4 | 0 | 7 |
| Focus | 0 | 0 | 16 | 3 | 39 |
| Settings | 0 | 0 | 7 | 0 | 11 |
| Later, Done and Stats | 0 | 0 | 10 | 0 | 17 |
| Everywhere | 0 | 0 | 22 | 0 | 41 |
| Release | 0 | 0 | 10 | 0 | 22 |

## Backlog order

Every unstarted story, in the order to build it. **Proposed:** weeks come before the side menu, and the place of the TestFlight marker. Everything above a release marker belongs to that release.

**First, try the delivered stories:** S14, S18, S76, S77, S78, S20, S21, S22, S23, S27, S28, S29, S30, S31, S39, S40, S43, S44, S52, S66, S67, S88, S89, S90, S91, S92. Leave S39 until S41 is fixed.

**Finish what's started on Home**

1. S37 · The week's first finished task lands neatly `S 2`
2. S71 · Finished tasks don't move on their own with VoiceOver `S 2`
3. S74 · See fades in place of motion with Reduce Motion on `S 2`
4. S82 · Headers say "1 pts" `Q 1`
5. S41 · My new order is lost after leaving the app `S 2`
6. S42 · The wrong task flashes in place after a drop `S 2`
7. S32 · See the check pop when I finish a task `S 2`
8. S33 · Feel and hear a task finish `Q 1`
9. S34 · See finished tasks dimmed, with their points `Q 1`
10. S45 · Tap the dots to change a task's size `S 2`

**Weeks and velocity (proposed before the side menu)**

11. S53 · See this week's dates `M 3`
12. S94 · A new week starts by itself `S 2`
13. S54 · See the points I've finished this week in a ring `M 3`
14. S55 · See how much is left this week `Q 1`
15. S56 · See my velocity learned from past weeks `L 4`
16. S97 · My velocity starts over after a long break `Q 1`
17. S60 · Next shows a made-up total `Q 1`
18. S61 · See which tasks fit this week and next week `M 3`
19. S107 · A task bigger than my velocity gets its own week `Q 1`
20. S108 · A smaller task never jumps ahead to fill a gap `Q 1`
21. S119 · Test every way tasks can change weeks `S 2`
22. S109 · See each week's dates and planned points `Q 1`
23. S62 · See why a week has no tasks `Q 1`
24. S63 · Weeks hold still while I type `S 2`
25. S117 · Tasks move smoothly when weeks change `M 3`
26. S118 · Weeks appear and disappear smoothly `Q 1`
27. S120 · Hear when tasks change weeks `Q 1`
28. S110 · Drag a task into another week `M 3`
29. S64 · Tasks pushed to a later week stay visible until I come back `S 2`
30. S35 · Finished shows only this week's tasks `S 2`
31. S57 · See the ring keep going past my velocity `S 2`
32. S58 · Celebrate reaching my velocity `Q 1`
33. S59 · See a welcome card in my first week `Q 1`
34. S73 · Hear my weekly progress `Q 1`

**Adding, starting and undo**

35. S11 · ⊕ adds the new task at the top of Next `Q 1`
36. S12 · Press Return or paste while editing an In progress or Finished task to add to Next `S 2`
37. S13 · Paste a list into a titled task without changing its title `S 2`
38. S15 · A blank task may be left behind if the app closes while adding `Q 1`
39. S80 · Done ignores the first tap right after a paste `S 2`
40. S81 · Return moves the whole list with a hardware keyboard `Q 1`
41. S209 · Check that pasting blank lines adds nothing `Q 1`
42. S19 · Drop the extra editing guard `Q 1`
43. S16 · See a blue outline around the task I'm editing `Q 1`
44. S17 · Press Escape to finish editing `Q 1`
45. S24 · Watch a started task lift before it glides up `Q 1`
46. S26 · An accidental second tap doesn't start another task `Q 1`
47. S72 · Hear when a task starts `Q 1`
48. S99 · Undo the last thing I did `M 3`
49. S100 · Undo safely when a task has changed since `Q 1`
50. S25 · Undo starting a task `S 2`
51. S36 · Undo reopening a task `Q 1`

**Side menu and Next**

52. S121 · Open and close a side menu `M 3`
53. S101 · Open a screen with everything that's next `S 2`
54. S102 · Add tasks from the Next screen `Q 1`
55. S103 · Start tasks and read their details in Next `S 2`
56. S104 · Drag tasks into order on the Next screen `S 2`
57. S105 · See a hint when Next is empty `S 2`
58. S106 · See every week on the Next screen `S 2`
59. S65 · Tap "See all" to open the full Next list `Q 1`
60. S126 · Leaving Home moves finished tasks at once `Q 1`

**Week strip**

61. S111 · See how full each week is `M 3`
62. S113 · Read the strip in a crowded week `S 2`
63. S114 · Watch the strip update as tasks move `S 2`
64. S115 · See finished and started work in this week's strip `S 2`
65. S116 · Watch my work move through this week's strip `M 3`

**Task editor**

66. S127 · Open a task to see its details `S 2`
67. S49 · Tap ⓘ to open a task's details `Q 1`
68. S38 · Opening a task's details could move finished tasks early `Q 1`
69. S128 · Save my changes with Done, or drop them with Cancel `M 3`
70. S129 · Get asked before I lose changes `Q 1`
71. S130 · Change a task's title in the editor `Q 1`
72. S131 · Paste several lines into one title `Q 1`
73. S136 · One look for every editor section `Q 1`
74. S135 · Change a task's size in the editor `Q 1`
75. S132 · Change a task's status in the editor `S 2`
76. S133 · Hear and feel a finish made in the editor `Q 1`
77. S48 · See how long I've been on a task `M 3`
78. S134 · See time spent in the editor `Q 1`
79. S137 · Add, change or remove a due date `S 2`
80. S46 · See when a task is due `S 2`
81. S47 · See when a task is due soon or overdue `S 2`
82. S138 · Add a time to a due date `S 2`
83. S112 · Spot overdue and due soon tasks in the strip `Q 1`
84. S208 · Hear how each week is planned `Q 1`
85. S145 · See a task's history `M 3`
86. S150 · Deleting a task deletes everything in it `Q 1`

**To-dos, comments and description**

87. S214 · Decide between "Checklist" and "To-Dos" `Q 1`
88. S139 · One to-do row for the editor and Focus `S 2`
89. S140 · Add to-dos to a task `M 3`
90. S141 · Check off to-dos `Q 1`
91. S142 · Reorder and delete to-dos `S 2`
92. S215 · Decide what Return does in a comment `Q 1`
93. S143 · Add a comment to a task `S 2`
94. S144 · Delete a comment `Q 1`
95. S151 · See a task's description in the editor `S 2`
96. S152 · Write a long description on its own page `S 2`
97. S153 · My description follows the editor's Done and Cancel `S 2`
98. S154 · Start typing at once in an empty description `Q 1`

**Later, Done and quick actions**

99. S178 · Park tasks in Later `S 2`
100. S179 · Reorder tasks in Later `Q 1`
101. S205 · See a hint when Later is empty `Q 1`
102. S148 · Move a task to Later or back from the editor `Q 1`
103. S149 · Delete a task from the editor `S 2`
104. S186 · Swipe a task to move, edit or delete it `M 3`
105. S188 · Long-press a task for the same actions `S 2`
106. S189 · Move a started task back to Next `S 2`
107. S180 · Look back at finished tasks by week `M 3`
108. S181 · Reopen a task from Done `S 2`
109. S206 · See a hint when Done is empty `Q 1`
110. S122 · Switch between Current, Next, Later and Done `S 2`
111. S123 · See how many tasks each list has `Q 1`
112. S124 · See this week's progress in the menu `S 2`

**First use and accessibility**

113. S68 · The welcome arrow never covers the text `S 2`
114. S69 · Read the welcome at the largest text sizes `Q 1`
115. S190 · Use Home with VoiceOver `S 2`
116. S191 · Read Home at the largest text sizes `M 3`
117. S217 · Use the Next screen with VoiceOver `Q 1`
118. S222 · Read the Next screen at the largest text sizes `Q 1`
119. S219 · Use the task editor with VoiceOver `S 2`
120. S224 · Read the task editor at the largest text sizes `S 2`
121. S218 · Use Later and Done with VoiceOver `Q 1`
122. S223 · Read Later and Done at the largest text sizes `Q 1`

**Get ready for testers**

123. S213 · Settle the app's name `Q 1`
124. S198 · Choose what to measure and with which tool `S 2`
125. S199 · Add analytics without personal data `S 2`
126. S211 · Publish the support and privacy pages `S 2`
127. S210 · Invite testers with a TestFlight link `S 2`

**▸ Release: TestFlight** (unstarted points up to here: 214)

**Focus**

128. S155 · A tested timer that works from saved times `L 4`
129. S156 · Open a Focus screen for a task `S 2`
130. S157 · See the time left in a ring `M 3`
131. S158 · Pause and resume a focus session `Q 1`
132. S159 · Work in focus blocks with short and long breaks `S 2`
133. S203 · Skip a break `Q 1`
134. S146 · Turn on Focus for a task `Q 1`
135. S50 · Start focusing from a task's row `S 2`
136. S51 · See a running focus session on its row `Q 1`
137. S161 · Finish a task from the Focus screen `M 3`
138. S162 · Use the Focus screen in a short window `Q 1`
139. S163 · My session is right after I leave the app `M 3`
140. S165 · Get asked before starting a second session `S 2`
141. S168 · My focus sessions are saved `M 3`
142. S166 · Check off to-dos while I focus `S 2`
143. S167 · See today's sessions while I focus `Q 1`
144. S147 · See a task's focus sessions `S 2`
145. S187 · Swipe a task to focus on it `Q 1`
146. S169 · Get told when a block or break is over `M 3`
147. S170 · Alerts follow when I pause, resume or end `Q 1`
148. S171 · Choose whether to allow notifications `S 2`
149. S220 · Use the Focus screen with VoiceOver `S 2`
150. S225 · Read the Focus screen at the largest text sizes `Q 1`

**Settings and Stats**

151. S216 · Decide which settings ship in 1.0 `Q 1`
152. S172 · Open Settings and see the app version `Q 1`
153. S173 · Choose light, dark or system appearance `S 2`
154. S174 · Hide the time spent on tasks `S 2`
155. S175 · Turn sounds off `S 2`
156. S176 · Choose which focus alerts I get `S 2`
157. S177 · See when notifications are off in iOS `Q 1`
158. S182 · See my velocity over time `M 3`
159. S183 · See this week's totals `Q 1`
160. S184 · See where my time went `S 2`
161. S185 · See how many focus sessions I finished `Q 1`
162. S125 · Open Stats and Settings from the menu `Q 1`
163. S221 · Use the side menu, Stats and Settings with VoiceOver `Q 1`
164. S226 · Read the side menu, Stats and Settings at the largest text sizes `Q 1`

**Everywhere**

165. S79 · The line I'm editing can leave the screen in a very tall title `S 2`
166. S192 · Use every screen without motion `S 2`
167. S193 · Check every screen in light and dark `S 2`
168. S194 · Read comfortably in a wide window `M 3`
169. S195 · Fold and unfold without losing my place `S 2`
170. S196 · Learn if a custom title field can work `S 2`
171. S197 · One title field that never holds a line break `L 4`

**Sync and release**

172. S200 · See my tasks on all my devices `M 3`
173. S227 · See my to-dos, comments and history on all my devices `S 2`
174. S201 · Test sync when two devices change the same things `M 3`
175. S202 · Get focus alerts only on the device I started on `S 2`
176. S212 · Prepare the App Store page `M 3`

**▸ Release: 1.0** (unstarted points up to here: 309)

**Icebox:** S70 · See a message when everything is finished, S160 · Breaks start on their own, and I start the next block, S164 · Close the Focus screen without ending the session, S204 · Start a new session after ending one, S207 · The row below disappears while I drag a task I just finished.

## Merged stories

These numbers are no longer used. The work is part of another story.

| Number | Was | Now part of |
|---|---|---|
| S75 | Check Home with VoiceOver and large text | S190, S191 |
| S93 | Work out the current week | S53 |
| S95 | Finished tasks move to Done after their week | S35 |
| S96 | Work out velocity from past weeks | S56 |
| S98 | Work out how long a task has been started | S48 |

---

## Home

### Add tasks

- [x] **S1 · See an add button in the corner of Home** `S 2` `Feature` · **Accepted**
  - The blue ⊕ stays in the bottom corner while you scroll, at every text size.
  - Built Nov 29 · From HOME-15
- [x] **S2 · Tap ⊕ and type a new task** `S 2` `Feature` · **Accepted**
  - A new row appears with the keyboard up, and the list scrolls to it.
  - Built Dec 1 · From HOME-12
- [x] **S3 · Tap a task's title to edit it** `Q 1` `Feature` · **Accepted**
  - Tap a title, change it, and the new title is kept.
  - Built Dec 1 · From HOME-12
- [x] **S4 · Leave a new task blank and it disappears** `Q 1` `Feature` · **Accepted**
  - Tap ⊕, type nothing or only spaces, then finish editing. No empty task is left.
  - Built Dec 11 · From HOME-12
- [x] **S5 · Press Return to add another task below** `S 2` `Feature` · **Accepted**
  - Return keeps the title whole and opens a new row right below. Return on a blank row ends adding.
  - Built Dec 13 · From HOME-12
- [x] **S6 · Paste a list to create one task per line** `S 2` `Feature` · **Accepted**
  - Paste three lines into a blank row. You get three tasks in order, with blank lines skipped.
  - Built Dec 12 · From HOME-12
- [x] **S7 · Tap Done to finish editing** `Q 1` `Feature` · **Accepted**
  - The checkmark shows only while you're editing. Tapping it closes the keyboard.
  - Built Dec 14 · From HOME-12
- [x] **S8 · New tasks open behind the keyboard** `Q 1` `Bug` · **Accepted**
  - On a long list, press Return in the row just above the keyboard. The new row scrolls into view.
  - Built Dec 13 · From HOME-12
- [x] **S9 · Keyboard suggestions lose or repeat words** `S 2` `Bug` · **Accepted**
  - Pick several suggestions quickly, then press Return. The title is exactly what you picked.
  - Built Dec 13 · From HOME-12
- [x] **S10 · A new task sometimes jumps to the top** `Q 1` `Bug` · **Accepted**
  - End adding with Return on a blank row, then tap ⊕ right away. The new task goes to the bottom.
  - Built Dec 13 · From HOME-12
- [ ] **S11 · ⊕ adds the new task at the top of Next** `Q 1` `Feature` · **Unstarted**
  - Tap ⊕ on Home. The new row is the first one in Next, not the last.
  - From HOME-13
- [ ] **S12 · Press Return or paste while editing an In progress or Finished task to add to Next** `S 2` `Feature` · **Unstarted**
  - The new tasks appear at the top of Next, ready to type.
  - From HOME-13
- [ ] **S13 · Paste a list into a titled task without changing its title** `S 2` `Feature` · **Unstarted**
  - Paste three lines into "Foo bar". The title stays, and three new tasks appear below it.
  - From HOME-12
- [ ] **S14 · The list jumps on Return when the new row is already visible** `Q 1` `Bug` · **Delivered**
  - Press Return in a row near the top. The list doesn't move when the new row already shows.
  - Built Dec 29 · From HOME-12
- [ ] **S15 · A blank task may be left behind if the app closes while adding** `Q 1` `Bug` · **Unstarted**
  - Tap ⊕, force-quit the app and reopen it. There's no blank task.
  - From HOME-12
- [ ] **S16 · See a blue outline around the task I'm editing** `Q 1` `Feature` · **Unstarted**
  - The outline follows the row you're typing in and leaves when you finish. All of it shows above the keyboard and ⊕.
  - From HOME-12
- [ ] **S17 · Press Escape to finish editing** `Q 1` `Feature` · **Unstarted**
  - With a hardware keyboard, Escape does the same as Done. Scrolling doesn't end editing.
  - From HOME-12
- [ ] **S18 · Automate the Return checks** `Q 1` `Chore` · **Delivered**
  - UI tests cover Return on a titled row and on a blank row.
  - Built Dec 29 · From HOME-12
- [ ] **S19 · Drop the extra editing guard** `Q 1` `Chore` · **Unstarted**
  - A device test shows that a row leaving editing no longer reports its text twice. If it still does, the guard stays.
  - From HOME-12
- [ ] **S76 · ⊕ is the size and place it has in Reminders** `Q 1` `Feature` · **Delivered**
  - ⊕ is a little smaller and closer to the corner, as in Reminders.
  - Built Dec 29 · From HOME-15
- [ ] **S77 · ⊕ covered the last task's ⓘ button** `Q 1` `Bug` · **Delivered**
  - Scroll a long list to the end. The last task stops above ⊕, and its ⓘ can be tapped.
  - Built Dec 29 · From HOME-12
- [ ] **S78 · The task I'm editing stays fully visible** `M 3` `Feature` · **Delivered**
  - Edit a task low on a long list, and type until the title wraps. Its size dots stay above the keyboard. Scroll away, and the list waits until you type again.
  - Built Dec 29 · From HOME-12
- [ ] **S79 · The line I'm editing can leave the screen in a very tall title** `S 2` `Bug` · **Unstarted**
  - With very large text and a long title, edit near the beginning. That line stays in view. Fix before 1.0.
  - From HOME-12
- [ ] **S80 · Done ignores the first tap right after a paste** `S 2` `Bug` · **Unstarted**
  - Paste a list, then tap Done at once. Editing ends on the first tap. Seen in the simulator, so check it on your phone.
  - From HOME-12
- [ ] **S81 · Return moves the whole list with a hardware keyboard** `Q 1` `Bug` · **Unstarted**
  - With a real keyboard, press Return in a row near the top. The list stays still. Seen in the simulator only so far.
  - From HOME-12
- [ ] **S209 · Check that pasting blank lines adds nothing** `Q 1` `Chore` · **Unstarted**
  - Paste two blank lines at the end of a title, then type a letter. The title has no extra line, and no stray task appears.
  - From HOME-12

### Start tasks

- [ ] **S20 · See my next tasks below the ones in progress** `Q 1` `Feature` · **Delivered**
  - Tasks you haven't started are in their own group, in your order.
  - Built Dec 17 · From HOME-05
- [ ] **S21 · Tap Start to begin a task** `S 2` `Feature` · **Delivered**
  - The task moves to the bottom of In progress. Start is dimmed while the title is blank.
  - Built Dec 17 · From HOME-08
- [ ] **S22 · See what's in progress, with a count and total points** `S 2` `Feature` · **Delivered**
  - The header matches the tasks shown under it.
  - Built Dec 17 · From HOME-03
- [ ] **S23 · Rows lose their rounded corners while moving between groups** `M 3` `Bug` · **Delivered**
  - Start, finish and reopen tasks. Rows stay rounded and don't jump when they land.
  - Built Dec 28 · From HOME-03
- [ ] **S24 · Watch a started task lift before it glides up** `Q 1` `Feature` · **Unstarted**
  - The row lifts, then glides to In progress while its neighbors close the gap.
  - From HOME-09
- [ ] **S25 · Undo starting a task** `S 2` `Feature` · **Unstarted**
  - When In progress is off screen, "Started · Undo" appears for 4 seconds. Undo puts the task back in its old place.
  - Needs S99 · From HOME-09
- [ ] **S26 · An accidental second tap doesn't start another task** `Q 1` `Feature` · **Unstarted**
  - Tap Start twice quickly. Only one task starts.
  - From HOME-09
- [ ] **S82 · Headers say "1 pts"** `Q 1` `Bug` · **Unstarted**
  - With one 1 point task, In progress and Finished say "1 pt".
  - From HOME-03

### Finish tasks

- [ ] **S27 · Tap the circle to finish a task** `Q 1` `Feature` · **Delivered**
  - The circle becomes a green check.
  - Built Dec 23 · From HOME-06
- [ ] **S28 · Change my mind before a finished task moves** `S 2` `Feature` · **Delivered**
  - A finished task waits about 2.5 seconds. Tap the check again in that time and it stays put.
  - Built Dec 23 · From HOME-06, HOME-10
- [ ] **S29 · Finished tasks stay put while I scroll or type** `S 2` `Feature` · **Delivered**
  - Finish a task, then keep scrolling or start editing. It moves only after you stop.
  - Built Dec 24 · From HOME-10
- [ ] **S30 · Open the Finished group to see completed tasks** `S 2` `Feature` · **Delivered**
  - The group shows a count and points, starts closed, and lists the latest first.
  - Built Dec 17 · From HOME-04
- [ ] **S31 · Tap a green check to reopen a task** `Q 1` `Feature` · **Delivered**
  - A task in Finished returns to the bottom of In progress.
  - Built Dec 23 · From HOME-06
- [ ] **S32 · See the check pop when I finish a task** `S 2` `Feature` · **Unstarted**
  - The green check pops in and draws itself at once.
  - From HOME-07
- [ ] **S33 · Feel and hear a task finish** `Q 1` `Feature` · **Unstarted**
  - A short click and a success tap, once per task. The Ring/Silent switch mutes the sound.
  - From HOME-07
- [ ] **S34 · See finished tasks dimmed, with their points** `Q 1` `Feature` · **Unstarted**
  - In the open Finished group, titles are dimmed and points replace the size dots.
  - From HOME-04
- [ ] **S35 · Finished shows only this week's tasks** `S 2` `Feature` · **Unstarted**
  - On Sunday, last week's finished tasks leave Home. They belong to Done.
  - Needs S53 · From HOME-04, FND-05
- [ ] **S36 · Undo reopening a task** `Q 1` `Feature` · **Unstarted**
  - "Reopened · Undo" appears every time. Undo brings back the original finish time and place.
  - Needs S25, S99 · From HOME-06
- [ ] **S37 · The week's first finished task lands neatly** `S 2` `Feature` · **Unstarted**
  - The Finished header opens first, then the task slides behind it. Its text never shows through.
  - From HOME-10
- [ ] **S38 · Opening a task's details could move finished tasks early** `Q 1` `Bug` · **Unstarted**
  - Finish a task and open another task's details. The finished one still waits its full time.
  - Needs S127 · From HOME-10

### Reorder tasks

- [ ] **S39 · Drag tasks into the order I want** `M 3` `Feature` · **Delivered**
  - Drag within In progress and within Next. The order is kept.
  - Built Dec 16 · From NEXT-05
  - Fix the lost-order bug before accepting this one.
- [ ] **S40 · Feel a nudge when a task can't be dropped there** `Q 1` `Feature` · **Delivered**
  - Drag a task from In progress into Next. It returns with a warning tap.
  - Built Dec 17 · From HOME-03
- [ ] **S41 · My new order is lost after leaving the app** `S 2` `Bug` · **Unstarted**
  - Drag the fourth task above the first, go to the Home Screen and come back. The order holds. A gap also opens under your finger while you drag.
  - From NEXT-05
- [ ] **S42 · The wrong task flashes in place after a drop** `S 2` `Bug` · **Unstarted**
  - After a drop, the right task shows at once.
  - From HOME-03
- [ ] **S207 · The row below disappears while I drag a task I just finished** `S 2` `Bug` · **Icebox**
  - Finish a task, then drag it for more than 2.5 seconds. The row below stays where it is.
  - From HOME-10
  - Accepted as a known issue: iOS 27.2 can't stop a drag for one row. Check again in new iOS versions.

### Task details

- [ ] **S43 · See a task's size as dots** `Q 1` `Feature` · **Delivered**
  - One to four dots, from Quick to Long, on every task including new ones.
  - Built Dec 17 · From ROW-02
- [ ] **S44 · Read long titles over two lines** `Q 1` `Feature` · **Delivered**
  - Long titles wrap once and then end in "…". Buttons line up with the first line.
  - Built Dec 17 · From ROW-01
- [ ] **S45 · Tap the dots to change a task's size** `S 2` `Feature` · **Unstarted**
  - Pick from Quick to Long. The dots and points update at once. If a finished task moves while the menu is open, the menu stays open and changes the right task.
  - From ROW-02, HOME-10
- [ ] **S46 · See when a task is due** `S 2` `Feature` · **Unstarted**
  - Shows "Dec 1" or "Dec 1, 4 PM" in gray.
  - Needs S137 · From ROW-03
- [ ] **S47 · See when a task is due soon or overdue** `S 2` `Feature` · **Unstarted**
  - Today and tomorrow are orange with a clock. Overdue is red with a warning icon.
  - Needs S46 · From ROW-03
- [ ] **S48 · See how long I've been on a task** `M 3` `Feature` · **Unstarted**
  - Started tasks show time since they began, such as "3h 05m", and it keeps counting. It adds up every started period, and a task sent back to Next stops counting.
  - From ROW-02, FND-09
- [ ] **S49 · Tap ⓘ to open a task's details** `Q 1` `Feature` · **Unstarted**
  - The button shows today but does nothing. It should open the editor.
  - Needs S127 · From ROW-04
- [ ] **S50 · Start focusing from a task's row** `S 2` `Feature` · **Unstarted**
  - Focus tasks in progress show a Focus button that opens the Focus screen.
  - Needs S146, S156 · From HOME-11
- [ ] **S51 · See a running focus session on its row** `Q 1` `Feature` · **Unstarted**
  - The row shows a pulsing dot and "Focus 2 of 4".
  - Needs S156 · From HOME-11

### This week

- [ ] **S52 · See the screen title shrink as I scroll** `Q 1` `Feature` · **Delivered**
  - "Current" collapses into the top bar smoothly.
  - Built Dec 23 · From HOME-01
- [ ] **S53 · See this week's dates** `M 3` `Feature` · **Unstarted**
  - The dates are fixed text today. They should show the current Sunday to Saturday, in local time. Unit tests cover the edges of a week and clock changes.
  - From HOME-01, FND-07
- [ ] **S54 · See the points I've finished this week in a ring** `M 3` `Feature` · **Unstarted**
  - Finish a 3 point task and the ring grows by 3. Reopen it and the ring shrinks.
  - Needs S53 · From HOME-02
- [ ] **S55 · See how much is left this week** `Q 1` `Feature` · **Unstarted**
  - Shows "7 points to go" and "2 days left", or "Last day" on Saturday.
  - Needs S54 · From HOME-02
- [ ] **S56 · See my velocity learned from past weeks** `L 4` `Feature` · **Unstarted**
  - It averages your last three full weeks, and starts at 10 until you have one. The first part week doesn't count. Unit tests cover it.
  - Needs S54 · From HOME-02, FND-08
- [ ] **S57 · See the ring keep going past my velocity** `S 2` `Feature` · **Unstarted**
  - At 17 of 14, the ring laps itself and says "3 points over", with "121%" after the days left.
  - Needs S54 · From HOME-02
- [ ] **S58 · Celebrate reaching my velocity** `Q 1` `Feature` · **Unstarted**
  - One celebration a week, even if you reopen and finish again.
  - Needs S54 · From HOME-02
- [ ] **S59 · See a welcome card in my first week** `Q 1` `Feature` · **Unstarted**
  - New users see "Your first week" in place of a velocity.
  - Needs S54 · From HOME-14

### Plan ahead

- [ ] **S60 · Next shows a made-up total** `Q 1` `Bug` · **Unstarted**
  - It always says "8 / 14 pts". It should show "Up next this week" and the real points.
  - From HOME-05
- [ ] **S61 · See which tasks fit this week and next week** `M 3` `Feature` · **Unstarted**
  - Tasks fill each week in your order, up to your velocity. The Next screen uses the same groups.
  - Needs S56 · From HOME-05, NEXT-02
- [ ] **S62 · See why a week has no tasks** `Q 1` `Feature` · **Unstarted**
  - "This week is full", or "The next task doesn't fit this week".
  - Needs S61 · From HOME-05
- [ ] **S63 · Weeks hold still while I type** `S 2` `Feature` · **Unstarted**
  - Totals and groups change once, when you finish editing.
  - Needs S61 · From HOME-05
- [ ] **S64 · Tasks pushed to a later week stay visible until I come back** `S 2` `Feature` · **Unstarted**
  - Reopen the app or return from another screen, and they move behind "See all".
  - Needs S61 · From HOME-05
- [ ] **S65 · Tap "See all" to open the full Next list** `Q 1` `Feature` · **Unstarted**
  - Shows how many more tasks there are, and opens the Next screen.
  - Needs S61, S101 · From HOME-05

### First use

- [ ] **S66 · See a welcome when I have no tasks** `S 2` `Feature` · **Delivered**
  - A picture, "Let's get moving" and an arrow to ⊕. It returns when every group is empty.
  - Built Dec 17 · From HOME-14
- [ ] **S67 · See what to do when nothing is in progress or up next** `S 2` `Feature` · **Delivered**
  - A dashed card says to tap Start, and an empty Next says "Nothing up next."
  - Built Dec 17 · From HOME-14
- [ ] **S68 · The welcome arrow never covers the text** `S 2` `Feature` · **Unstarted**
  - It fades out when space is tight, on small phones or with large text. It also shows in previews.
  - From HOME-17
- [ ] **S69 · Read the welcome at the largest text sizes** `Q 1` `Feature` · **Unstarted**
  - The text starts below the title and scrolls. Nothing is cut off.
  - From HOME-16
- [ ] **S70 · See a message when everything is finished** `Q 1` `Feature` · **Icebox**
  - Needs a design decision first.
  - From HOME-14

### Accessibility

- [ ] **S71 · Finished tasks don't move on their own with VoiceOver** `S 2` `Feature` · **Unstarted**
  - With VoiceOver or Switch Control on, they move only when you open Finished or leave.
  - From HOME-10
- [ ] **S72 · Hear when a task starts** `Q 1` `Feature` · **Unstarted**
  - VoiceOver says "Started. Moved to In progress."
  - From HOME-09
- [ ] **S73 · Hear my weekly progress** `Q 1` `Feature` · **Unstarted**
  - VoiceOver reads "17 of 14 points finished, 3 over".
  - Needs S54 · From HOME-02
- [ ] **S74 · See fades in place of motion with Reduce Motion on** `S 2` `Feature` · **Unstarted**
  - Starting and finishing tasks fades them, with no gliding.
  - From HOME-09, HOME-10

---

## Foundation

### App basics

- [x] **S83 · Set up the app project** `S 2` `Chore` · **Accepted**
  - The app builds and runs on iPhone, in light and dark.
  - Built Nov 28 · From FND-01
- [x] **S84 · Shared colors, type and spacing** `M 3` `Chore` · **Accepted**
  - Screens use the shared design values, and text scales with the text size setting.
  - Built Nov 29 · From FND-10
- [x] **S85 · App icon, colors and artwork** `M 3` `Chore` · **Accepted**
  - The icon shows in its light, dark and tinted versions.
  - Built Nov 29 · From FND-12
- [x] **S86 · See the Velocity mark while the app opens** `Q 1` `Feature` · **Accepted**
  - Open the app in light and in dark mode. The mark shows on the right background.
  - Built Nov 29 · From FND-13
- [x] **S87 · Make room when many tasks are added in one spot** `M 3` `Chore` · **Accepted**
  - Unit tests cover adding between two tasks with no room left. The order stays the same.
  - Built Dec 16 · From FND-14

### Saving tasks

- [ ] **S88 · Store tasks in a form that can sync later** `M 3` `Chore` · **Delivered**
  - Tasks, history, to-dos, comments and focus sessions are saved, following iCloud's rules. A unit test covers the setup.
  - Built Nov 28 · From FND-02
- [ ] **S89 · Store every task field** `S 2` `Chore` · **Delivered**
  - Title, description, size, due date and time, focus, Later and order are all stored.
  - Built Nov 28 · From FND-03
- [ ] **S90 · Record when tasks start and finish** `S 2` `Chore` · **Delivered**
  - Every start, finish and reopen adds a dated history entry.
  - Built Nov 28 · From FND-04
- [ ] **S91 · Work out which list a task belongs to** `S 2` `Chore` · **Delivered**
  - Unit tests cover every mix of started, finished and Later.
  - Built Dec 16 · From FND-05
- [ ] **S92 · Keep the order without renumbering** `S 2` `Chore` · **Delivered**
  - A new or moved task gets a place between its neighbors. Unit tests cover it.
  - Built Dec 13 · From FND-06

### Weeks and velocity

- [ ] **S94 · A new week starts by itself** `S 2` `Feature` · **Unstarted**
  - Open the app after Saturday night, or after weeks away. Home shows the right week.
  - Needs S53 · From FND-07
- [ ] **S97 · My velocity starts over after a long break** `Q 1` `Feature` · **Unstarted**
  - After three weeks with nothing finished, velocity goes back to 10.
  - Needs S56 · From FND-08

### Undo

- [ ] **S99 · Undo the last thing I did** `M 3` `Feature` · **Unstarted**
  - A message with Undo shows for 4 seconds. A new one replaces it. Undo restores the task's place, history and time.
  - From FND-11
- [ ] **S100 · Undo safely when a task has changed since** `Q 1` `Chore` · **Unstarted**
  - If the task has newer history, Undo adds a reversing entry and deletes nothing.
  - Needs S99 · From FND-11

---

## Next

### Next screen

- [ ] **S101 · Open a screen with everything that's next** `S 2` `Feature` · **Unstarted**
  - Shows "Next", "Planned by your velocity of 14 pts / week" and your tasks in order.
  - Needs S121 · From NEXT-01
- [ ] **S102 · Add tasks from the Next screen** `Q 1` `Feature` · **Unstarted**
  - ⊕ works as it does on Home.
  - Needs S101 · From NEXT-01
- [ ] **S103 · Start tasks and read their details in Next** `S 2` `Feature` · **Unstarted**
  - Each row has Start, the title, size dots and ⓘ. The due date and Focus tag show once those stories are done.
  - Needs S101 · From NEXT-04
- [ ] **S104 · Drag tasks into order on the Next screen** `S 2` `Feature` · **Unstarted**
  - Drop a task at the top, middle and bottom. The order holds after you leave the app.
  - Needs S101 · From NEXT-05
- [ ] **S105 · See a hint when Next is empty** `S 2` `Feature` · **Unstarted**
  - "What's coming up?", a picture and an arrow to ⊕.
  - Needs S101 · From NEXT-06

### Week groups

- [ ] **S106 · See every week on the Next screen** `S 2` `Feature` · **Unstarted**
  - This week, Next week, then "Week of" each date, all the way down.
  - Needs S61, S101 · From NEXT-02
- [ ] **S107 · A task bigger than my velocity gets its own week** `Q 1` `Feature` · **Unstarted**
  - With velocity 3, a 4 point task has a week to itself and the rest follow.
  - Needs S61 · From NEXT-02
- [ ] **S108 · A smaller task never jumps ahead to fill a gap** `Q 1` `Feature` · **Unstarted**
  - If the next task doesn't fit, the week keeps its gap and your order stays.
  - Needs S61 · From NEXT-02
- [ ] **S109 · See each week's dates and planned points** `Q 1` `Feature` · **Unstarted**
  - "Next week · Nov 29 – Dec 5" with "8 pts" on the right.
  - Needs S61 · From NEXT-03
- [ ] **S110 · Drag a task into another week** `M 3` `Feature` · **Unstarted**
  - Drop it at the end of a full week, and it leads the next one. Drop it higher, and the tasks behind it move along.
  - Needs S61 · From NEXT-05

### Week strip

- [ ] **S111 · See how full each week is** `M 3` `Feature` · **Unstarted**
  - A thin strip has one piece per task, sized by points, with the free room at the end.
  - Needs S61 · From NEXT-03
- [ ] **S112 · Spot overdue and due soon tasks in the strip** `Q 1` `Feature` · **Unstarted**
  - Overdue pieces are red, and those due today or tomorrow are orange.
  - Needs S47, S111 · From NEXT-03
- [ ] **S113 · Read the strip in a crowded week** `S 2` `Feature` · **Unstarted**
  - With many small tasks, gray pieces join up. Red and orange ones always show.
  - Needs S111 · From NEXT-03
- [ ] **S114 · Watch the strip update as tasks move** `S 2` `Feature` · **Unstarted**
  - Reorder tasks or change a size. Pieces slide, grow and shrink smoothly.
  - Needs S111 · From NEXT-03
- [ ] **S115 · See finished and started work in this week's strip** `S 2` `Feature` · **Unstarted**
  - Green for finished, teal for in progress, then what's up next. The three always match your tasks.
  - Needs S111 · From NEXT-08
- [ ] **S116 · Watch my work move through this week's strip** `M 3` `Feature` · **Unstarted**
  - Start a task and its piece slides into teal. Finish it and green grows. Undo plays it backwards.
  - Needs S115 · From NEXT-08

### Tasks changing weeks

- [ ] **S117 · Tasks move smoothly when weeks change** `M 3` `Feature` · **Unstarted**
  - Make a task bigger. Rows, headers and totals move together, no row passes another, and the screen doesn't scroll.
  - Needs S61 · From NEXT-07
- [ ] **S118 · Weeks appear and disappear smoothly** `Q 1` `Feature` · **Unstarted**
  - A new week's header fades in with its first task. An empty last week goes away.
  - Needs S61 · From NEXT-07
- [ ] **S119 · Test every way tasks can change weeks** `S 2` `Chore` · **Unstarted**
  - The examples in the spec's reflow table all pass.
  - Needs S61 · From NEXT-07
- [ ] **S120 · Hear when tasks change weeks** `Q 1` `Feature` · **Unstarted**
  - VoiceOver says it once, such as "Moved to this week. 9 points planned." It says nothing if no task changed weeks.
  - Needs S61 · From NEXT-07, X-02
- [ ] **S208 · Hear how each week is planned** `Q 1` `Feature` · **Unstarted**
  - VoiceOver reads "Up next this week, 9 points planned, 6 finished, 3 in progress, 1 overdue, 3 due soon", and leaves out zeros.
  - Needs S47, S61 · From NEXT-03, NEXT-08

---

## Side menu

- [ ] **S121 · Open and close a side menu** `M 3` `Feature` · **Unstarted**
  - Tap ☰ or swipe from the edge. Tap the dimmed area to close.
  - From MENU-01
- [ ] **S122 · Switch between Current, Next, Later and Done** `S 2` `Feature` · **Unstarted**
  - Tap a list to open it. The one you're in is highlighted.
  - Needs S101, S121, S178, S180 · From MENU-03
- [ ] **S123 · See how many tasks each list has** `Q 1` `Feature` · **Unstarted**
  - Add or finish a task, and the counts change.
  - Needs S122 · From MENU-03
- [ ] **S124 · See this week's progress in the menu** `S 2` `Feature` · **Unstarted**
  - The app's name and mark, "7 of 14 points", a green bar and your velocity.
  - Needs S56, S121 · From MENU-02
- [ ] **S125 · Open Stats and Settings from the menu** `Q 1` `Feature` · **Unstarted**
  - Both are under a line, with the week at the bottom.
  - Needs S121, S172, S182 · From MENU-04
- [ ] **S126 · Leaving Home moves finished tasks at once** `Q 1` `Feature` · **Unstarted**
  - Finish a task and open another list right away. It's in Finished when you come back.
  - Needs S101, S121 · From MENU-01

---

## Task editor

### Edit a task

- [ ] **S127 · Open a task to see its details** `S 2` `Feature` · **Unstarted**
  - A sheet opens with Cancel, "Details" and Done.
  - From EDIT-01
- [ ] **S128 · Save my changes with Done, or drop them with Cancel** `M 3` `Feature` · **Unstarted**
  - Change a task both ways. Only Done keeps the changes.
  - Needs S127 · From EDIT-15
- [ ] **S129 · Get asked before I lose changes** `Q 1` `Feature` · **Unstarted**
  - Swipe down after a change. It asks "Discard Changes?".
  - Needs S127 · From EDIT-15
- [ ] **S130 · Change a task's title in the editor** `Q 1` `Feature` · **Unstarted**
  - Done is off while the title is empty. Return ends editing.
  - Needs S127 · From EDIT-03
- [ ] **S131 · Paste several lines into one title** `Q 1` `Feature` · **Unstarted**
  - The lines join with spaces, and one shake to undo brings the old title back.
  - Needs S127 · From EDIT-03
- [ ] **S132 · Change a task's status in the editor** `S 2` `Feature` · **Unstarted**
  - Pick Not started, In progress or Finished, then Done. The task is in its new group, and the time is when you tapped.
  - Needs S127 · From EDIT-04
- [ ] **S133 · Hear and feel a finish made in the editor** `Q 1` `Feature` · **Unstarted**
  - Set Finished and tap Done. The sound and tap play as the sheet closes.
  - Needs S33, S127 · From EDIT-04
- [ ] **S134 · See time spent in the editor** `Q 1` `Feature` · **Unstarted**
  - "1h 12m · since Wed 9:02 AM" on a started task.
  - Needs S48, S127 · From EDIT-04
- [ ] **S135 · Change a task's size in the editor** `Q 1` `Feature` · **Unstarted**
  - Pick Quick, Short, Medium or Long. The points follow.
  - Needs S127 · From EDIT-05
- [ ] **S136 · One look for every editor section** `Q 1` `Chore` · **Unstarted**
  - Small gray headers sit outside the cards, with any count on the right.
  - Needs S127 · From EDIT-02

### Due dates

- [ ] **S137 · Add, change or remove a due date** `S 2` `Feature` · **Unstarted**
  - Add starts at today, and the date opens a calendar. Removing the date also removes the time.
  - Needs S127 · From EDIT-06
- [ ] **S138 · Add a time to a due date** `S 2` `Feature` · **Unstarted**
  - The row shows only when there's a date. Add starts at the next full hour.
  - Needs S137 · From EDIT-07

### To-dos

- [ ] **S214 · Decide between "Checklist" and "To-Dos"** `Q 1` `Chore` · **Unstarted**
  - The editor, the Focus tab and the button use one word. The decision is in the spec.
  - From EDIT-10, FOC-04
- [ ] **S139 · One to-do row for the editor and Focus** `S 2` `Chore` · **Unstarted**
  - A checkbox, a title you can edit, and swipe to delete.
  - Needs S127 · From EDIT-16
- [ ] **S140 · Add to-dos to a task** `M 3` `Feature` · **Unstarted**
  - Tap "Add to-do" and type. Return adds the next one, a pasted list adds one per line, and blank ones go away. Tasks and to-dos share one tested function for pasted text.
  - Needs S139 · From EDIT-10, HOME-12
- [ ] **S141 · Check off to-dos** `Q 1` `Feature` · **Unstarted**
  - A light tap you can feel, with no sound. The header says "2 of 4".
  - Needs S139, S214 · From EDIT-10, EDIT-16
- [ ] **S142 · Reorder and delete to-dos** `S 2` `Feature` · **Unstarted**
  - Drag to reorder and swipe to delete. Cancel puts them back.
  - Needs S139 · From EDIT-10

### Comments

- [ ] **S215 · Decide what Return does in a comment** `Q 1` `Chore` · **Unstarted**
  - Also decide what happens to an unsent comment on Done and on Cancel. Both decisions are in the spec.
  - From EDIT-11
- [ ] **S143 · Add a comment to a task** `S 2` `Feature` · **Unstarted**
  - Send is off until you type. Comments save at once, oldest first, with the time.
  - Needs S127, S215 · From EDIT-11
- [ ] **S144 · Delete a comment** `Q 1` `Feature` · **Unstarted**
  - Swipe a comment to delete it.
  - Needs S143 · From EDIT-11

### Task history

- [ ] **S145 · See a task's history** `M 3` `Feature` · **Unstarted**
  - Lists each change, each started period and the total time.
  - Needs S48, S127 · From EDIT-12
- [ ] **S146 · Turn on Focus for a task** `Q 1` `Feature` · **Unstarted**
  - The switch is indigo when on, and a "Focus history" row appears.
  - Needs S127 · From EDIT-08
- [ ] **S147 · See a task's focus sessions** `S 2` `Feature` · **Unstarted**
  - Lists its focus sessions and breaks.
  - Needs S146, S168 · From EDIT-13

### Move or delete

- [ ] **S148 · Move a task to Later or back from the editor** `Q 1` `Feature` · **Unstarted**
  - The button changes to Move to Next for a Later task.
  - Needs S99, S127, S178 · From EDIT-14
- [ ] **S149 · Delete a task from the editor** `S 2` `Feature` · **Unstarted**
  - Delete is red, works at once and can be undone.
  - Needs S99 · From EDIT-14
- [ ] **S150 · Deleting a task deletes everything in it** `Q 1` `Chore` · **Unstarted**
  - A test checks that to-dos, comments, history and focus sessions go too.
  - From EDIT-14

---

## Description

- [ ] **S151 · See a task's description in the editor** `S 2` `Feature` · **Unstarted**
  - Shows up to four lines that fade out, or "Add a description".
  - Needs S127 · From EDIT-09
- [ ] **S152 · Write a long description on its own page** `S 2` `Feature` · **Unstarted**
  - Tap the description. A full page opens for plain text, with "‹ Details" to go back.
  - Needs S127 · From DESC-01, DESC-02
- [ ] **S153 · My description follows the editor's Done and Cancel** `S 2` `Feature` · **Unstarted**
  - Go back and the text is kept. Done saves it and Cancel drops it.
  - Needs S152 · From DESC-03
- [ ] **S154 · Start typing at once in an empty description** `Q 1` `Feature` · **Unstarted**
  - The keyboard is up, with a hint. Leaving it empty saves nothing.
  - Needs S152 · From DESC-04

---

## Focus

### Focus timer

- [ ] **S155 · A tested timer that works from saved times** `L 4` `Chore` · **Unstarted**
  - Phase, time left and place in the cycle come from timestamps. Tests use made-up clocks.
  - From FOC-13
- [ ] **S156 · Open a Focus screen for a task** `S 2` `Feature` · **Unstarted**
  - A full screen shows the task's title, "Focus 2 of 4" and ✕.
  - Needs S155 · From FOC-01
- [ ] **S157 · See the time left in a ring** `M 3` `Feature` · **Unstarted**
  - An indigo ring fills up around a large countdown. "25:00" fits at every text size.
  - Needs S156 · From FOC-02
- [ ] **S158 · Pause and resume a focus session** `Q 1` `Feature` · **Unstarted**
  - Pause stops the countdown, and Resume carries on.
  - Needs S156 · From FOC-03
- [ ] **S159 · Work in focus blocks with short and long breaks** `S 2` `Feature` · **Unstarted**
  - 25 minutes of focus and 5 of break, with 15 after the fourth block. Dots show where you are.
  - Needs S155 · From FOC-03, FOC-05
- [ ] **S160 · Breaks start on their own, and I start the next block** `S 2` `Feature` · **Icebox**
  - Proposed in the spec. Confirm it before building.
  - Needs S155 · From FOC-06
- [ ] **S203 · Skip a break** `Q 1` `Feature` · **Unstarted**
  - During a break, tap Skip break. The next focus block is ready to start.
  - Needs S159 · From SPEC §7.2
- [ ] **S161 · Finish a task from the Focus screen** `M 3` `Feature` · **Unstarted**
  - The screen closes at once and Home already shows the task checked. It can be un-finished for 2.5 seconds.
  - Needs S33, S156 · From FOC-03
- [ ] **S162 · Use the Focus screen in a short window** `Q 1` `Feature` · **Unstarted**
  - Below about 500 points of height, it shows two columns.
  - Needs S156 · From FOC-01

### Stay on track

- [ ] **S163 · My session is right after I leave the app** `M 3` `Feature` · **Unstarted**
  - Lock the phone, or quit the app, and come back. The time and phase are correct.
  - Needs S155 · From FOC-08
- [ ] **S164 · Close the Focus screen without ending the session** `S 2` `Feature` · **Icebox**
  - The session keeps going, and End session stops it. Proposed in the spec. Confirm it before building.
  - Needs S156 · From FOC-09
- [ ] **S204 · Start a new session after ending one** `Q 1` `Feature` · **Icebox**
  - Open Focus on a task whose session was ended. It offers "Start new session", and the count starts over.
  - Needs S164 · From SPEC §7.1
  - Waits for S164, which adds End session.
- [ ] **S165 · Get asked before starting a second session** `S 2` `Feature` · **Unstarted**
  - Start Focus on another task. It asks to end the current one first.
  - Needs S156 · From FOC-07
- [ ] **S166 · Check off to-dos while I focus** `S 2` `Feature` · **Unstarted**
  - Tick or delete to-dos under the timer. They save at once.
  - Needs S139, S156 · From FOC-04
- [ ] **S167 · See today's sessions while I focus** `Q 1` `Feature` · **Unstarted**
  - A second tab lists today's sessions and breaks.
  - Needs S156, S168 · From FOC-04
- [ ] **S168 · My focus sessions are saved** `M 3` `Feature` · **Unstarted**
  - Each session keeps its blocks and breaks. They never change task time or velocity.
  - Needs S155 · From FOC-10

### Notifications

- [ ] **S169 · Get told when a block or break is over** `M 3` `Feature` · **Unstarted**
  - With the phone locked, an alert comes at the right time for each kind.
  - Needs S155 · From FOC-11
- [ ] **S170 · Alerts follow when I pause, resume or end** `Q 1` `Feature` · **Unstarted**
  - Pause a session and no alert comes. Resume it, and the alert comes at the new time.
  - Needs S169 · From FOC-11
- [ ] **S171 · Choose whether to allow notifications** `S 2` `Feature` · **Unstarted**
  - It asks on your first focus session and says why. Focus still works if you say no.
  - Needs S169 · From FOC-12

---

## Settings

- [ ] **S216 · Decide which settings ship in 1.0** `Q 1` `Chore` · **Unstarted**
  - The list is in the spec. Settings that are left out move to the Icebox.
  - From SET-01
- [ ] **S172 · Open Settings and see the app version** `Q 1` `Feature` · **Unstarted**
  - Shows the weekly schedule, About and the version.
  - Needs S121 · From SET-01
- [ ] **S173 · Choose light, dark or system appearance** `S 2` `Feature` · **Unstarted**
  - The whole app changes at once and remembers it.
  - Needs S172, S216 · From SET-01
- [ ] **S174 · Hide the time spent on tasks** `S 2` `Feature` · **Unstarted**
  - Off hides time everywhere but keeps recording it. Focus still shows its timer.
  - Needs S48, S172, S216 · From SET-01, FND-09
- [ ] **S175 · Turn sounds off** `S 2` `Feature` · **Unstarted**
  - Finishing a task is silent, but you still feel it.
  - Needs S33, S172, S216 · From SET-02
- [ ] **S176 · Choose which focus alerts I get** `S 2` `Feature` · **Unstarted**
  - Separate switches for focus blocks, breaks, long breaks and sound.
  - Needs S169, S172, S216 · From SET-03
- [ ] **S177 · See when notifications are off in iOS** `Q 1` `Feature` · **Unstarted**
  - Settings says so, and can take you there.
  - Needs S169, S172 · From SET-03

---

## Later, Done and Stats

### Later

- [ ] **S178 · Park tasks in Later** `S 2` `Feature` · **Unstarted**
  - Later lists tasks you've set aside. New ones go to the bottom.
  - Needs S121 · From LATER-01
- [ ] **S179 · Reorder tasks in Later** `Q 1` `Feature` · **Unstarted**
  - Drag a task, and the order holds.
  - Needs S178 · From LATER-01
- [ ] **S205 · See a hint when Later is empty** `Q 1` `Feature` · **Unstarted**
  - "Ideas for someday live here."
  - Needs S178 · From SPEC §9.9
  - No picture has been designed yet.

### Done

- [ ] **S180 · Look back at finished tasks by week** `M 3` `Feature` · **Unstarted**
  - Newest week first, with points and total time for each.
  - Needs S35, S48, S121 · From DONE-01
- [ ] **S181 · Reopen a task from Done** `S 2` `Feature` · **Unstarted**
  - It goes to the bottom of In progress. Undo brings back its week and points.
  - Needs S180 · From DONE-01
- [ ] **S206 · See a hint when Done is empty** `Q 1` `Feature` · **Unstarted**
  - "Finished tasks land here at the end of each week."
  - Needs S180 · From SPEC §9.9
  - No picture has been designed yet.

### Stats

- [ ] **S182 · See my velocity over time** `M 3` `Feature` · **Unstarted**
  - A bar for each week, with a line for the average.
  - Needs S56, S121 · From STATS-01
- [ ] **S183 · See this week's totals** `Q 1` `Feature` · **Unstarted**
  - Matches the ring on Home.
  - Needs S54, S182 · From STATS-01
- [ ] **S184 · See where my time went** `S 2` `Feature` · **Unstarted**
  - Tasks ranked by time spent.
  - Needs S48, S182 · From STATS-01
- [ ] **S185 · See how many focus sessions I finished** `Q 1` `Feature` · **Unstarted**
  - Matches the sessions you completed.
  - Needs S168, S182 · From STATS-01

---

## Everywhere

### Quick actions

- [ ] **S186 · Swipe a task to move, edit or delete it** `M 3` `Feature` · **Unstarted**
  - Swipe left for Delete, Move to Later and Edit. A full swipe does nothing by itself, and Undo works. VoiceOver offers the same actions.
  - Needs S99, S178 · From X-06
- [ ] **S187 · Swipe a task to focus on it** `Q 1` `Feature` · **Unstarted**
  - Only focus tasks in progress show it.
  - Needs S146, S156 · From X-06
- [ ] **S188 · Long-press a task for the same actions** `S 2` `Feature` · **Unstarted**
  - The menu has the row's swipe actions, with Delete on its own.
  - Needs S186 · From X-05
- [ ] **S189 · Move a started task back to Next** `S 2` `Feature` · **Unstarted**
  - Long-press a task in progress. It goes to the top of Next, its time stops, and Undo puts it back.
  - Needs S99, S188 · From X-05

### Accessibility

- [ ] **S190 · Use Home with VoiceOver** `S 2` `Feature` · **Unstarted**
  - The title, menu, Done, Finish and Reopen all read correctly. Rows also read their size, due date and time.
  - From X-02, HOME-01, HOME-06
- [ ] **S217 · Use the Next screen with VoiceOver** `Q 1` `Feature` · **Unstarted**
  - Every row, control and total reads clearly, and everything can be reached.
  - Needs S101 · From X-02
- [ ] **S218 · Use Later and Done with VoiceOver** `Q 1` `Feature` · **Unstarted**
  - Every row, control and total reads clearly, and everything can be reached.
  - Needs S178, S180 · From X-02
- [ ] **S219 · Use the task editor with VoiceOver** `S 2` `Feature` · **Unstarted**
  - Every row, control and total reads clearly, and everything can be reached.
  - Needs S127 · From X-02
- [ ] **S220 · Use the Focus screen with VoiceOver** `S 2` `Feature` · **Unstarted**
  - The time left and phase are read as words, such as "14 minutes 32 seconds left, focus 2 of 4". Every control can be reached.
  - Needs S157 · From X-02
- [ ] **S221 · Use the side menu, Stats and Settings with VoiceOver** `Q 1` `Feature` · **Unstarted**
  - Every row, control and total reads clearly, and everything can be reached.
  - Needs S121, S172, S182 · From X-02
- [ ] **S191 · Read Home at the largest text sizes** `M 3` `Feature` · **Unstarted**
  - Titles get about four lines and nothing is cut off. It needs work from the third largest size up.
  - From X-03, HOME-01
- [ ] **S222 · Read the Next screen at the largest text sizes** `Q 1` `Feature` · **Unstarted**
  - Nothing is cut off, and everything can be scrolled to.
  - Needs S101 · From X-03
- [ ] **S223 · Read Later and Done at the largest text sizes** `Q 1` `Feature` · **Unstarted**
  - Nothing is cut off, and everything can be scrolled to.
  - Needs S178, S180 · From X-03
- [ ] **S224 · Read the task editor at the largest text sizes** `S 2` `Feature` · **Unstarted**
  - Nothing is cut off, and everything can be scrolled to.
  - Needs S127 · From X-03
- [ ] **S225 · Read the Focus screen at the largest text sizes** `Q 1` `Feature` · **Unstarted**
  - Nothing is cut off, and everything can be scrolled to.
  - Needs S157 · From X-03
- [ ] **S226 · Read the side menu, Stats and Settings at the largest text sizes** `Q 1` `Feature` · **Unstarted**
  - Nothing is cut off, and everything can be scrolled to.
  - Needs S121, S172, S182 · From X-03
- [ ] **S192 · Use every screen without motion** `S 2` `Feature` · **Unstarted**
  - With Reduce Motion on, slides and pulses become fades.
  - From X-04
- [ ] **S193 · Check every screen in light and dark** `S 2` `Chore` · **Unstarted**
  - Nothing is hard to read in either. Problems become bugs.
  - From X-01

### Screen sizes

- [ ] **S194 · Read comfortably in a wide window** `M 3` `Feature` · **Unstarted**
  - Content sits in a centered column on an unfolded iPhone Duo. ⊕ stays in the window's corner.
  - From X-07
- [ ] **S195 · Fold and unfold without losing my place** `S 2` `Feature` · **Unstarted**
  - Unfold while editing or scrolled down. You stay where you were.
  - From X-07

### Typing

- [ ] **S196 · Learn if a custom title field can work** `S 2` `Chore` · **Unstarted**
  - A small test answers the questions on keyboard focus, row height and undo.
  - From X-08
- [ ] **S197 · One title field that never holds a line break** `L 4` `Chore` · **Unstarted**
  - Tasks, to-dos and the editor share it. Return and pastes behave as they do now.
  - Needs S196 · From X-08

---

## Release

### Before TestFlight

- [ ] **S198 · Choose what to measure and with which tool** `S 2` `Chore` · **Unstarted**
  - A short list of questions, the events that answer them, and a privacy check.
  - From BETA-01
- [ ] **S199 · Add analytics without personal data** `S 2` `Chore` · **Unstarted**
  - Events arrive from a test build. Task titles are never sent.
  - Needs S198 · From BETA-01
- [ ] **S213 · Settle the app's name** `Q 1` `Chore` · **Unstarted**
  - The exact name Velocity is taken on the App Store. The final name is reserved in App Store Connect and used in the app.
  - From Marketing/Name.md
  - The shortlist is in `Marketing/Name.md`.
- [ ] **S211 · Publish the support and privacy pages** `S 2` `Chore` · **Unstarted**
  - Both are live, with a contact email. The privacy page says what's stored, where, and what syncs.
  - Needs S213 · From Marketing/launch-plan.md
- [ ] **S210 · Invite testers with a TestFlight link** `S 2` `Chore` · **Unstarted**
  - Someone outside the project installs the app from a public link.
  - Needs S199, S211 · From Marketing/launch-plan.md

### Before the App Store

- [ ] **S200 · See my tasks on all my devices** `M 3` `Feature` · **Unstarted**
  - Add, change and reorder tasks on two devices. Nothing is lost or doubled.
  - From REL-01
- [ ] **S227 · See my to-dos, comments and history on all my devices** `S 2` `Feature` · **Unstarted**
  - Focus sessions sync too. Velocity and time spent match on both devices.
  - Needs S200 · From REL-01
- [ ] **S201 · Test sync when two devices change the same things** `M 3` `Chore` · **Unstarted**
  - Order, history and running focus sessions come out right after both were offline.
  - Needs S200, S227 · From REL-01, FND-14
- [ ] **S202 · Get focus alerts only on the device I started on** `S 2` `Feature` · **Unstarted**
  - Start on one device. The other one stays quiet.
  - Needs S200 · From REL-02
- [ ] **S212 · Prepare the App Store page** `M 3` `Chore` · **Unstarted**
  - Description, screenshots and privacy answers are ready. The screenshots use sample tasks that match Dana's week.
  - Needs S211, S213 · From Marketing/launch-plan.md
