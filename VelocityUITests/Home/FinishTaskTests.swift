//
//  FinishTaskTests.swift
//  VelocityUITests
//

import XCTest

/// Finish tasks.
@MainActor
final class FinishTaskTests: HomeUITestCase {

    func testFinishShowsCheckAtOnce() {
        let home = HomeApp()
        home.add("Call Mom")
        home.tap("Start", on: "Call Mom")
        home.tap("Finish", on: "Call Mom")
        XCTAssertTrue(home.wait(timeout: 2) { home.control("Reopen", for: "Call Mom") != nil }, "The circle should become a check at once")
    }

    func testUnfinishedTaskStaysInPlace() {
        let home = HomeApp()
        home.add("First", "Second")
        home.tap("Start", on: "First")
        home.tap("Start", on: "Second")
        home.tap("Finish", on: "First")
        XCTAssertFalse(home.finishedGroup.exists, "The row should wait before it moves")
        home.tap("Reopen", on: "First")
        XCTAssertTrue(home.wait { home.control("Finish", for: "First") != nil })

        // Past the wait: it never moved, and kept its place above Second.
        XCTAssertTrue(home.holds(for: 4) { !home.finishedGroup.exists }, "An un-finished task shouldn't move")
        XCTAssertEqual(home.order(of: ["First", "Second"]), ["First", "Second"])

        // Left alone, a finished task does move.
        home.finishAndWaitForMove("First")
    }

    func testFinishedTaskWaitsWhileEditing() {
        let home = HomeApp()
        home.add("First", "Second")
        home.tap("Start", on: "First")
        home.tap("Start", on: "Second")

        home.tap("Finish", on: "First")
        home.title("Second").tap()
        XCTAssertTrue(home.titleField.waitForExistence(timeout: HomeApp.timeout))
        XCTAssertTrue(home.holds(for: 5) { !home.finishedGroup.exists }, "Nothing should move while editing")
        home.finishEditing()
        XCTAssertTrue(home.finishedGroup.waitForExistence(timeout: HomeApp.moveTimeout), "It should move once editing ends")
    }

    func testFinishedTaskWaitsWhileScrolling() {
        let home = HomeApp()
        // A short list: it still bounces, and Finished can't be off screen when it's checked.
        home.add("First", "Second")
        home.tap("Start", on: "First")
        home.tap("Finish", on: "First")

        let scrollingEnds = Date.now.addingTimeInterval(6)
        while Date.now < scrollingEnds {
            home.list.swipeUp(velocity: .slow)
            home.list.swipeDown(velocity: .slow)
        }
        XCTAssertFalse(home.finishedGroup.exists, "Nothing should move while scrolling")
        XCTAssertTrue(
            home.finishedGroup.waitForExistence(timeout: HomeApp.moveTimeout),
            "It should move once scrolling stops"
        )
    }

    func testFinishedTaskWaitsWhileDragging() {
        let home = HomeApp()
        let titles = ["First", "Second", "Third"]
        home.add(titles)
        for title in titles { home.tap("Start", on: title) }

        home.tap("Finish", on: "Second")
        // Past the waiting row, and held for longer than the wait.
        home.drag("Third", .above, "First", holdingFor: 4)
        XCTAssertFalse(home.finishedGroup.exists, "Nothing should move while dragging")
        XCTAssertEqual(home.order(of: titles), ["Third", "First", "Second"])
        XCTAssertTrue(home.finishedGroup.waitForExistence(timeout: HomeApp.moveTimeout), "It should move once the drag ends")
    }
    
    func testUnfinishingRestartsTheWaitForOthers() {
        let home = HomeApp()
        home.add("First", "Second", "Third")
        home.tap("Start", on: "First")
        home.tap("Start", on: "Second")
        home.tap("Start", on: "Third")
        home.tap("Finish", on: "First")
        home.tap("Finish", on: "Second")
        home.tap("Finish", on: "Third")

        home.tap("Reopen", on: "Second")
        XCTAssertTrue(home.holds(for: 2) { !home.finishedGroup.exists }, "The others should wait again")

        XCTAssertTrue(home.finishedGroup.waitForExistence(timeout: HomeApp.moveTimeout), "They should move in the end")
        XCTAssertEqual(home.order(of: ["First", "Second", "Third"]), ["Second"])
    }
}
