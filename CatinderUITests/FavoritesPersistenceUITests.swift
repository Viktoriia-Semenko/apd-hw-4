import XCTest

final class FavoritesPersistenceUITests: XCTestCase {
    @MainActor
    func testFavoritesSurviveRelaunchRemovalPersistsAndResetClears() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "success"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()

        waitForCat("milo", in: app)
        app.buttons["cat.favorite"].tap()
        app.buttons["cat.next"].tap()
        waitForCat("luna", in: app)
        app.buttons["cat.favorite"].tap()
        app.terminate()

        app.launchEnvironment.removeValue(forKey: "CATINDER_RESET")
        app.launch()
        app.buttons["nav.favorites"].tap()
        let milo = app.staticTexts["favorite.milo"]
        let luna = app.staticTexts["favorite.luna"]
        XCTAssertTrue(milo.waitForExistence(timeout: 10))
        XCTAssertTrue(luna.waitForExistence(timeout: 10))
        XCTAssertEqual(milo.value as? String, "milo")
        XCTAssertEqual(luna.value as? String, "luna")
        XCTAssertLessThan(milo.frame.minY, luna.frame.minY)
        app.buttons["favorite.remove.milo"].tap()
        XCTAssertFalse(milo.exists)
        app.terminate()

        app.launch()
        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(luna.waitForExistence(timeout: 10))
        XCTAssertFalse(milo.exists)
        XCTAssertEqual(luna.value as? String, "luna")
        app.terminate()

        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()
        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(app.staticTexts["favorites.empty"].waitForExistence(timeout: 10))
        XCTAssertFalse(milo.exists)
        XCTAssertFalse(luna.exists)
        app.terminate()
    }

    @MainActor
    private func waitForCat(_ id: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let name = app.staticTexts["cat.name"]
        let predicate = NSPredicate(format: "exists == true AND value == %@", id)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: name)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 10), .completed, "Expected cat \(id)", file: file, line: line)
    }
}
