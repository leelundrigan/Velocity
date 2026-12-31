//
//  TaskStoreTests.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/11/26.
//

import Foundation
import SwiftData
import Testing
@testable import Velocity

@MainActor
struct TaskStoreTests {
    let container: ModelContainer
    let context: ModelContext
    let taskStore: TaskStore

    init() throws {
        container = try VelocitySchema.makeContainer(inMemory: true)
        context = container.mainContext
        taskStore = TaskStore(modelContext: context)
    }
    
    func fetchTask(id: UUID) throws -> [TaskItem] {
        try context.fetch(
            FetchDescriptor<TaskItem>(predicate: #Predicate { $0.id == id })
        )
    }

    @Test
    func addTask() throws {
        let task = try taskStore.addTask()
        let id = task.id
        #expect(task.sortIndex == 0)
        
        let remaining = try fetchTask(id: id)
        #expect(!remaining.isEmpty)
    }
    
    @Test
    func incrementsSortIndex() throws {
        let firstTask = try taskStore.addTask()
        let secondTask = try taskStore.addTask()
        #expect(secondTask.sortIndex > firstTask.sortIndex)
    }
    
    @Test
    func addsAfterRemainingTasksWhenLastIsDeleted() throws {
        let firstTask = try taskStore.addTask()
        let secondTask = try taskStore.addTask()
        let thirdTask = try taskStore.addTask()
        try context.save()
        
        context.delete(thirdTask)
        let fourthTask = try taskStore.addTask()
        #expect(fourthTask.sortIndex > firstTask.sortIndex)
        #expect(fourthTask.sortIndex > secondTask.sortIndex)
    }
    
    @Test(arguments: ["   ", ""])
    func discardsTaskWithoutTitle(title: String) throws {
        let task = try taskStore.addTask()
        let id = task.id
        task.title = title
        try taskStore.saveOrDiscard(task)

        let remaining = try fetchTask(id: id)
        #expect(remaining.isEmpty)
    }
    
    @Test(arguments: [
        ("  Buy milk ", "Buy milk"),
        ("Buy   milk",  "Buy   milk"),
        ("Buy milk",    "Buy milk"),
        ("\tBuy milk",  "Buy milk"),
    ])
    func savesTrimmedTitle(title: String, expectedTitle: String) throws {
        let task = try taskStore.addTask()
        let id = task.id
        task.title = title
        
        try taskStore.saveOrDiscard(task)
        #expect(!context.hasChanges)

        let remaining = try #require(try fetchTask(id: id).first)
        #expect(remaining.title == expectedTitle)
    }
    
    @Test
    func deletesTaskWhenTitleIsRemoved() throws {
        let task = try taskStore.addTask()
        let id = task.id
        
        task.title = "Buy groceries"
        try taskStore.saveOrDiscard(task)

        let tasks = try fetchTask(id: id)
        #expect(!tasks.isEmpty)
        
        task.title = ""
        try taskStore.saveOrDiscard(task)

        let remaining = try fetchTask(id: id)
        #expect(remaining.isEmpty)
    }
    
    @Test
    func noChangesKeepsTask() throws {
        let task = try taskStore.addTask()
        let id = task.id
        
        task.title = "Buy groceries"
        try context.save()
        try taskStore.saveOrDiscard(task)
        
        let remaining = try fetchTask(id: id)
        #expect(!remaining.isEmpty)
    }
    
    @Test(arguments: [
        // Return: one line break added to the current title.
        // The title stays as it was, wherever the cursor was.
        ("Buy milk", "Buy milk\n",     "Buy milk", [""]),         // Return at end → one empty new task
        ("Buy milk", "\nBuy milk",     "Buy milk", [""]),         // Return at start → no split
        ("Buy milk", "Buy \nmilk",     "Buy milk", [""]),         // Return in middle → no split
        ("",         "\n",             "",         []),           // Return on empty row → ends adding
        ("   ",      "   \n",          "   ",      []),           // Return on blank row → ends adding
        ("The most ", "The most\n",    "The most ", [""]),        // Suggestion's trailing space removed by Return
        ("Buy",      "Buy \n",         "Buy",      [""]),         // Pasted " \n" can't be told apart from Return

        // Paste: one task per non-blank line, no trailing empty row.
        ("",         "Milk\n\nEggs",   "Milk",     ["Eggs"]),     // blank line dropped
        ("",         "Milk\nEggs\n",   "Milk",     ["Eggs"]),     // trailing break dropped
        ("",         "1\n3\n ",        "1",        ["3"]),        // whitespace-only line dropped (Reminders)
        ("",         "\nMilk",         "Milk",     []),           // leading break dropped
        ("",         "Milk\n",         "Milk",     []),
        ("",         "Buy \nmilk",     "Buy",      ["milk"]),     // paste does split
        ("",         "Milk\r\nEggs",   "Milk",     ["Eggs"]),
        ("",         "Milk\r\n",       "Milk",     []),
        ("",         "\n\n",           "",         []),           // nothing but blank lines
        // Paste into a titled row: today's behaviour, not SPEC rev. 30
        // (deferred; see pasteIntoTitledRowFollowsSpec below).
        ("Buy ",     "Buy milk\nEggs", "Buy milk", ["Eggs"]),
    ])
    func appliesLineBreaks(startingTitle: String, text: String, expectedTitle: String, expectedNewTitles: [String]) throws {
        let task = try taskStore.addTask(title: startingTitle)
        let id = task.id
        
        let tasks = try taskStore.applyLineBreaks(text, in: task)
        let titles = tasks.map { $0.title }
        #expect(titles == expectedNewTitles)

        let remaining = try #require(try fetchTask(id: id).first)
        #expect(remaining.title == expectedTitle)

        // New tasks come after the edited task, in order.
        let sortIndexes = ([task] + tasks).map(\.sortIndex)
        #expect(sortIndexes == sortIndexes.sorted())
        #expect(Set(sortIndexes).count == sortIndexes.count)
    }

    /// The paste rules for a titled row from SPEC rev. 30 (§9.4 item 4,
    /// decision 56). Not built yet: the code still splits the text like a text
    /// editor. When enabled, remove the "Buy " row from `appliesLineBreaks`.
    @Test(.disabled("Deferred (2026-12-14): paste into a titled row, SPEC rev. 30. See STORIES HOME-12."),
          arguments: [
        // Two or more non-blank lines: the title is unchanged and every pasted
        // line becomes a new task.
        ("Foo bar",   "Foo 1\n2\n3 bar",   "Foo bar",        ["1", "2", "3"]),   // mid-title
        ("Foo bar",   "1\n2\n3Foo bar",    "Foo bar",        ["1", "2", "3"]),   // at start
        ("Buy ",      "Buy milk\nEggs",    "Buy ",           ["milk", "Eggs"]),  // at end
        ("Foo bar",   "Foo 1\n2",          "Foo bar",        ["1", "2"]),        // replaces the selection "bar"

        // At most one non-blank line: an ordinary paste. Each run of line
        // breaks becomes one space; no new tasks.
        ("Buy bread", "Buy milk\nbread",   "Buy milk bread", []),                // copied word with a stray break
        ("Buy bread", "Buy milk\n\nbread", "Buy milk bread", []),                // a run of breaks → one space
        ("Buy milk",  "Buy milk\n\n",      "Buy milk",       []),                // only line breaks: nothing inserted
        ("Buy milk",  "Buy \n\nmilk",      "Buy milk",       []),                // only line breaks, mid-title: no extra space
    ])
    func pasteIntoTitledRowFollowsSpec(startingTitle: String, text: String, expectedTitle: String, expectedNewTitles: [String]) throws {
        let task = try taskStore.addTask(title: startingTitle)

        let tasks = try taskStore.applyLineBreaks(text, in: task)

        #expect(tasks.map(\.title) == expectedNewTitles)
        #expect(task.title == expectedTitle)
    }

    // MARK: Insert below (Return or paste in a middle row)

    @Test(arguments: [
        "Buy milk\n",   // Return at end
        "\nBuy milk",   // Return at start
        "Buy \nmilk",   // Return in middle
    ])
    func returnInMiddleRowInsertsDirectlyBelow(text: String) throws {
        let edited = try taskStore.addTask(title: "Buy milk")
        let next = try taskStore.addTask(title: "Eggs")
        let last = try taskStore.addTask(title: "Bread")

        let newTasks = try taskStore.applyLineBreaks(text, in: edited)

        let newTask = try #require(newTasks.first)
        #expect(newTasks.count == 1)
        #expect(newTask.sortIndex > edited.sortIndex)
        #expect(newTask.sortIndex < next.sortIndex)
        #expect(next.sortIndex < last.sortIndex)
    }

    @Test
    func pasteInMiddleRowInsertsDirectlyBelowInOrder() throws {
        let edited = try taskStore.addTask()
        let next = try taskStore.addTask(title: "Bread")

        let newTasks = try taskStore.applyLineBreaks("Milk\nEggs\nButter", in: edited)

        #expect(edited.title == "Milk")
        #expect(newTasks.map(\.title) == ["Eggs", "Butter"])
        let sortIndexes = ([edited] + newTasks + [next]).map(\.sortIndex)
        #expect(sortIndexes == sortIndexes.sorted())
        #expect(Set(sortIndexes).count == sortIndexes.count)
    }

    @Test
    func returnInsertsDirectlyBelowWhenNextRowIsDeleted() throws {
        // A blank row below the edited one was saved, then discarded (pending delete),
        // so the task below the edited row is now `next`.
        let edited = try taskStore.addTask(title: "Buy milk")
        let discarded = try taskStore.addTask()
        let next = try taskStore.addTask(title: "Eggs")
        try context.save()
        context.delete(discarded)

        let newTasks = try taskStore.applyLineBreaks("Buy milk\n", in: edited)

        let newTask = try #require(newTasks.first)
        #expect(newTask.sortIndex > edited.sortIndex)
        #expect(newTask.sortIndex < next.sortIndex)
    }

    @Test
    func returnOnBlankRowEndsAddingEvenWithNoRoomBelow() throws {
        // Adjacent Doubles: no key fits between the blank row and the task below.
        let blankRow = try taskStore.addTask(sortIndex: 1.0)
        _ = try taskStore.addTask(title: "Eggs", sortIndex: 1.0.nextUp)

        let newTasks = try taskStore.applyLineBreaks("\n", in: blankRow)

        #expect(newTasks.isEmpty)
    }

    @Test
    func pasteRebalancesWhenNoRoomBelow() throws {
        // Adjacent Doubles: no key fits between the edited row and the task below.
        let edited = try taskStore.addTask(sortIndex: 1.0)
        let next = try taskStore.addTask(title: "Bread", sortIndex: 1.0.nextUp)

        let newTasks = try taskStore.applyLineBreaks("Milk\nEggs", in: edited)

        // The tasks are renumbered, then the paste goes in directly below.
        #expect(edited.title == "Milk")
        #expect(newTasks.map(\.title) == ["Eggs"])
        let sortIndexes = ([edited] + newTasks + [next]).map(\.sortIndex)
        #expect(sortIndexes == sortIndexes.sorted())
        #expect(Set(sortIndexes).count == sortIndexes.count)
    }

    // MARK: Rebalance (FND-14)

    /// Every task, in the order the list shows it (`sortIndex`, then `createdAt`).
    func tasksInOrder() throws -> [TaskItem] {
        try context.fetch(FetchDescriptor<TaskItem>())
            .sorted(using: [SortDescriptor(\TaskItem.sortIndex), SortDescriptor(\TaskItem.createdAt)])
    }

    @Test
    func insertingWithNoRoomRenumbersThenInsertsBetween() throws {
        // Adjacent Doubles between `edited` and `next`: Return must rebalance first.
        let first = try taskStore.addTask(title: "First", sortIndex: 0.5)
        let edited = try taskStore.addTask(title: "Buy milk", sortIndex: 1.0)
        let next = try taskStore.addTask(title: "Eggs", sortIndex: 1.0.nextUp)
        let last = try taskStore.addTask(title: "Bread", sortIndex: 5.0)

        let newTask = try #require(try taskStore.applyLineBreaks("Buy milk\n", in: edited).first)

        // The new task lands between `edited` and `next`; the order is otherwise unchanged.
        #expect(try tasksInOrder().map(\.id) == [first, edited, newTask, next, last].map(\.id))
        // The renumbering leaves whole-number gaps (the new task sits in one of them).
        #expect([first, edited, next, last].map(\.sortIndex) == [0, 1, 2, 3])
    }

    @Test
    func insertingWithRoomDoesNotRenumber() throws {
        let edited = try taskStore.addTask(title: "Buy milk", sortIndex: 1.0)
        let next = try taskStore.addTask(title: "Eggs", sortIndex: 2.0)
        let last = try taskStore.addTask(title: "Bread", sortIndex: 7.0)

        _ = try taskStore.applyLineBreaks("Buy milk\n", in: edited)

        #expect([edited, next, last].map(\.sortIndex) == [1.0, 2.0, 7.0])
    }

    @Test
    func rebalanceKeepsTiedTasksInCreationOrder() throws {
        // Duplicate indexes (left by older builds) are ordered by `createdAt`.
        // `later` is inserted first, so insertion order alone would get this wrong.
        let edited = try taskStore.addTask(title: "Buy milk", sortIndex: 1.0)
        _ = try taskStore.addTask(title: "Eggs", sortIndex: 1.0.nextUp)
        let later = try taskStore.addTask(title: "Later", sortIndex: 5.0)
        let earlier = try taskStore.addTask(title: "Earlier", sortIndex: 5.0)
        earlier.createdAt = later.createdAt.addingTimeInterval(-60)

        _ = try taskStore.applyLineBreaks("Buy milk\n", in: edited)   // no room: rebalances

        #expect(earlier.sortIndex < later.sortIndex)
    }

    @Test
    func rebalanceIncludesUnsavedTasksAndSkipsDeletedOnes() throws {
        let edited = try taskStore.addTask(title: "Buy milk", sortIndex: 1.0)
        let next = try taskStore.addTask(title: "Eggs", sortIndex: 1.0.nextUp)
        let discarded = try taskStore.addTask(sortIndex: 3.0)
        try context.save()
        context.delete(discarded)                                          // pending delete
        let unsaved = try taskStore.addTask(title: "Bread", sortIndex: 4.0) // pending insert

        let newTask = try #require(try taskStore.applyLineBreaks("Buy milk\n", in: edited).first)

        #expect(try tasksInOrder().map(\.id) == [edited, newTask, next, unsaved].map(\.id))
        #expect(unsaved.sortIndex == 2)   // renumbered after `next`, the deleted row took no slot
    }

    @Test
    func returnInLastRowAddsAfterEveryTask() throws {
        let first = try taskStore.addTask(title: "Eggs")
        let edited = try taskStore.addTask(title: "Buy milk")

        let newTasks = try taskStore.applyLineBreaks("Buy milk\n", in: edited)

        let newTask = try #require(newTasks.first)
        #expect(newTask.sortIndex > edited.sortIndex)
        #expect(newTask.sortIndex > first.sortIndex)
    }

    // MARK: Move (NEXT-05)

    /// Adds tasks titled A, B and C, in that order, and returns them by title.
    func addTasksABC() throws -> [String: TaskItem] {
        let tasks = try ["A", "B", "C"].map { try taskStore.addTask(title: $0) }
        return Dictionary(uniqueKeysWithValues: tasks.map { ($0.title, $0) })
    }

    @Test(arguments: [
        ("A", nil, ["B", "C", "A"]),   // top to bottom (.end)
        ("A", "C", ["B", "A", "C"]),   // top to middle
        ("C", "A", ["C", "A", "B"]),   // bottom to top (no task above A: the `- 1` fallback)
        ("C", "B", ["A", "C", "B"]),   // bottom to middle
    ] as [(String, String?, [String])])
    func moveReordersAndSaves(moved: String, target: String?, expectedOrder: [String]) throws {
        let tasks = try addTasksABC()
        let task = try #require(tasks[moved])
        let targetTask = try target.map { try #require(tasks[$0]) }

        try taskStore.move(task, before: targetTask)

        #expect(try tasksInOrder().map(\.title) == expectedOrder)
        #expect(!context.hasChanges)   // saved, so @Query re-sorts as the drop ends
    }

    @Test(arguments: [
        ("B", "B"),   // before itself
        ("C", "C"),   // before itself, last row
        ("B", "C"),   // already directly above the target
        ("C", nil),   // already last, dropped at the end
    ] as [(String, String?)])
    func moveThatKeepsTheOrderChangesNothing(moved: String, target: String?) throws {
        let tasks = try addTasksABC()
        let task = try #require(tasks[moved])
        let targetTask = try target.map { try #require(tasks[$0]) }
        let sortIndex = task.sortIndex
        try context.save()
        // Leave an unrelated change pending: if `move` saved, it would write this too.
        try #require(tasks["A"]).title = "A edited"

        try taskStore.move(task, before: targetTask)

        #expect(task.sortIndex == sortIndex)
        #expect(context.hasChanges)
    }

    @Test
    func moveWithNoRoomRenumbersThenMovesBetween() throws {
        // Adjacent Doubles between `above` and `target`: the move must rebalance first.
        let above = try taskStore.addTask(title: "A", sortIndex: 1.0)
        let target = try taskStore.addTask(title: "B", sortIndex: 1.0.nextUp)
        let moved = try taskStore.addTask(title: "C", sortIndex: 5.0)

        try taskStore.move(moved, before: target)

        #expect(try tasksInOrder().map(\.id) == [above, moved, target].map(\.id))
        // Renumbered to whole numbers; the moved task sits in the gap. Both bounds
        // must be read again after the rebalance, or the retry uses the old keys.
        #expect([above, target].map(\.sortIndex) == [0, 1])
        #expect(!context.hasChanges)   // the renumbering is saved with the move
    }
    
    // Tasks A, B, C are added in that order (keys 0, 1, 2). `started` are started
    // before the test calls `start`; `expected` is In progress (started tasks by key) afterwards.
    @Test(arguments: [
        (["A", "C"], "B", ["A", "C", "B"]),   // between started tasks → moves to the bottom
        (["B", "C"], "A", ["B", "C", "A"]),   // above every started task → moves to the bottom
        (["A", "B"], "C", ["A", "B", "C"]),   // already below every started task → stays last
        ([],         "A", ["A"]),             // nothing started yet → the only one
        (["A"],      "C", ["A", "C"]),        // an unstarted task (B) sits between → C mustn't take B's key
    ] as [([String], String, [String])])
    func startPutsTaskAtBottomOfInProgress(started: [String], start: String, expected: [String]) throws {
        let tasks = try addTasksABC()
        // Set up with `transition` directly, so the setup doesn't depend on `start`.
        for (index, title) in started.enumerated() {
            try #require(tasks[title]).transition(to: .started, at: TestDates.minutes(Double(index)))
        }

        try taskStore.start(try #require(tasks[start]))

        // In progress: the started tasks in list order. Compare titles, not states:
        // every started task has the same state, so states can't show the order.
        let inProgress = try tasksInOrder().filter { $0.state == .started }.map(\.title)
        #expect(inProgress == expected)

        // Keys are global (sections are filters), so they must stay unique across
        // every task, not just within In progress. A duplicate would surface later,
        // e.g. when Unstart puts two tasks with the same key back into Next.
        let keys = try tasksInOrder().map(\.sortIndex)
        #expect(Set(keys).count == keys.count)

        #expect(!context.hasChanges)   // saved, so the sections update as the task starts
    }
    
    @Test
    func startOnAStartedTaskDoesNothing() throws {
        let task = try taskStore.addTask()
        let sortIndex = task.sortIndex
        
        task.transition(to: .started, at: TestDates.minutes(0.0))
        try context.save()
        
        _ = try taskStore.addTask()
        
        try taskStore.start(task)
        
        #expect(context.hasChanges) // the pending task wasn't saved

        #expect(task.state == .started)
        #expect(task.sortIndex == sortIndex)
        #expect(try #require(task.stateChanges).count == 1)
    }
    
    @Test
    func finishKeepsKeyAndRecordsTheFinish() throws {
        let task = try taskStore.addTask()
        let sortIndex = task.sortIndex
        
        task.transition(to: .started, at: TestDates.minutes(0))
        
        try taskStore.finish(task, at: TestDates.minutes(1))
        
        #expect(!context.hasChanges)
        #expect(task.state == .finished)
        #expect(task.sortIndex == sortIndex)
        #expect(try #require(task.stateChanges).count == 2)
        #expect(task.finishedAt == TestDates.minutes(1))
    }
    
    @Test
    func finishOnAFinishedTaskDoesNothing() throws {
        let task = try taskStore.addTask()
        let sortIndex = task.sortIndex
        
        task.transition(to: .finished, at: TestDates.minutes(0.0))
        try context.save()
        
        _ = try taskStore.addTask()
        
        try taskStore.finish(task)
        
        #expect(context.hasChanges) // the pending task wasn't saved
        #expect(task.sortIndex == sortIndex)
        #expect(task.state == .finished)
        #expect(try #require(task.stateChanges).count == 1)
    }
    
    // Tasks A, B, C are added in that order (keys 0, 1, 2). `started` are started and `reopen` is
    // started, then finished, before the test calls `reopen`; `expected` is In progress (started
    // tasks by key) afterwards. Reopen lands where Start does (decision 89).
    @Test(arguments: [
        (["A", "C"], "B", ["A", "C", "B"]),   // old key between started tasks → moves to the bottom
        (["B", "C"], "A", ["B", "C", "A"]),   // old key above every started task → moves to the bottom
        (["A", "B"], "C", ["A", "B", "C"]),   // already below every started task → stays last
        ([],         "A", ["A"]),             // nothing else started → the only one
    ] as [([String], String, [String])])
    func reopenPutsTaskAtBottomOfInProgress(started: [String], reopen: String, expected: [String]) throws {
        let tasks = try addTasksABC()
        // Set up with `transition` directly, so the setup doesn't depend on `start` or `finish`.
        for (index, title) in started.enumerated() {
            try #require(tasks[title]).transition(to: .started, at: TestDates.minutes(Double(index)))
        }
        let task = try #require(tasks[reopen])
        task.transition(to: .started, at: TestDates.minutes(10))
        task.transition(to: .finished, at: TestDates.minutes(11))

        try taskStore.reopen(task, at: TestDates.minutes(12))

        // In progress: the started tasks in list order. Compare titles, not states:
        // every started task has the same state, so states can't show the order.
        let inProgress = try tasksInOrder().filter { $0.state == .started }.map(\.title)
        #expect(inProgress == expected)

        // Keys are global (sections are filters), so they must stay unique across
        // every task, as for `start`.
        let keys = try tasksInOrder().map(\.sortIndex)
        #expect(Set(keys).count == keys.count)

        // Started, finished, reopened: the reopen is the latest entry.
        let history = task.orderedStateChanges
        #expect(history.count == 3)
        #expect(history.last?.from == .finished)
        #expect(history.last?.to == .started)

        #expect(!context.hasChanges)   // saved, so the sections update as the task is reopened
    }

    @Test(arguments: [.unstarted, .started] as [TaskState])
    func reopenOnATaskThatIsNotFinishedDoesNothing(state: TaskState) throws {
        let task = try taskStore.addTask()
        let sortIndex = task.sortIndex
        
        task.transition(to: state, at: TestDates.minutes(0.0))
        try context.save()
        
        let historyCount = task.stateChanges?.count ?? 0
        
        _ = try taskStore.addTask()
        
        try taskStore.reopen(task)
        
        #expect(context.hasChanges) // the pending task wasn't saved
        #expect(task.sortIndex == sortIndex)
        #expect(task.state == state)
        #expect(task.stateChanges?.count == historyCount)   // no entry added
    }

    // Tasks A, B, C are added in that order (keys 0, 1, 2). `started` are started and `unfinish` is
    // started, then finished, before the test calls `unfinish`; `expected` is In progress (started
    // tasks by key) afterwards. Same setup as the reopen test, different results: un-finish keeps the
    // key, so the task goes back to where it was instead of to the bottom (decision 89, HOME-10).
    @Test(arguments: [
        (["A", "C"], "B", ["A", "B", "C"]),   // old key between started tasks → back between them
        (["B", "C"], "A", ["A", "B", "C"]),   // old key above every started task → back on top
        (["A", "B"], "C", ["A", "B", "C"]),   // already below every started task → stays last
        ([],         "A", ["A"]),             // nothing else started → the only one
    ] as [([String], String, [String])])
    func unfinishPutsTaskBackWhereItWas(started: [String], unfinish: String, expected: [String]) throws {
        // Setup: as in reopenPutsTaskAtBottomOfInProgress (transition directly, not start/finish).
        //        Remember the task's key before the call.
        let tasks = try addTasksABC()

        for (index, title) in started.enumerated() {
            try #require(tasks[title]).transition(to: .started, at: TestDates.minutes(Double(index)))
        }
        let task = try #require(tasks[unfinish])
        let sortIndex = task.sortIndex
        task.transition(to: .started, at: TestDates.minutes(10))
        task.transition(to: .finished, at: TestDates.minutes(11))

        try taskStore.unfinish(task, at: TestDates.minutes(12))

        let inProgress = try tasksInOrder().filter { $0.state == .started }.map(\.title)
        #expect(inProgress == expected)
        #expect(task.sortIndex == sortIndex)
        #expect(task.finishedAt == nil)
        
        let history = task.orderedStateChanges
        #expect(history.count == 3)
        #expect(history.last?.from == .finished)
        #expect(history.last?.to == .started)

        #expect(!context.hasChanges)
    }

    /// Only finished tasks are un-finished. Any other task is left alone: same key and state, no history
    /// entry, no save. Mirrors `reopenOnATaskThatIsNotFinishedDoesNothing`.
    @Test(arguments: [.unstarted, .started] as [TaskState])
    func unfinishOnATaskThatIsNotFinishedDoesNothing(state: TaskState) throws {
        let task = try taskStore.addTask()
        let sortIndex = task.sortIndex

        task.transition(to: state, at: TestDates.minutes(0))
        let historyCount = task.orderedStateChanges.count
        
        try context.save()

        _ = try taskStore.addTask()   // left unsaved: a save in unfinish would clear it

        try taskStore.unfinish(task)

        #expect(task.state == state)
        #expect(task.sortIndex == sortIndex)
        #expect(task.orderedStateChanges.count == historyCount)

        #expect(context.hasChanges) // the pending task wasn't saved
    }
    
    @Test
    func setEstimateUpdatesTheTask() throws {
        let task = try taskStore.addTask()
        
        try taskStore.setEstimate(.long, for: task)
        
        #expect(!context.hasChanges)
        #expect(task.estimate == .long)
    }
    
    @Test
    func setEstimateWithTheSameValueDoesNothing() throws {
        let task = try taskStore.addTask()
        
        try context.save()

        _ = try taskStore.addTask()   // left unsaved: a save in setEstimate would clear it
        
        try taskStore.setEstimate(.quick, for: task)
        
        #expect(context.hasChanges)
        #expect(task.estimate == .quick)
    }
}
