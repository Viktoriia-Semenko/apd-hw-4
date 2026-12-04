import XCTest

final class AccessibilityContractUITests: XCTestCase {
    @MainActor
    func testLeoAccessibilityAndFavoriteStateAfterRemoval() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "success"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()

        let discovery = app.buttons["nav.discovery"]
        let favorites = app.buttons["nav.favorites"]
        let next = app.buttons["cat.next"]
        let save = app.buttons["cat.favorite"]
        let name = app.staticTexts["cat.name"]

        waitForValue("milo", on: name)
        XCTAssertTrue(discovery.isSelected)
        XCTAssertTrue(discovery.isHittable)
        XCTAssertTrue(favorites.isHittable)
        XCTAssertTrue(next.isHittable)
        XCTAssertTrue(save.isHittable)
        XCTAssertTrue(app.images["cat.image"].exists)

        for id in ["luna", "leo"] {
            tapWhenReady(app.buttons["cat.next"])
            waitForValue(id, on: app.staticTexts["cat.name"])
        }
        XCTAssertTrue(app.images["cat.image"].exists)
        XCTAssertTrue(save.isHittable)
        waitForValue("Not saved", on: save)
        tapWhenReady(save)
        waitForValue("Saved", on: save)

        tapWhenReady(favorites)
        let leo = app.staticTexts["favorite.leo"]
        let remove = app.buttons["favorite.remove.leo"]
        waitForValue("leo", on: leo)
        XCTAssertTrue(remove.waitForExistence(timeout: 10))
        XCTAssertTrue(remove.isHittable)
        XCTAssertFalse(app.staticTexts["favorites.empty"].exists)
        tapWhenReady(remove)
        XCTAssertTrue(app.staticTexts["favorites.empty"].waitForExistence(timeout: 10))
        XCTAssertFalse(leo.exists)

        tapWhenReady(discovery)
        waitForValue("leo", on: name)
        XCTAssertTrue(save.isHittable)
        waitForValue("Not saved", on: save)
    }

    @MainActor
    private func tapWhenReady(
        _ element: XCUIElement,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), file: file, line: line)
        XCTAssertTrue(element.isHittable, file: file, line: line)
        XCTAssertTrue(element.isEnabled, file: file, line: line)
        element.tap()
    }

    @MainActor
    private func waitForValue(
        _ value: String,
        on element: XCUIElement,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let predicate = NSPredicate(format: "exists == true AND value == %@", value)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        let result = XCTWaiter.wait(for: [expectation], timeout: 10)
        if result != .completed {
            let actual = element.exists ? String(describing: element.value) : "element missing"
            XCTFail(
                "Expected accessibility value \(value); actual: \(actual)",
                file: file,
                line: line
            )
        }
    }
}
