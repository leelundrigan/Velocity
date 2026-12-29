//
//  StartTaskTests.swift
//  VelocityUITests
//

import XCTest

/// Start tasks.
@MainActor
final class StartTaskTests: HomeUITestCase {

    func testNextShowsBelowInProgress() {
        let home = HomeApp()
        home.add("Working on it", "Up next", "After that")
        home.tap("Start", on: "Working on it")
        XCTAssertTrue(home.wait { home.control("Finish", for: "Working on it") != nil })

        XCTAssertLessThan(home.title("Working on it").frame.maxY, home.nextHeader.frame.minY)
        XCTAssertGreaterThan(home.title("Up next").frame.minY, home.nextHeader.frame.maxY)
        XCTAssertEqual(home.order(of: ["After that", "Up next"]), ["Up next", "After that"])
    }

    func testStartMovesTaskToBottomOfInProgress() {
        let home = HomeApp()
        home.startAdding()
        XCTAssertFalse(home.app.buttons["Start"].isEnabled, "Start should be dimmed while the title is blank")
        home.titleField.typeText("First")
        XCTAssertTrue(home.wait { home.app.buttons["Start"].isEnabled })
        home.pressReturn()
        home.focusedField.typeText("Second")
        home.finishEditing()

        home.tap("Start", on: "Second")
        XCTAssertTrue(home.wait { home.control("Finish", for: "Second") != nil })
        home.tap("Start", on: "First")
        XCTAssertTrue(home.wait { home.control("Finish", for: "First") != nil })
        XCTAssertTrue(
            home.wait { home.order(of: ["First", "Second"]) == ["Second", "First"] },
            "A started task should go to the bottom of In progress"
        )
    }

    func testInProgressHeaderShowsCountAndPoints() {
        let home = HomeApp()
        home.add("One", "Two", "Three")
        home.tap("Start", on: "One")
        XCTAssertTrue(home.inProgressHeader.exists)
        // Only the start: the app says "1 pts" today, and a test shouldn't lock that in.
        let oneTask = home.app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH '1 task · 1 pt'")).firstMatch
        XCTAssertTrue(oneTask.waitForExistence(timeout: HomeApp.timeout))
        home.tap("Start", on: "Two")
        XCTAssertTrue(home.app.staticTexts["2 tasks · 2 pts"].waitForExistence(timeout: HomeApp.timeout))
    }
}
