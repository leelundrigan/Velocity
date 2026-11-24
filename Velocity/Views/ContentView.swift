//
//  ContentView.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/24/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Todo.order) private var tasks: [Todo]

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(tasks) { task in
                    NavigationLink {
                        Text("Item at \(task.createdAt, format: Date.FormatStyle(date: .numeric, time: .standard))")
                    } label: {
                        Text(task.createdAt, format: Date.FormatStyle(date: .numeric, time: .standard))
                    }
                }
                .onMove(perform: move)
                .onDelete(perform: deleteTasks)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
                ToolbarItem {
                    Button(action: addTask) {
                        Label("Add Task", systemImage: "plus")
                    }
                }
            }
            .overlay {
                if tasks.isEmpty {
                    ContentUnavailableView("No Tasks Yet", systemImage: "list.bullet.clipboard")
                }
            }
            .listStyle(.plain)
        } detail: {
            Text("Select a task")
        }
    }

    private func addTask() {
        withAnimation {
            let topOrder = (tasks.map(\.order).min() ?? 1) - 1
            let newTodo = Todo(title: "", notes: "", createdAt: Date(), state: TodoState.unstarted, order: topOrder)
            modelContext.insert(newTodo)
        }
    }
    
    private func move(from source: IndexSet, to destination: Int) {
        var reordered = tasks
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, task) in reordered.enumerated() {
            task.order = index   // rewrite positions; autosave persists them
        }
    }

    private func deleteTasks(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(tasks[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Todo.self, inMemory: true)
}
