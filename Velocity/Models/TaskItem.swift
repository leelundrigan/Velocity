//
//  TaskItem.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/24/26.
//

import Foundation
import SwiftUI
import SwiftData
import UniformTypeIdentifiers


enum TaskState: String, Codable, CaseIterable, Identifiable {
    case unstarted = "unstarted", started = "started", finished = "finished"
    var id: Self { self }
}

enum TaskEstimate: Int, Codable, CaseIterable, Identifiable {
    case quick = 1, short = 2, medium = 3, long = 4
    var id: Self { self }
}

/*
Field | Type | Notes |
|---|---|---|
| Title | String | Required. Single line in list, wraps in editor. |
| Description | Text | Optional, can be long. Shown to users as **Description** (never "Notes"). In code, name the property `details` or `taskDescription`; `description` clashes with Swift's `CustomStringConvertible`. |
| Estimate | 1 Quick · 2 Short · 3 Medium · 4 Long | Defaults to **Quick (1)**. There are no unestimated tasks. |
| Due date | Date? | Optional. A day the task must be done by. |
| Due time | Time? | Optional, and only when a due date is set. Clearing the date clears the time. |
| Checklist | [ChecklistItem] | Ordered subtasks: title + done. Shown as "2/5" in the row. |
| Comments | [Comment] | Timestamped entries added over time (a log, distinct from the description). |
| Focus mode | Bool | Off by default. When on, starting the task opens the pomodoro timer. |
| State | unstarted · started · finished | See §3.2. |
| Frozen | Bool | True when the task is in **Later**. |
| State history | [StateChange] | Every state change with a timestamp. Total task time is derived from this (§6). |
| Pomodoro history | [PomodoroSession] | Focus sessions and breaks (focus tasks only). For the user's reference only; doesn't affect task time or velocity. |
| Sort order | Number | Position within its list. |
| Created at | Date | |
*/

@Model final class TaskItem {
    var title: String = ""
    var details: String = ""
    var estimate: TaskEstimate = TaskEstimate.quick
    var dueDate: Date? = nil
    
    var checklist: [ChecklistItem] = []
    var comments: [Comment] = []
    
    var focus: Bool = false
    var state: TaskState = TaskState.unstarted
    var frozen: Bool = false
    var sortOrder: Double = 0
    var createdAt: Date = Date.now

    init(title: String, details: String, estimate: TaskEstimate, dueDate: Date?, checklist: [ChecklistItem], comments: [Comment], focus: Bool, state: TaskState, frozen: Bool, sortOrder: Double, createdAt: Date) {
        self.title = title
        self.details = details
        self.estimate = estimate
        self.dueDate = dueDate

        self.checklist = checklist
        self.comments = comments
        
        self.focus = focus
        self.state = state
        self.frozen = frozen
        self.sortOrder = sortOrder
        
        self.createdAt = createdAt
    }
}

// SwiftData models aren't Transferable, so we drag the Codable identifier.
struct TaskItemRef: Codable, Transferable {
    let id: PersistentIdentifier

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .json)
    }
}
