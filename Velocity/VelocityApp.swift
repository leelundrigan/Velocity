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
        do {
            return try VelocitySchema.makeContainer(inMemory: false)
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .background(Color(.appBackground))
        }
        .modelContainer(sharedModelContainer)
    }
}
