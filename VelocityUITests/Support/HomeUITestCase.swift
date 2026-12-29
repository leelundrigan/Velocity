//
//  HomeUITestCase.swift
//  VelocityUITests
//

import XCTest

/// Base class for the Home UI tests. Each test checks one behavior the way a person would see it. A passing test
/// doesn't accept a story: that stays a decision made on the phone.
///
/// One class per file and area, because Xcode runs whole classes in parallel, each on its own copy of the simulator.
///
/// Not covered, because a UI test can't see them:
/// - Keyboard suggestions: the suggestion bar isn't reliable in the simulator.
/// - Rounded corners while rows move: drawing and animation.
/// - Estimate pips: they have no accessibility value yet (X-02).
/// - The haptic when a drop is rejected.
@MainActor
class HomeUITestCase: XCTestCase {

    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// Keeps a picture of the screen with every failure, so it can be judged without running the test again.
    override func tearDown() async throws {
        // Not `hasSucceeded`: that is still false here for a passing test, because the test hasn't ended yet.
        guard let testRun, testRun.totalFailureCount > 0 else { return }
        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Screen at failure"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
