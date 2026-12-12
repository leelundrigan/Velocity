//
//  String+TrimmedLines.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/12/26.
//

import Foundation

extension String {
    /// Splits the string at every line break and trims leading and trailing
    /// whitespace from each line.
    ///
    /// Blank lines are kept, so the result always has one more element than
    /// the number of line breaks. Deciding which blank lines matter is left to
    /// the caller.
    ///
    /// ```swift
    /// "Buy \nmilk".trimmedLines()    // ["Buy", "milk"]
    /// "Milk\n\nEggs".trimmedLines()  // ["Milk", "", "Eggs"]
    /// "Milk\n".trimmedLines()        // ["Milk", ""]
    /// "".trimmedLines()              // [""]
    /// ```
    ///
    /// - Note: Lines are split on `CharacterSet.newlines`, which treats `\r`
    ///   and `\n` as separate breaks. A Windows-style `"\r\n"` therefore
    ///   produces an extra empty line: `"Milk\r\nEggs"` becomes
    ///   `["Milk", "", "Eggs"]`.
    ///
    /// - Returns: The trimmed lines in their original order. The array is never empty.
    func trimmedLines() -> [String] {
        components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }
    }
}
