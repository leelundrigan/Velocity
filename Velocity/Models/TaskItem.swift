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
    var points: Int { rawValue }
}

@Model final class TaskItem {
    var id: UUID = UUID()
    var title: String = ""
    var details: String = ""
    var estimate: TaskEstimate = TaskEstimate.quick
    var dueDate: Date? = nil
    var hasDueTime: Bool = false

    @Relationship(deleteRule: .cascade, inverse: \ChecklistItem.task)
    var checklist: [ChecklistItem]? = []
    var orderedChecklist: [ChecklistItem] {
        (checklist ?? []).sorted(using: ChecklistItem.displayOrder)
    }

    @Relationship(deleteRule: .cascade, inverse: \Comment.task)
    var comments: [Comment]? = []
    var orderedComments: [Comment] {
        (comments ?? []).sorted(using: SortDescriptor(\.createdAt))
    }
    
    @Relationship(deleteRule: .cascade, inverse: \TaskStateChange.task)
    var stateChanges: [TaskStateChange]? = []
    var orderedStateChanges: [TaskStateChange] {
        (stateChanges ?? []).sorted(using: SortDescriptor(\.changedAt))
    }
    
    @Relationship(deleteRule: .cascade, inverse: \PomodoroSession.task)
    var pomodoroSessions: [PomodoroSession]? = []
    var orderedPomodoroSessions: [PomodoroSession] {
        (pomodoroSessions ?? []).sorted(using: SortDescriptor(\.startedAt))
    }

    var isFocusMode: Bool = false
    private(set) var state: TaskState = TaskState.unstarted
    var isFrozen: Bool = false
    var sortIndex: Double = 0
    var createdAt: Date = Date.now
    
    var hasTitle: Bool {
        !title.isBlank
    }
    
    init(sortIndex: Double) {
        self.sortIndex = sortIndex
    }
    
    func transition(to newState: TaskState, at date: Date = .now) {
        guard newState != self.state else { return }
        let stateChange = TaskStateChange(from: self.state, to: newState, changedAt: date)
        stateChange.task = self
        self.state = newState
    }
}
