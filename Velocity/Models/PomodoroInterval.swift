//
//  PomodoroInterval.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/28/26.
//

import Foundation
import SwiftData

enum PomodoroIntervalKind: String, Codable, CaseIterable, Identifiable {
    case focus, shortBreak, longBreak
    var id: Self { self }
}

enum PomodoroOutcome: String, Codable, CaseIterable, Identifiable {
    case completed, skipped, endedEarly
    var id: Self { self }
}

@Model final class PomodoroInterval {
    var session: PomodoroSession?
    var kind: PomodoroIntervalKind = PomodoroIntervalKind.focus
    var startedAt: Date = Date.now
    var endedAt: Date? = nil
    var pausedAt: Date? = nil
    var plannedDuration: TimeInterval = 0
    var totalPausedDuration: TimeInterval = 0
    var outcome: PomodoroOutcome? = nil
    
    init(kind: PomodoroIntervalKind, plannedDuration: TimeInterval, startedAt: Date = .now) {
        self.kind = kind
        self.plannedDuration = plannedDuration
        self.startedAt = startedAt
    }
}
