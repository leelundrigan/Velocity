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
}
