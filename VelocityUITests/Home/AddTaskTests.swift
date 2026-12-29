//
//  AddTaskTests.swift
//  VelocityUITests
//

import XCTest

/// Add tasks, one at a time.
@MainActor
final class AddTaskTests: HomeUITestCase {

    func testAddButtonSitsInTheWindowCorner() {
        let home = HomeApp()
        XCTAssertTrue(home.addButton.waitForExistence(timeout: HomeApp.timeout))
        let window = home.app.windows.firstMatch.frame
        let button = home.addButton.frame
        // From the window's edges, not the safe area (SPEC §9.3).
        XCTAssertEqual(button.width, 48, accuracy: 0.5)
        XCTAssertEqual(button.height, 48, accuracy: 0.5)
        XCTAssertEqual(window.maxX - button.maxX, 28, accuracy: 0.5)
        XCTAssertEqual(window.maxY - button.maxY, 28, accuracy: 0.5)
    }

    func testAddButtonStaysInPlaceWhileScrolling() {
        let home = HomeApp(taskCount: 12)
        XCTAssertTrue(home.addButton.waitForExistence(timeout: HomeApp.timeout))
        let corner = home.addButton.frame

        // Check that the list really moved, or the button staying put proves nothing.
        let before = home.title("Task 1").frame.minY
        home.list.swipeUp()
        XCTAssertTrue(
            home.wait { !home.title("Task 1").exists || home.title("Task 1").frame.minY < before - 50 },
            "The list should scroll"
        )
        XCTAssertEqual(home.addButton.frame, corner)
        XCTAssertTrue(home.addButton.isHittable)
    }

    func testAddButtonKeepsItsSizeAtLargestTextSize() {
        let home = HomeApp()
        XCTAssertTrue(home.addButton.waitForExistence(timeout: HomeApp.timeout))
        let frame = home.addButton.frame
        let titleHeight = home.app.staticTexts["Current"].firstMatch.frame.height
        home.app.terminate()

        let largeText = HomeApp(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
        XCTAssertTrue(largeText.addButton.waitForExistence(timeout: HomeApp.timeout))
        XCTAssertGreaterThan(
            largeText.app.staticTexts["Current"].firstMatch.frame.height, titleHeight,
            "The large text size should be on"
        )
        XCTAssertEqual(largeText.addButton.frame, frame)
    }

    func testAddButtonDoesNotCoverLastTask() {
        let home = HomeApp(taskCount: 12)
        XCTAssertTrue(home.addButton.waitForExistence(timeout: HomeApp.timeout))
        home.scrollToEnd(lastTitle: "Task 12")
        XCTAssertLessThanOrEqual(
            home.title("Task 12").frame.maxY, home.addButton.frame.minY,
            "The last task should stop above ⊕ at the end of the list"
        )
    }

    /// Works with the on-screen keyboard and with a hardware one, where ⊕ is what covers the bottom.
    func testEditedRowStaysVisible() {
        let home = HomeApp(taskCount: 14)
        home.startAdding()
        assertRowIsClear(home, "after ⊕")

        home.focusedField.typeText("Book a dentist appointment, ask about the night guard and move the cleaning")
        assertRowIsClear(home, "after the title wrapped")

        home.list.swipeDown()
        XCTAssertGreaterThan(rowBottom(home), bottomLimit(home), "The list should have scrolled away from the row")
        XCTAssertTrue(home.holds(for: 2) { rowBottom(home) > bottomLimit(home) }, "The list shouldn't scroll back by itself")
        home.focusedField.typeText("s")
        assertRowIsClear(home, "after typing again")
    }

    /// At a very large text size, a long title is taller than the space above the keyboard. Editing its beginning
    /// shouldn't scroll to its end, away from the cursor.
    func testTypingEarlierInVeryTallTitleDoesNotScroll() {
        let home = HomeApp(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
        home.startAdding()
        home.focusedField.typeText("Book a dentist appointment, ask about the night guard and move the cleaning to next month")
        let atEnd = home.focusedField.frame
        XCTAssertTrue(home.holds(for: 1) { home.focusedField.exists })

        // Scroll up to the beginning of the title and put the cursor there.
        for _ in 0..<4 where home.focusedField.frame.minY < 150 { home.list.swipeDown(velocity: .slow) }
        let start = home.focusedField.frame
        XCTAssertGreaterThan(start.minY, atEnd.minY + 100, "The list should have scrolled to the beginning of the title")
        home.focusedField.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: 60, dy: 40)).tap()
        let before = home.focusedField.frame.minY

        home.focusedField.typeText("x")
        XCTAssertFalse(home.fieldText(home.focusedField).hasSuffix("x"), "The cursor should be in the beginning of the title")
        XCTAssertTrue(
            home.holds(for: 2) { abs(home.focusedField.frame.minY - before) < 60 },
            "The list jumped from \(before) to \(home.focusedField.frame.minY)"
        )
    }

    /// The bottom of the row being edited: the size dots and the row's padding take 29 pt below the title.
    private func rowBottom(_ home: HomeApp) -> CGFloat {
        home.focusedField.frame.maxY + 29
    }

    /// The lowest the row may reach: 12 pt above the keyboard or ⊕ (SPEC §9.4).
    private func bottomLimit(_ home: HomeApp) -> CGFloat {
        // The keyboard's frame leaves out its suggestion bar, which is about 45 pt tall.
        min(home.keyboard.frame.minY - 45, home.addButton.frame.minY) - 12
    }

    private func assertRowIsClear(_ home: HomeApp, _ moment: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(
            home.wait { home.focusedField.exists && rowBottom(home) <= bottomLimit(home) + 1 },
            "The row should be clear \(moment): it ends at \(rowBottom(home)), the limit is \(bottomLimit(home))",
            file: file, line: line
        )
    }

    func testTappingTitleEditsTask() {
        let home = HomeApp()
        home.add("Call Mom")
        home.title("Call Mom").tap()
        XCTAssertTrue(home.titleField.waitForExistence(timeout: HomeApp.timeout))
        home.titleField.typeText(" tonight")
        home.finishEditing()
        XCTAssertTrue(home.title("Call Mom tonight").waitForExistence(timeout: HomeApp.timeout))
        XCTAssertFalse(home.title("Call Mom").exists)
    }

    func testBlankTaskIsDiscarded() {
        for text in ["", "   "] {
            let home = HomeApp()
            home.startAdding()
            if !text.isEmpty { home.titleField.typeText(text) }
            home.finishEditing()
            XCTAssertTrue(
                home.title("Let's get moving").waitForExistence(timeout: HomeApp.timeout),
                "A task titled \"\(text)\" should be discarded"
            )
            home.app.terminate()
        }
    }
}
