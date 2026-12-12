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

    /// Which row is being edited. Plain state, so it keeps its value even before the field exists.
    /// The row shows its TextField while it's being edited or still has focus (see body).
    @Binding var editingTaskID: UUID?
    /// Where the keyboard is. Only set once the TextField is on screen (see onAppear).
    var focusedTaskID: FocusState<UUID?>.Binding
    
    /// Called with the field's full text when an edit contains a line break
    /// (Return or a multi-line paste). The row only reports it; the parent decides what happens.
    let onLineBreak: (String) -> Void

    /// Titles never contain line breaks. Edits with one are handed to `onLineBreak`
    /// instead of reaching the model, so `task.title` still holds the pre-edit title when it runs.
    private var titleBinding: Binding<String> {
        Binding(
            get: { task.title },
            set: { newValue in
                if newValue.contains(where: \.isNewline) {
                    onLineBreak(newValue)
                } else {
                    task.title = newValue
                }
            }
        )
    }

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

            // Keep the field while this row still has focus, even after editing moved to another row.
            // Focus then goes straight from this field to the new one, so the keyboard stays up instead of
            // dropping and reappearing (which made the list jump).
            if editingTaskID == task.id || focusedTaskID.wrappedValue == task.id {
                TextField("New task", text: titleBinding, axis: .vertical)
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
    List {
        TaskTitleRow(task: task, editingTaskID: $editingTaskID, focusedTaskID: $focusedTaskID) { _ in }
    }
    .modelContainer(container)
}
