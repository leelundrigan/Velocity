//
//  Todo.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/24/26.
//

import Foundation
import SwiftUI
import SwiftData
import UniformTypeIdentifiers

// Users see these as "tasks"; the model layer calls them todos.
enum TodoState: String, Codable, CaseIterable, Identifiable {
    case unstarted = "unstarted", started = "started", finished = "finished"
    var id: Self { self }
}

@Model final class Todo {
    var title: String
    var notes: String
    var createdAt: Date = Date.now
    var state: TodoState = TodoState.unstarted
    var order: Int

    init(title: String, notes: String, createdAt: Date, state: TodoState, order: Int) {
        self.title = title
        self.notes = notes
        self.createdAt = createdAt
        self.state = state
        self.order = order
    }
}

// Used by the drag-between-lists example (BetweenListsTodoView).
// SwiftData models aren't Transferable, so we drag the Codable identifier.
struct TodoRef: Codable, Transferable {
    let id: PersistentIdentifier

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .json)
    }
}
