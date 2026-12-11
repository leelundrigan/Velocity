//
//  TaskItemTests.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/1/26.
//

import SwiftData
import Testing
@testable import Velocity

@MainActor
struct TaskItemTests {
    let container: ModelContainer
    let context: ModelContext

    init() throws {
        container = try VelocitySchema.makeContainer(inMemory: true)
        context = container.mainContext
    }
    
    @Test
    func hasDefaults() {
        let task = TaskItem(sortIndex: 1)
        context.insert(task)

        #expect(task.state == .unstarted)
        #expect(task.estimate == .quick)
        #expect(!task.isFrozen)
        #expect(task.dueDate == nil)
        #expect(!task.hasDueTime)
        #expect(!task.isFocusMode)
    }

    @Test(arguments: ["", " ", "\n\t"])
    func hasNoTitle(_ title: String) {
        let task = TaskItemFactory.make(in: context, title: title)
        #expect(!task.hasTitle)
    }
    
    @Test(arguments: ["New task", " New task "])
    func hasTitle(_ title: String) {
        let task = TaskItemFactory.make(in: context, title: title)
        #expect(task.hasTitle)
    }
}
