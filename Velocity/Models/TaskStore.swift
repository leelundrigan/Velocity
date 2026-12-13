//
//  TaskStore.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/11/26.
//

import Foundation
import SwiftData

struct TaskStore {
    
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
    /// - Throws: An error if the neighbouring sort index can't be fetched, or
    ///   ``SortKey/Error/noRoom`` if the new tasks don't fit below `task`. Until
    ///   rebalancing exists (FND-14), `noRoom` reaches the caller, which logs it
    ///   and adds nothing. A throw leaves `task` unchanged: its title is only
    ///   replaced after the new tasks are created. Return on a blank row never
    ///   throws `noRoom`: it ends adding before any key is calculated.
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
        // Change the title only once the new tasks exist, so a throw (noRoom)
        // doesn't leave the first line applied and the rest lost.
        let tasks = try createTasks(with: newTitles, after: task)
        task.title = first
        return tasks
    }
    
    /// Creates one task per title, inserted directly below `task` in order:
    /// after `task` and before the task that followed it, or at the end of the
    /// list when `task` is the last row.
    ///
    /// Keys are spread evenly across the gap by ``SortKey/between(_:and:count:)``,
    /// with ``sortIndexUpperBound(after:)`` as the upper bound. The tasks are
    /// inserted into the context but not saved (see ``addTask(title:sortIndex:)``).
    ///
    /// - Parameters:
    ///   - titles: The new tasks' titles, in order. Empty creates no tasks.
    ///   - task: The task to insert below. Only its `sortIndex` is read.
    /// - Returns: The new tasks, in the same order as `titles`.
    /// - Throws: An error if the neighbouring sort index can't be fetched, or
    ///   ``SortKey/Error/noRoom`` if the titles don't fit in the gap below `task`.
    private func createTasks(with titles: [String], after task: TaskItem) throws -> [TaskItem] {
        guard !titles.isEmpty else { return [] }
        let upper = try sortIndexUpperBound(after: task)
        let keys = try SortKey.between(task.sortIndex, and: upper, count: titles.count)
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
}
