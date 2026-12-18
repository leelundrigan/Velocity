//
//  TaskItemFactory.swift
//  VelocityTests
//

import Foundation
import SwiftData
@testable import Velocity

/// Builds `TaskItem`s for tests.
///
/// Every parameter has a default, so a test passes only the values it cares about,
/// and those values stay visible in the test itself.
/// The task is inserted into `context` because relationships and `transition(to:at:)`
/// only work on inserted models.
enum TaskItemFactory {
    @discardableResult
    static func make(
        in context: ModelContext,
        title: String = "Test task",
        sortIndex: Double = 0,
        estimate: TaskEstimate = .quick,
        dueDate: Date? = nil,
        isFrozen: Bool = false,
        createdAt: Date = TestDates.reference
    ) -> TaskItem {
        let task = TaskItem(sortIndex: sortIndex)
        task.title = title
        task.dueDate = dueDate
        task.estimate = estimate
        task.isFrozen = isFrozen
        task.createdAt = createdAt
        context.insert(task)
        return task
    }
}
