//
//  TaskStore.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/11/26.
//

import Foundation
import SwiftData

struct TaskStore {
    
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func nextSortIndex() throws -> Double {
        var descriptor = FetchDescriptor<TaskItem>(
            sortBy: [
                SortDescriptor(\.sortIndex, order: .reverse)
            ]
        )
        descriptor.fetchLimit = 1
        if let task = try modelContext.fetch(descriptor).first {
            return task.sortIndex + 1
        } else {
            return 0
        }
    }
    
    func addTask() throws -> TaskItem {
        let sortIndex = try nextSortIndex()
        let newTask = TaskItem(sortIndex: sortIndex)
        modelContext.insert(newTask)
        return newTask
    }
    
    func finishEditing(_ task: TaskItem) throws {
        if task.hasTitle {
            if modelContext.hasChanges { try modelContext.save() }
        } else {
            modelContext.delete(task)
        }
    }
}
