//
//  EditingRowVisibility.swift
//  Velocity
//

import SwiftUI

/// Decides when Home scrolls to keep the row being edited fully visible (SPEC §9.4).
///
/// It asks for a scroll when something the user did leaves the row covered: editing starts, the text changes, the row
/// grows, or the keyboard changes height. Scrolling never asks for one, so a user who scrolls away isn't pulled back
/// until they type again.
///
/// A plain class, not `@Observable`: the row's position changes on every scroll frame, and that shouldn't redraw Home.
@MainActor
final class EditingRowVisibility {
    /// Top and bottom edges, in window coordinates.
    nonisolated struct Span: Equatable, Sendable {
        var top: CGFloat
        var bottom: CGFloat
        var height: CGFloat { bottom - top }
    }

    private var row: Span?
    /// The task ``row`` belongs to.
    private var rowID: UUID?
    private var clearArea: Span?
    private var scrollOffset: CGFloat = 0
    /// Whether the row should be kept in view. Off once the user scrolls it out of the clear area.
    private var isFollowing = false
    /// Whether the user is editing the end of the title. Only matters for a row that's too tall to fit.
    private var isEditingEnd = true

    /// Editing starts, or moves to another row.
    func editingStarted(_ id: UUID) {
        // A new row can be measured before this is called. Keep that: it isn't measured again until it changes.
        if rowID != id { row = nil }
        isFollowing = true
        isEditingEnd = true   // the cursor starts at the end of the title
    }

    func editingEnded() {
        row = nil
        rowID = nil
        isFollowing = false
    }

    /// The user typed, so the row should be in view again.
    func textChanged(from oldText: String, to newText: String) {
        isFollowing = true
        // Only adding or deleting at the end leaves the beginning as it was.
        isEditingEnd = newText.hasPrefix(oldText) || oldText.hasPrefix(newText)
    }

    /// The row's frame was measured.
    func rowMeasured(_ newRow: Span, of id: UUID) {
        row = newRow
        rowID = id
    }

    /// The part of the window that nothing covers changed: the keyboard or its suggestion bar.
    func clearAreaChanged(to newArea: Span) {
        clearArea = newArea
    }

    /// The navigation bar's bottom edge moved, for example while the large title collapses.
    func clearTopChanged(to top: CGFloat) {
        clearArea = Span(top: top, bottom: clearArea?.bottom ?? .infinity)
    }

    /// The keyboard or ⊕ moved.
    func clearBottomChanged(to bottom: CGFloat) {
        clearArea = Span(top: clearArea?.top ?? 0, bottom: bottom)
    }

    /// The list scrolled. `List` doesn't measure its rows again while it scrolls, so the row is moved along here. If
    /// that takes the row out of place, the user scrolled it away.
    func scrolled(to offset: CGFloat) {
        let distance = offset - scrollOffset
        scrollOffset = offset
        guard let oldRow = row else { return }
        let newRow = Span(top: oldRow.top - distance, bottom: oldRow.bottom - distance)
        row = newRow
        if isInPlace(oldRow), !isInPlace(newRow) { isFollowing = false }
    }

    /// The edge to scroll the row to, or `nil` if it shouldn't move: it's already in place, or the user scrolled away.
    var anchorToReveal: UnitPoint? {
        guard isFollowing, let clearArea else { return nil }
        // Never measured: `List` only creates rows near the screen, so a new row far below doesn't exist yet.
        // Scrolling there creates it.
        guard let row else { return .bottom }
        guard !isInPlace(row) else { return nil }
        // Too tall to fit: scrolling to its end would take the user away from a cursor further up.
        if isTooTall(row), !isEditingEnd { return nil }
        return row.bottom > clearArea.bottom || isTooTall(row) ? .bottom : .top
    }

    /// How far to scroll to show the row, or `nil` if it shouldn't move or hasn't been measured. Positive moves it up.
    var distanceToReveal: CGFloat? {
        guard let anchor = anchorToReveal, let row, let clearArea else { return nil }
        return anchor == .bottom ? row.bottom - clearArea.bottom : row.top - clearArea.top
    }

    var isRowMeasured: Bool { row != nil }

    /// Whether the row is fully visible. A row that's too tall to fit is in place when its end is visible: that's
    /// where the cursor is when a title is typed or tapped.
    private func isInPlace(_ row: Span) -> Bool {
        guard let clearArea else { return true }
        // A point of slack for rounding.
        if isTooTall(row) { return abs(row.bottom - clearArea.bottom) <= 1 }
        return row.top >= clearArea.top - 1 && row.bottom <= clearArea.bottom + 1
    }

    /// Whether the row is taller than the space there is, which takes a long title at a very large text size.
    private func isTooTall(_ row: Span) -> Bool {
        guard let clearArea else { return false }
        return row.height > clearArea.height
    }
}

/// Reports a row's frame and text to ``EditingRowVisibility`` while it's being edited.
/// A modifier with its own body, so typing updates only this row and not all of Home.
struct EditingRowTracker: ViewModifier {
    let task: TaskItem
    let isEditing: Bool
    let visibility: EditingRowVisibility
    /// Called when the row may need to scroll into view.
    let onChange: () -> Void

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: EditingRowVisibility.Span?.self) { proxy in
                guard isEditing else { return nil }
                let frame = proxy.frame(in: .global)
                return EditingRowVisibility.Span(top: frame.minY, bottom: frame.maxY)
            } action: { old, new in
                guard let new else { return }
                visibility.rowMeasured(new, of: task.id)
                if old?.height.rounded() != new.height.rounded() { onChange() }
            }
            .onChange(of: task.title) { oldTitle, newTitle in
                guard isEditing else { return }
                visibility.textChanged(from: oldTitle, to: newTitle)
                onChange()
            }
    }
}
