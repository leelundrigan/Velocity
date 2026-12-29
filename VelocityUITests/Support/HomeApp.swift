//
//  HomeApp.swift
//  VelocityUITests
//

import XCTest

/// Drives Home the way a person does: everything is set up by tapping and typing, in an empty in-memory store.
/// Shared by the Home tests, so each test reads as the behavior it checks.
@MainActor
struct HomeApp {
    let app = XCUIApplication()

    /// How long to wait for something that should appear by itself.
    static let timeout: TimeInterval = 5
    /// Longer than `Tokens.Motion.finishMoveDelay` (2.5 s) plus the move, for "it moved by itself" checks.
    static let moveTimeout: TimeInterval = 10

    /// Launches with an empty store. `textSize` is a `UIContentSizeCategory` raw value.
    init(textSize: String? = nil) {
        app.launchArguments = ["-uiTesting"]
        if let textSize {
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", textSize]
        }
        app.launch()
    }

    // MARK: Elements

    var addButton: XCUIElement { app.buttons["Add task"] }
    var doneButton: XCUIElement { app.buttons["doneEditingButton"] }
    var titleField: XCUIElement { app.textFields["taskTitleField"] }
    var keyboard: XCUIElement { app.keyboards.firstMatch }
    var list: XCUIElement { app.collectionViews.firstMatch }
    var inProgressHeader: XCUIElement { app.staticTexts["In progress"] }
    var nextHeader: XCUIElement { app.staticTexts["This week"] }
    /// The card that opens and closes the Finished group.
    var finishedGroup: XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Finished'")).firstMatch
    }

    func title(_ title: String) -> XCUIElement { app.staticTexts[title] }

    /// The Start pill, circle or check in the same row as `title`.
    func control(_ label: String, for title: String) -> XCUIElement? {
        guard self.title(title).exists else { return nil }
        let row = self.title(title).frame
        return app.buttons.matching(identifier: label).allElementsBoundByIndex.first {
            $0.frame.minY < row.maxY && $0.frame.maxY > row.minY
        }
    }

    /// The titles from top to bottom, as shown on screen.
    func order(of titles: [String]) -> [String] {
        titles.filter { title($0).exists }.sorted { title($0).frame.minY < title($1).frame.minY }
    }

    // MARK: Actions

    /// Taps ⊕ and waits for the new row to be ready for typing.
    func startAdding(file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(addButton.waitForExistence(timeout: Self.timeout), "⊕ didn't appear", file: file, line: line)
        addButton.tap()
        XCTAssertTrue(titleField.waitForExistence(timeout: Self.timeout), "The new row's field didn't appear", file: file, line: line)
        XCTAssertTrue(keyboard.waitForExistence(timeout: Self.timeout), "The keyboard didn't appear", file: file, line: line)
    }

    /// Adds tasks one after another with Return, then taps Done.
    func add(_ titles: String..., file: StaticString = #filePath, line: UInt = #line) {
        add(titles, file: file, line: line)
    }

    func add(_ titles: [String], file: StaticString = #filePath, line: UInt = #line) {
        startAdding(file: file, line: line)
        for (index, title) in titles.enumerated() {
            if index > 0 {
                pressReturn(file: file, line: line)
            }
            focusedField.typeText(title)
        }
        finishEditing(file: file, line: line)
    }

    /// Fills Home with "Task 1", "Task 2"… for tests that need a list longer than the screen. Pasted, because
    /// typing them takes most of a minute. Leaves the list scrolled to its end.
    func addLongList(_ count: Int, file: StaticString = #filePath, line: UInt = #line) {
        startAdding(file: file, line: line)
        paste((1...count).map { "Task \($0)" }.joined(separator: "\n"), file: file, line: line)
        XCTAssertTrue(
            wait { fieldText(focusedField) == "Task \(count)" },
            "The list wasn't pasted", file: file, line: line
        )
        finishEditingAfterPaste(file: file, line: line)
    }

    /// Pastes into the row being edited, with the field's own Paste menu.
    func paste(_ text: String, file: StaticString = #filePath, line: UInt = #line) {
        UIPasteboard.general.string = text
        focusedField.press(forDuration: 1.2)
        let paste = app.menuItems["Paste"]
        XCTAssertTrue(paste.waitForExistence(timeout: Self.timeout), "The Paste menu didn't appear", file: file, line: line)
        paste.tap()
    }

    /// The field with the keyboard. During a move between rows, both rows briefly have one.
    var focusedField: XCUIElement {
        app.textFields.matching(NSPredicate(format: "hasKeyboardFocus == true")).firstMatch
    }

    /// Presses Return and waits until an empty row has the keyboard.
    func pressReturn(file: StaticString = #filePath, line: UInt = #line) {
        focusedField.typeText("\n")
        XCTAssertTrue(
            wait { titleField.exists && fieldText(focusedField).isEmpty },
            "Return didn't open an empty row", file: file, line: line
        )
    }

    /// A field's text, or "" while it shows its placeholder.
    func fieldText(_ field: XCUIElement) -> String {
        guard field.exists, let value = field.value as? String, value != field.placeholderValue else { return "" }
        return value
    }

    func finishEditing(file: StaticString = #filePath, line: UInt = #line) {
        doneButton.tap()
        XCTAssertTrue(titleField.waitForNonExistence(timeout: Self.timeout), "Editing didn't end", file: file, line: line)
    }

    /// Ends editing after a paste, tapping Done again if needed.
    ///
    /// Known bug (HOME-12): Done often ignores a tap in the first second or so after a paste; the tap never reaches
    /// the button's action. Tests that paste aren't about that, so it shouldn't fail them.
    func finishEditingAfterPaste(file: StaticString = #filePath, line: UInt = #line) {
        for _ in 0..<3 where doneButton.exists {
            doneButton.tap()
            if titleField.waitForNonExistence(timeout: 2) { return }
        }
        XCTAssertFalse(titleField.exists, "Editing didn't end", file: file, line: line)
    }

    /// Scrolls until the first section title shows, then once more to open the large title. Adding tasks leaves a
    /// long list scrolled to its end.
    func scrollToTop(file: StaticString = #filePath, line: UInt = #line) {
        for _ in 0..<6 where !(inProgressHeader.exists && inProgressHeader.isHittable) {
            list.swipeDown()
        }
        list.swipeDown()
        XCTAssertTrue(inProgressHeader.isHittable, "The list didn't scroll to the top", file: file, line: line)
    }

    /// Scrolls to the end: until another swipe no longer moves `lastTitle`.
    func scrollToEnd(lastTitle: String) {
        var previous: CGFloat?
        for _ in 0..<8 {
            list.swipeUp()
            let position = title(lastTitle).exists ? title(lastTitle).frame.minY : nil
            if let position, position == previous { return }
            previous = position
        }
    }

    /// Taps the Start pill, circle or check in a task's row.
    func tap(_ label: String, on title: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(
            wait { control(label, for: title)?.isHittable == true },
            "\"\(title)\" has no \(label) button", file: file, line: line
        )
        control(label, for: title)?.tap()
    }

    /// Finishes a started task and waits for its row to move into Finished.
    func finishAndWaitForMove(_ title: String, file: StaticString = #filePath, line: UInt = #line) {
        tap("Finish", on: title, file: file, line: line)
        XCTAssertTrue(
            finishedGroup.waitForExistence(timeout: Self.moveTimeout),
            "\"\(title)\" didn't move into Finished", file: file, line: line
        )
    }

    /// Drags a row by its title to just above or below another row's title.
    func drag(_ title: String, _ edge: VerticalEdge, _ target: String) {
        let from = self.title(title).coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.5))
        let to = self.title(target)
            .coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.5))
            .withOffset(CGVector(dx: 0, dy: edge == .above ? -30 : 15))
        from.press(forDuration: 1, thenDragTo: to, withVelocity: .slow, thenHoldForDuration: 0.6)
    }

    enum VerticalEdge { case above, below }

    /// Sends the app to the background and brings it back, without relaunching it.
    func leaveAndComeBack() {
        XCUIDevice.shared.press(.home)
        _ = app.wait(for: .runningBackground, timeout: Self.timeout)
        app.activate()
        _ = app.wait(for: .runningForeground, timeout: Self.timeout)
    }

    /// Polls until `condition` is true. For checks that `waitForExistence` can't express.
    func wait(timeout: TimeInterval = HomeApp.timeout, until condition: () -> Bool) -> Bool {
        let deadline = Date.now.addingTimeInterval(timeout)
        while Date.now < deadline {
            if condition() { return true }
            RunLoop.current.run(until: .now.addingTimeInterval(0.1))
        }
        return condition()
    }

    /// Whether `condition` stays true for the whole time.
    func holds(for duration: TimeInterval, _ condition: () -> Bool) -> Bool {
        !wait(timeout: duration) { !condition() }
    }
}
