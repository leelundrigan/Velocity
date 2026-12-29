//
//  FinishedGroupTests.swift
//  VelocityUITests
//

import XCTest

/// Finished tasks and reopening them.
@MainActor
final class FinishedGroupTests: HomeUITestCase {

    func testFinishedGroupOpensAndCloses() {
        let home = HomeApp()
        home.add("First", "Second")
        home.tap("Start", on: "First")
        home.tap("Start", on: "Second")
        home.finishAndWaitForMove("First")
        home.tap("Finish", on: "Second")
        XCTAssertTrue(home.wait(timeout: HomeApp.moveTimeout) { home.finishedGroup.label.contains("2 tasks · 2 pts") })

        XCTAssertEqual(home.finishedGroup.value as? String, "Collapsed", "The group should start closed")
        XCTAssertFalse(home.title("First").exists)
        home.finishedGroup.tap()
        XCTAssertTrue(home.title("First").waitForExistence(timeout: HomeApp.timeout))
        XCTAssertEqual(home.finishedGroup.value as? String, "Expanded")
        XCTAssertEqual(home.order(of: ["First", "Second"]), ["Second", "First"], "The latest should be first")
        home.finishedGroup.tap()
        XCTAssertTrue(home.title("First").waitForNonExistence(timeout: HomeApp.timeout))
    }

    func testReopenMovesTaskToBottomOfInProgress() {
        let home = HomeApp()
        home.add("Done early", "Still going")
        home.tap("Start", on: "Done early")
        home.tap("Start", on: "Still going")
        home.finishAndWaitForMove("Done early")
        home.finishedGroup.tap()
        home.tap("Reopen", on: "Done early")
        XCTAssertTrue(home.finishedGroup.waitForNonExistence(timeout: HomeApp.timeout), "Finished should hide when it's empty")
        XCTAssertTrue(home.wait { home.control("Finish", for: "Done early") != nil })
        XCTAssertTrue(
            home.wait { home.order(of: ["Done early", "Still going"]) == ["Still going", "Done early"] },
            "A reopened task should go to the bottom of In progress"
        )
    }
}
