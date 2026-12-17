//
//  HomeSectionsTests.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/16/26.
//

import Foundation
import SwiftData
import Testing
@testable import Velocity

/// Tests what `HomeSections` adds on top of `TaskItem.list` (covered by `TaskItemTests.taskBelongsToList`):
/// which section each task lands in, the order within each section, and `HomeSections.order` itself.
@MainActor
struct HomeSectionsTests {
    let container: ModelContainer
    let context: ModelContext

    init() throws {
        container = try VelocitySchema.makeContainer(inMemory: true)
        context = container.mainContext
    }

    /// Inserts a task with a fixed key and creation date, and puts it in `state`. A finished task is
    /// started first, as in the app; its finish time is `finishedAt`.
    @discardableResult
    private func addTask(
        _ title: String,
        key: Double,
        state: TaskState = .unstarted,
        isFrozen: Bool = false,
        createdAt: Date = TestDates.reference,
        finishedAt: Date = TestDates.reference
    ) -> TaskItem {
        let task = TaskItemFactory.make(in: context, title: title, sortIndex: key, createdAt: createdAt)
        if state != .unstarted {
            task.transition(to: .started, at: TestDates.reference)
        }
        if state == .finished {
            task.transition(to: .finished, at: finishedAt)
        }
        task.isFrozen = isFrozen
        return task
    }

    /// Fetches every task the way `HomeView`'s `@Query` does.
    private func fetchInOrder() throws -> [TaskItem] {
        try context.fetch(FetchDescriptor<TaskItem>(sortBy: HomeSections.order))
    }

    /// Each task lands in exactly one section, in key order; Later (frozen) tasks are left out.
    /// Inserted out of key order, so the result depends on the fetch's sort, not on insertion order.
    @Test
    func splitsTasksIntoSectionsInKeyOrder() throws {
        addTask("F", key: 5)
        addTask("C", key: 2, isFrozen: true)   // Later: not on Home
        addTask("A", key: 0)
        addTask("D", key: 3, state: .started)
        addTask("B", key: 1, state: .started)

        let sections = HomeSections(tasks: try fetchInOrder())

        #expect(sections.inProgress.map(\.title) == ["B", "D"])
        #expect(sections.finished.isEmpty)
        #expect(sections.next.map(\.title) == ["A", "F"])
    }

    /// Tasks with the same key are ordered by creation date. Checked with an in-memory sort, not a
    /// fetch: without the `createdAt` descriptor the store returns tied keys in an order that changes
    /// between runs, so a fetch could pass by chance. Swift's sort is stable, so G (passed first)
    /// only comes out after D if `order` compares `createdAt`.
    @Test
    func orderBreaksTiesByCreationDate() {
        let g = addTask("G", key: 3, createdAt: TestDates.minutes(2))
        let d = addTask("D", key: 3, createdAt: TestDates.minutes(1))

        #expect([g, d].sorted(using: HomeSections.order).map(\.title) == ["D", "G"])
    }

    /// Finished is ordered by most recently finished first (SPEC §3.3), not by key. Keys and finish
    /// times disagree on purpose, so key order gives the wrong answer.
    @Test
    func finishedIsMostRecentlyFinishedFirst() throws {
        addTask("X", key: 0, state: .finished, finishedAt: TestDates.minutes(2))
        addTask("Y", key: 1, state: .finished, finishedAt: TestDates.minutes(5))
        addTask("Z", key: 2, state: .finished, finishedAt: TestDates.minutes(3))

        let sections = HomeSections(tasks: try fetchInOrder())

        #expect(sections.finished.map(\.title) == ["Y", "Z", "X"])
    }
}
