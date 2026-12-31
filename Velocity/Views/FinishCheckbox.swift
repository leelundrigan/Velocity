//
//  FinishCheckbox.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/30/26.
//

import SwiftUI

/// The leading checkbox of a Current row: the gray circle (finish) or the green check (reopen).
///
/// Drawn in three layers that are always there, so each one can animate when `isFinished` changes: the ring fades, the
/// green circle pops and the check draws itself in (SPEC §8.5). With one image for each state, SwiftUI could only fade
/// between them. A checkbox that appears already finished, such as in the Finished group, shows its check at once.
struct FinishCheckbox: View {
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @ScaledMetric(relativeTo: .body) private var checkboxSize = Tokens.Size.checkbox
    /// Half the title's cap height: how far above the title's baseline the circle's center sits.
    @ScaledMetric(relativeTo: .body) private var titleMidline: CGFloat = 6

    let isFinished: Bool
    
    /// Called on a tap. The checkbox only reports it; the parent finishes or reopens the task.
    let action: () -> Void

    var body: some View {
        // The tap area is padded out to 44 pt inside the label. The same amount is taken back off outside
        // the `Button` on the top, bottom and leading edges, so the row doesn't grow. The trailing edge
        // keeps it: the tap area stays in the layout on the title's side, so the row's spacing
        // (`rowItemGap`) separates it from the title's tap area and a near-miss doesn't start an edit.
        Button {
            // `isFinished` is still the value from before this tap.
            if !isFinished { FinishSound.play() }
            action()
        } label: {
            ZStack {
                Image(systemName: "circle")
                    .resizable()
                    .fontWeight(.semibold)          // outline weight; resizable keeps it
                    .foregroundStyle(Color(.checkboxBorder))
                    .opacity(isFinished ? 0 : 1)
                Circle()
                    .fill(Color(.success))
                    .scaleEffect(isFinished || reduceMotion ? 1 : 0.3)
                    .opacity(isFinished ? 1 : 0)
                // The card's color, as if cut out of the circle. It has to match the card: with Reduce Motion the check is
                // always there, and without it, it takes a moment to undraw. Neither shows on the card without the green.
                Image(systemName: "checkmark")
                    .font(.system(size: checkboxSize * 0.46, weight: .black))
                    .foregroundStyle(Color(.cardBackground))
                    .symbolEffect(.drawOn, isActive: !isFinished && !reduceMotion)   // active means not drawn
            }
            .animation(Tokens.Motion.checkPop, value: isFinished)
            .sensoryFeedback(trigger: isFinished) { _, newValue in
                newValue ? .success : nil
            }
            .frame(width: checkboxSize, height: checkboxSize)
            .padding(checkboxTapInset)
            .contentShape(.rect)            // the padding is tappable too
        }
        .buttonStyle(.plain)
        .padding([.top, .bottom, .leading], -checkboxTapInset)
        // On the `Button`, after the padding, so the circle's center sits on the title's first line.
        .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + titleMidline }
        .accessibilityLabel(isFinished ? "Reopen" : "Finish")
    }
    
    /// How far the checkbox's tap area reaches past the circle on each side, so the target is at least
    /// 44 pt while the circle stays 26 pt. Uses the scaled size, so it shrinks to 0 once Dynamic Type makes
    /// the circle itself 44 pt or larger.
    private var checkboxTapInset: CGFloat {
        max(0, (Tokens.Size.touchTarget - checkboxSize) / 2)
    }
}

#Preview("Pop") {
    @Previewable @State var isFinished = false
    FinishCheckbox(isFinished: isFinished) { isFinished.toggle() }
        .scaleEffect(4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.cardBackground))
}

/// `accessibilityReduceMotion` is read-only. The underscored one can be set; only use it in previews.
#Preview("Reduce Motion") {
    @Previewable @State var isFinished = false
    FinishCheckbox(isFinished: isFinished) { isFinished.toggle() }
        .scaleEffect(4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.cardBackground))
        .environment(\._accessibilityReduceMotion, true)
}
