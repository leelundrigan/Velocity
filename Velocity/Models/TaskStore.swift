//
//  TaskStore.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/11/26.
//

import Foundation
import SwiftData

struct TaskStore {
    
    enum Error: Swift.Error {
        /// ``SortKey/between(_:and:count:)`` returned a different number of keys
        /// than requested. A bug: it returns exactly `count` keys or throws.
        case unexpectedKeyCount
    }
    
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// The sort index for a task added at the end of the list: one more than the highest
    /// remaining index, or `0` when there are no tasks.
    ///
    /// - Important: Don't add `fetchLimit = 1` (with a reverse sort) to make this cheaper.
    ///   A limited fetch is applied to the saved store first. If the task with the highest
    ///   index has an unsaved delete (a blank bottom row just discarded, before autosave),
    ///   it's dropped and the result comes back empty, so the new task gets `0` and sorts to
    ///   the top. Covered by `TaskStoreTests.addsAfterRemainingTasksWhenLastIsDeleted`.
    ///
    /// Fetching every task is cheap enough: only `sortIndex` is loaded, and even a few
    /// thousand tasks (the Done list grows over the years) take milliseconds.
    private func nextSortIndex() throws -> Double {
        var descriptor = FetchDescriptor<TaskItem>()
        descriptor.propertiesToFetch = [\TaskItem.sortIndex]
        let tasks = try modelContext.fetch(descriptor)
        guard let maxSortIndex = tasks.map(\.sortIndex).max() else { return 0 }
        return maxSortIndex + 1
    }
    
    /// The upper bound for new keys inserted directly below `task`, for
    /// ``SortKey/between(_:and:count:)``. Not a usable key itself.
    ///
    /// - In a middle row: the `sortIndex` of the task directly below `task`.
    /// - In the last row: `task.sortIndex + 1`, so the new keys come after every task.
    ///
    /// No `fetchLimit`, for the same reason as ``nextSortIndex()``: a limited fetch
    /// skips the real neighbour when it has an unsaved delete, which would put the
    /// new task at the end of the list. Covered by
    /// `TaskStoreTests.returnInsertsDirectlyBelowWhenNextRowIsDeleted`.
    private func sortIndexUpperBound(after task: TaskItem) throws -> Double {
        let sortIndex = task.sortIndex
        var descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate { $0.sortIndex > sortIndex }
        )
        descriptor.propertiesToFetch = [\TaskItem.sortIndex]
        let tasks = try modelContext.fetch(descriptor)
        guard let minSortIndex = tasks.map(\.sortIndex).min() else { return sortIndex + 1 }
        return minSortIndex
    }

    /// The lower bound for a key placed directly above `task`, for
    /// ``SortKey/between(_:and:count:)``: the highest `sortIndex` below
    /// `task.sortIndex`. Not a usable key itself.
    ///
    /// - In a middle or last row: the `sortIndex` of the task directly above `task`.
    /// - In the first row: `task.sortIndex - 1`, so the new key comes before every task.
    ///
    /// Every task is considered, including one being moved. If the result is the
    /// moved task's own key, it's already directly above `task`; ``move(_:before:)``
    /// uses this to detect a no-op drop.
    ///
    /// No `fetchLimit`, for the same reason as ``sortIndexUpperBound(after:)``.
    private func sortIndexLowerBound(before task: TaskItem) throws -> Double {
        let sortIndex = task.sortIndex
        var descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate { $0.sortIndex < sortIndex }
        )
        descriptor.propertiesToFetch = [\TaskItem.sortIndex]
        let tasks = try modelContext.fetch(descriptor)
        guard let maxSortIndex = tasks.map(\.sortIndex).max() else { return sortIndex - 1 }
        return maxSortIndex
    }

    /// Renumbers every task `0, 1, 2, …` in its current order, so each gap
    /// between neighbours is `1` again (FND-14). Doesn't save: the new indexes
    /// are pending changes, written by the next save or autosave, like the
    /// other changes `TaskStore` makes.
    ///
    /// Current order is `sortIndex`, then `createdAt` for tasks with the same
    /// index (duplicates left by older builds), so ties keep a stable order.
    /// Sorted in memory rather than in the fetch: the fetch includes unsaved
    /// inserts (a new row being edited) and skips unsaved deletes, as in
    /// ``nextSortIndex()``.
    ///
    /// Every task is renumbered, not one list: `sortIndex` is global until
    /// lists exist (FND-05). Only tasks whose index changes are written.
    private func rebalance() throws {
        let tasks = try modelContext.fetch(FetchDescriptor<TaskItem>())
            .sorted(using: [SortDescriptor(\TaskItem.sortIndex), SortDescriptor(\TaskItem.createdAt)])
        for (index, task) in tasks.enumerated() {
            let newIndex = Double(index)
            if task.sortIndex != newIndex { task.sortIndex = newIndex }
        }
    }

    /// Returns `count` keys strictly between the bounds that `bounds` returns,
    /// rebalancing once if they don't fit. The only place that handles
    /// ``SortKey/Error/noRoom``.
    ///
    /// 1. Read the bounds and ask ``SortKey/between(_:and:count:)`` for keys.
    /// 2. On `noRoom`: ``rebalance()``, then read the bounds **again** (the
    ///    renumbering changed them) and ask once more.
    /// 3. A second `noRoom` isn't caught. After a rebalance neighbours are `1`
    ///    apart, so it means a bug; it reaches the caller, which logs it.
    ///
    /// `bounds` is a closure so it can be read twice. Callers must not change
    /// anything before this returns, so the retry starts from a clean state.
    ///
    /// - Parameters:
    ///   - count: How many keys to return.
    ///   - bounds: Reads the current `lower` and `upper` keys for the insertion point.
    /// - Returns: `count` keys in increasing order.
    /// - Throws: A fetch error, or `noRoom` if the keys still don't fit after rebalancing.
    private func keys(
        count: Int,
        between bounds: () throws -> (lower: Double, upper: Double)
    ) throws -> [Double] {
        do {
            let (lower, upper) = try bounds()
            return try SortKey.between(lower, and: upper, count: count)
        } catch SortKey.Error.noRoom {
            try rebalance()
            let (lower, upper) = try bounds()
            return try SortKey.between(lower, and: upper, count: count)
        }
    }
    
    /// The key for a task joining In progress through Start or Reopen: currently the
    /// bottom of In progress.
    ///
    /// Start and Reopen must land in the same place (SPEC §3.4, decision 89), and user
    /// testing may move both to the top. Change the landing spot here only; the
    /// `startPutsTaskAtBottomOfInProgress` and `reopenPutsTaskAtBottomOfInProgress`
    /// tests then both have to change with it.
    ///
    /// Uses ``nextSortIndex()``, a key after *every* task, not just the started ones.
    /// Sections are filters over one global key order, so a key above everything is
    /// also above every started task, and it can't collide with another task's key.
    ///
    /// - Throws: A fetch error.
    private func inProgressLandingKey() throws -> Double {
        try nextSortIndex()
    }

    /// Creates a task and inserts it into the context, without saving.
    ///
    /// - Parameters:
    ///   - title: The new task's title.
    ///   - sortIndex: Where the task goes in the list. `nil` adds it at the end
    ///     (``nextSortIndex()``), as ⊕ does.
    /// - Returns: The new task.
    /// - Throws: An error if the next sort index can't be fetched.
    func addTask(title: String = "", sortIndex: Double? = nil) throws -> TaskItem {
        let sortIndex = try sortIndex ?? nextSortIndex()
        let newTask = TaskItem(sortIndex: sortIndex)
        newTask.title = title
        modelContext.insert(newTask)
        return newTask
    }
    
    /// Decides what happens to a task once editing it has ended: a titled task
    /// is kept, a blank one is discarded.
    ///
    /// - Important: `save()` saves every pending change in the context, not
    ///   just `task`. Other unsaved tasks (for example, an empty row the user
    ///   has just moved to) are written too. They are discarded later, when
    ///   editing ends on them. A delete is not saved here; autosave or the
    ///   next save writes it.
    func saveOrDiscard(_ task: TaskItem) throws {
        if task.hasTitle {
            let trimmed = task.title.trimmingCharacters(in: .whitespaces)
            if trimmed != task.title { task.title = trimmed }
            if modelContext.hasChanges { try modelContext.save() }
        } else {
            modelContext.delete(task)
        }
    }
    
    /// Handles a title edit that contains line breaks, the way Reminders
    /// handles Return and multi-line pastes (SPEC §9.4).
    ///
    /// `text` is the full contents of the title field after the edit.
    /// `task.title` still holds the title from before the edit, because the
    /// row intercepts line breaks before they reach the model.
    ///
    /// - **Return** (see ``isReturn(_:in:)``): the title is left unchanged,
    ///   wherever the cursor was. A titled row gets one new empty task; a blank
    ///   row gets none (the caller then ends adding).
    /// - **Paste** (anything else): each non-blank line, trimmed, becomes a
    ///   task. The first replaces `task`'s title; the rest are new tasks.
    ///
    /// ```swift
    /// // title "Buy milk", text "Buy \nmilk"  → title "Buy milk", new: [""]
    /// // title "",         text "\n"          → title "",         new: []
    /// // title "",         text "1\n3\n "     → title "1",        new: ["3"]
    /// // title "",         text "\nMilk"      → title "Milk",     new: []
    /// ```
    ///
    /// New tasks are inserted directly below `task`, in order (see
    /// ``createTasks(with:after:)``). This method doesn't save; keeping or
    /// discarding each task is decided by ``saveOrDiscard(_:)`` when editing on
    /// it ends. Autosave may still write the unsaved tasks to disk before then.
    ///
    /// - Parameters:
    ///   - text: The field's full text, including line breaks.
    ///   - task: The task being edited. Its title may be updated in place.
    /// - Returns: The newly created tasks in order, or an empty array if none
    ///   were needed. An empty array doesn't mean adding has ended: a paste
    ///   of a single line (`"Milk\n"`) also returns none, and the user keeps
    ///   editing `task`.
    /// - Throws: An error if the neighbouring sort index can't be fetched. When
    ///   the new tasks don't fit below `task`, every task is renumbered first
    ///   (see ``keys(count:between:)``), so ``SortKey/Error/noRoom`` only
    ///   reaches the caller if that fails, which would be a bug. A throw leaves
    ///   `task` unchanged: its title is only replaced after the new tasks are
    ///   created. Return on a blank row ends adding before any key is calculated.
    func applyLineBreaks(_ text: String, in task: TaskItem) throws -> [TaskItem] {
        if isReturn(text, in: task) {
            // A blank row ends adding. Check before calculating a key, so a full gap
            // below can't make Return fail here.
            guard task.hasTitle else { return [] }
            return try createTasks(with: [""], after: task)
        }
        
        let titles = text.trimmedLines().filter { !$0.isBlank }
        guard let first = titles.first else { return [] }
        
        let newTitles = Array(titles.dropFirst())
        // Change the title only once the new tasks exist, so a throw doesn't
        // leave the first line applied and the rest lost. createTasks changes
        // nothing before its keys exist, which also makes its rebalance retry safe.
        let tasks = try createTasks(with: newTitles, after: task)
        task.title = first
        return tasks
    }
    
    /// Creates one task per title, inserted directly below `task` in order:
    /// after `task` and before the task that followed it, or at the end of the
    /// list when `task` is the last row.
    ///
    /// Keys are spread evenly across the gap by ``keys(count:between:)``, from
    /// `task.sortIndex` to ``sortIndexUpperBound(after:)``. If the gap is too
    /// small, every task is renumbered first. The tasks are inserted into the
    /// context but not saved (see ``addTask(title:sortIndex:)``).
    ///
    /// - Parameters:
    ///   - titles: The new tasks' titles, in order. Empty creates no tasks.
    ///   - task: The task to insert below. Only its `sortIndex` is read.
    /// - Returns: The new tasks, in the same order as `titles`.
    /// - Throws: An error if the neighbouring sort index can't be fetched, or
    ///   ``SortKey/Error/noRoom`` if the titles still don't fit after rebalancing.
    private func createTasks(with titles: [String], after task: TaskItem) throws -> [TaskItem] {
        guard !titles.isEmpty else { return [] }
        // Both bounds are read inside the closure, so a retry after rebalancing
        // sees the new indexes (task.sortIndex changes too).
        let keys = try keys(count: titles.count) {
            (lower: task.sortIndex, upper: try sortIndexUpperBound(after: task))
        }
        return try zip(titles, keys).map { try addTask(title: $0, sortIndex: $1) }
    }

    /// Whether `text` is `task`'s title with a single Return pressed in it.
    ///
    /// SwiftUI's `TextField` doesn't report where an edit came from, so this
    /// is a heuristic: Return inserts exactly one line break and changes
    /// nothing else apart from whitespace at the start or end. Any other edit
    /// containing a line break is treated as a paste.
    ///
    /// Whitespace at the ends is ignored because the keyboard's suggestion bar
    /// adds a trailing space when a suggestion is tapped, and removes it again
    /// when Return is pressed (title `"The most "`, text `"The most\n"`).
    ///
    /// A paste can look the same as Return: a lone `"\n"`, or `" \n"` at the
    /// end of the title. Those pastes get the Return result, which is harmless.
    ///
    /// - Note: If autocorrect changes a word in the same edit as the line
    ///   break, this returns `false` and the edit is handled as a paste.
    ///   Check this on a device.
    private func isReturn(_ text: String, in task: TaskItem) -> Bool {
        let editedTitle = text.filter { !$0.isNewline }.trimmingCharacters(in: .whitespaces)
        let currentTitle = task.title.trimmingCharacters(in: .whitespaces)
        return text.count(where: \.isNewline) == 1 && editedTitle == currentTitle
    }

    /// Moves `task` to a new place in the list, for drag and drop (NEXT-05).
    ///
    /// - `target` is a task: `task` gets a key between `target` and the task
    ///   above it (see ``sortIndexLowerBound(before:)``), or below `target`'s
    ///   key when `target` is the first row. If the gap is full, every task is
    ///   renumbered first (see ``keys(count:between:)``).
    /// - `target` is `nil`: `task` moves after every task (``nextSortIndex()``).
    ///
    /// A drop that doesn't change the order does nothing and doesn't save:
    /// - `target` is `task` itself.
    /// - `task` is already directly above `target`.
    /// - `target` is `nil` and `task` already has the highest key. If another
    ///   task shares that key (a duplicate from an older build), this is also
    ///   treated as a no-op, even when `task` is shown above it.
    ///
    /// - Important: Unlike the other changes `TaskStore` makes, a move is saved
    ///   right away, so `@Query` re-sorts the list as the drop ends. Without the
    ///   save, the dropped row sits on top of its target until autosave runs.
    ///   `save()` writes every pending change in the context, including keys
    ///   renumbered by a rebalance and any unsaved task, such as a blank row
    ///   that's being edited.
    ///
    /// - Parameters:
    ///   - task: The task being dragged.
    ///   - target: The task to place `task` above, or `nil` for the end of the list.
    /// - Throws: A fetch or save error. ``SortKey/Error/noRoom`` if the key
    ///   still doesn't fit after rebalancing, or ``Error/unexpectedKeyCount``;
    ///   both mean a bug. A throw before the save leaves the order unchanged
    ///   (a rebalance may already have renumbered the keys, unsaved).
    func move(_ task: TaskItem, before target: TaskItem?) throws {
        if let upper = target { // dragged before target
            guard task.id != upper.id else { return }
            let lower = try sortIndexLowerBound(before: upper)
            guard lower != task.sortIndex else { return }
            // Read the lower bound again inside the closure, not `lower` from above:
            // after a rebalance the closure runs a second time and needs the new keys.
            let keys = try keys(count: 1) {
                (lower: try sortIndexLowerBound(before: upper), upper: upper.sortIndex)
            }
            guard keys.count == 1, let sortIndex = keys.first else { throw Error.unexpectedKeyCount }
            task.sortIndex = sortIndex
        } else { // dragged to end of the list
            let sortIndex = try nextSortIndex()
            guard sortIndex != task.sortIndex + 1 else { return }
            task.sortIndex = sortIndex
        }
        if modelContext.hasChanges { try modelContext.save() }
    }
    
    /// Starts `task`: it moves to the bottom of In progress (HOME-08, SPEC §3.4).
    ///
    /// `task` gets its key from ``inProgressLandingKey()``, shared with
    /// ``reopen(_:at:)`` so both land in the same place. The state change is recorded
    /// through ``TaskItem/transition(to:at:)``.
    ///
    /// A task that's already started is left where it is: no new key, no history
    /// entry, no save.
    ///
    /// - Important: Like ``move(_:before:)``, this saves right away, so `@Query`
    ///   moves the row into In progress as soon as Start is tapped. `save()` writes
    ///   every pending change in the context, not just `task`.
    ///
    /// - Parameters:
    ///   - task: The task to start.
    ///   - date: When it was started, recorded as the history entry's `changedAt`.
    /// - Throws: A fetch or save error.
    func start(_ task: TaskItem, at date: Date = .now) throws {
        guard task.state != .started else { return }

        task.sortIndex = try inProgressLandingKey()
        task.transition(to: .started, at: date)
        
        // No hasChanges check: past the guard, transition always changes state.
        try modelContext.save()
    }
    
    /// Finishes `task` (HOME-06, SPEC §3.4).
    ///
    /// The key doesn't change. Finished sorts by ``TaskItem/finishedAt``, not by key, and
    /// keeping it means ``unfinish(_:at:)`` puts the task back exactly where it was.
    /// Holding the row in place until the user leaves the screen is the view's job
    /// (HOME-10), not the store's. The state change is recorded through
    /// ``TaskItem/transition(to:at:)``.
    ///
    /// Works from any state that isn't finished: the checkbox finishes started tasks,
    /// and the editor's Status control can finish an unstarted one (EDIT-04). A task
    /// that's already finished is left alone: no history entry, no save.
    ///
    /// - Important: This saves right away. `save()` writes every pending change in the
    ///   context, not just `task`.
    ///
    /// - Parameters:
    ///   - task: The task to finish.
    ///   - date: When it was finished, recorded as the history entry's `changedAt`.
    /// - Throws: A save error.
    func finish(_ task: TaskItem, at date: Date = .now) throws {
        guard task.state != .finished else { return }

        task.transition(to: .finished, at: date)
        // No hasChanges check: past the guard, transition always changes state.
        try modelContext.save()
    }
    
    /// Reopens a finished `task`: it goes back to In progress, at the bottom
    /// (HOME-06, SPEC §3.4, decision 89).
    ///
    /// For a task that has already left the screen's In progress section: the
    /// Finished group's check, and later Done. It gets a new key from
    /// ``inProgressLandingKey()``, the same landing spot as ``start(_:at:)``. Its old
    /// key may sit anywhere among the started tasks and no longer means anything.
    /// Un-finishing a row that hasn't settled yet is different: it keeps the key so
    /// the row stays in place (HOME-10). The state change is recorded through
    /// ``TaskItem/transition(to:at:)``.
    ///
    /// Only finished tasks are reopened. Any other task is left alone: no new key, no
    /// history entry, no save. (Reopening an unstarted task would really be a Start.)
    ///
    /// - Important: This saves right away, so `@Query` moves the row into In progress
    ///   as soon as the check is tapped. `save()` writes every pending change in the
    ///   context, not just `task`.
    ///
    /// - Parameters:
    ///   - task: The task to reopen.
    ///   - date: When it was reopened, recorded as the history entry's `changedAt`.
    /// - Throws: A fetch or save error.
    func reopen(_ task: TaskItem, at date: Date = .now) throws {
        guard task.state == .finished else { return }

        task.sortIndex = try inProgressLandingKey()
        task.transition(to: .started, at: date)

        // No hasChanges check: past the guard, transition always changes state.
        try modelContext.save()
    }

    /// Un-finishes a finished `task` whose row hasn't moved into Finished yet: it goes
    /// back to In progress, exactly where it was (HOME-10, decision 89, decision 91).
    ///
    /// For the check tapped again during the wait before a finished row moves. The task
    /// keeps its key: ``finish(_:at:)`` didn't change it, so the row stays in place. That's
    /// the difference from ``reopen(_:at:)``, which is for a task already in the Finished
    /// group and lands it at the bottom of In progress. The state change is recorded
    /// through ``TaskItem/transition(to:at:)``, so the history keeps both the finish and
    /// the un-finish.
    ///
    /// Only finished tasks are un-finished. Any other task is left alone: same key, no
    /// history entry, no save.
    ///
    /// - Important: This saves right away. `save()` writes every pending change in the
    ///   context, not just `task`. The caller also removes the task from its waiting set.
    ///
    /// - Parameters:
    ///   - task: The task to un-finish.
    ///   - date: When it was un-finished, recorded as the history entry's `changedAt`.
    /// - Throws: A save error.
    func unfinish(_ task: TaskItem, at date: Date = .now) throws {
        guard task.state == .finished else { return }

        task.transition(to: .started, at: date)

        // No hasChanges check: past the guard, transition always changes state.
        try modelContext.save()
    }
    
    func setEstimate(_ estimate: TaskEstimate, for task: TaskItem) throws {
        guard task.estimate != estimate else { return }
        
        task.estimate = estimate
        
        try modelContext.save()
    }
}
