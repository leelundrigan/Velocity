//
//  Logger+Persistence.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/11/26.
//

import os
import Foundation

extension Logger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "Velocity"

    static let persistence = Logger(subsystem: subsystem, category: "Persistence")
}
