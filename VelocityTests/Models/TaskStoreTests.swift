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
    func discardsTaskWithoutTitle() throws {
        let task = try taskStore.addTask()
        let id = task.id
        try taskStore.finishEditing(task)

        let remaining = try fetchTask(id: id)
        #expect(remaining.isEmpty)
    }
    
    @Test
    func savesTaskWhenTitleChanges() throws {
        let task = try taskStore.addTask()
        let id = task.id
        task.title = "Buy groceries"
        
        try taskStore.finishEditing(task)
        #expect(!context.hasChanges)

        let remaining = try fetchTask(id: id)
        #expect(!remaining.isEmpty)
    }
    
    @Test
    func deletesTaskWhenTitleIsRemoved() throws {
        let task = try taskStore.addTask()
        let id = task.id
        
        task.title = "Buy groceries"
        try taskStore.finishEditing(task)

        let tasks = try fetchTask(id: id)
        #expect(!tasks.isEmpty)
        
        task.title = ""
        try taskStore.finishEditing(task)

        let remaining = try fetchTask(id: id)
        #expect(remaining.isEmpty)
    }
    
    @Test
    func noChangesKeepsTask() throws {
        let task = try taskStore.addTask()
        let id = task.id
        
        task.title = "Buy groceries"
        try context.save()
        try taskStore.finishEditing(task)
        
        let remaining = try fetchTask(id: id)
        #expect(!remaining.isEmpty)
    }
}
