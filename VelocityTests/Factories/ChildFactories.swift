//
//  ChildFactories.swift
//  VelocityTests
//

import Foundation
import SwiftData
@testable import Velocity

// Factories for models that belong to a task (or, for intervals, to a session).
// Each one inserts the new model first, then links it to its parent,
// the same order the app should use.

enum ChecklistItemFactory {
    @discardableResult
    static func make(
        in context: ModelContext,
        task: TaskItem,
        title: String = "Test item",
        sortIndex: Double = 0
    ) -> ChecklistItem {
        let item = ChecklistItem(sortIndex: sortIndex)
        item.title = title
        context.insert(item)
        item.task = task
        return item
    }
}

enum CommentFactory {
    @discardableResult
    static func make(
        in context: ModelContext,
        task: TaskItem,
        text: String = "Test comment"
    ) -> Comment {
        let comment = Comment(text: text)
        context.insert(comment)
        comment.task = task
        return comment
    }
}

enum TaskStateChangeFactory {
    /// Inserts a raw history record. Use this to set up history directly;
    /// to test real state changes, call `task.transition(to:at:)` instead.
    @discardableResult
    static func make(
        in context: ModelContext,
        task: TaskItem,
        from: TaskState? = .unstarted,
        to: TaskState = .started,
        changedAt: Date = TestDates.reference
    ) -> TaskStateChange {
        let change = TaskStateChange(from: from, to: to, changedAt: changedAt)
        context.insert(change)
        change.task = task
        return change
    }
}

enum PomodoroFactory {
    @discardableResult
    static func makeSession(
        in context: ModelContext,
        task: TaskItem,
        settings: PomodoroSettings = PomodoroSettings(),
        startedAt: Date = TestDates.reference
    ) -> PomodoroSession {
        let session = PomodoroSession(settings: settings, startedAt: startedAt)
        context.insert(session)
        session.task = task
        return session
    }

    @discardableResult
    static func makeInterval(
        in context: ModelContext,
        session: PomodoroSession,
        kind: PomodoroIntervalKind = .focus,
        plannedDuration: TimeInterval = PomodoroSettings().focus,
        startedAt: Date = TestDates.reference
    ) -> PomodoroInterval {
        let interval = PomodoroInterval(kind: kind, plannedDuration: plannedDuration, startedAt: startedAt)
        context.insert(interval)
        interval.session = session
        return interval
    }
}
