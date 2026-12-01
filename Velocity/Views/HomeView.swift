//
//  HomeView.swift
//  Velocity
//
//  Created by Lee Lundrigan on 11/29/26.
//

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
                            TaskTitleRow(task: task, editingTaskID: $editingTaskID, focusedTaskID: $focusedTaskID)
                        }
                    }
                    .onChange(of: focusedTaskID) { oldValue, newValue in
                        // Focus left the row being edited (keyboard dismissed, or the user moved to another row):
                        // stop editing it. Only react when focus leaves *the editing row*, so switching to a new
                        // row (editingTaskID already points at it, its field not yet focused) isn't undone.
                        if oldValue == editingTaskID && newValue != editingTaskID {
                            editingTaskID = newValue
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
    
    private func addTask() {
        withAnimation {
            let sortIndex = (tasks.map(\.sortIndex).max() ?? 0) + 1
            let newTask = TaskItem(sortIndex: sortIndex)
            modelContext.insert(newTask)
            editingTaskID = newTask.id   // the row's TextField sets focus once it appears
            scrollTarget = newTask.id
            editingTaskID = newTask.id
        }
    }
}


#Preview {
    let container = try! VelocitySchema.makeContainer(inMemory: true)
    HomeView()
        .modelContainer(container)
}
