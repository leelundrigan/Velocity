//
//  TaskItemTests.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/1/26.
//

import Foundation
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
    
    @Test
    func transitionRecordsOneStateChange() throws {
        let task = TaskItemFactory.make(in: context)
        let now = TestDates.reference

        task.transition(to: .started, at: now)

        #expect(task.state == .started)
        #expect(task.stateChanges?.count == 1)

        let taskStateChanges = try context.fetch(FetchDescriptor<TaskStateChange>())
        #expect(taskStateChanges.count == 1)

        let stateChange = try #require(task.stateChanges?.first)
        #expect(stateChange.task?.id == task.id)
        #expect(stateChange.from == .unstarted)
        #expect(stateChange.to == .started)
        #expect(stateChange.changedAt == now)
    }
    
    @Test
    func transitionToCurrentStateDoesNothing() throws {
        let task = TaskItemFactory.make(in: context)
        let now = TestDates.reference

        task.transition(to: .unstarted, at: now)
        #expect(task.state == .unstarted)
        #expect(task.stateChanges?.count == 0)

        let taskStateChanges = try context.fetch(FetchDescriptor<TaskStateChange>())
        #expect(taskStateChanges.count == 0)
    }

    /// After any sequence of transitions, `state` equals the `to` of the latest
    /// history entry, and repeated states add no entry.
    @Test(arguments: [
        // Each step is one `transition(to:)` call, applied in order to a new (unstarted) task.
        // The expected history is the `to` of each recorded entry, oldest first.
        ([.started],                                   [.started]),                          // Start
        ([.started, .finished],                        [.started, .finished]),               // Start, then Finish
        ([.started, .finished, .started],              [.started, .finished, .started]),     // Reopen
        ([.started, .unstarted],                       [.started, .unstarted]),              // Unstart
        ([.started, .started],                         [.started]),                          // Repeated state: skipped by the guard
        ([.started, .finished, .finished, .unstarted], [.started, .finished, .unstarted]),   // Repeated state mid-sequence
    ] as [([TaskState], [TaskState])])
    func stateMatchesLatestHistoryEntry(steps: [TaskState], expectedHistory: [TaskState]) throws {
        let task = TaskItemFactory.make(in: context)

        for (index,step) in steps.enumerated() {
            task.transition(to: step, at: TestDates.minutes(Double(index)))
        }
        #expect(task.state == steps.last)

        let stateChanges = task.orderedStateChanges
        #expect(stateChanges.map { $0.to } == expectedHistory)

        let latestStateChange = try #require(stateChanges.last)
        #expect(latestStateChange.to == task.state)
    }
    
    @Test(arguments: [
        (.started,   false, .inProgress),
        (.started,   true,  .inProgress), // shouldn't happen: state wins
        (.finished,  false, .finished),
        (.finished,  true,  .finished),   // shouldn't happen: state wins
        (.unstarted, true,  .later),
        (.unstarted, false, .next),
    ] as [(TaskState, Bool, TaskList)])
    func taskBelongsToList(state: TaskState, frozen: Bool, expected: TaskList) {
        let task = TaskItemFactory.make(in: context)
        task.transition(to: state, at: TestDates.reference)
        task.isFrozen = frozen
        #expect(task.list == expected)
    }

    /// `finishedAt` is the time of the latest finish, and only while the task is finished.
    @Test(arguments: [
        // Each step is one `transition(to:)` call at minute = its index, applied to a new (unstarted) task.
        // `expectedMinute` is the minute `finishedAt` should return, or nil.
        ([],                                         nil),   // never started
        ([.started],                                 nil),   // in progress
        ([.started, .finished],                      1),     // finished
        ([.started, .finished, .started],            nil),   // reopened: no longer finished
        ([.started, .finished, .started, .finished], 3),     // finished again: the latest finish, not the first
        ([.started, .finished, .unstarted],          nil),   // finished, then sent back to Next
    ] as [([TaskState], Double?)])
    func finishedAtIsTheLatestFinish(steps: [TaskState], expectedMinute: Double?) {
        let task = TaskItemFactory.make(in: context)

        for (index, step) in steps.enumerated() {
            task.transition(to: step, at: TestDates.minutes(Double(index)))
        }

        #expect(task.finishedAt == expectedMinute.map { TestDates.minutes($0) })
    }
}
