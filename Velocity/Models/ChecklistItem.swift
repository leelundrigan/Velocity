//
//  ChecklistItem.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/28/26.
//

import Foundation
import SwiftData

@Model final class ChecklistItem {
    var title: String = ""
    var sortOrder: Double = 0
    var isDone: Bool = false
    var task: TaskItem?
    var createdAt: Date = Date.now

    init(sortOrder: Double) {
        self.sortOrder = sortOrder
    }
}
