//
//  AddTodoView.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/25/26.
//

import SwiftUI
import SwiftData

struct TodoEditorView: View {
        
    @Environment(\.dismiss) private var dismiss

    @Bindable var todo: Todo
    
    let onSave: (Todo) -> Void
    
    var body: some View {
        Form {
            Section {
                TextField("Title", text: $todo.title)
            }
            
            Section("Description") {
                TextEditor(text: $todo.notes)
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
        onSave(todo)
    }
    
    private func dismissCreateTask() {
        dismiss()
    }
}

#Preview {
    do {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Todo.self, configurations: config)

        let example = Todo(title: "", notes: "", createdAt: Date.now, state: TodoState.unstarted, order: -1)
        return NavigationStack {
            TodoEditorView(todo: example) { todo in
            }
        }
        .modelContainer(container)
    } catch {
        fatalError("Failed to create model container.")
    }
}
