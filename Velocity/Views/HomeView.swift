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

    @Query(sort: [
        SortDescriptor(\TaskItem.sortIndex),
        SortDescriptor(\TaskItem.createdAt)
    ]) private var tasks: [TaskItem]
    
    @FocusState private var focusedTaskID: UUID?
    @State private var scrollTargetID: UUID?
    @State private var editingTaskID: UUID?
    
    private var showsEmptyStateArrow: Bool {
        tasks.isEmpty && !dynamicTypeSize.isAccessibilitySize
    }
    
    private var taskStore: TaskStore { TaskStore(modelContext: modelContext) }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(alignment: .leading) {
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
                        .reorderable()
                    }
                    .reorderContainer(for: TaskItem.self) { difference in
                        doneEditing()
                        guard difference.sources.count == 1,
                              let sourceID = difference.sources.first,
                              let sourceTask = tasks.first(where: { $0.id == sourceID }) else { return }

                        switch difference.destination.position {
                        case .before(let targetID):
                            if let destinationTask = tasks.first(where: { $0.id == targetID }) {
                                moveTask(sourceTask, before: destinationTask)
                            }
                        case .end:
                            moveTask(sourceTask, before: nil)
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
                    // Scroll to a new row once it's in the list. @Query adds a new task after scrollTargetID
                    // is set, so scrolling right away finds no row and does nothing. The row must be on screen
                    // before it can take focus: List only creates visible rows, and the row's TextField sets
                    // focus in onAppear. The target is cleared after scrolling, so later list changes (such as
                    // discarding a blank row) don't scroll back to it.
                    .onChange(of: isScrollTargetListed) { _, newValue in
                        guard newValue else { return }
                        withAnimation(.snappy) {
                            if let targetID = scrollTargetID {
                                proxy.scrollTo(targetID, anchor: .bottom)
                            }
                        }
                        scrollTargetID = nil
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
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                } label: {
                    Image(systemName: "line.3.horizontal")
                        .foregroundStyle(Color(.action))
                }
                .accessibilityLabel("Menu")
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Done", systemImage: "checkmark") {
                    doneEditing()
                }
                .accessibilityIdentifier("doneEditingButton")
            }
            .hidden(focusedTaskID == nil)
        }
        .background(Color(.appBackground))
    }
    
    private func doneEditing() {
        focusedTaskID = nil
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
                scrollTargetID = newTask.id
            } catch {
                let nsError = error as NSError
                Logger.persistence.error(
                    "Couldn't add task: \(nsError.domain, privacy: .public) \(nsError.code, privacy: .public) – \(error)"
                )
            }
        }
    }
    
    private func moveTask(_ task: TaskItem, before target: TaskItem?) {
        do {
            try taskStore.move(task, before: target)
        } catch {
            let nsError = error as NSError
            Logger.persistence.error(
                "Couldn't move task [\(task.id, privacy: .public)]: \(nsError.domain, privacy: .public) \(nsError.code, privacy: .public) – \(error)"
            )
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
                    scrollTargetID = lastTask.id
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

    /// Whether the task to scroll to is in `tasks` yet. Becomes `true` whichever happens last:
    /// `scrollTargetID` being set, or `@Query` adding the new task.
    private var isScrollTargetListed: Bool {
        guard let scrollTargetID else { return false }
        return tasks.contains { $0.id == scrollTargetID }
    }
}

#Preview {
    let container = try! VelocitySchema.makeContainer(inMemory: true)
    NavigationStack {
        HomeView()
            .modelContainer(container)
    }
}
