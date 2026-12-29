//
//  UITestSetup.swift
//  Velocity
//

#if DEBUG
import SwiftData
import UIKit

/// What the UI tests ask for when they launch the app. Not in Release builds.
///
/// The tests set these as environment variables (see `HomeApp` in VelocityUITests):
/// - `UITEST_TASK_COUNT`: start with "Task 1", "Task 2"… already in Next.
/// - `UITEST_CLIPBOARD`: put this text on the clipboard. On a real iPhone the app can't see what the test runner copies,
///   but it can always paste its own text.
@MainActor
enum UITestSetup {
    static var isActive: Bool { ProcessInfo.processInfo.arguments.contains("-uiTesting") }

    /// Only for the empty in-memory store that UI tests use, so it can't add tasks to real data.
    static func prepare(_ container: ModelContainer) throws {
        guard isActive else { return }
        let environment = ProcessInfo.processInfo.environment

        if let count = environment["UITEST_TASK_COUNT"].flatMap(Int.init), count > 0 {
            let store = TaskStore(modelContext: container.mainContext)
            for number in 1...count {
                _ = try store.addTask(title: "Task \(number)")
            }
            try container.mainContext.save()
        }
        if let text = environment["UITEST_CLIPBOARD"] {
            UIPasteboard.general.string = text
        }
    }
}
#endif
