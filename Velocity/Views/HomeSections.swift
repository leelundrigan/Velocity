//
//  HomeSections.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/16/26.
//

import Foundation

/// Splits Home's tasks into its sections: In progress, Finished and Next (SPEC §9.1).
///
/// The "view controller" for reading Home: `HomeView` fetches the tasks with `@Query` and builds this
/// on every render, so the sections are never out of date. No SwiftUI, so it's tested with plain arrays.
///
/// Each task goes to the section of its ``TaskItem/list``. Later tasks (frozen) aren't on Home and are
/// left out.
///
/// - Important: `tasks` must already be in ``order``. The sections keep the order they're given
///   instead of sorting again; `HomeView`'s `@Query` sorts with ``order``, so the order is defined once.
struct HomeSections {
    var tasks: [TaskItem]

    /// - Parameter tasks: Every task to show, sorted by ``order``.
    init(tasks: [TaskItem]) {
        self.tasks = tasks
    }

    /// The order the tasks must be in: by key, then by creation date for tasks with the same key
    /// (duplicates left by older builds), so ties keep a stable order. Use it to fetch the tasks
    /// (`@Query(sort: HomeSections.order)`).
    static let order: [SortDescriptor<TaskItem>] = [
        SortDescriptor(\TaskItem.sortIndex),
        SortDescriptor(\TaskItem.createdAt)
    ]
    
    var inProgress: [TaskItem] {
        tasks.filter { $0.list == .inProgress }
    }
    
    var finished: [TaskItem] {
        tasks.filter { $0.list == .finished }.sorted { a, b in
            (a.finishedAt ?? .distantPast) > (b.finishedAt ?? .distantPast)
        }
    }
    
    var next: [TaskItem] {
        tasks.filter { $0.list == .next }
    }
    
    // Empty states (SPEC §9.9, rev. 45). The full-screen state replaces the sections, so when it shows,
    // neither section message does: at most one of the full-screen state and the section messages applies.

    /// Whether Home shows the full-screen empty state: In progress, Finished and Next are all empty.
    /// Later tasks aren't on Home, so a Home with only frozen tasks still counts as empty.
    var showsEmptyScreen: Bool {
        inProgress.isEmpty && finished.isEmpty && next.isEmpty
    }

    /// Whether In progress shows its empty message (the dashed "Nothing in progress" card): In progress is
    /// empty but Home isn't. Can be true together with ``showsNothingUpNext`` when only Finished has tasks.
    var showsNothingInProgress: Bool {
        inProgress.isEmpty && !showsEmptyScreen
    }

    /// Whether Next shows its "Next" title and the gray "Nothing up next." line: Next is empty but Home
    /// isn't.
    var showsNothingUpNext: Bool {
        next.isEmpty && !showsEmptyScreen
    }
    
    /// Task count and points for the In progress header ("4 tasks · 5 pts", HOME-03). The view hides it
    /// when In progress is empty (rev. 45).
    var inProgressSummary: PointsSummary {
        PointsSummary(tasks: inProgress)
    }

    /// Task count and points for the Finished header ("Finished · 3 tasks · 7 pts", HOME-04).
    ///
    /// - Note: Counts every finished task for now. Once iterations exist (FND-07), Finished holds only
    ///   this week's finished tasks and older ones move to Done (FND-05), so this total follows.
    var finishedSummary: PointsSummary {
        PointsSummary(tasks: finished)
    }
}
