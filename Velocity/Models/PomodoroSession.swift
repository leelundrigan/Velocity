//
//  PomodoroSession.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/28/26.
//

import Foundation
import SwiftData

@Model final class PomodoroSession {
    var task: TaskItem?
    var startedAt: Date = Date.now
    var endedAt: Date? = nil
    var focusIntervalsPerCycle: Int = 4
    
    @Relationship(deleteRule: .cascade, inverse: \PomodoroInterval.session)
    var intervals: [PomodoroInterval]? = []
    var orderedIntervals: [PomodoroInterval] {
        (intervals ?? []).sorted(using: SortDescriptor(\.startedAt))
    }
    
    init(settings: PomodoroSettings, startedAt: Date = .now){
        self.focusIntervalsPerCycle = settings.focusIntervalsPerCycle
        self.startedAt = startedAt
    }
}
