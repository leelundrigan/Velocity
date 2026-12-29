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

    /// Every stored field gets a value that isn't its default, so a field that isn't saved fails.
    @Test func everyTaskFieldRoundTrips() throws {
        let id = UUID()
        let task = TaskItem(sortIndex: 2.5)
        context.insert(task)
        task.id = id
        task.title = "Write report"
        task.details = "Two pages"
        task.estimate = .long
        task.dueDate = TestDates.minutes(60)
        task.hasDueTime = true
        task.isFocusMode = true
        task.isFrozen = true
        task.createdAt = TestDates.reference
        task.transition(to: .started, at: TestDates.reference)
        try context.save()

        // A new context reads from the store, not from the objects still in memory.
        let fetched = try #require(try ModelContext(container).fetch(FetchDescriptor<TaskItem>()).first)

        #expect(fetched.id == id)
        #expect(fetched.title == "Write report")
        #expect(fetched.details == "Two pages")
        #expect(fetched.estimate == .long)
        #expect(fetched.dueDate == TestDates.minutes(60))
        #expect(fetched.hasDueTime)
        #expect(fetched.isFocusMode)
        #expect(fetched.isFrozen)
        #expect(fetched.sortIndex == 2.5)
        #expect(fetched.createdAt == TestDates.reference)
        #expect(fetched.state == .started)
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
