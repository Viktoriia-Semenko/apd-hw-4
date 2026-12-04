import XCTest

final class BreedFilteringUITests: XCTestCase {
    @MainActor
    func testFilteredSequencesAndFavoritesRemainIndependent() {
        continueAfterFailure = false
        let app = launch()
        waitForCat("milo", in: app)
        waitForSelection("all", in: app)
        tap(app.buttons["cat.favorite"])

        choose("tabby", in: app)
        waitForCat("milo", in: app)
        tap(app.buttons["cat.next"])
        waitForCat("leo", in: app)
        tap(app.buttons["cat.favorite"])
        tap(app.buttons["cat.next"])
        waitForCat("milo", in: app)

        choose("siamese", in: app)
        waitForCat("luna", in: app)
        tap(app.buttons["cat.next"])
        waitForCat("luna", in: app)
        tap(app.buttons["cat.favorite"])
        choose("tabby", in: app)
        waitForCat("leo", in: app)
        choose("all", in: app)
        waitForCat("luna", in: app)

        tap(app.buttons["nav.favorites"])
        let milo = app.staticTexts["favorite.milo"]
        let leo = app.staticTexts["favorite.leo"]
        let luna = app.staticTexts["favorite.luna"]
        waitForValue("milo", on: milo)
        waitForValue("leo", on: leo)
        waitForValue("luna", on: luna)
        XCTAssertLessThan(milo.frame.minY, leo.frame.minY)
        XCTAssertLessThan(leo.frame.minY, luna.frame.minY)
        tap(app.buttons["favorite.remove.leo"])
        XCTAssertFalse(leo.exists)
        XCTAssertTrue(milo.exists)
        XCTAssertTrue(luna.exists)
        tap(app.buttons["nav.discovery"])
        waitForSelection("all", in: app)
        waitForCat("luna", in: app)
    }

    @MainActor
    func testSelectionSurvivesRelaunchRetryUsesFilterAndResetRestoresAll() {
        continueAfterFailure = false
        let app = launch()
        waitForCat("milo", in: app)
        choose("siamese", in: app)
        waitForCat("luna", in: app)
        tap(app.buttons["cat.favorite"])
        app.terminate()

        app.launchEnvironment.removeValue(forKey: "CATINDER_RESET")
        app.launch()
        waitForSelection("siamese", in: app)
        waitForCat("luna", in: app)
        waitForValue("Saved", on: app.buttons["cat.favorite"])
        app.terminate()

        app.launchEnvironment["CATINDER_SCENARIO"] = "fail-first"
        app.launch()
        waitForSelection("siamese", in: app)
        XCTAssertTrue(app.staticTexts["cat.error"].waitForExistence(timeout: 10))
        tap(app.buttons["cat.retry"])
        waitForCat("luna", in: app)
        app.terminate()

        app.launchEnvironment["CATINDER_SCENARIO"] = "success"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()
        waitForSelection("all", in: app)
        waitForCat("milo", in: app)
        tap(app.buttons["nav.favorites"])
        XCTAssertTrue(app.staticTexts["favorites.empty"].waitForExistence(timeout: 10))
        app.terminate()
    }

    @MainActor
    func testPendingRequestDisablesFiltersButPreservesNavigation() {
        continueAfterFailure = false
        let app = launch(scenario: "loading")
        XCTAssertTrue(app.descendants(matching: .any)["cat.loading"].waitForExistence(timeout: 10))
        waitForSelection("all", in: app)
        for id in ["all", "tabby", "siamese"] {
            let button = app.buttons["breed.\(id)"]
            XCTAssertTrue(button.exists)
            XCTAssertFalse(button.isEnabled)
        }
        XCTAssertTrue(app.buttons["nav.favorites"].isHittable)
        tap(app.buttons["nav.favorites"])
        tap(app.buttons["nav.discovery"])
    }

    @MainActor
    private func launch(scenario: String = "success") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = scenario
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()
        return app
    }

    @MainActor
    private func choose(_ filter: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        tap(app.buttons["breed.\(filter)"], file: file, line: line)
        waitForValue(filter, on: app.staticTexts["breed.selection"], file: file, line: line)
    }

    @MainActor
    private func waitForSelection(_ filter: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        waitForValue(filter, on: app.staticTexts["breed.selection"], file: file, line: line)
    }

    @MainActor
    private func waitForCat(_ id: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        waitForValue(id, on: app.staticTexts["cat.name"], file: file, line: line)
        XCTAssertTrue(app.images["cat.image"].exists, file: file, line: line)
    }

    @MainActor
    private func tap(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), "Missing button", file: file, line: line)
        let ready = NSPredicate(format: "exists == true AND enabled == true AND hittable == true")
        let expectation = XCTNSPredicateExpectation(predicate: ready, object: element)
        let result = XCTWaiter.wait(for: [expectation], timeout: 10)
        guard result == .completed else {
            XCTFail("Button \(element.identifier) not ready: enabled=\(element.isEnabled), hittable=\(element.isHittable), frame=\(element.frame)", file: file, line: line)
            return
        }
        element.tap()
    }

    @MainActor
    private func waitForValue(_ value: String, on element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        let predicate = NSPredicate(format: "exists == true AND value == %@", value)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        let result = XCTWaiter.wait(for: [expectation], timeout: 10)
        if result != .completed {
            let actual = element.exists ? String(describing: element.value) : "element missing"
            XCTFail("Expected \(value); actual: \(actual)", file: file, line: line)
        }
    }
}
