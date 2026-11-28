//
//  TaskItemEditorView.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/25/26.
//

import SwiftUI
import SwiftData

struct TaskItemEditorView: View {
        
    @Environment(\.dismiss) private var dismiss

    @Bindable var task: TaskItem
    
    let onSave: (TaskItem) -> Void
    
    var body: some View {
        Form {
            Section {
                TextField("Title", text: $task.title)
            }
            
            Section("Description") {
                TextEditor(text: $task.details)
                    .frame(minHeight: 100)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                dismissCreateTask()
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                        }

            ToolbarItem(placement: .bottomBar) {
                Button("Create") {
                    createTask()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
    
    private func createTask() {
        onSave(task)
    }
    
    private func dismissCreateTask() {
        dismiss()
    }
}

#Preview {
    let container = try! VelocitySchema.makeContainer(inMemory: true)
    NavigationStack {
        TaskItemEditorView(task: TaskItem(sortIndex: -1)) { _ in }
    }
    .modelContainer(container)
}
