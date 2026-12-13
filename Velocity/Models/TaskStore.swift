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
    
    func nextSortIndex() throws -> Double {
        var descriptor = FetchDescriptor<TaskItem>(
            sortBy: [
                SortDescriptor(\.sortIndex, order: .reverse)
            ]
        )
        descriptor.fetchLimit = 1
        if let task = try modelContext.fetch(descriptor).first {
            return task.sortIndex + 1
        } else {
            return 0
        }
    }
    
    func addTask(title: String = "") throws -> TaskItem {
        let sortIndex = try nextSortIndex()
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
    /// New tasks are added at the end of the list, in order. This method
    /// doesn't save; keeping or discarding each task is decided by
    /// ``saveOrDiscard(_:)`` when editing on it ends. Autosave may still write
    /// the unsaved tasks to disk before then.
    ///
    /// - Parameters:
    ///   - text: The field's full text, including line breaks.
    ///   - task: The task being edited. Its title may be updated in place.
    /// - Returns: The newly created tasks in order, or an empty array if none
    ///   were needed. An empty array doesn't mean adding has ended: a paste
    ///   of a single line (`"Milk\n"`) also returns none, and the user keeps
    ///   editing `task`.
    /// - Throws: An error if the next sort index can't be fetched.
    func applyLineBreaks(_ text: String, in task: TaskItem) throws -> [TaskItem] {
        if isReturn(text, in: task) {
            return task.hasTitle ? [try addTask()] : []
        }

        let titles = text.trimmedLines().filter { !$0.isBlank }
        guard let first = titles.first else { return [] }

        task.title = first
        return try titles.dropFirst().map { try addTask(title: $0) }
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
