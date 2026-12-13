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
        ("Buy ",     "Buy milk\nEggs", "Buy milk", ["Eggs"]),     // paste into an existing title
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
    func pasteLeavesTitleUnchangedWhenNoRoomBelow() throws {
        // Adjacent Doubles: no key fits between the edited row and the task below.
        let edited = try taskStore.addTask(sortIndex: 1.0)
        _ = try taskStore.addTask(title: "Bread", sortIndex: 1.0.nextUp)

        #expect(throws: SortKey.Error.noRoom) {
            try taskStore.applyLineBreaks("Milk\nEggs", in: edited)
        }

        // Nothing changes before the keys are known, so a failed paste loses nothing.
        #expect(edited.title == "")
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
}
