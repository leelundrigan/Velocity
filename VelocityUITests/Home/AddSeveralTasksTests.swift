//
//  AddSeveralTasksTests.swift
//  VelocityUITests
//

import XCTest

/// Add tasks, several in a row.
@MainActor
final class AddSeveralTasksTests: HomeUITestCase {

    func testReturnAddsTaskBelow() {
        let home = HomeApp()
        home.add("First", "Last")

        // In the middle of the list: the new row goes directly below, and the title stays whole.
        home.title("First").tap()
        XCTAssertTrue(home.titleField.waitForExistence(timeout: HomeApp.timeout))
        home.pressReturn()
        home.focusedField.typeText("Middle")
        home.pressReturn()

        // Return on a blank row ends adding.
        home.focusedField.typeText("\n")
        XCTAssertTrue(home.titleField.waitForNonExistence(timeout: HomeApp.timeout), "Return on a blank row should end adding")
        XCTAssertTrue(home.keyboard.waitForNonExistence(timeout: HomeApp.timeout))
        XCTAssertEqual(home.order(of: ["First", "Middle", "Last"]), ["First", "Middle", "Last"])
        XCTAssertEqual(home.app.buttons.matching(identifier: "Start").count, 3, "No blank task should be left")
    }

    func testPastingListCreatesTaskPerLine() {
        let home = HomeApp(clipboard: "Milk\n\nEggs\n   \nBread\n")
        home.startAdding()
        home.paste()
        XCTAssertTrue(
            home.wait { home.fieldText(home.focusedField) == "Bread" },
            "The last pasted task should have the keyboard"
        )
        home.finishEditingAfterPaste()
        XCTAssertTrue(home.title("Bread").waitForExistence(timeout: HomeApp.timeout))
        XCTAssertEqual(home.order(of: ["Bread", "Eggs", "Milk"]), ["Milk", "Eggs", "Bread"])
        XCTAssertEqual(home.app.buttons.matching(identifier: "Start").count, 3, "Blank lines should be skipped")
    }

    func testDoneEndsEditing() {
        let home = HomeApp()
        XCTAssertTrue(home.addButton.waitForExistence(timeout: HomeApp.timeout))
        XCTAssertFalse(home.doneButton.exists, "Done should show only while editing")
        home.startAdding()
        XCTAssertTrue(home.doneButton.waitForExistence(timeout: HomeApp.timeout))
        home.titleField.typeText("Call Mom")
        home.doneButton.tap()
        XCTAssertTrue(home.doneButton.waitForNonExistence(timeout: HomeApp.timeout))
        XCTAssertTrue(home.keyboard.waitForNonExistence(timeout: HomeApp.timeout))
        XCTAssertTrue(home.title("Call Mom").exists)
    }

    func testNewTaskOpensAboveKeyboard() throws {
        // From the top of a long list, the new row starts far below the screen.
        let home = HomeApp(taskCount: 14)
        XCTAssertTrue(home.addButton.waitForExistence(timeout: HomeApp.timeout))
        home.addButton.tap()
        XCTAssertTrue(home.keyboard.waitForExistence(timeout: HomeApp.timeout))
        // With a hardware keyboard connected, the on-screen one stays below the screen and this would always pass.
        try XCTSkipUnless(
            home.wait { home.keyboard.frame.minY < home.app.windows.firstMatch.frame.maxY },
            "Needs the on-screen keyboard. In the Simulator, turn off I/O > Keyboard > Connect Hardware Keyboard."
        )
        XCTAssertTrue(
            home.wait { home.focusedField.exists && home.focusedField.frame.maxY <= home.keyboard.frame.minY },
            "⊕ opened the new row out of sight"
        )
        // Now the row being edited is just above the keyboard.
        for number in 15...17 {
            home.focusedField.typeText("Task \(number)")
            home.pressReturn()
            XCTAssertTrue(
                home.wait { home.focusedField.exists && home.focusedField.frame.maxY <= home.keyboard.frame.minY },
                "The row after task \(number) opened behind the keyboard"
            )
        }
    }

    func testTaskAddedAfterBlankOneGoesToBottom() {
        let home = HomeApp()
        // Return after a title saves the new blank row along with it. Return on that row then deletes it, and the
        // delete isn't saved yet when ⊕ is tapped. That's what used to send the next task to the top.
        home.startAdding()
        home.focusedField.typeText("First")
        home.pressReturn()
        home.focusedField.typeText("Second")
        home.pressReturn()
        home.focusedField.typeText("\n")
        home.addButton.tap()                    // right away, before autosave
        XCTAssertTrue(home.wait { home.focusedField.exists && home.fieldText(home.focusedField).isEmpty })
        home.focusedField.typeText("Third")
        home.finishEditing()
        XCTAssertTrue(home.title("Third").waitForExistence(timeout: HomeApp.timeout))
        XCTAssertEqual(home.order(of: ["First", "Second", "Third"]), ["First", "Second", "Third"])
    }
}
