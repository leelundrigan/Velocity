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
    var finished: Bool = false
    var createdAt: Date = Date.now

    init(title: String, sortOrder: Double, finished: Bool, createdAt: Date) {
        self.title = title
        self.sortOrder = sortOrder
        self.finished = finished
        self.createdAt = createdAt
    }
}
