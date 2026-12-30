//
//  ListScroller.swift
//  Velocity
//

import SwiftUI
import UIKit

/// Scrolls a `List` by an exact distance, in one smooth movement (S14).
///
/// - Important: A workaround for iOS 27.2. Try `ScrollViewProxy.scrollTo` again in each new iOS version, and delete
///   this file once it works. What's wrong with it, seen in a plain `List` too:
///   - When a scroll makes the large title finish collapsing, the list jumps by the title's height (71 pt) in a single
///     frame and stops that much too far.
///   - `List` supports only the top, center and bottom anchors, and ignores `ScrollPosition`.
///
/// So this moves the `UIScrollView` behind the list, using public API only. It moves a little on every frame, as a
/// finger does, so the title collapses as part of the scroll. A `UIView` animation would jump the title to its end state.
@MainActor
final class ListScroller: NSObject {
    /// The scroll view behind the list, found by ``ListScrollerAnchor``.
    fileprivate(set) weak var scrollView: UIScrollView?

    private static let duration: CFTimeInterval = 0.4
    /// How long to keep holding the end position, in case the title finishes collapsing on the last frame.
    private static let settling: CFTimeInterval = 0.1
    /// The shift that iOS adds when the large title finishes collapsing (71 pt), with some room.
    private static let titleShift: ClosedRange<CGFloat> = 60...80

    private var displayLink: CADisplayLink?
    private var start: CGFloat = 0
    private var target: CGFloat = 0
    /// Seconds into the movement.
    private var elapsed: CFTimeInterval = 0
    /// Where the list should be in this frame.
    private var expectedOffset: CGFloat = 0
    private var offsetObservation: NSKeyValueObservation?

    var canScroll: Bool { scrollView != nil }

    /// Whether the user is dragging a row to reorder it. SwiftUI doesn't report this for a `List` (iOS 27.2).
    var isDraggingRow: Bool { (scrollView as? UICollectionView)?.hasActiveDrag ?? false }

    /// Scrolls by `distance` points. Positive moves the rows up.
    func scroll(by distance: CGFloat) {
        guard let scrollView else { return }
        let newTarget = scrollView.contentOffset.y + distance
        // Already on its way there: starting again would slow it down halfway.
        if displayLink != nil, abs(newTarget - target) < 1 { return }

        stop()
        start = scrollView.contentOffset.y
        target = newTarget
        elapsed = 0
        expectedOffset = start
        hideTitleShift(in: scrollView)

        let link = CADisplayLink(target: self, selector: #selector(step))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
        offsetObservation = nil
        scrollView?.layer.sublayerTransform = CATransform3DIdentity
    }

    @objc private func step(_ link: CADisplayLink) {
        // The user's finger always wins.
        guard let scrollView, !scrollView.isTracking else { return stop() }

        // At most one 60 Hz frame at a time. Opening the keyboard can hold up the main thread, and catching up in one
        // frame would show as a jump.
        elapsed += min(link.targetTimestamp - link.timestamp, 1.0 / 60)
        let progress = min(1, elapsed / Self.duration)
        let eased = progress * progress * (3 - 2 * progress)
        let offset = start + (target - start) * eased

        expectedOffset = offset
        scrollView.layer.sublayerTransform = CATransform3DIdentity
        scrollView.contentOffset.y = offset
        if elapsed >= Self.duration + Self.settling { stop() }
    }

    /// Hides the shift that iOS makes when the large title finishes collapsing. For the rest of that frame, the rows are
    /// drawn lower by the same distance, so nothing seems to move; the next ``step(_:)`` sets the right offset.
    ///
    /// Setting the offset back right here doesn't work: iOS applies its shift again in the same layout pass.
    private func hideTitleShift(in scrollView: UIScrollView) {
        offsetObservation = scrollView.observe(\.contentOffset) { [weak self] scrollView, _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                let shift = scrollView.contentOffset.y - self.expectedOffset
                guard Self.titleShift.contains(shift) else { return }
                scrollView.layer.sublayerTransform = CATransform3DMakeTranslation(0, shift, 0)
            }
        }
    }
}

/// Finds the scroll view for a ``ListScroller``. Put it in the background of something inside the list.
struct ListScrollerAnchor: UIViewRepresentable {
    let scroller: ListScroller

    func makeUIView(context: Context) -> AnchorView {
        let view = AnchorView()
        view.scroller = scroller
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: AnchorView, context: Context) {}

    final class AnchorView: UIView {
        weak var scroller: ListScroller?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return }
            var ancestor = superview
            while let view = ancestor {
                if let scrollView = view as? UIScrollView {
                    scroller?.scrollView = scrollView
                    return
                }
                ancestor = view.superview
            }
        }
    }
}
