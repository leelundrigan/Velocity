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
    @Query(sort: \TaskItem.sortIndex) private var tasks: [TaskItem]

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
                        Label("Add task", systemImage: "plus")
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
            let topOrder = (tasks.map(\.sortIndex).min() ?? 1) - 1
            let newTask = TaskItem(sortIndex: topOrder)
            modelContext.insert(newTask)
        }
    }
    
    private func move(from source: IndexSet, to destination: Int) {
        var reordered = tasks
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, task) in reordered.enumerated() {
            task.sortIndex = Double(index)   // rewrite positions; autosave persists them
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
    let container = try! VelocitySchema.makeContainer(inMemory: true)
    ContentView()
        .modelContainer(container)
}
