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
    var task: TaskItem?
    var createdAt: Date = Date.now
    
    init(text: String) {
        self.text = text
    }
}
