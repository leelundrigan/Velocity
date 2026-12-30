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

    /// S42: the row that used to be there flashed where the dropped row landed, and its own place stayed empty for most
    /// of a second. It depended on how many rows each section had: with 6 tasks in progress, a Finished group and 13
    /// tasks in Next, most drops did it.
    func testDroppedRowShowsInItsPlaceAtOnce() {
        let home = HomeApp(taskCount: 20)
        let titles = (1...6).map { "Task \($0)" }
        for title in titles + ["Task 7"] { home.tap("Start", on: title) }
        home.finishAndWaitForMove("Task 7")

        XCTAssertLessThan(home.dragAndWatch("Task 3", .above, "Task 1", among: titles), 0.3, "A place stayed empty after a drop at the top")
        XCTAssertLessThan(home.dragAndWatch("Task 3", .below, "Task 2", among: titles), 0.3, "A place stayed empty after a drop lower down")
        XCTAssertEqual(home.order(of: titles), titles)
    }

    /// A finished row that's waiting to move into Finished has no order of its own. Editing another task keeps it
    /// waiting, so there's time to try.
    func testWaitingFinishedTaskCannotBeDragged() {
        let home = HomeApp()
        let titles = ["One", "Two", "Three"]
        home.add(titles)
        for title in titles { home.tap("Start", on: title) }
        home.tap("Finish", on: "Three")
        home.title("Two").tap()
        XCTAssertTrue(home.titleField.waitForExistence(timeout: HomeApp.timeout))

        home.drag("Three", .above, "One")
        XCTAssertFalse(home.finishedGroup.exists, "It should still be waiting")
        XCTAssertEqual(home.order(of: ["One", "Three"]), ["One", "Three"])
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
