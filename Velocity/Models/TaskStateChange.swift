//
//  TaskStateChange.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/28/26.
//

import Foundation
import SwiftData

@Model final class TaskStateChange {
    var task: TaskItem?
    var from: TaskState?
    var to: TaskState = TaskState.unstarted
    var changedAt: Date = Date.now
    
    init(from: TaskState?, to: TaskState, changedAt: Date) {
        self.from = from
        self.to = to
        self.changedAt = changedAt
    }
}
