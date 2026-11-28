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
    var sortIndex: Double = 0
    var isDone: Bool = false
    var task: TaskItem?
    var createdAt: Date = Date.now

    init(sortIndex: Double) {
        self.sortIndex = sortIndex
    }
}

extension ChecklistItem {
    static let displayOrder = [SortDescriptor(\ChecklistItem.sortIndex),
                               SortDescriptor(\ChecklistItem.createdAt)]
}
