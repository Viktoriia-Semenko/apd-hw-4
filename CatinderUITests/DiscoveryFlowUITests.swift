import XCTest

final class DiscoveryFlowUITests: XCTestCase {
    @MainActor
    func testNextCyclesAndNavigationPreservesCurrentCat() {
        let app = launch(scenario: "success")
        let name = app.staticTexts["cat.name"]
        let next = app.buttons["cat.next"]

        waitForCat("milo", in: app)
        XCTAssertTrue(app.images["cat.image"].exists)

        for id in ["luna", "leo", "milo"] {
            XCTAssertTrue(next.waitForExistence(timeout: 10))
            XCTAssertTrue(next.isHittable)
            next.tap()
            waitForCat(id, in: app)
        }

        app.buttons["nav.favorites"].tap()
        app.buttons["nav.discovery"].tap()
        XCTAssertTrue(name.exists)
        XCTAssertEqual(name.value as? String, "milo")
    }

    @MainActor
    func testFailFirstShowsErrorAndRetryLoadsMilo() {
        let app = launch(scenario: "fail-first")
        let error = app.staticTexts["cat.error"]
        let retry = app.buttons["cat.retry"]

        XCTAssertTrue(error.waitForExistence(timeout: 10))
        XCTAssertTrue(retry.isHittable)
        XCTAssertFalse(app.staticTexts["cat.name"].exists)
        XCTAssertFalse(app.buttons["cat.next"].isHittable)
        XCTAssertFalse(app.buttons["cat.favorite"].isHittable)
        retry.tap()
        waitForCat("milo", in: app)
        XCTAssertFalse(error.exists)
        XCTAssertFalse(retry.isHittable)
    }

    @MainActor
    func testPendingRequestHidesContentAndAllowsNavigation() {
        let app = launch(scenario: "loading")
        let loading = app.descendants(matching: .any).matching(identifier: "cat.loading").firstMatch

        XCTAssertTrue(loading.waitForExistence(timeout: 10))
        XCTAssertFalse(app.images["cat.image"].exists)
        XCTAssertFalse(app.staticTexts["cat.name"].exists)
        for identifier in ["cat.next", "cat.favorite", "cat.retry"] {
            XCTAssertFalse(app.buttons[identifier].isHittable)
        }

        let favorites = app.buttons["nav.favorites"]
        let discovery = app.buttons["nav.discovery"]
        XCTAssertTrue(favorites.isHittable)
        favorites.tap()
        XCTAssertTrue(discovery.isHittable)
        discovery.tap()
        XCTAssertTrue(discovery.isSelected)
    }

    @MainActor
    private func launch(scenario: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = scenario
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()
        return app
    }

    @MainActor
    private func waitForCat(_ id: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let name = app.staticTexts["cat.name"]
        let predicate = NSPredicate(format: "exists == true AND value == %@", id)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: name)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 10), .completed, "Expected cat \(id)", file: file, line: line)
    }
}
