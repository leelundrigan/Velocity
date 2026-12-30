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
/// once per render, so the sections are never out of date. The sections are worked out once, in `init`.
/// No SwiftUI, so it's tested with plain arrays.
///
/// Each task goes to the section of its ``TaskItem/list``, except finished tasks that are still waiting
/// to move (HOME-10, decision 91), which stay in In progress. Later tasks (frozen) aren't on Home and are
/// left out. Every task on Home is in exactly one section.
///
/// - Important: `tasks` must already be in ``order``. The sections keep the order they're given
///   instead of sorting again; `HomeView`'s `@Query` sorts with ``order``, so the order is defined once.
struct HomeSections {
    /// Started tasks, plus finished tasks still waiting to move into Finished, in key order. Finishing
    /// keeps the key, so a waiting task stays exactly where it was.
    let inProgress: [TaskItem]
    /// Finished tasks that aren't waiting, most recently finished first (SPEC §3.3).
    let finished: [TaskItem]
    /// Unstarted tasks that aren't frozen, in key order.
    let next: [TaskItem]
    /// Whether the Finished header shows: Finished has tasks, or the wait is over and a task is about to move in
    /// (S37, decision 100). In the second case the header has no rows yet.
    let showsFinished: Bool

    /// - Parameters:
    ///   - tasks: Every task to show, sorted by ``order``.
    ///   - waitingIDs: Tasks just finished whose rows haven't moved yet (`HomeView` keeps the set and
    ///     empties it when the rows move). Only changes which section a row appears in: the task is
    ///     really finished, so anything reading its state (the velocity ring) sees it at once. IDs of
    ///     tasks that aren't finished are ignored, so a stale ID can't show a task twice or put a Later
    ///     task on Home.
    ///   - isMakingRoomForFinished: The wait is over and the rows are about to move, so the Finished header should
    ///     be there before they do.
    init(tasks: [TaskItem], waitingIDs: Set<UUID> = [], isMakingRoomForFinished: Bool = false) {
        /// Finished and in the set. Both filters use this, so a finished task lands in exactly one of them.
        func isWaiting(_ task: TaskItem) -> Bool {
            task.list == .finished && waitingIDs.contains(task.id)
        }
        self.inProgress = tasks.filter { $0.list == .inProgress || isWaiting($0) }
        // Each finish time is read once, then sorted. Reading it inside the comparison read every task's history
        // about 14 times with 100 finished tasks, which froze scrolling for 0.2–0.4 s on a phone (S228).
        self.finished = tasks
            .filter { $0.list == .finished && !isWaiting($0) }
            .map { (task: $0, finishedAt: $0.finishedAt ?? .distantPast) }
            .sorted { $0.finishedAt > $1.finishedAt }
            .map(\.task)
        self.next = tasks.filter { $0.list == .next }
        
        let isAnyTaskWaiting = tasks.contains(where: isWaiting)
        self.showsFinished = !finished.isEmpty || (isMakingRoomForFinished && isAnyTaskWaiting)
    }

    /// The order the tasks must be in: by key, then by creation date for tasks with the same key
    /// (duplicates left by older builds), so ties keep a stable order. Use it to fetch the tasks
    /// (`@Query(sort: HomeSections.order)`).
    static let order: [SortDescriptor<TaskItem>] = [
        SortDescriptor(\TaskItem.sortIndex),
        SortDescriptor(\TaskItem.createdAt)
    ]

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
