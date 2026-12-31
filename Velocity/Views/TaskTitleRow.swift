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
    
    let isInFinishedGroup: Bool
    
    /// Called with the field's full text when an edit contains a line break
    /// (Return or a multi-line paste). The row only reports it; the parent decides what happens.
    /// Line breaks never reach the model, so `task.title` still holds the pre-edit title when this runs.
    /// Afterwards the row resets the field to `task.title`, which the parent may have changed (a paste).
    let onLineBreak: (String) -> Void

    /// Called when the Start pill is tapped. The row only reports it; the parent starts the task
    /// (and decides what happens to editing and scrolling).
    let onStart: () -> Void
    
    let onFinish: () -> Void
    
    let onReopen: () -> Void
    
    /// Called when a size is picked in the estimate menu. The row only reports it; the parent saves it.
    let onEstimate: (TaskEstimate) -> Void
    
    @ScaledMetric(relativeTo: .footnote) private var pipSize = Tokens.Size.estimatePip
    /// Distance from the top of the title to its first baseline (body text's ascent, ~16 pt at the default size).
    @ScaledMetric(relativeTo: .body) private var titleFirstBaseline: CGFloat = 16

    var body: some View {
        let isFinished = task.list == .finished
        HStack(alignment: .firstTextBaseline, spacing: Tokens.Spacing.rowItemGap) {
            switch task.list {
            case .next:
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
                .padding(.vertical, -Tokens.Spacing.tapAreaOverhang)
                .disabled(!task.hasTitle)
                .animation(Tokens.Motion.quick, value: !task.hasTitle)
            case .inProgress, .finished:
                FinishCheckbox(isFinished: isFinished) {
                    if isFinished {
                        onReopen()
                    } else {
                        onFinish()
                    }
                }
            case .later:
                EmptyView()
            }
            
            VStack(alignment: .leading) {
                // Keep the field while this row still has focus, even after editing moved to another row.
                // Focus then goes straight from this field to the new one, so the keyboard stays up instead of
                // dropping and reappearing (which made the list jump).
                if editingTaskID == task.id || focusedTaskID.wrappedValue == task.id {
                    TextField("New task", text: $text, axis: .vertical)
                        .font(isInFinishedGroup ? Tokens.Typography.finishedRowTitle : Tokens.Typography.rowTitle)
                        // An empty multi-line TextField doesn't report a real first baseline (it acts like its top edge), so the
                        // pill and ⓘ would sit a line above "New task". Give it the title's baseline explicitly.
                        .alignmentGuide(.firstTextBaseline) { d in d[.top] + titleFirstBaseline }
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
                        .font(isInFinishedGroup ? Tokens.Typography.finishedRowTitle : Tokens.Typography.rowTitle)
                        .lineLimit(Tokens.Size.titleLineLimit)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(.rect)
                        .onTapGesture { editingTaskID = task.id }
                        .foregroundStyle(isFinished ? .secondary : .primary)
                }
                
                if !isInFinishedGroup {
                    Menu {
                        Picker("Estimate", selection: Binding(
                            get: { task.estimate },
                            set: { onEstimate($0) }
                        )) {
                            ForEach(TaskEstimate.allCases) { level in
                                HStack {
                                    Image(level.menuImage)
                                    Text("\(level.label) · \(level.points) pts")
                                }
                            }
                        }
                        .pickerStyle(.inline)
                        .labelsHidden()
                    } label: {
                        HStack(spacing: Tokens.Spacing.estimatePipGap) {
                            ForEach(TaskEstimate.allCases) { level in
                                Circle()
                                    .fill(level.points <= task.points ? Color(.estimatePipOn) : Color(.estimatePipOff))
                                    .frame(width: pipSize, height: pipSize)
                            }
                        }
                        .padding(.top, 8)
                        .padding(.bottom, Tokens.Spacing.rowPaddingVertical + Tokens.Spacing.rowGap / 2)
                        .padding(.trailing, Tokens.Spacing.metaGap)
                        .contentShape(.rect)
                    }
                    .padding(.top, -8)
                    .padding(.bottom, -(Tokens.Spacing.rowPaddingVertical + Tokens.Spacing.rowGap / 2))
                    .padding(.trailing, -Tokens.Spacing.metaGap)
                    .accessibilityLabel("Change Estimate")
                    .accessibilityValue("\(task.estimate.label), \(task.points) points")
                }
            }

            if !isInFinishedGroup || (editingTaskID == task.id) {
                Button {
                    // ROW-04: open the editor
                } label: {
                    Image(systemName: "info.circle")
                        .frame(minHeight: Tokens.Size.touchTarget)
                        .contentShape(.rect)
                        .foregroundStyle(Color(.action))
                        .accessibilityLabel("Task details")
                }
                .buttonStyle(.borderless)
                .padding(.vertical, -Tokens.Spacing.tapAreaOverhang)
            } else {
                Text("\(task.points) pts")
                    .font(Tokens.Typography.meta)
                    .foregroundStyle(Color.secondary)
            }
        }
        // Starting a task swaps the pill for the circle and moves the title to its new place at once, so only the
        // card glides. Animated, "Start" showed through the circle and the title slid sideways inside the card.
        .transaction(value: task.list == .next) { $0.animation = nil }
    }
}


/// Inserts preview tasks into a new in-memory container. `setup` returns the tasks to show, in order.
/// Setup runs here, not in the `#Preview` body, because plain statements in a preview body break the build.
private func previewTasks(_ setup: (ModelContext) -> [TaskItem]) -> (ModelContainer, [TaskItem]) {
    let container = try! VelocitySchema.makeContainer(inMemory: true)
    return (container, setup(container.mainContext))
}

/// A row in a preview, with callbacks that do nothing.
private func previewRow(
    _ task: TaskItem,
    editingTaskID: Binding<UUID?>,
    focusedTaskID: FocusState<UUID?>.Binding,
    isInFinishedGroup: Bool
) -> some View {
    TaskTitleRow(task: task, editingTaskID: editingTaskID, focusedTaskID: focusedTaskID, isInFinishedGroup: isInFinishedGroup) { _ in
    } onStart: {
    } onFinish: {
    } onReopen: {
    } onEstimate: {_ in
    }
}

/// One row per leading control (SPEC §9.1), plus the cases that change the layout: a title that wraps
/// to two lines and gets cut off, and a new task without a title (disabled Start pill).
#Preview("States") {
    @Previewable @FocusState var focusedTaskID: UUID?
    @Previewable @State var editingTaskID: UUID?
    let (container, tasks) = previewTasks { context in
        [
            context.addPreviewTask("Renew car registration", key: 0, estimate: .short),
            context.addPreviewTask("", key: 1, estimate: .quick),
            context.addPreviewTask("Write chapter 3 summary", key: 2, state: .started, estimate: .medium),
            context.addPreviewTask("Ship the onboarding flow", key: 3, state: .finished, estimate: .long),
            context.addPreviewTask("Plan the holiday grocery run and pick up the turkey order", key: 4, estimate: .short),
            context.addPreviewTask(
                "Book a dentist appointment, ask about the night guard and move the cleaning to next month",
                key: 5,
                state: .started,
                estimate: .quick
            ),
        ]
    }
    List {
        ForEach(tasks) { task in
            previewRow(task, editingTaskID: $editingTaskID, focusedTaskID: $focusedTaskID, isInFinishedGroup: task.list == .finished)
        }
    }
    .modelContainer(container)
}

/// A row being edited: the TextField with the same font as the title, so editing doesn't shift the row.
#Preview("Editing") {
    @Previewable @FocusState var focusedTaskID: UUID?
    @Previewable @State var editingTaskID: UUID?
    let (container, tasks) = previewTasks { context in
        [
            context.addPreviewTask("Renew car registration", key: 0),
            context.addPreviewTask("Write chapter 3 summary", key: 1, state: .started),
        ]
    }
    List {
        ForEach(tasks) { task in
            previewRow(task, editingTaskID: $editingTaskID, focusedTaskID: $focusedTaskID, isInFinishedGroup: task.list == .finished)
        }
    }
    .modelContainer(container)
    .onAppear { editingTaskID = tasks.first?.id }
}
