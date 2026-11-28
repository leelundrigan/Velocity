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
    @Query(sort: \TaskItem.sortOrder) private var tasks: [TaskItem]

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
            let topOrder = (tasks.map(\.sortOrder).min() ?? 1) - 1
            let newTask = TaskItem(title: "", details: "", estimate: TaskEstimate.quick, dueDate: nil, checklist: [], comments: [], focus: false, state: TaskState.unstarted, frozen: false, sortOrder: topOrder, createdAt: Date.now)
            modelContext.insert(newTask)
        }
    }
    
    private func move(from source: IndexSet, to destination: Int) {
        var reordered = tasks
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, task) in reordered.enumerated() {
            task.sortOrder = Double(index)   // rewrite positions; autosave persists them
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
        .modelContainer(for: TaskItem.self, inMemory: true)
}
