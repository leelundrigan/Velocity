//
//  EditingRowVisibilityTests.swift
//  VelocityTests
//

import SwiftUI
import Testing
@testable import Velocity

/// Tests when Home scrolls to the row being edited, and to which edge (SPEC §9.4). The scrolling itself is covered by
/// the UI test `AddTaskTests.testEditedRowStaysVisible`.
@MainActor
struct EditingRowVisibilityTests {
    typealias Span = EditingRowVisibility.Span

    let visibility = EditingRowVisibility()
    let id = UUID()

    /// Starts editing a row, with 100–500 clear.
    private func edit(_ row: Span) {
        visibility.clearAreaChanged(to: Span(top: 100, bottom: 500))
        visibility.editingStarted(id)
        visibility.rowMeasured(row, of: id)
    }

    @Test(arguments: [
        (Span(top: 200, bottom: 270), nil),       // clear: don't move
        (Span(top: 430, bottom: 500), nil),       // touching the edge is still clear
        (Span(top: 460, bottom: 530), .bottom),   // partly behind the keyboard
        (Span(top: 60, bottom: 130), .top),       // partly behind the navigation bar
        (Span(top: 50, bottom: 600), .bottom),    // too tall: show its end, where the cursor is
        (Span(top: -50, bottom: 500), nil),       // too tall, end already visible
    ] as [(Span, UnitPoint?)])
    func scrollsOnlyWhenRowIsCovered(row: Span, anchor: UnitPoint?) {
        edit(row)
        #expect(visibility.anchorToReveal == anchor)
    }

    @Test(arguments: [
        (Span(top: 200, bottom: 270), nil),    // clear: don't move
        (Span(top: 460, bottom: 530), 30),     // 30 pt behind the keyboard: move up
        (Span(top: 60, bottom: 130), -40),     // 40 pt behind the navigation bar: move down
        (Span(top: 50, bottom: 600), 100),     // too tall: bring its end into view
    ] as [(Span, CGFloat?)])
    func distanceMovesRowExactlyIntoView(row: Span, distance: CGFloat?) {
        edit(row)
        #expect(visibility.distanceToReveal == distance)
    }

    /// Without a measurement there's no distance to give, even though the row should be revealed.
    @Test
    func rowThatIsNotOnScreenYetHasNoDistance() {
        visibility.clearAreaChanged(to: Span(top: 100, bottom: 500))
        visibility.editingStarted(id)
        #expect(visibility.anchorToReveal == .bottom)
        #expect(visibility.distanceToReveal == nil)
    }

    /// A new row far below the screen doesn't exist yet, so it has no frame. Scrolling to it creates it.
    @Test
    func scrollsToRowThatIsNotOnScreenYet() {
        visibility.clearAreaChanged(to: Span(top: 100, bottom: 500))
        visibility.editingStarted(id)
        #expect(visibility.anchorToReveal == .bottom)
    }

    /// A new row can be measured before editing starts on it. Forgetting that would scroll a row that's already clear.
    @Test
    func keepsMeasurementMadeBeforeEditingStarted() {
        visibility.clearAreaChanged(to: Span(top: 100, bottom: 500))
        visibility.rowMeasured(Span(top: 200, bottom: 270), of: id)
        visibility.editingStarted(id)
        #expect(visibility.anchorToReveal == nil)
    }

    @Test
    func scrollsWhenKeyboardCoversRow() {
        edit(Span(top: 400, bottom: 470))
        visibility.clearAreaChanged(to: Span(top: 100, bottom: 450))
        #expect(visibility.anchorToReveal == .bottom)
    }

    /// After the user scrolls the row away, a keyboard change doesn't pull them back. Typing does.
    @Test
    func userWhoScrolledAwayIsPulledBackOnlyByTyping() {
        edit(Span(top: 400, bottom: 470))
        visibility.scrolled(to: -300)   // the row moves down, out of view

        visibility.clearAreaChanged(to: Span(top: 100, bottom: 450))
        #expect(visibility.anchorToReveal == nil)

        visibility.textChanged(from: "Mil", to: "Milk")
        #expect(visibility.anchorToReveal == .bottom)
    }

    /// A row that's too tall to fit scrolls to its end only while the user edits the end. Otherwise it would leave the
    /// cursor behind.
    @Test(arguments: [
        ("Call Mom", "Call Mom!", .bottom),   // typed at the end
        ("Call Mom", "Call Mo", .bottom),     // deleted at the end
        ("Call Mom", "xCall Mom", nil),       // typed at the beginning
        ("Call Mom", "Call xMom", nil),       // typed in the middle
        ("Call Mom", "Cal Mom", nil),         // deleted in the middle
    ] as [(String, String, UnitPoint?)])
    func tallRowFollowsOnlyEditsAtItsEnd(oldText: String, newText: String, anchor: UnitPoint?) {
        edit(Span(top: 120, bottom: 700))
        visibility.textChanged(from: oldText, to: newText)
        #expect(visibility.anchorToReveal == anchor)
    }

    /// A row that fits is always shown in full, wherever the cursor is.
    @Test
    func rowThatFitsIsShownWhereverTheUserEdits() {
        edit(Span(top: 460, bottom: 530))
        visibility.textChanged(from: "Call Mom", to: "xCall Mom")
        #expect(visibility.anchorToReveal == .bottom)
    }

    /// Scrolling a covered row into view isn't the user leaving it: the next keyboard change still counts.
    @Test
    func keepsFollowingAfterScrollingRowIntoView() {
        edit(Span(top: 460, bottom: 530))
        visibility.scrolled(to: 30)
        #expect(visibility.anchorToReveal == nil)

        visibility.clearAreaChanged(to: Span(top: 100, bottom: 450))
        #expect(visibility.anchorToReveal == .bottom)
    }

    @Test
    func neverScrollsWhenNothingIsEdited() {
        edit(Span(top: 460, bottom: 530))
        visibility.editingEnded()
        #expect(visibility.anchorToReveal == nil)
    }
}
