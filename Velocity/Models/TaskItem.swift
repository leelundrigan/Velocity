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


enum TaskItemState: String, Codable, CaseIterable, Identifiable {
    case unstarted = "unstarted", started = "started", finished = "finished"
    var id: Self { self }
}

@Model final class TaskItem {
    var title: String
    var notes: String
    var createdAt: Date = Date.now
    var state: TaskItemState = TaskItemState.unstarted
    var order: Int

    init(title: String, notes: String, createdAt: Date, state: TaskItemState, order: Int) {
        self.title = title
        self.notes = notes
        self.createdAt = createdAt
        self.state = state
        self.order = order
    }
}

// SwiftData models aren't Transferable, so we drag the Codable identifier.
struct TaskItemRef: Codable, Transferable {
    let id: PersistentIdentifier

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .json)
    }
}
