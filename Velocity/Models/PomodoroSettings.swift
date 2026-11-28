//
//  PomodoroSettings.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/28/26.
//
import Foundation

struct PomodoroSettings: Equatable, Sendable {
   var focus: TimeInterval = 25 * 60
   var shortBreak: TimeInterval = 5 * 60
   var longBreak: TimeInterval = 15 * 60
   var focusIntervalsPerCycle = 4
}
