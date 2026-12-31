//
//  RowCard.swift
//  Velocity
//

import SwiftUI

/// Where a row sits in its card. Decides which corners are rounded and whether a separator is drawn.
struct RowCardPosition: Equatable {
    var isFirst: Bool
    var isLast: Bool

    /// A row that is a card by itself.
    static let single = RowCardPosition(isFirst: true, isLast: true)
}

/// What a Home row needs to know to draw its card. Observable, so the row reads it directly: see ``RowCard`` for
/// why that matters.
@MainActor
@Observable
final class HomeCards {
    /// Finished tasks whose rows haven't moved into Finished yet (HOME-10, decision 91).
    var waitingIDs: Set<UUID> = []
    /// Whether the Finished group is open and shows its rows.
    var isFinishedOpen = false
    /// The tasks drawn as one shared card in Finished and in Next, in order. A row that isn't in its group's list
    /// yet is still a card by itself.
    private var finishedIDs: [UUID] = []
    private var nextIDs: [UUID] = []

    /// Where the row of `task` sits in its card.
    func position(of task: TaskItem) -> RowCardPosition {
        guard !isSeparate(task) else { return .single }
        let group = group(of: task)
        return RowCardPosition(isFirst: group.first == task.id, isLast: group.last == task.id)
    }

    /// Whether the row is a card by itself: In progress rows, including finished ones still waiting to move, and
    /// rows gliding into a group they haven't joined yet.
    func isSeparate(_ task: TaskItem) -> Bool {
        task.list == .inProgress || (task.list == .finished && waitingIDs.contains(task.id))
            || !group(of: task).contains(task.id)
    }
    
    /// Whether the row shows as a finished one: the task is finished and no longer waiting to move.
    func isInFinishedGroup(_ task: TaskItem) -> Bool {
        task.list == .finished && !waitingIDs.contains(task.id)
    }

    /// Whether the row is moving into the closed Finished group, so it fades out behind the header.
    func isLeaving(_ task: TaskItem) -> Bool {
        isInFinishedGroup(task) && !isFinishedOpen
    }

    private func group(of task: TaskItem) -> [UUID] {
        task.list == .finished ? finishedIDs : nextIDs
    }

    /// Updates the Finished card. Rows that join it stay rounded cards while they glide and merge as they land, so
    /// the change waits for most of the glide. When rows only leave, the card closes up at once.
    func setFinished(_ ids: [UUID]) {
        let hasJoiningRows = !Set(ids).subtracting(finishedIDs).isEmpty
        let animation = hasJoiningRows ? Tokens.Motion.quick.delay(Tokens.Motion.cardMergeDelay) : Tokens.Motion.quick
        // Nothing to animate when the group first appears.
        withAnimation(finishedIDs.isEmpty ? nil : animation) { finishedIDs = ids }
    }

    /// Updates the Next card. New rows are part of it from the start; when rows leave, the card closes up.
    func setNext(_ ids: [UUID]) {
        let hasNewRows = !Set(ids).subtracting(nextIDs).isEmpty
        withAnimation(hasNewRows ? nil : Tokens.Motion.quick) { nextIDs = ids }
    }
}

/// Draws the card behind a Home task row, instead of letting `List` draw it.
///
/// When a row changes section (Start, Finish, Reopen), `List` glides its cell to the new place, but until the glide
/// ends it keeps the cell's old section background, old layout and old values passed in by the section. That showed
/// up as square corners and stray separators during the glide, and a jump at the end. So:
/// - Every row draws its own card, and ``SwiftUI/View/clearListRow()`` turns off everything `List` would draw.
/// - The card's shape comes from data the row observes itself (the task's state and ``HomeCards``), not from values
///   passed in by the section, so it can change while the row is still moving.
/// - Every row has the **same padding** in every section. The gap around a separate card is an inset of the shape,
///   not padding. A difference in padding would bring back the jump and the cut-off corners.
struct RowCard: ViewModifier {
    let task: TaskItem
    let cards: HomeCards

    func body(content: Content) -> some View {
        let isSeparate = cards.isSeparate(task)
        content.rowCard(cards.position(of: task), gap: isSeparate ? Tokens.Spacing.rowGap / 2 : 0)
            // The row lifted by a drag is always a rounded card, wherever it came from.
            .contentShape(.dragPreview, RowCardShape(
                topRadius: Tokens.Radius.card,
                bottomRadius: Tokens.Radius.card,
                verticalInset: isSeparate ? Tokens.Spacing.rowGap / 2 : 0
            ))
            // Faster than the list's own fade. The Finished header moves up as the row leaves, and the row would
            // still show below it.
            .opacity(cards.isLeaving(task) ? 0 : 1)
            .animation(Tokens.Motion.rowLeaves, value: cards.isLeaving(task))
    }
}

extension View {
    /// Draws a card, or a row's slice of one, behind the row's content.
    func rowCard(_ position: RowCardPosition, gap: CGFloat = 0) -> some View {
        self
            .padding(.vertical, Tokens.Spacing.rowPaddingVertical + Tokens.Spacing.rowGap / 2)
            .padding(.horizontal, Tokens.Spacing.cardPaddingHorizontal)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RowCardShape(
                    topRadius: position.isFirst ? Tokens.Radius.card : 0,
                    bottomRadius: position.isLast ? Tokens.Radius.card : 0,
                    verticalInset: gap
                )
                .fill(Color(.cardBackground))
                // A row that leaves its group is a finished card before it moves, so its corners and height don't
                // change on the way. Joining a group is animated: that happens as the row lands.
                .transaction(value: gap) { if gap > 0 { $0.animation = nil } }
            }
            .overlay(alignment: .bottom) {
                // 1 pt, like the separators List draws.
                Color(.separator)
                    .frame(height: 1)
                    .padding(.horizontal, Tokens.Spacing.cardPaddingHorizontal)
                    .opacity(position.isLast ? 0 : 1)
                    .transaction(value: gap) { if gap > 0 { $0.animation = nil } }
            }
    }

    /// Turns off what `List` draws and adds around a row, so the row's own card is all there is.
    /// Goes on the `ForEach` (after `.onMove`): on a row inside its closure, the list ignores it.
    func clearListRow() -> some View {
        listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}

/// A card, or a row's slice of one. All its values animate, so the corners and the gap change smoothly while the
/// row glides to another section.
@Animatable
private struct RowCardShape: Shape {
    var topRadius: CGFloat
    var bottomRadius: CGFloat
    /// Space left empty above and below the card, inside the row.
    var verticalInset: CGFloat

    func path(in rect: CGRect) -> Path {
        UnevenRoundedRectangle(
            topLeadingRadius: topRadius,
            bottomLeadingRadius: bottomRadius,
            bottomTrailingRadius: bottomRadius,
            topTrailingRadius: topRadius,
            style: .continuous
        )
        .path(in: rect.insetBy(dx: 0, dy: verticalInset))
    }
}
