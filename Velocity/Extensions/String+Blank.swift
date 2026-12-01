//
//  StringExtension.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/1/26.
//

import Foundation

extension String {
    var isBlank: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
