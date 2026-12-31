//
//  EstimateMenuTests.swift
//  Velocity
//
//  Created by Lee Lundrigan on 12/31/26.
//
import XCTest

@MainActor
final class EstimateMenuTests: HomeUITestCase {
    func testPickingASizeUpdatesTheTask() {
        let home = HomeApp()
        home.add("First")
        home.tap("Start", on: "First")
        let dots = home.app.buttons["Change Estimate"]
        XCTAssertEqual(dots.value as? String, "Quick, 1 point")

        dots.tap()
        home.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Long'")).firstMatch.tap()
        XCTAssertTrue(home.app.staticTexts["1 task · 4 pts"].waitForExistence(timeout: HomeApp.timeout))
        XCTAssertEqual(dots.value as? String, "Long, 4 points")
    }
}
