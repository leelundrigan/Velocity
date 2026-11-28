//
//  TaskItem.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/24/26.
//

import Foundation
import SwiftData

enum TaskState: String, Codable, CaseIterable, Identifiable {
    case unstarted, started, finished
    var id: Self { self }
}

enum TaskEstimate: Int, Codable, CaseIterable, Identifiable {
    case quick = 1, short = 2, medium = 3, long = 4
    var id: Self { self }
}

@Model final class TaskItem {
    var title: String = ""
    var details: String = ""
    var estimate: TaskEstimate = TaskEstimate.quick
    var dueDate: Date? = nil

    @Relationship(deleteRule: .cascade, inverse: \ChecklistItem.task)
    var checklist: [ChecklistItem]? = []

    @Relationship(deleteRule: .cascade, inverse: \Comment.task)
    var comments: [Comment]? = []

    var isFocusMode: Bool = false
    var state: TaskState = TaskState.unstarted
    var isFrozen: Bool = false
    var sortOrder: Double = 0
    var createdAt: Date = Date.now
    
    init(sortOrder: Double) {
        self.sortOrder = sortOrder
    }
}
