//
//  TestDates.swift
//  VelocityTests
//

import Foundation

/// Fixed dates for tests. Never use `Date.now` in a test: results would change
/// with the clock, and failures couldn't be reproduced.
enum TestDates {
    /// An arbitrary but fixed moment that every test date is offset from.
    static let reference = Date(timeIntervalSinceReferenceDate: 800_000_000)

    /// `reference` shifted by `minutes`, e.g. `TestDates.minutes(25)` for the end of a focus block.
    static func minutes(_ minutes: Double) -> Date {
        reference.addingTimeInterval(minutes * 60)
    }
}
