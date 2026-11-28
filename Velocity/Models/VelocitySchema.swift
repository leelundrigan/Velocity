//
//  VelocitySchema.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/28/26.
//

import SwiftData

enum VelocitySchema {
    static let models: [any PersistentModel.Type] = [
        TaskItem.self,
        ChecklistItem.self,
        Comment.self,
        TaskStateChange.self,
        PomodoroSession.self,
        PomodoroInterval.self,
    ]
    
    static func makeContainer(inMemory: Bool) throws -> ModelContainer {
        let schema = Schema(models)
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [modelConfiguration])
    }
}
