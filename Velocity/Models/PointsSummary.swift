//
//  PointsSummary.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/17/26.
//

/// How many tasks a group has and how many points they add up to, e.g. "4 tasks · 5 pts".
///
/// One type for every place that totals tasks: Home's section headers now, and later Next's week groups
/// ("x / y pts", §5.3) and Done's groups. Only numbers, no strings: the view words and pluralizes them.
struct PointsSummary {
    /// The number of tasks.
    let count: Int
    /// The sum of the tasks' estimates, in points (Quick 1 … Long 4).
    let points: Int

    /// Totals `tasks`. An empty array gives 0 tasks and 0 points.
    init(tasks: [TaskItem]) {
        self.count = tasks.count
        self.points = tasks.map(\.points).reduce(0,+)
    }
}
