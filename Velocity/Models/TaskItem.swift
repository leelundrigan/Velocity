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

/// The list or section a task belongs to, derived from its state (SPEC §3.3).
///
/// Never saved: it's computed from `state` and `isFrozen` by ``TaskItem/list``.
/// The order of the cases means nothing; each screen decides how to order its
/// sections.
nonisolated enum TaskList {
    case finished, inProgress, next, later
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
    
    /// The list this task belongs to, from its own properties only:
    ///
    /// - Started → In progress, finished → Finished (both in Current).
    /// - Unstarted → Next, or Later when frozen.
    ///
    /// `isFrozen` only matters for unstarted tasks: freezing a started task
    /// unstarts it (SPEC §3.4), so a frozen started or finished task shouldn't
    /// exist. If one does, its state wins.
    ///
    /// - Note: This is where the task *belongs*, which isn't always where it's
    ///   *shown*. A screen can keep a task in its previous section for a while:
    ///   a finished row stays in place until the user leaves the screen
    ///   (HOME-10), and nothing leaves Home while editing (HOME-05).
    var list: TaskList {
        switch state {
        case .started:   .inProgress
        case .finished:  .finished
        case .unstarted: isFrozen ? .later : .next
        }
    }
    
    var finishedAt: Date? {
        guard state == .finished else { return nil }
        // The latest change, without sorting the history: this runs for every finished task on every Home redraw.
        return stateChanges?.lazy.map(\.changedAt).max()
    }
    
    /// The task's size in points, from its estimate (``TaskEstimate/points``). What velocity and every
    /// points total add up.
    var points: Int {
        self.estimate.points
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
