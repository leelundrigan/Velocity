//
//  Logger+Velocity.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/11/26.
//

import os
import Foundation

extension Logger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "Velocity"

    static let persistence = Logger(subsystem: subsystem, category: "Persistence")
    static let sound = Logger(subsystem: subsystem, category: "Sound")
    
    /// Runs `action` and logs an error to this logger if it throws. The error isn't passed on: the
    /// caller carries on as if `action` returned early.
    ///
    /// Put everything that should only happen on success inside `action`, after the `try`, so a
    /// failure skips it. Animation stays with the caller (wrap the call in `withAnimation`).
    ///
    /// ```swift
    /// Logger.persistence.attempt("Couldn't start task", taskID: task.id) {
    ///     try taskStore.start(task)
    /// }
    /// ```
    ///
    /// What reaches the log, and why it's safe:
    /// - `failureMessage` is public. It's a `StaticString`, so only a literal written in the code
    ///   compiles here: user content such as a task title can't be passed in.
    /// - `taskID`, when given, is public: an ID identifies the task without revealing its content.
    /// - The error's domain and code are public; the full error stays private, because its
    ///   description can contain user data.
    ///
    /// - Parameters:
    ///   - failureMessage: What failed, e.g. "Couldn't start task".
    ///   - taskID: The task involved, if any.
    ///   - action: The work to run.
    func attempt(_ failureMessage: StaticString, taskID: UUID? = nil, _ action: () throws -> Void) {
        do {
            try action()
        } catch {
            let nsError = error as NSError
            if let taskID {
                self.error(
                    "\(failureMessage, privacy: .public) [\(taskID, privacy: .public)]: \(nsError.domain, privacy: .public) \(nsError.code, privacy: .public) – \(error)"
                )
            } else {
                self.error(
                    "\(failureMessage, privacy: .public): \(nsError.domain, privacy: .public) \(nsError.code, privacy: .public) – \(error)"
                )
            }
        }
    }
}
