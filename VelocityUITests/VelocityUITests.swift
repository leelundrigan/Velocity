//
//  VelocityUITests.swift
//  VelocityUITests
//
//  Created by Lee Lundrigan on 11/24/26.
//

import XCTest

final class VelocityUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
    
    /// Launches the app with an empty in-memory store.
    @MainActor
    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        return app
    }

    /// Taps ⊕ and returns the new row's title field once it's ready for typing.
    @MainActor
    private func addTask(in app: XCUIApplication) -> XCUIElement {
        let addTaskButton = app.buttons["Add task"]
        XCTAssertTrue(addTaskButton.waitForExistence(timeout: 5), "⊕ didn't appear")
        addTaskButton.tap()

        let textField = app.textFields["taskTitleField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 5), "New row's field didn't appear")
        return textField
    }
    
    @MainActor
    func testNewUserHomeScreen() throws {
        let app = launchApp()
        XCTAssertTrue(app.staticTexts["Current"].waitForExistence(timeout: 5), "Should see Current title")
        XCTAssertTrue(app.staticTexts["Week of Nov 22 – 28"].waitForExistence(timeout: 5), "Should see date range")
        XCTAssertTrue(app.staticTexts["Let's get moving"].waitForExistence(timeout: 5), "List should be empty")
        XCTAssertTrue(app.staticTexts["Add what's on your plate, then start the first thing you'll do."].waitForExistence(timeout: 5), "List should be empty")
    }
    
    @MainActor
    func testAddTaskToHomeScreen() throws {
        let app = launchApp()
        let textField = addTask(in: app)
        textField.typeText("Newest task")
        XCTAssertEqual(textField.value as? String, "Newest task")
    }
    
    @MainActor
    func testDoneKeepsTitledTask() throws {
        let app = launchApp()
        let textField = addTask(in: app)
        textField.typeText("Newest task")
        
        let doneEditingButton = app.buttons["doneEditingButton"]
        XCTAssertTrue(doneEditingButton.waitForExistence(timeout: 5), "Done editing button should appear")
        doneEditingButton.tap()

        XCTAssertTrue(doneEditingButton.waitForNonExistence(timeout: 5), "Done editing button should not be visible")
        
        XCTAssertTrue(textField.waitForNonExistence(timeout: 5), "Row should leave editing")
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 5), "Keyboard should be dismissed")
        
        XCTAssertTrue(app.staticTexts["Newest task"].waitForExistence(timeout: 5), "Titled task should be kept")
    }
    
    @MainActor
    func testDoneDiscardsBlankTask() throws {
        let app = launchApp()
        let textField = addTask(in: app)

        let doneButton = app.buttons["doneEditingButton"]
        XCTAssertTrue(doneButton.waitForExistence(timeout: 5), "Done should appear while editing")
        doneButton.tap()

        XCTAssertTrue(doneButton.waitForNonExistence(timeout: 5), "Done should be removed when editing ends")
        XCTAssertTrue(textField.waitForNonExistence(timeout: 5), "Blank row should be discarded")
        XCTAssertTrue(app.staticTexts["Let's get moving"].waitForExistence(timeout: 5), "List should be empty again")
    }
}
