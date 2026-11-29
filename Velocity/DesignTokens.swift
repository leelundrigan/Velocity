import SwiftUI

/// Non-color design tokens from the Velocity mockups (SPEC.md §8).
/// Colors live in Assets.xcassets; Xcode generates `Color(.action)`, `.dueSoonText`, etc.
enum Tokens {

    enum Radius {
        static let card: CGFloat = 16          // task rows, list cards
        static let headerCard: CGFloat = 20    // velocity header card
        static let editorCard: CGFloat = 12    // editor section cards
        static let segmentTrack: CGFloat = 10  // segmented control track
        static let chip: CGFloat = 8           // date / time chips
        static let pill: CGFloat = 15          // Start pill (height 30)
        static let capsule: CGFloat = 12       // Focus capsule (height 24)
        static let appIcon: CGFloat = 0.225    // fraction of size, for the in-app mark
    }

    enum Spacing {
        static let screenHorizontal: CGFloat = 16
        static let section: CGFloat = 20       // between editor sections
        static let headerToContent: CGFloat = 6
        static let rowGap: CGFloat = 8         // between in-progress cards
        static let rowPaddingVertical: CGFloat = 12
        static let rowPaddingLeading: CGFloat = 8
        static let metaGap: CGFloat = 10       // between items in a row's meta line
    }

    enum Size {
        static let touchTarget: CGFloat = 44
        static let checkbox: CGFloat = 26
        static let checklistBox: CGFloat = 20
        static let estimatePip: CGFloat = 6
        static let addButton: CGFloat = 58
        static let velocityRing: CGFloat = 64
        static let velocityRingStroke: CGFloat = 7
        static let focusRing: CGFloat = 220
        static let focusRingStroke: CGFloat = 12
        static let titleLineLimit = 2          // ~4 at accessibility sizes
    }

    enum Motion {
        static let quick = Animation.spring(response: 0.25, dampingFraction: 0.85)   // 0.2–0.35 s
        static let startGlide = Animation.spring(response: 0.5, dampingFraction: 0.9) // Next → In progress
        static let checkPop = Animation.spring(response: 0.32, dampingFraction: 0.55)
        static let pulseDuration: Double = 2.4     // running-pomodoro dot
        static let undoToastSeconds: Double = 4
    }

    enum Typography {
        static let screenTitle = Font.system(size: 34, weight: .heavy)      // "Current", "Next"
        static let sectionTitle = Font.system(size: 20, weight: .heavy)     // "In progress"
        static let rowTitle = Font.body.weight(.semibold)                   // 16–17 pt
        static let meta = Font.footnote                                     // 13 pt
        static let editorHeader = Font.caption.weight(.semibold)            // 12 pt, uppercase
        static let timer = Font.system(size: 52, weight: .light).monospacedDigit()
    }
}
