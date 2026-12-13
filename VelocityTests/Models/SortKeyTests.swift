//
//  SortKeyTests.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/13/26.
//

import Testing
@testable import Velocity

struct SortKeyTests {

    @Test(arguments: [
        (1.0, 2.0, 1, [1.5]),
        (1.0, 2.0, 3, [1.25, 1.5, 1.75]),
    ])
    func spacesKeysEvenlyBetweenBounds(lower: Double, upper: Double, count: Int, expected: [Double]) throws {
        #expect(try SortKey.between(lower, and: upper, count: count) == expected)
    }
    
    @Test
    func returnsNoKeysForZeroCount() throws {
        #expect(try SortKey.between(1.0, and: 2.0, count: 0) == [])
    }
    
    @Test
    func throwsInvalidArgumentsWhenBoundsAreSwapped() {
        #expect(throws: SortKey.Error.invalidArguments) { try SortKey.between(2.0, and: 1.0, count: 1) }
    }
    
    @Test(arguments: [
        (1.0, 1.0,               1), // equal bounds (duplicate keys)
        (1.0, 1.0.nextUp,        1), // adjacent Doubles, nothing between them
        (1.0, 1.0.nextUp.nextUp, 2), // one Double between the bounds, but two keys needed
    ])
    func throwsNoRoomWhenKeysDontFit(lower: Double, upper: Double, count: Int) throws {
        #expect(throws: SortKey.Error.noRoom) { try SortKey.between(lower, and: upper, count: count) }
    }
}
