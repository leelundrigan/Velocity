import SwiftUI

/// Non-color design tokens from the Velocity mockups (SPEC.md §8).
/// Colors live in Assets.xcassets; Xcode generates `Color(.action)`, `.dueSoonText`, etc.
enum Tokens {

    enum Radius {
        /// Task cards and list sections on Home / Next. Platform-driven: iOS 26+ `List` clips inset-grouped
        /// sections to ~26 pt continuous corners, so cards match it (SPEC §8, decision 79). Use `.continuous`.
        /// Re-measure if a future iOS changes List's corners.
        static let card: CGFloat = 26
        static let headerCard: CGFloat = 26    // velocity header card; a row in Home's List, so it matches `card` (decision 79)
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
        /// Inset of the floating ⊕ from the window's trailing and bottom edges, not the safe area, as in Reminders
        /// (SPEC §9.3, decision 104). It reaches slightly into the bottom safe area on purpose.
        /// Used on the button AND in any math that depends on its position (content margins, arrow safeguard).
        static let addButtonInset: CGFloat = 28
        /// Space between the last row and the top of ⊕ when a list is scrolled to its end.
        static let addButtonListGap: CGFloat = 12
        /// Start pill inner padding. Height comes from text + padding, so it scales with Dynamic Type (~30 pt at default).
        static let pillHorizontal: CGFloat = 14
        static let pillVertical: CGFloat = 5
        /// Gap between segments of the week strip under group headers (SPEC §5.3 item 6).
        static let weekStripGap: CGFloat = 3
        /// Smallest gap the week strip shrinks to when a week has many tasks.
        static let weekStripGapMin: CGFloat = 1
        /// Inset of a section header's text from the card edge (mockup: about 4 pt), so headers line up with
        /// the cards rather than with the text inside the rows (where `List` puts them by default).
        static let sectionHeaderInset: CGFloat = 4
        /// Inset of a row's content from its card edge. Matches the inset `List` gives grouped rows, so the
        /// separate In progress cards line up with the Finished and Next rows.
        static let cardPaddingHorizontal: CGFloat = 20
        /// Gap between the estimate pips in a row's meta line (mockup: 6 pt pips, 3 pt apart).
        static let estimatePipGap: CGFloat = 3
        /// How far a row control's 44 pt tap area (Start pill, ⓘ) may reach above and below it without making the
        /// row taller. Applied as negative vertical padding on the `Button`, outside its label, so the label keeps
        /// its full tap area. Fixed for now; revisit in the Dynamic Type pass (X-03).
        static let tapAreaOverhang: CGFloat = 10
        /// Gap between the items of a task row: leading control, title, ⓘ. The leading checkbox keeps its tap area
        /// in the layout on the side facing the title, so this is also the strip between the checkbox's tap area and
        /// the title's, where a tap does nothing. Stops near-misses on the checkbox from starting a title edit.
        static let rowItemGap: CGFloat = 8
        /// Extra space above a Home section title further down the screen ("This week", "Next"), so each titled
        /// group reads as separate. Added on top of the list's section spacing (`rowGap`), giving ~25 pt from the
        /// card above to the title, as in the mockup. Applied as the header's top inset (`SectionHeader.topInset`).
        static let homeSectionGap: CGFloat = 12
    }

    enum Size {
        static let touchTarget: CGFloat = 44
        static let checkbox: CGFloat = 26
        static let checklistBox: CGFloat = 20
        static let estimatePip: CGFloat = 6
        static let addButton: CGFloat = 48      // as in Reminders (SPEC §9.3, decision 103)
        static let velocityRing: CGFloat = 64
        static let velocityRingStroke: CGFloat = 7
        static let focusRing: CGFloat = 220
        static let focusRingStroke: CGFloat = 12
        /// Week strip under group headers: one segment per task, width ∝ points (SPEC §5.3 item 6).
        static let weekStripHeight: CGFloat = 4
        /// Narrowest a week-strip segment may get; below this, adjacent gray segments merge (red/orange never do).
        static let weekStripMinSegment: CGFloat = 3
        static let titleLineLimit = 2          // ~4 at accessibility sizes
    }

    enum Icon {
        /// Plus glyph on the floating add button (48 pt circle).
        /// Fixed size on purpose: the ⊕ doesn't scale with Dynamic Type; the Large Content Viewer covers accessibility (HOME-15).
        static let addButtonSize: CGFloat = 22
        static let addButtonWeight: Font.Weight = .semibold
        // No menu-button tokens: ☰ is a standard toolbar item (SPEC §9.1), so iOS sizes it.
    }

    enum EmptyState {
        /// Tip of the EmptyStateArrow artwork, in the image's own points (canvas 150 × 190).
        /// Update only if the artwork changes.
        static let arrowTip = CGPoint(x: 129, y: 159)
        /// Space between the arrow tip and the add button's top-leading corner.
        static let arrowGap: CGFloat = 2
        /// Wrap width for the empty-state caption.
        static let textMaxWidth: CGFloat = 270
        /// Fade for empty-state content and the arrow.
        static let fade = Animation.easeInOut(duration: 0.25)
    }

    enum Shadow {
        /// Soft glow under the floating add button (mockup: 0 8 24, action blue at 35%).
        static let addButtonOpacity: Double = 0.35
        static let addButtonRadius: CGFloat = 12
        static let addButtonY: CGFloat = 8
    }

    enum Motion {
        static let quick = Animation.spring(response: 0.25, dampingFraction: 0.85)   // 0.2–0.35 s
        static let startGlide = Animation.spring(response: 0.5, dampingFraction: 0.9) // Next → In progress
        static let checkPop = Animation.spring(response: 0.32, dampingFraction: 0.55)
        static let pulseDuration: Double = 2.4     // running-pomodoro dot
        static let undoToastSeconds: Double = 4
        /// Wait before a finished row moves into Finished (SPEC §8.5, decision 91). 2.5 s after device testing
        /// (1.5–3 s tried, 2026-12-23); may change with longer use.
        static let finishMoveDelay: Double = 2.5
        /// A finished row fading out behind the closed Finished group's header.
        static let rowLeaves = Animation.easeOut(duration: 0.1)
        /// How long the Finished header has to open before the week's first finished row moves (SPEC §8.5, decision 100).
        static let finishedHeaderDelay: Double = 0.25
        /// How long after a row starts gliding into a group its card starts merging with it, so it merges as it lands.
        static let cardMergeDelay: Double = 0.15
    }

    enum Typography {
        // Built-in text styles so everything scales with Dynamic Type.
        // Default sizes match the mockups: largeTitle 34, title2 22, title3 20, body 17,
        // headline 17 (semibold), subheadline 15, footnote 13, caption 12.

        // Screens
        // Screen titles and subtitles have no tokens: they're the system navigation title and subtitle (SPEC §9.1).
        static let sectionTitle = Font.title3.weight(.heavy)            // "In progress"

        // Task rows
        static let rowTitle = Font.body.weight(.semibold)
        static let meta = Font.footnote                                 // pips, due date, elapsed time
        static let pillLabel = Font.subheadline.weight(.bold)           // "Start" pill
        static let capsuleLabel = Font.footnote.weight(.semibold)       // Focus capsule: "Focus 2 of 4"
        static let finishedRowTitle = Font.body.weight(.medium)         // finished rows, also while editing.

        // Velocity card
        static let cardLabel = Font.caption.weight(.semibold)           // "VELOCITY 14"; uppercase in the view
        static let cardHeadline = Font.headline.weight(.bold)           // "7 points to go"
        static let ringValue = Font.title3.weight(.heavy)               // "7" inside the ring; "/14" uses .caption

        // Editor
        static let editorHeader = Font.caption.weight(.semibold)        // "STATUS", "CHECKLIST"; uppercase in the view
        static let commentBody = Font.subheadline
        static let timestamp = Font.caption                             // "Today · 9:40 AM"; .secondary

        // Empty states
        static let emptyStateTitle = Font.title2.weight(.heavy)         // "Let's get moving", "What's coming up?"
        static let emptyStateBody = Font.subheadline                    // caption: .secondary, centered

        // Focus screen
        static let focusTitle = Font.title2.weight(.heavy)              // task title on the Focus screen
        static let timerPhase = Font.subheadline                        // "Short break next"

        /// Focus timer digits: 52 pt light at the default text size, scaled relative to
        /// .largeTitle and capped at ~1.3×. Use with @ScaledMetric in the view, e.g.
        ///   @ScaledMetric(relativeTo: .largeTitle) private var timerSize = Tokens.Typography.timerBaseSize
        ///   Font.system(size: min(timerSize, Tokens.Typography.timerMaxSize), weight: .light).monospacedDigit()
        static let timerBaseSize: CGFloat = 52
        static let timerMaxSize: CGFloat = 68
    }
}
