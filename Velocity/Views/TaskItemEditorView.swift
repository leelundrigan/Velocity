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
                TextEditor(text: $task.notes)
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
    do {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: TaskItem.self, configurations: config)

        let task = TaskItem(title: "", notes: "", createdAt: Date.now, state: TaskItemState.unstarted, order: -1)
        return NavigationStack {
            TaskItemEditorView(task: task) { _ in }
        }
        .modelContainer(container)
    } catch {
        fatalError("Failed to create model container.")
    }
}
