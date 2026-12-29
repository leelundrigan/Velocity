//
//  HomeLayoutTests.swift
//  VelocityUITests
//

import XCTest

/// Task details, this week and first use.
@MainActor
final class HomeLayoutTests: HomeUITestCase {

    func testLongTitleTakesTwoLines() throws {
        let home = HomeApp()
        let long = "Book a dentist appointment, ask about the night guard and move the cleaning to next month if they have room"
        home.add("Call Mom", long)
        let oneLine = home.title("Call Mom").frame
        let wrapped = home.title(long).frame
        // One more line of body text is ~22 pt; two more would be ~44.
        XCTAssertEqual(wrapped.height - oneLine.height, 22, accuracy: 6, "A long title should take two lines, no more")

        // Start sits as far from the top of a long title as it does from a one-line title.
        let start = try XCTUnwrap(home.control("Start", for: long))
        let reference = try XCTUnwrap(home.control("Start", for: "Call Mom"))
        XCTAssertEqual(
            start.frame.midY - wrapped.minY, reference.frame.midY - oneLine.minY, accuracy: 2,
            "Start should line up with the first line"
        )
    }

    func testScreenTitleCollapsesOnScroll() {
        let home = HomeApp(taskCount: 14)
        XCTAssertTrue(home.addButton.waitForExistence(timeout: HomeApp.timeout))
        let bar = home.app.navigationBars.firstMatch
        let large = bar.frame.height
        home.list.swipeUp()
        XCTAssertTrue(home.wait { bar.frame.height < large - 20 }, "The large title should collapse into the bar")
        XCTAssertTrue(bar.staticTexts["Current"].exists, "The small title should still say Current")
        home.scrollToTop()
        XCTAssertTrue(
            home.wait { abs(bar.frame.height - large) < 1 },
            "The large title should come back at the top: \(bar.frame.height) instead of \(large)"
        )
    }

    func testEmptyScreenShowsWithoutTasks() {
        let home = HomeApp()
        let welcome = home.app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH \"Let's get moving\"")).firstMatch
        XCTAssertTrue(welcome.waitForExistence(timeout: HomeApp.timeout))
        XCTAssertFalse(home.inProgressHeader.exists)
        home.startAdding()
        XCTAssertTrue(welcome.waitForNonExistence(timeout: HomeApp.timeout), "It should leave once there's a task")
        home.finishEditing()
        XCTAssertTrue(welcome.waitForExistence(timeout: HomeApp.timeout), "It should return when every group is empty")
    }

    func testEmptySectionsShowMessages() {
        let home = HomeApp()
        home.add("Call Mom")
        let nothingStarted = home.app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS 'Tap Start on a task below.'")).firstMatch
        XCTAssertTrue(nothingStarted.waitForExistence(timeout: HomeApp.timeout))
        XCTAssertFalse(home.title("Nothing up next.").exists)

        home.tap("Start", on: "Call Mom")
        XCTAssertTrue(home.title("Nothing up next.").waitForExistence(timeout: HomeApp.timeout))
        XCTAssertTrue(nothingStarted.waitForNonExistence(timeout: HomeApp.timeout))
    }
}
