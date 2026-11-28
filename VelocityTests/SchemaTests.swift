//
//  SchemaTests.swift
//  VelocityTests
//

import Foundation
import SwiftData
import Testing
@testable import Velocity

/// FND-02 smoke tests: the app's real schema (`VelocitySchema`) builds, and every
/// relationship and inverse survives a save and fetch.
///
/// Swift Testing creates a new instance of this suite for every test, so each
/// test gets its own empty in-memory store from `init()`, with no teardown code.
@MainActor
struct SchemaTests {
    // Keep the container alive for the whole test: a ModelContext doesn't retain it.
    let container: ModelContainer
    let context: ModelContext

    init() throws {
        container = try VelocitySchema.makeContainer(inMemory: true)
        context = container.mainContext
    }

    @Test func containerIncludesEveryModel() {
        #expect(container.schema.entities.count == VelocitySchema.models.count)
    }

    @Test func taskAndAllChildrenRoundTrip() throws {
        let task = TaskItemFactory.make(in: context, title: "Write report")
        ChecklistItemFactory.make(in: context, task: task)
        CommentFactory.make(in: context, task: task)
        TaskStateChangeFactory.make(in: context, task: task)
        let session = PomodoroFactory.makeSession(in: context, task: task)
        PomodoroFactory.makeInterval(in: context, session: session)
        try context.save()

        // Read back through a new context, so the data comes from the store
        // rather than from the objects still held by `context`.
        let freshContext = ModelContext(container)
        let fetched = try #require(try freshContext.fetch(FetchDescriptor<TaskItem>()).first)

        #expect(fetched.title == "Write report")
        #expect(fetched.checklist?.count == 1)
        #expect(fetched.comments?.count == 1)
        #expect(fetched.stateChanges?.count == 1)
        #expect(fetched.pomodoroSessions?.count == 1)
        #expect(fetched.pomodoroSessions?.first?.intervals?.count == 1)

        // Inverses: each child points back to the same task.
        #expect(fetched.checklist?.first?.task?.persistentModelID == fetched.persistentModelID)
        #expect(fetched.comments?.first?.task?.persistentModelID == fetched.persistentModelID)
        #expect(fetched.stateChanges?.first?.task?.persistentModelID == fetched.persistentModelID)
        #expect(fetched.pomodoroSessions?.first?.task?.persistentModelID == fetched.persistentModelID)
    }
}
