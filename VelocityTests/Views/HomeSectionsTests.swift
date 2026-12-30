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
        estimate: TaskEstimate = .quick,
        isFrozen: Bool = false,
        createdAt: Date = TestDates.reference,
        finishedAt: Date = TestDates.reference
    ) -> TaskItem {
        let task = TaskItemFactory.make(in: context, title: title, sortIndex: key, estimate: estimate, createdAt: createdAt)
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
    
    /// Which empty states show, from how many tasks are in each list (SPEC §9.9, rev. 45). Every row checks
    /// all three flags, so a flag that's wrongly on (or off) fails. The full-screen state shows only when
    /// In progress, Finished and Next are all empty (Later tasks aren't on Home), and it replaces the
    /// section messages.
    @Test(arguments: [
        // inProgress, finished, next, later → emptyScreen, nothingInProgress, nothingUpNext
        (0, 0, 0, 0,   true,  false, false),   // no tasks
        (0, 0, 0, 2,   true,  false, false),   // only Later: not on Home
        (0, 0, 2, 0,   false, true,  false),   // planned, nothing started: dashed card
        (2, 0, 0, 0,   false, false, true),    // nothing up next
        (2, 1, 2, 1,   false, false, false),   // every section has tasks
        (0, 1, 0, 0,   false, true,  true),    // only Finished. Revisit: rev. 45 proposal (gray line, no dashed card)
    ] as [(Int, Int, Int, Int, Bool, Bool, Bool)])
    func emptyStatesFollowSectionCounts(
        inProgress: Int, finished: Int, next: Int, later: Int,
        emptyScreen: Bool, nothingInProgress: Bool, nothingUpNext: Bool
    ) throws {
        // Only the states matter here, so titles and keys are just a running count.
        var key = 0.0
        func add(_ count: Int, state: TaskState = .unstarted, isFrozen: Bool = false) {
            for _ in 0..<count {
                addTask("\(key)", key: key, state: state, isFrozen: isFrozen)
                key += 1
            }
        }
        add(inProgress, state: .started)
        add(finished, state: .finished)
        add(next)
        add(later, isFrozen: true)

        let sections = HomeSections(tasks: try fetchInOrder())

        #expect(sections.showsEmptyScreen == emptyScreen)
        #expect(sections.showsNothingInProgress == nothingInProgress)
        #expect(sections.showsNothingUpNext == nothingUpNext)
    }
    
    /// Each section's summary counts only that section's tasks. Next and Later have estimates that would
    /// change the totals if they were counted, and the two summaries differ, so one section's summary
    /// built from the other's tasks fails (mutation-checked).
    @Test func summariesCountOnlyTheirOwnSection() throws {
        addTask("A", key: 1, state: .started, estimate: .quick)
        addTask("B", key: 2, state: .started, estimate: .long)
        addTask("C", key: 3, state: .finished, estimate: .medium)
        addTask("D", key: 4, estimate: .short)
        addTask("E", key: 5, estimate: .long, isFrozen: true)
        
        let sections = HomeSections(tasks: try fetchInOrder())
        
        #expect(sections.inProgressSummary.count == 2)
        #expect(sections.inProgressSummary.points == 5)
        
        #expect(sections.finishedSummary.count == 1)
        #expect(sections.finishedSummary.points == 3)
    }

    // MARK: - Waiting finished tasks (HOME-10, decision 91)

    /// A finished task that's still waiting to move stays in In progress, in its key position (finishing
    /// keeps the key), and the summaries follow the rows. A finished task that isn't waiting is in Finished.
    /// The waiting task sits between two started tasks, so landing at the end of In progress would fail.
    @Test
    func waitingTaskStaysInProgressAtItsKey() throws {
        addTask("A", key: 0, state: .started, estimate: .quick)
        let task = addTask("W", key: 1, state: .finished, estimate: .short)
        addTask("C", key: 2, state: .started, estimate: .medium)
        addTask("F", key: 3, state: .finished, estimate: .long)

        let sections = HomeSections(tasks: try fetchInOrder(), waitingIDs: [task.id])

        #expect(sections.inProgress.map(\.title) == ["A", "W", "C"])
        #expect(sections.finished.map(\.title) == ["F"])
        #expect(sections.inProgressSummary.count == 3)
        #expect(sections.inProgressSummary.points == 6)
        #expect(sections.finishedSummary.count == 1)
        #expect(sections.finishedSummary.points == 4)
    }

    /// The only task in progress is waiting (design chat's test, rev. 54). Until it moves, In progress isn't
    /// empty, so there's no dashed card, and Finished is empty, so its group stays hidden.
    @Test
    func waitingTaskThatIsLastInProgressKeepsTheSectionShowing() throws {
        addTask("A", key: 0)
        let task = addTask("W", key: 1, state: .finished, estimate: .short)

        let sections = HomeSections(tasks: try fetchInOrder(), waitingIDs: [task.id])

        #expect(sections.showsNothingInProgress == false)
        #expect(sections.finished.isEmpty)
        #expect(sections.showsEmptyScreen == false)
        #expect(sections.inProgress.map(\.title) == ["W"])
    }

    /// Two waiting tasks, one un-finished (design chat's test, rev. 54). `HomeView` removes only that task's
    /// ID from the set; the other keeps waiting. Both stay in In progress, in key order, until the other one
    /// moves; then only the still-finished one goes to Finished.
    @Test
    func unfinishingOneOfTwoWaitingTasksKeepsTheOtherWaiting() throws {
        let w1Task = addTask("W1", key: 0, state: .finished)
        let w2Task = addTask("W2", key: 1, state: .finished)
        addTask("S", key: 2, state: .started)
        
        try TaskStore(modelContext: context).unfinish(w1Task, at: TestDates.minutes(1))

        var sections = HomeSections(tasks: try fetchInOrder(), waitingIDs: [w2Task.id])
        #expect(sections.inProgress.map(\.title) == ["W1", "W2", "S"])
        #expect(sections.finished.isEmpty)

        sections = HomeSections(tasks: try fetchInOrder())
        #expect(sections.inProgress.map(\.title) == ["W1", "S"])
        #expect(sections.finished.map(\.title) == ["W2"])
    }

    /// Only finished tasks can be waiting. A task in any other list whose ID is in the set (a stale ID the view
    /// forgot to remove) stays where its list puts it: never shown twice, and Later tasks never appear on Home.
    @Test(arguments: [
        // state, isFrozen → times the task appears across inProgress, finished and next
        (TaskState.unstarted, false, 1),   // Next: only in next, not also in inProgress
        (TaskState.started,   false, 1),   // In progress: once, not twice
        (TaskState.unstarted, true,  0),   // Later: not on Home at all
    ] as [(TaskState, Bool, Int)])
    func waitingIDsOnlyAffectFinishedTasks(state: TaskState, isFrozen: Bool, timesOnHome: Int) throws {
        let task = addTask("W", key: 0, state: state, isFrozen: isFrozen)

        let sections = HomeSections(tasks: try fetchInOrder(), waitingIDs: [task.id])

        #expect((sections.inProgress + sections.finished + sections.next).filter { $0.id == task.id }.count == timesOnHome)
    }
    
    @Test(arguments: [
        (nil, "A", false, false),
        (nil, "A", true, true),
        ("A", "B", false, true),
        ("A", "B", true, true),
        (nil, nil, true, false),
    ])
    func finishedHeaderShowsWithTasksOrOnceTheWaitIsOver(finished: String?, waiting: String?, timerExpired: Bool, showsFinished: Bool) throws {
        if let finished = finished {
            addTask(finished, key: 0, state: .finished)
        }
        
        var waitingTask: TaskItem? = nil
        if let waiting = waiting {
            waitingTask = addTask(waiting, key: 1, state: .finished)
        }
        let waitingIDs = Set([waitingTask].compactMap { $0?.id })
        let sections = HomeSections(tasks: try fetchInOrder(), waitingIDs: waitingIDs, isMakingRoomForFinished: timerExpired)
        
        #expect(sections.showsFinished == showsFinished)
    }
    
}
