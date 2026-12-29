//
//  ReorderTaskTests.swift
//  VelocityUITests
//

import XCTest

/// Reorder tasks.
@MainActor
final class ReorderTaskTests: HomeUITestCase {

    func testDraggingReordersTasks() {
        let home = HomeApp()
        let titles = ["One", "Two", "Three", "Four"]
        home.add(titles)
        home.drag("One", .below, "Two")
        XCTAssertTrue(home.wait { home.order(of: titles) == ["Two", "One", "Three", "Four"] }, "Next: \(home.order(of: titles))")

        for title in ["Two", "One", "Three", "Four"] { home.tap("Start", on: title) }
        XCTAssertTrue(home.app.staticTexts["4 tasks · 4 pts"].waitForExistence(timeout: HomeApp.timeout))
        home.drag("Four", .above, "Two")
        XCTAssertTrue(home.wait { home.order(of: titles) == ["Four", "Two", "One", "Three"] }, "In progress: \(home.order(of: titles))")

        home.leaveAndComeBack()
        XCTAssertTrue(home.title("Four").waitForExistence(timeout: HomeApp.timeout))
        XCTAssertTrue(
            home.holds(for: 3) { home.order(of: titles) == ["Four", "Two", "One", "Three"] },
            "After coming back: \(home.order(of: titles))"
        )
    }

    func testDraggingToAnotherSectionIsRejected() {
        let home = HomeApp()
        home.add("First", "Second", "Next one", "Next two")
        home.tap("Start", on: "First")
        home.tap("Start", on: "Second")
        XCTAssertTrue(home.wait { home.control("Finish", for: "Second") != nil })
        home.drag("First", .below, "Next one")
        let titles = ["First", "Second", "Next one", "Next two"]
        XCTAssertTrue(home.wait { home.order(of: titles) == titles }, "The row should go back to its own place: \(home.order(of: titles))")
        XCTAssertLessThan(home.title("Second").frame.maxY, home.nextHeader.frame.minY)
        XCTAssertNotNil(home.control("Finish", for: "First"), "It should still be started")
    }
}
