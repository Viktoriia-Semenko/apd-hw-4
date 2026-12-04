import XCTest

final class FavoritesFlowUITests: XCTestCase {
    @MainActor
    func testEmptyFavoritesAndRemovingLastCat() {
        let app = launch()
        let empty = app.staticTexts["favorites.empty"]
        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(empty.waitForExistence(timeout: 10))

        app.buttons["nav.discovery"].tap()
        waitForCat("milo", in: app)
        app.buttons["cat.favorite"].tap()
        app.buttons["nav.favorites"].tap()

        let milo = favorite("milo", in: app)
        XCTAssertTrue(milo.waitForExistence(timeout: 10))
        XCTAssertEqual(milo.value as? String, "milo")
        XCTAssertFalse(empty.exists)

        let remove = app.buttons["favorite.remove.milo"]
        XCTAssertTrue(remove.waitForExistence(timeout: 10))
        XCTAssertTrue(remove.isHittable)
        remove.tap()
        XCTAssertTrue(empty.waitForExistence(timeout: 10))
        XCTAssertFalse(milo.exists)
    }

    @MainActor
    func testFavoritesPreserveOrderPreventDuplicatesAndAppendAfterReadding() {
        let app = launch()
        let save = app.buttons["cat.favorite"]
        waitForCat("milo", in: app)
        save.tap()
        save.tap()

        app.buttons["cat.next"].tap()
        waitForCat("luna", in: app)
        save.tap()
        app.buttons["nav.favorites"].tap()

        let milo = favorite("milo", in: app)
        let luna = favorite("luna", in: app)
        XCTAssertTrue(milo.waitForExistence(timeout: 10))
        XCTAssertTrue(luna.waitForExistence(timeout: 10))
        XCTAssertEqual(milo.value as? String, "milo")
        XCTAssertEqual(luna.value as? String, "luna")
        XCTAssertEqual(app.staticTexts.matching(identifier: "favorite.milo").count, 1)
        XCTAssertLessThan(milo.frame.minY, luna.frame.minY)

        app.buttons["favorite.remove.milo"].tap()
        XCTAssertFalse(milo.exists)
        XCTAssertTrue(luna.exists)

        app.buttons["nav.discovery"].tap()
        XCTAssertEqual(app.staticTexts["cat.name"].value as? String, "luna")
        app.buttons["cat.next"].tap()
        waitForCat("leo", in: app)
        app.buttons["cat.next"].tap()
        waitForCat("milo", in: app)
        save.tap()
        app.buttons["nav.favorites"].tap()

        XCTAssertTrue(milo.waitForExistence(timeout: 10))
        XCTAssertTrue(luna.exists)
        XCTAssertLessThan(luna.frame.minY, milo.frame.minY)
        XCTAssertEqual(app.staticTexts.matching(identifier: "favorite.milo").count, 1)
    }

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "success"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()
        return app
    }

    @MainActor
    private func favorite(_ id: String, in app: XCUIApplication) -> XCUIElement {
        app.staticTexts["favorite.\(id)"]
    }

    @MainActor
    private func waitForCat(_ id: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let name = app.staticTexts["cat.name"]
        let predicate = NSPredicate(format: "exists == true AND value == %@", id)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: name)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 10), .completed, "Expected cat \(id)", file: file, line: line)
    }
}
