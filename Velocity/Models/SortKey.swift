//
//  SortKey.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/13/26.
//

/// Fractional sort keys for ordered lists (tasks, to-dos, drag and drop).
///
/// Items sort by a `Double` key. Inserting between two items picks keys in the
/// gap between their keys, so no other item has to be renumbered.
enum SortKey {
    enum Error: Swift.Error {
        /// The gap between the bounds is too small for the keys requested, or the
        /// bounds are equal (duplicate keys). Rebalance the list's keys (FND-14),
        /// then try again.
        case noRoom
        /// `lower` is greater than `upper`. A bug in the caller: the bounds were
        /// passed in the wrong order.
        case invalidArguments
    }

    /// Returns `count` keys evenly spaced strictly between `lower` and `upper`.
    ///
    /// Every key is greater than the one before it (the first is greater than
    /// `lower`), and less than `upper`. Each key is calculated from the bounds,
    /// not from the previous key, so a multi-line paste spreads its keys across
    /// the whole gap and leaves room on both sides.
    ///
    /// ```swift
    /// try SortKey.between(1, and: 2, count: 1)  // [1.5]
    /// try SortKey.between(1, and: 2, count: 3)  // [1.25, 1.5, 1.75]
    /// ```
    ///
    /// The caller handles the ends of the list: with no item below, add after the
    /// highest key instead (`TaskStore.nextSortIndex()`).
    ///
    /// - Parameters:
    ///   - lower: The key of the item above the insertion point.
    ///   - upper: The key of the item below the insertion point.
    ///   - count: How many keys to return. Zero or less returns `[]`: there's
    ///     nothing to insert, which isn't an error.
    /// - Returns: `count` keys in increasing order.
    /// - Throws: ``Error/noRoom`` if the keys don't fit between the bounds, or the
    ///   bounds are equal. ``Error/invalidArguments`` if `lower > upper`.
    static func between(_ lower: Double, and upper: Double, count: Int) throws -> [Double] {
        guard count > 0 else { return [] }
        guard lower != upper else { throw Error.noRoom }
        guard lower < upper else { throw Error.invalidArguments }

        var result: [Double] = []
        for i in 1...count {
            let key = lower + (upper - lower) * Double(i) / Double(count + 1)
            if key <= (result.last ?? lower) || key >= upper {
                throw Error.noRoom
            }
            result.append(key)
        }
        return result
    }
}
