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
    
    @MainActor
    func testNewUserHomeScreen() throws {
        // UI tests must launch the application that they test.
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()

        XCTAssertEqual(app.staticTexts["Current"].label, "Current")
        XCTAssertEqual(app.staticTexts["Week of Nov 22 – 28"].label, "Week of Nov 22 – 28")
        XCTAssertEqual(app.staticTexts["Let's get moving"].label, "Let's get moving")
        XCTAssertEqual(app.staticTexts["Add what's on your plate, then start the first thing you'll do."].label, "Add what's on your plate, then start the first thing you'll do.")
    }
    
    @MainActor
    func testAddTaskToHomeScreen() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()

        let addTaskButton = app.buttons["Add task"]
        XCTAssertTrue(addTaskButton.waitForExistence(timeout: 5))
        addTaskButton.tap()
        
        let textField = app.textFields["taskTitleField"]
        textField.typeText("Newest task")
        
        XCTAssertTrue(textField.waitForExistence(timeout: 5),
                      "Text field did not appear")
        
        XCTAssertEqual(textField.value as! String, "Newest task")
    }
}
