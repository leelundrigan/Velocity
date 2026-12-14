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
        let useInMemory = ProcessInfo.processInfo.arguments.contains("-uiTesting")
        do {
            return try VelocitySchema.makeContainer(inMemory: useInMemory)
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView()
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
