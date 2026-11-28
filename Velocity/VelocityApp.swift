//
//  VelocityApp.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/24/26.
//

import SwiftUI
import SwiftData

@main
struct VelocityApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            TaskItem.self,
            ChecklistItem.self,
            Comment.self,
            TaskStateChange.self,
            PomodoroSession.self,
            PomodoroInterval.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
