//
//  HomeCardsTests.swift
//  VelocityTests
//

import Foundation
import SwiftData
import Testing
@testable import Velocity

/// Tests which rows share a card on Home, and where each row sits in it (`HomeCards`). The drawing and the
/// animation timing aren't covered: check those on a device.
@MainActor
struct HomeCardsTests {
    let container: ModelContainer
    let context: ModelContext
    let cards = HomeCards()

    init() throws {
        container = try VelocitySchema.makeContainer(inMemory: true)
        context = container.mainContext
    }

    private func addTask(_ state: TaskState = .unstarted) -> TaskItem {
        let task = TaskItemFactory.make(in: context)
        if state != .unstarted {
            task.transition(to: .started, at: TestDates.reference)
        }
        if state == .finished {
            task.transition(to: .finished, at: TestDates.minutes(1))
        }
        return task
    }

    /// Sets the group that tasks in `state` belong to.
    private func setGroup(_ tasks: [TaskItem], state: TaskState) {
        if state == .finished {
            cards.setFinished(tasks.map(\.id))
        } else {
            cards.setNext(tasks.map(\.id))
        }
    }

    /// Only the ends of a group are rounded, in Next and in Finished.
    @Test(arguments: [TaskState.unstarted, .finished])
    func groupIsRoundedOnlyAtItsEnds(state: TaskState) {
        let tasks = [addTask(state), addTask(state), addTask(state)]
        setGroup(tasks, state: state)

        #expect(tasks.map(cards.position(of:)) == [
            RowCardPosition(isFirst: true, isLast: false),
            RowCardPosition(isFirst: false, isLast: false),
            RowCardPosition(isFirst: false, isLast: true),
        ])
        #expect(tasks.allSatisfy { !cards.isSeparate($0) })
    }

    /// A group of one is rounded all around, but isn't a separate card: it has no gap above and below.
    @Test(arguments: [TaskState.unstarted, .finished])
    func onlyRowInAGroupIsRoundedAllAround(state: TaskState) {
        let task = addTask(state)
        setGroup([task], state: state)

        #expect(cards.position(of: task) == .single)
        #expect(!cards.isSeparate(task))
    }

    /// Starting a task makes its row a separate card at once, before the Next group is updated. Otherwise it
    /// would glide with the square corners of its old place.
    @Test
    func startedTaskIsSeparateBeforeItsOldGroupUpdates() {
        let tasks = [addTask(), addTask(), addTask()]
        setGroup(tasks, state: .unstarted)

        tasks[1].transition(to: .started, at: TestDates.reference)

        #expect(cards.isSeparate(tasks[1]))
        #expect(cards.position(of: tasks[1]) == .single)
    }

    /// When the first row leaves, the next one becomes the rounded top of the group.
    @Test
    func groupClosesUpWhenItsFirstRowLeaves() {
        let tasks = [addTask(), addTask(), addTask()]
        setGroup(tasks, state: .unstarted)

        setGroup(Array(tasks.dropFirst()), state: .unstarted)

        #expect(cards.position(of: tasks[1]) == RowCardPosition(isFirst: true, isLast: false))
        #expect(cards.position(of: tasks[2]) == RowCardPosition(isFirst: false, isLast: true))
    }

    /// A finished task goes through three steps: waiting in In progress, gliding, and part of the Finished group.
    /// It stays a separate card until it joins the group. It lands above another task, so its place in the group
    /// looks different from a separate card.
    @Test
    func finishedTaskIsSeparateUntilItJoinsTheGroup() {
        let older = addTask(.finished)
        let task = addTask(.finished)
        cards.setFinished([older.id])

        cards.waitingIDs = [task.id]
        #expect(cards.isSeparate(task))
        #expect(cards.position(of: task) == .single)

        cards.waitingIDs = []   // the wait ended: the row is gliding
        #expect(cards.isSeparate(task))
        #expect(cards.position(of: task) == .single)

        cards.setFinished([task.id, older.id])
        #expect(!cards.isSeparate(task))
        #expect(cards.position(of: task) == RowCardPosition(isFirst: true, isLast: false))
        #expect(cards.position(of: older) == RowCardPosition(isFirst: false, isLast: true))
    }

    /// Waiting wins over the group: a finished task that's waiting is a separate card even if the group still
    /// lists it (reopened and finished again before the group was updated).
    @Test
    func waitingTaskIsSeparateEvenIfTheGroupStillListsIt() {
        let tasks = [addTask(.finished), addTask(.finished)]
        setGroup(tasks, state: .finished)

        cards.waitingIDs = [tasks[0].id]

        #expect(cards.isSeparate(tasks[0]))
        #expect(cards.position(of: tasks[0]) == .single)
    }

    /// A finished row fades out only while it moves into the closed Finished group. In the open group it stays visible.
    @Test
    func rowLeavesOnlyIntoTheClosedFinishedGroup() {
        let started = addTask(.started)
        let task = addTask(.finished)

        cards.waitingIDs = [task.id]
        #expect(!cards.isLeaving(task))      // still waiting

        cards.waitingIDs = []
        #expect(cards.isLeaving(task))
        #expect(!cards.isLeaving(started))

        cards.isFinishedOpen = true
        #expect(!cards.isLeaving(task))
    }

    /// A stale waiting ID doesn't pull a Next row out of its group: only finished tasks can be waiting.
    @Test
    func waitingIDsOnlyAffectFinishedTasks() {
        let tasks = [addTask(), addTask()]
        setGroup(tasks, state: .unstarted)

        cards.waitingIDs = [tasks[0].id]

        #expect(!cards.isSeparate(tasks[0]))
        #expect(cards.position(of: tasks[0]) == RowCardPosition(isFirst: true, isLast: false))
    }
    
    @Test(arguments: [
        (.finished, false, true),
        (.finished, true, false),
        (.started, false, false),
    ] as [(TaskState, Bool, Bool)])
    func finishedTaskIsInTheGroupOnceItStopsWaiting(taskState: TaskState, inWaitingIDs: Bool, expected: Bool) {
        let task = addTask(taskState)
        
        if inWaitingIDs {
            cards.waitingIDs = [task.id]
        }
        
        #expect(cards.isInFinishedGroup(task) == expected)
    }
}
