//
//  HomeView.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/29/26.
//

import os
import SwiftUI
import SwiftData

struct HomeView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    @Query(sort: HomeSections.order) private var tasks: [TaskItem]
    
    @FocusState private var focusedTaskID: UUID?
    @State private var scrollTargetID: UUID?
    /// Keeps the row being edited clear of the keyboard and ⊕ (SPEC §9.4).
    @State private var editingRowVisibility = EditingRowVisibility()
    /// Scrolls the list for ``editingRowVisibility``.
    @State private var listScroller = ListScroller()
    /// Bumped to check whether the row being edited needs to scroll into view. The `.task(id:)` that does it starts
    /// again whenever this changes.
    @State private var revealGeneration = 0
    @State private var editingTaskID: UUID?
    /// Bumped when a drop into another section is rejected (see the reorder container). The reorderable
    /// sections include it in their identity, so a change makes SwiftUI rebuild them from `@Query`, which puts
    /// back the row the list had already moved on screen.
    @State private var rejectedDropCount = 0
    
    @State private var isFinishedExpanded = false

    /// The window's safe area, without the keyboard. ⊕ and the end of the list are placed from the window's edges
    /// (SPEC §9.3), so both take it into account.
    @State private var safeArea = EdgeInsets()
    /// The bottom edge of the list: the top of the keyboard, or of the bottom safe area, in window coordinates.
    ///
    /// Only the bottom is state. The top follows the navigation bar, which moves on every frame while the large
    /// title collapses, and redrawing Home on every frame made scrolling stutter. It goes straight to
    /// ``EditingRowVisibility`` instead, which isn't observed.
    @State private var listBottom: CGFloat = 0
    /// The top edge of ⊕, in window coordinates.
    @State private var addButtonTop: CGFloat = .infinity
    
    /// Finished tasks whose rows haven't moved into Finished yet (HOME-10, decision 91). `HomeSections` keeps
    /// them in In progress; emptying the set moves them. Not saved: after a relaunch they're simply in Finished.
    ///
    /// Kept in an observable object so a row's card can read it directly (see ``RowCard``).
    @State private var cards = HomeCards()
    private var waitingIDs: Set<UUID> {
        get { cards.waitingIDs }
        nonmutating set { cards.waitingIDs = newValue }
    }
    /// Bumped to (re)start the wait before waiting rows move (see ``restartWait()``). The `.task(id:)` that runs
    /// the wait restarts whenever this changes, so every finish restarts it for all waiting rows and they move
    /// together.
    @State private var finishGeneration = 0
    /// The wait is over and the Finished header is opening, just before the week's first finished rows move into it
    /// (S37, decision 100). Off again once they move, or if they're all un-finished first.
    @State private var isMakingRoomForFinished = false
    /// When the wait last started again: the last finish, hold change or scroll movement. The wait ends
    /// `finishMoveDelay` after this. A reference, so scrolling can update it on every frame without
    /// redrawing Home (see ``WaitActivity``).
    @State private var waitActivity = WaitActivity()

    private var taskStore: TaskStore { TaskStore(modelContext: modelContext) }

    /// Whether the user is busy, so waiting rows must not move yet (HOME-10, decision 91, rev. 53–54): a row is
    /// being edited.
    ///
    /// Only holds the timer. When it changes, the wait restarts (`.onChange` → ``restartWait()``): when the user
    /// becomes busy, the running wait is replaced by one that won't move rows; when they stop, a full wait starts
    /// again. The other ways rows move (background, opening Finished, leaving Home) ignore it.
    ///
    /// Scrolling isn't a hold: it pushes the wait back instead (``waitActivity``), because `onScrollPhaseChange`
    /// doesn't fire for this `List` (iOS 27.2), so a resting finger can't be seen. Dragging a row can't be seen
    /// either: `onDragSessionUpdated` doesn't fire for `List` reorder drags.
    private var isHoldingWait: Bool {
        editingTaskID != nil
    }

    var body: some View {
        
        let sections = HomeSections(
            tasks: tasks,
            waitingIDs: waitingIDs,
            isMakingRoomForFinished: isMakingRoomForFinished
        )
        
        ZStack(alignment: .bottomTrailing) {
            VStack(alignment: .leading) {
                ScrollViewReader { proxy in
                    List {
                        Section {
                            if sections.showsNothingInProgress {
                                HStack(spacing: 14) {
                                    Image(systemName: "arrow.down")
                                        .font(.body)
                                        .foregroundStyle(.secondary)
                                        .accessibilityHidden(true)

                                    VStack(alignment: .leading) {
                                        Text("Nothing in progress")
                                            .font(Tokens.Typography.rowTitle)
                                            .foregroundStyle(.primary)
                                        Text("Tap Start on a task below.")
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, Tokens.Spacing.rowPaddingVertical)
                                .padding(.horizontal, Tokens.Spacing.cardPaddingHorizontal)
                                .background {
                                    RoundedRectangle(cornerRadius: Tokens.Radius.card, style: .continuous)
                                        .strokeBorder(Color(.checkboxBorder), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                                }
                                .listRowInsets(EdgeInsets(top: Tokens.Spacing.rowGap / 2, leading: 0, bottom: Tokens.Spacing.rowGap / 2, trailing: 0))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .accessibilityElement(children: .combine)
                            }
                            ForEach(sections.inProgress) { task in
                                // Each In progress task is its own card (SPEC §9.1). Every row on Home draws its
                                // card itself (see RowCard). clearListRow goes on the ForEach, after
                                // .reorderable: on the row inside the closure the list ignores it.
                                row(for: task)
                            }
                            .reorderable(collectionID: TaskList.inProgress)
                            .clearListRow()
                        } header: {
                            // No header behind the full-screen empty state. Otherwise always titled; the totals
                            // are hidden while In progress is empty (SPEC rev. 45).
                            if !sections.showsEmptyScreen {
                                let summary = sections.inProgressSummary
                                SectionHeader(
                                    title: "In progress",
                                    detail: sections.showsNothingInProgress ? nil : Text("^[\(summary.count) task](inflect: true) · \(summary.points) pts")
                                )
                                .background(ListScrollerAnchor(scroller: listScroller))
                            }
                        }
                        .id("inProgress-\(rejectedDropCount)")
                        
                        let summary = sections.finishedSummary
                        if sections.showsFinished {
                            Section {
                                Button {
                                    toggleFinishedGroup()
                                } label: {
                                    HStack {
                                        Text("Finished")
                                            .font(Tokens.Typography.rowTitle)
                                            .foregroundStyle(Color.primary)
                                        Spacer()
                                        // No count while the header opens for the week's first rows.
                                        if !sections.finished.isEmpty {
                                            Text("^[\(summary.count) task](inflect: true) · \(summary.points) pts")
                                                .font(.footnote)
                                                .foregroundStyle(Color.secondary)
                                        }
                                        Image(systemName: "chevron.down")
                                            .rotationEffect(.degrees(isFinishedExpanded ? 180 : 0))
                                            .font(.footnote.weight(.semibold))
                                    }
                                    .rowCard(.single)
                                    .contentShape(.rect)
                                }
                                .buttonStyle(.plain)
                                .clearListRow()
                                .foregroundStyle(Color.secondary)
                                .accessibilityValue(isFinishedExpanded ? "Expanded" : "Collapsed")
                            }

                            if isFinishedExpanded {
                                Section {
                                    ForEach(sections.finished) { task in
                                        row(for: task)
                                    }
                                    .clearListRow()
                                }
                            }
                        }

                        Section {
                            if sections.showsNothingUpNext {
                                Text("Nothing up next.")
                                    .font(.body)
                                    .foregroundStyle(Color.secondary)
                                    .listRowInsets(EdgeInsets(top: 0, leading: Tokens.Spacing.sectionHeaderInset, bottom: 0, trailing: Tokens.Spacing.sectionHeaderInset))
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                            }
                            ForEach(sections.next) { task in
                                row(for: task)
                            }
                            .reorderable(collectionID: TaskList.next)
                            .clearListRow()
                        } header: {
                            if sections.next.isEmpty {
                                if sections.showsNothingUpNext {
                                    SectionHeader(title: "Next", topInset: Tokens.Spacing.homeSectionGap)
                                }
                            } else {
                                SectionHeader(
                                    title: "This week",
                                    detail: Text("8 / 14 pts"),   // PLACEHOLDER (HOME-05): planned / capacity once Next is grouped
                                    topInset: Tokens.Spacing.homeSectionGap
                                )
                            }
                        }
                        .id("next-\(rejectedDropCount)")

                    }
                    .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y } action: { _, _ in
                        // Runs on every frame of a scroll, so it only stamps the time: no @State write, no redraw.
                        // The wait's loop sees the new time when it wakes and sleeps again.
                        guard !waitingIDs.isEmpty else { return }
                        waitActivity.last = .now
                    }
                    .environment(\.defaultMinListRowHeight, 0)
                    // One small gap between all sections, so the Finished card sits as close to the In progress
                    // cards as they sit to each other. Titled sections add their own space above the title
                    // (SectionHeader's topInset): a section's spacing applies on both sides of it, so per-section
                    // values can't give Finished a small gap above and a large one below.
                    .listSectionSpacing(Tokens.Spacing.rowGap)
                    .contentMargins(.horizontal, Tokens.Spacing.screenHorizontal, for: .scrollContent)
                    .reorderContainer(for: TaskItem.self, in: TaskList.self) { difference in
                        doneEditing()
                        guard difference.sources.count == 1,
                              let sourceID = difference.sources.first,
                              let sourceTask = tasks.first(where: { $0.id == sourceID }) else { return }

                        // Rows can't be dragged between sections (SPEC §9.3; Start and Unstart are the only ways
                        // across). iOS 27 can't keep a drag inside its section, so reject the drop here. Moving
                        // it anyway would be wrong: keys are global, so the row would land at a new position in
                        // its own section. Nothing changes in @Query, so SwiftUI wouldn't move back the row the
                        // list has already moved on screen; rebuild the sections instead (rejectedDropCount).
                        // Deferred to the next main-actor turn, so the list finishes its drop first. HOME-03 has
                        // the device findings.
                        //
                        // This also rejects a drop of a waiting row (HOME-10): its task is already finished, and
                        // finished tasks have no user-set order. Known issue, accepted (SPEC §8.5, rev. 57): a
                        // waiting row can still be dragged, and if the wait ends mid-drag the row below vanishes
                        // until the drop. iOS 27.2 has no per-row way to stop a drag: `.moveDisabled` is ignored by
                        // `.reorderable`, and a `dragContainer` returning an empty payload didn't stop the lift
                        // (both tried on the device). Re-check in later iOS releases. Fallback if testers hit it:
                        // `reorderContainer(isEnabled:)` off during the timed wait only (not the VoiceOver wait).
                        guard sourceTask.list == difference.destination.collectionID else {
                            Task { @MainActor in rejectedDropCount += 1 }
                            return
                        }

                        switch difference.destination.position {
                        case .before(let targetID):
                            if let destinationTask = tasks.first(where: { $0.id == targetID }) {
                                moveTask(sourceTask, before: destinationTask)
                            }
                        case .end:
                            moveTask(sourceTask, before: nil)
                        }
                    }
                    .sensoryFeedback(.warning, trigger: rejectedDropCount)
                    .onChange(of: focusedTaskID) { oldValue, newValue in
                        // Focus left the row being edited (keyboard dismissed, the user moved to another row, or
                        // Return on an empty row): stop editing it. Only react when focus leaves *the editing row*,
                        // so switching to a new row (editingTaskID already points at it, its field not yet focused)
                        // isn't undone. This is the one place where editing ends and the task is kept or discarded.
                        if oldValue == editingTaskID && newValue != editingTaskID {
                            editingTaskID = newValue
                        }

                        if let oldValue, let task = tasks.first(where: { $0.id == oldValue }) {
                            saveOrDiscard(task)
                        }
                    }
                    .scrollContentBackground(.hidden)
                    // Safe area padding, not a content margin: `scrollTo` stops at the safe area, but ignores margins.
                    .safeAreaPadding(.bottom, bottomClearance)
                    .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y } action: { _, offset in
                        editingRowVisibility.scrolled(to: offset)
                    }
                    .onChange(of: editingTaskID) { _, newValue in
                        if let newValue {
                            editingRowVisibility.editingStarted(newValue)
                            revealGeneration += 1
                        } else {
                            editingRowVisibility.editingEnded()
                        }
                    }
                    .task(id: revealGeneration) { await revealEditingRow(with: proxy) }
                    // Scroll to a new row once it's in the list. @Query adds a new task after scrollTargetID
                    // is set, so scrolling right away finds no row and does nothing. The row must be on screen
                    // before it can take focus: List only creates rows near the screen, and the row's TextField
                    // sets focus in onAppear.
                    .onChange(of: isScrollTargetListed) { _, newValue in
                        guard newValue else { return }
                        scrollTargetID = nil
                        revealGeneration += 1
                    }
                    .task(id: finishGeneration) {
                        guard !waitingIDs.isEmpty else { return }
                        // Sleep until the deadline, then check it again: scrolling may have pushed it back while
                        // this slept. Rows move only once a full delay has passed since the last activity.
                        let delay = Duration.seconds(Tokens.Motion.finishMoveDelay)
                        while true {
                            let deadline = waitActivity.last + delay
                            guard deadline > ContinuousClock.now else { break }
                            do {
                                try await Task.sleep(until: deadline, clock: .continuous)
                            } catch {
                                return   // cancelled: the wait was restarted, or the view went away
                            }
                        }
                        guard !isHoldingWait else { return }
                        // The first rows of the week: open the Finished header first. When both happened at once, the
                        // task seemed to turn into the header.
                        if !hasFinishedRows {
                            withAnimation(Tokens.Motion.quick) { isMakingRoomForFinished = true }
                            do {
                                try await Task.sleep(for: .seconds(Tokens.Motion.finishedHeaderDelay))
                            } catch {
                                return   // cancelled: another task was finished. The header stays while both wait.
                            }
                        }
                        moveWaitingRows()
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { top in
                editingRowVisibility.clearTopChanged(to: top)
            }
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { bottom in
                listBottom = bottom
                clearBottomChanged()
            }
            .overlay {
                if sections.showsEmptyScreen {
                    HomeEmptyStateView()
                        // Centered on the whole screen, as mocked (HOME-14), not on the space below the bar.
                        // The large title makes the bar much taller, which pushed the caption down onto the
                        // ⊕ arrow.
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .ignoresSafeArea(.container)
                }
            }
            ZStack {
                Button {
                    addTask()
                } label: {
                    Image(systemName: "plus")
                        .frame(width: Tokens.Size.addButton, height: Tokens.Size.addButton)
                        .font(.system(size: Tokens.Icon.addButtonSize, weight: Tokens.Icon.addButtonWeight))
                        .background(Color(.action), in: .circle)
                        .foregroundStyle(.white)
                }
                .accessibilityShowsLargeContentViewer {
                    Label("Add task", systemImage: "plus")
                }
                .accessibilityLabel("Add task")
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { top in
                    addButtonTop = top
                    clearBottomChanged()
                }
                .overlay(alignment: .topLeading) {
                    if showsEmptyStateArrow(sections: sections) {
                        Image(.emptyStateArrow)
                            .foregroundStyle(Color(.action))
                        // Move the artwork up/left so its tip lands just outside the circle's top-leading corner.
                            .offset(x: -(Tokens.EmptyState.arrowTip.x + Tokens.EmptyState.arrowGap),
                                    y: -(Tokens.EmptyState.arrowTip.y + Tokens.EmptyState.arrowGap))
                            .accessibilityHidden(true)
                            .allowsHitTesting(false)
                            .transition(.opacity)
                    }
                }
                .padding(addButtonPadding)
                .shadow(color: Color(.action).opacity(Tokens.Shadow.addButtonOpacity),
                        radius: Tokens.Shadow.addButtonRadius,
                        y: Tokens.Shadow.addButtonY)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            // Only the edges ⊕ uses: the top changes on every frame while the large title collapses.
            .onGeometryChange(for: EdgeInsets.self) { proxy in
                EdgeInsets(top: 0, leading: 0, bottom: proxy.safeAreaInsets.bottom, trailing: proxy.safeAreaInsets.trailing)
            } action: { safeArea = $0 }
            .ignoresSafeArea(.keyboard)
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                } label: {
                    Image(systemName: "line.3.horizontal")
                        .foregroundStyle(Color(.action))
                }
                .accessibilityLabel("Menu")
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Done", systemImage: "checkmark") {
                    doneEditing()
                }
                .accessibilityIdentifier("doneEditingButton")
            }
            .hidden(focusedTaskID == nil)
        }
        // Background moves waiting rows at once (decision 91). Only .background: .inactive also fires for Control Center and the app switcher, which shouldn't move rows.
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                moveWaitingRows()
            }
        }
        // Tells the rows which tasks share a card (see HomeCards).
        .onChange(of: sections.finished.map(\.id), initial: true) { _, ids in
            cards.setFinished(ids)
        }
        .onChange(of: sections.next.map(\.id), initial: true) { _, ids in
            cards.setNext(ids)
        }
        .onChange(of: isHoldingWait) {
            restartWait()
        }
        .onDisappear {
            moveWaitingRows()
        }
        .navigationTitle("Current")
        .navigationSubtitle("Week of Nov 22 – 28") // PLACEHOLDER (FND-07)
        .toolbarTitleDisplayMode(.large)
        .background(Color(.appBackground))
    }
    
    /// A Home section title with an optional detail on the right ("2 tasks · 4 pts"), lined up with the cards.
    private struct SectionHeader: View {
        let title: LocalizedStringKey
        var detail: Text? = nil
        /// Extra space above the title. 0 for the first section; `Tokens.Spacing.homeSectionGap` for titled
        /// sections further down, so each group reads as separate from the cards above it.
        var topInset: CGFloat = 0
        var body: some View {
            HStack {
                Text(title)
                    .font(Tokens.Typography.sectionTitle)
                    .foregroundStyle(Color.primary)
                Spacer()
                if let detail {
                    detail
                        .font(.footnote)
                        .foregroundStyle(Color.secondary)
                }
            }
            .padding(EdgeInsets(top: topInset, leading: Tokens.Spacing.sectionHeaderInset, bottom: Tokens.Spacing.headerToContent, trailing: Tokens.Spacing.sectionHeaderInset))
            // Opaque, so a row gliding to another section passes behind the title instead of mixing with its text.
            .background(Color(.appBackground))
            .listRowInsets(EdgeInsets())
        }
    }
    
    private func doneEditing() {
        focusedTaskID = nil
    }
    
    private func row(for task: TaskItem) -> some View {
        TaskTitleRow(task: task, editingTaskID: $editingTaskID, focusedTaskID: $focusedTaskID) { text in
            handleLineBreak(text, in: task)
        } onStart: {
            startTask(task)
        } onFinish: {
            finishTask(task)
        } onReopen: {
            // A waiting row hasn't moved yet: un-finish it in place. Otherwise it's in Finished: reopen it.
            if waitingIDs.contains(task.id) {
                unfinishTask(task)
            } else {
                reopenTask(task)
            }
        }
        .modifier(RowCard(task: task, cards: cards))
        .modifier(EditingRowTracker(
            task: task,
            isEditing: task.id == editingTaskID,
            visibility: editingRowVisibility
        ) { revealGeneration += 1 })
    }
    
    private func saveOrDiscard(_ task: TaskItem) {
        withAnimation {
            Logger.persistence.attempt("Couldn't save task", taskID: task.id) {
                try taskStore.saveOrDiscard(task)
            }
        }
    }
    
    private func addTask() {
        withAnimation {
            Logger.persistence.attempt("Couldn't add task") {
                let newTask = try taskStore.addTask()
                editingTaskID = newTask.id   // the row's TextField sets focus once it appears
                scrollTargetID = newTask.id
            }
        }
    }
    
    private func moveTask(_ task: TaskItem, before target: TaskItem?) {
        Logger.persistence.attempt("Couldn't move task", taskID: task.id) {
            try taskStore.move(task, before: target)
        }
    }
    
    /// Return or a multi-line paste in a row (SPEC §9.4).
    private func handleLineBreak(_ text: String, in task: TaskItem) {
        // Only the row being edited can change tasks. On a device, a row leaving editing can report its
        // text again (still containing the line break the model rejected), which created a duplicate row.
        // The simulator may not reproduce this, so don't remove the check based on simulator testing.
        guard task.id == editingTaskID else { return }
        withAnimation {
            Logger.persistence.attempt("Couldn't add new tasks", taskID: task.id) {
                let newTasks = try taskStore.applyLineBreaks(text, in: task)
                if let lastTask = newTasks.last {
                    // New rows: edit the last one. Its TextField sets focus once it appears (as in addTask).
                    editingTaskID = lastTask.id
                    scrollTargetID = lastTask.id
                } else if !task.hasTitle {
                    // Return on an empty row ends adding. Clearing focus triggers onChange(of: focusedTaskID),
                    // which discards the blank task. Otherwise (e.g. a pasted "Milk\n"), keep editing this row.
                    editingTaskID = nil
                    focusedTaskID = nil
                }
            }
        }
    }
    
    private func startTask(_ task: TaskItem) {
        withAnimation {
            Logger.persistence.attempt("Couldn't start task", taskID: task.id) {
                doneEditing()
                try taskStore.start(task)
            }
        }
    }
    
    private func finishTask(_ task: TaskItem) {
        withAnimation {
            Logger.persistence.attempt("Couldn't finish task", taskID: task.id) {
                try taskStore.finish(task)
                waitingIDs.insert(task.id)
                restartWait()
            }
        }
    }
    
    private func unfinishTask(_ task: TaskItem) {
        withAnimation {
            Logger.persistence.attempt("Couldn't un-finish task", taskID: task.id) {
                try taskStore.unfinish(task)
                waitingIDs.remove(task.id)
                if waitingIDs.isEmpty { isMakingRoomForFinished = false }
            }
        }
    }
    
    private func reopenTask(_ task: TaskItem) {
        withAnimation {
            Logger.persistence.attempt("Couldn't reopen task", taskID: task.id) {
                try taskStore.reopen(task)
            }
        }
    }
    
    private func toggleFinishedGroup() {
        cards.isFinishedOpen = !isFinishedExpanded
        withAnimation(Tokens.Motion.quick) {
            isFinishedExpanded.toggle()
        }
        
        if isFinishedExpanded { moveWaitingRows() }
    }

    /// Whether the task to scroll to is in `tasks` yet. Becomes `true` whichever happens last:
    /// `scrollTargetID` being set, or `@Query` adding the new task.
    private var isScrollTargetListed: Bool {
        guard let scrollTargetID else { return false }
        return tasks.contains { $0.id == scrollTargetID }
    }
    
    /// Padding that puts ⊕ `addButtonInset` from the window's trailing and bottom edges. It's applied inside the safe
    /// area, so the safe area is subtracted. The bottom is negative with a home indicator: ⊕ reaches into that safe
    /// area on purpose. The trailing side never is: a deeper safe area (landscape) moves ⊕ in instead.
    private var addButtonPadding: EdgeInsets {
        EdgeInsets(
            top: 0,
            leading: 0,
            bottom: Tokens.Spacing.addButtonInset - safeArea.bottom,
            trailing: max(0, Tokens.Spacing.addButtonInset - safeArea.trailing)
        )
    }

    /// Scrolls the row being edited clear of the keyboard and ⊕, only if it's covered (see ``EditingRowVisibility``).
    private func revealEditingRow(with proxy: ScrollViewProxy) async {
        guard let editingTaskID else { return }
        do {
            // One frame, so the list has taken in a new keyboard height. A new row gets a few more: it isn't measured
            // until the list has laid it out.
            try await Task.sleep(for: .milliseconds(16))
            for _ in 0..<8 where !editingRowVisibility.isRowMeasured {
                try await Task.sleep(for: .milliseconds(16))
            }

            // The last row: the list animates its own end while a row is added there, which ListScroller can't follow.
            // A row that still isn't measured is far off screen, and only `scrollTo` can reach it.
            let isLastRow = tasks.last(where: { $0.list == .next })?.id == editingTaskID
            guard listScroller.canScroll, editingRowVisibility.isRowMeasured, !isLastRow else {
                return try await scrollToEditingRow(editingTaskID, with: proxy)
            }

            guard let distance = editingRowVisibility.distanceToReveal else { return }
            listScroller.scroll(by: distance)

            // Never leave the row covered: check once more after the movement.
            try await Task.sleep(for: .milliseconds(600))
            if let remaining = editingRowVisibility.distanceToReveal { listScroller.scroll(by: remaining) }
        } catch {
            return   // cancelled: something changed again, and a new check has started
        }
    }

    /// Scrolls with SwiftUI's `scrollTo`, for the rows ``ListScroller`` can't reach. Checks again twice, in case the
    /// keyboard was still moving: `scrollTo` would stop short.
    private func scrollToEditingRow(_ id: UUID, with proxy: ScrollViewProxy) async throws {
        for delay in [0, 350, 350] {
            try await Task.sleep(for: .milliseconds(delay))
            guard let anchor = editingRowVisibility.anchorToReveal else { return }
            withAnimation(.snappy) { proxy.scrollTo(id, anchor: anchor) }
        }
    }

    /// The lowest a row can reach without anything covering it: `addButtonListGap` above the keyboard, or above ⊕
    /// when no keyboard covers it.
    private var clearBottom: CGFloat {
        min(listBottom, addButtonTop) - Tokens.Spacing.addButtonListGap
    }

    /// Called straight from the measurements, not from `onChange(of: clearBottom)`: at launch the positions change
    /// several times in one frame, and SwiftUI drops the last `onChange`. That left a wrong value until the keyboard
    /// opened, and Home started a scroll it didn't need.
    private func clearBottomChanged() {
        editingRowVisibility.clearBottomChanged(to: clearBottom)
        revealGeneration += 1
    }

    /// Space kept free at the bottom of the list. Scrolled to its end, the last row stops here too.
    private var bottomClearance: CGFloat {
        max(0, listBottom - clearBottom)
    }

    private func showsEmptyStateArrow(sections: HomeSections) -> Bool {
        sections.showsEmptyScreen && !dynamicTypeSize.isAccessibilitySize
    }
    
    /// Moves every waiting finished row into Finished (HOME-10, decision 91). The one place that ends the wait.
    ///
    /// Emptying `waitingIDs` is all it takes: `HomeSections` then puts the tasks in Finished, and the rows glide
    /// there with `startGlide`. The tasks were saved as finished when they were tapped, so nothing is saved here.
    ///
    /// Called by:
    /// - the wait's `.task(id: finishGeneration)`, when the delay ends;
    /// - the app going to the background (`scenePhase` becomes `.background`);
    /// - opening the Finished group (`toggleFinishedGroup()`);
    /// - leaving Home (`onDisappear`); later also the side menu and "See all".
    ///
    /// A wait still running when this is called finds the set empty and does nothing, so it doesn't need
    /// cancelling. Returns early when nothing is waiting, so the frequent callers (`onDisappear`, opening
    /// Finished) don't write `@State` or start an animation for nothing.
    private func moveWaitingRows() {
        guard !waitingIDs.isEmpty else { return }

        withAnimation(Tokens.Motion.startGlide) {
            waitingIDs.removeAll()
            isMakingRoomForFinished = false
        }
    }
    
    /// Whether any task has already moved into Finished.
    private var hasFinishedRows: Bool {
        tasks.contains { $0.list == .finished && !waitingIDs.contains($0.id) }
    }

    /// Starts the full wait again for every waiting row, cancelling the one that's running. Called when a task is
    /// finished and when ``isHoldingWait`` changes. Un-finishing doesn't call it, so the other rows keep their timer.
    private func restartWait() {
        waitActivity.last = .now
        finishGeneration += 1
    }
}

/// When Home's finish wait last started again (HOME-10). A plain class, not `@Observable`, on purpose: SwiftUI
/// doesn't watch its properties, so writing `last` on every scroll frame doesn't redraw Home (writing `@State`
/// did, and made scrolling jitter). Only the wait's loop reads it.
@MainActor
private final class WaitActivity {
    var last = ContinuousClock.now
}

/// An in-memory container for previews, filled by `setup`.
private func previewContainer(_ setup: (ModelContext) -> Void = { _ in }) -> ModelContainer {
    let container = try! VelocitySchema.makeContainer(inMemory: true)
    setup(container.mainContext)
    return container
}

private func previewHome(_ container: ModelContainer) -> some View {
    NavigationStack {
        HomeView()
            .modelContainer(container)
    }
}

// Not private: TaskTitleRow's previews use it too.
extension ModelContext {
    /// Inserts a task for a preview and moves it to `state` (started first if finished, as in the app).
    @discardableResult
    func addPreviewTask(
        _ title: String,
        key: Double,
        state: TaskState = .unstarted,
        estimate: TaskEstimate = .quick,
        isFrozen: Bool = false
    ) -> TaskItem {
        let task = TaskItem(sortIndex: key)
        task.title = title
        task.estimate = estimate
        task.isFrozen = isFrozen
        insert(task)                      // first: transition needs the task in the context

        if state != .unstarted {
            task.transition(to: .started)
        }
        if state == .finished {
            task.transition(to: .finished)
        }
        return task
    }
}

#Preview("Empty") {
    let container = previewContainer()
    previewHome(container)
}

#Preview("Only frozen") {
    let container = previewContainer { context in
        context.addPreviewTask("Write chapter 3 summary", key: 0, estimate: .medium, isFrozen: true)
    }
    previewHome(container)
}

#Preview("Busy") {
    let container = previewContainer { context in
        context.addPreviewTask("Write chapter 3 summary", key: 0, state: .started, estimate: .medium)
        context.addPreviewTask("Renew car registration", key: 1, state: .started)
        context.addPreviewTask("Ship the onboarding flow", key: 2, state: .finished, estimate: .medium)
        context.addPreviewTask("Interview prep: system design", key: 3, estimate: .short)
        context.addPreviewTask("Plan the holiday grocery run and pick up the turkey order", key: 4, estimate: .short)
        context.addPreviewTask("Reply to the recruiter", key: 5, estimate: .short)
        context.addPreviewTask("Call Mom", key: 6)
        context.addPreviewTask("Book a dentist appointment and ask about the night guard", key: 7)
    }
    previewHome(container)
}

#Preview("Nothing in progress") {
    let container = previewContainer { context in
        context.addPreviewTask("Write chapter 3 summary", key: 0, estimate: .long)
        context.addPreviewTask("Renew car registration", key: 1)
        context.addPreviewTask("Call Mom", key: 2)
    }
    previewHome(container)
}

#Preview("Next empty") {
    let container = previewContainer { context in
        context.addPreviewTask("Write chapter 3 summary", key: 0, state: .started, estimate: .long)
        context.addPreviewTask("Renew car registration", key: 1, state: .started, estimate: .medium)
        context.addPreviewTask("Call Mom", key: 2, state: .started, estimate: .short)
    }
    previewHome(container)
}

#Preview("Only finished") {
    let container = previewContainer { context in
        context.addPreviewTask("Write chapter 3 summary", key: 0, state: .finished, estimate: .long)
        context.addPreviewTask("Renew car registration", key: 1, state: .finished, estimate: .medium)
        context.addPreviewTask("Call Mom", key: 2, state: .finished, estimate: .short)
    }
    previewHome(container)
}
