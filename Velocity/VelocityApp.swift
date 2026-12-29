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
            let container = try VelocitySchema.makeContainer(inMemory: useInMemory)
            #if DEBUG
            try UITestSetup.prepare(container)
            #endif
            return container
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
