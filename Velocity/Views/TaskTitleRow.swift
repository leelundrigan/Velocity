//
//  TaskTitleRow.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/1/26.
//

import SwiftUI
import SwiftData

struct TaskTitleRow: View {
    
    @Bindable var task: TaskItem

    /// Which row shows its TextField. Plain state, so it keeps its value even before the field exists.
    @Binding var editingTaskID: UUID?
    /// Where the keyboard is. Only set once the TextField is on screen (see onAppear).
    var focusedTaskID: FocusState<UUID?>.Binding

    var body: some View {
        HStack {
            
            Button {
                // start the task
            } label: {
                Text("Start")
                    .font(Tokens.Typography.pillLabel)
                    .padding(.horizontal, Tokens.Spacing.pillHorizontal)
                    .padding(.vertical, Tokens.Spacing.pillVertical)
                    .foregroundStyle(task.hasTitle ? AnyShapeStyle(Color(.startPillText)) : AnyShapeStyle(.tertiary))
                    .background(task.hasTitle ? Color(.startPillFill) : Color(.tertiarySystemFill), in: .capsule)
                    .frame(minHeight: Tokens.Size.touchTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(!task.hasTitle)
            .animation(Tokens.Motion.quick, value: !task.hasTitle)

            if editingTaskID == task.id {
                TextField("New task", text: $task.title, axis: .vertical)
                    .focused(focusedTaskID, equals: task.id)
                    // The field exists now, so focus can attach and the keyboard appears.
                    .onAppear { focusedTaskID.wrappedValue = task.id }
                    .accessibilityIdentifier("taskTitleField")
            } else {
                Text(task.title)
                    .lineLimit(Tokens.Size.titleLineLimit)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(minHeight: Tokens.Size.touchTarget)
                    .contentShape(.rect)
                    .onTapGesture { editingTaskID = task.id }
            }
            
            Button {
                print("Show details view...")
            } label: {
                Image(systemName: "info.circle")
                    .frame(minHeight: Tokens.Size.touchTarget)
                    .foregroundStyle(Color(.action))
                    .accessibilityLabel("Task details")
            }
            .buttonStyle(.borderless)
        }
    }
}


#Preview {
    @Previewable @FocusState var focusedTaskID: UUID?
    @Previewable @State var editingTaskID: UUID?
    let container = try! VelocitySchema.makeContainer(inMemory: true)
    let task = TaskItem(sortIndex: 0)
    // insert the task into container.mainContext, give it a title
    List {
        TaskTitleRow(task: task, editingTaskID: $editingTaskID, focusedTaskID: $focusedTaskID)
    }
    .modelContainer(container)
}
