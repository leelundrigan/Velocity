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
    
    /// The field's text while the row is being edited. The field binds to this instead of `task.title`,
    /// so typing and keyboard suggestions don't wait for the model to update and the row to re-render.
    /// Loaded from `task.title` when the field appears; copied back to it on every edit without a line break.
    @State private var text: String = ""

    /// Which row is being edited. Plain state, so it keeps its value even before the field exists.
    /// The row shows its TextField while it's being edited or still has focus (see body).
    @Binding var editingTaskID: UUID?
    /// Where the keyboard is. Only set once the TextField is on screen (see onAppear).
    var focusedTaskID: FocusState<UUID?>.Binding
    
    /// Called with the field's full text when an edit contains a line break
    /// (Return or a multi-line paste). The row only reports it; the parent decides what happens.
    /// Line breaks never reach the model, so `task.title` still holds the pre-edit title when this runs.
    /// Afterwards the row resets the field to `task.title`, which the parent may have changed (a paste).
    let onLineBreak: (String) -> Void

    /// Called when the Start pill is tapped. The row only reports it; the parent starts the task
    /// (and decides what happens to editing and scrolling).
    let onStart: () -> Void

    var body: some View {
        HStack {
            if task.state == .unstarted {
                Button {
                    onStart()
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
            }

            // Keep the field while this row still has focus, even after editing moved to another row.
            // Focus then goes straight from this field to the new one, so the keyboard stays up instead of
            // dropping and reappearing (which made the list jump).
            if editingTaskID == task.id || focusedTaskID.wrappedValue == task.id {
                TextField("New task", text: $text, axis: .vertical)
                    .focused(focusedTaskID, equals: task.id)
                    // The field exists now: load the current title (it may have changed since the last edit,
                    // e.g. trimmed on save), and attach focus so the keyboard appears.
                    .onAppear {
                        text = task.title
                        focusedTaskID.wrappedValue = task.id
                    }
                    .onChange(of: text) { _, newValue in
                        // Titles never contain line breaks. An edit with one goes to `onLineBreak` instead of
                        // the model. Then the field is reset to the title (unchanged for Return, the first line
                        // for a paste). Writing @State is a real change, so SwiftUI pushes it into the text view
                        // and the line break doesn't stay in the field. Do this even if the parent ignores the
                        // report, so the field never keeps a line break.
                        if newValue.contains(where: \.isNewline) {
                            onLineBreak(newValue)
                            text = task.title
                        } else {
                            // Loading the title in onAppear and the reset above both land here with the same
                            // value. Skip the assignment so they don't mark the task as changed.
                            guard task.title != newValue else { return }
                            task.title = newValue
                        }
                    }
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
        TaskTitleRow(task: task, editingTaskID: $editingTaskID, focusedTaskID: $focusedTaskID) { _ in
        } onStart: {
        }
    }
    .modelContainer(container)
}
