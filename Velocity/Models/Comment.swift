//
//  Comment.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/28/26.
//

import Foundation
import SwiftData

@Model final class Comment {
    var text: String = ""
    var createdAt: Date = Date.now
    
    init(text: String, createdAt: Date) {
        self.text = text
        self.createdAt = createdAt
    }
}
