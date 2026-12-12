//
//  HomeView.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/29/26.
//

import os
import SwiftUI
import SwiftData

struct HomeView: View {
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \TaskItem.sortIndex) private var tasks: [TaskItem]
    
    @FocusState private var focusedTaskID: UUID?
    @State private var scrollTarget: UUID?
    @State private var editingTaskID: UUID?
    
    private var showsEmptyStateArrow: Bool {
        tasks.isEmpty && !dynamicTypeSize.isAccessibilitySize
    }
    
    private var taskStore: TaskStore { TaskStore(modelContext: modelContext) }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(alignment: .leading) {
                Button {
                } label: {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: Tokens.Icon.menuButtonSize, weight: Tokens.Icon.menuButtonWeight))
                        .foregroundStyle(Color(.action))
                        .frame(width: Tokens.Size.touchTarget, height: Tokens.Size.touchTarget)
                        .accessibilityLabel("Menu")
                }
                
                Text("Current")
                    .font(Tokens.Typography.screenTitle)
                    .foregroundStyle(.primary)
                Text("Week of Nov 22 – 28")
                    .font(Tokens.Typography.screenSubtitle)
                    .foregroundStyle(.secondary)
                
                ScrollViewReader { proxy in
                    List {
                        ForEach(tasks) { task in
                            TaskTitleRow(task: task, editingTaskID: $editingTaskID, focusedTaskID: $focusedTaskID) { text in
                                handleLineBreak(text, in: task)
                            }
                        }
                    }
                    .onChange(of: focusedTaskID) { oldValue, newValue in
                        // Focus left the row being edited (keyboard dismissed, the user moved to another row, or
                        // Return on an empty row): stop editing it. Only react when focus leaves *the editing row*,
                        // so switching to a new row (editingTaskID already points at it, its field not yet focused)
                        // isn't undone. This is the one place where editing ends and the task is kept or discarded.
                        if oldValue == editingTaskID && newValue != editingTaskID {
                            editingTaskID = newValue
                        }

                        if let oldValue, let task = tasks.first(where: { $0.id == oldValue }) {
                            saveOrDiscard(task)
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .contentMargins(.bottom, Tokens.Size.addButton + Tokens.Spacing.addButtonInset + Tokens.Spacing.rowGap)
                    .onChange(of: scrollTarget) { _, newValue in
                        guard let newValue else { return }
                        withAnimation(.snappy) {
                            proxy.scrollTo(newValue, anchor: .bottom)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding()
            .overlay {
                if tasks.isEmpty {
                    HomeEmptyStateView()
                }
            }
            ZStack {
                Button {
                    addTask()
                } label: {
                    Image(systemName: "plus")
                        .frame(width: Tokens.Size.addButton, height: Tokens.Size.addButton)
                        .font(.system(size: Tokens.Icon.addButtonSize, weight: Tokens.Icon.addButtonWeight))
                        .background(Color(.action), in: .circle)
                        .foregroundStyle(.white)
                }
                .accessibilityShowsLargeContentViewer {
                    Label("Add task", systemImage: "plus")
                }
                .accessibilityLabel("Add task")
                .overlay(alignment: .topLeading) {
                    if showsEmptyStateArrow {
                        Image(.emptyStateArrow)
                            .foregroundStyle(Color(.action))
                        // Move the artwork up/left so its tip lands just outside the circle's top-leading corner.
                            .offset(x: -(Tokens.EmptyState.arrowTip.x + Tokens.EmptyState.arrowGap),
                                    y: -(Tokens.EmptyState.arrowTip.y + Tokens.EmptyState.arrowGap))
                            .accessibilityHidden(true)
                            .allowsHitTesting(false)
                            .transition(.opacity)
                    }
                }
                .padding(Tokens.Spacing.addButtonInset)
                .shadow(color: Color(.action).opacity(Tokens.Shadow.addButtonOpacity),
                        radius: Tokens.Shadow.addButtonRadius,
                        y: Tokens.Shadow.addButtonY)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .ignoresSafeArea(.keyboard)
        }
        .background(Color(.appBackground))
    }
    
    private func saveOrDiscard(_ task: TaskItem) {
        withAnimation {
            do {
                try taskStore.saveOrDiscard(task)
            } catch {
                let nsError = error as NSError
                Logger.persistence.error(
                    "Couldn't save task [\(task.id, privacy: .public)]: \(nsError.domain, privacy: .public) \(nsError.code, privacy: .public) – \(error)"
                )
            }
        }
    }
    
    private func addTask() {
        withAnimation {
            do {
                let newTask = try taskStore.addTask()
                editingTaskID = newTask.id   // the row's TextField sets focus once it appears
                scrollTarget = newTask.id
            } catch {
                let nsError = error as NSError
                Logger.persistence.error(
                    "Couldn't add task: \(nsError.domain, privacy: .public) \(nsError.code, privacy: .public) – \(error)"
                )
            }
        }
    }
    
    /// Return or a multi-line paste in a row (SPEC §9.4).
    private func handleLineBreak(_ text: String, in task: TaskItem) {
        // Only the row being edited can change tasks. On a device, a row leaving editing can report its
        // text again (still containing the line break the model rejected), which created a duplicate row.
        // The simulator may not reproduce this, so don't remove the check based on simulator testing.
        guard task.id == editingTaskID else { return }
        withAnimation {
            do {
                let newTasks = try taskStore.applyLineBreaks(text, in: task)
                if let lastTask = newTasks.last {
                    // New rows: edit the last one. Its TextField sets focus once it appears (as in addTask).
                    editingTaskID = lastTask.id
                    scrollTarget = lastTask.id
                } else if !task.hasTitle {
                    // Return on an empty row ends adding. Clearing focus triggers onChange(of: focusedTaskID),
                    // which discards the blank task. Otherwise (e.g. a pasted "Milk\n"), keep editing this row.
                    editingTaskID = nil
                    focusedTaskID = nil
                }
            } catch {
                let nsError = error as NSError
                Logger.persistence.error(
                    "Couldn't add new tasks [\(task.id, privacy: .public)]: \(nsError.domain, privacy: .public) \(nsError.code, privacy: .public) – \(error)"
                )
            }
        }
    }
}


#Preview {
    let container = try! VelocitySchema.makeContainer(inMemory: true)
    HomeView()
        .modelContainer(container)
}
