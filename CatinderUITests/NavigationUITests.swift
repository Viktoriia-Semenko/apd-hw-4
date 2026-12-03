import XCTest

final class NavigationUITests: XCTestCase {
    @MainActor
    func testDiscoveryIsInitiallySelectedAndTabsCanBeSwitched() {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "loading"
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()

        let discovery = app.buttons["nav.discovery"]
        let favorites = app.buttons["nav.favorites"]

        XCTAssertTrue(discovery.waitForExistence(timeout: 10))
        XCTAssertTrue(favorites.waitForExistence(timeout: 10))
        XCTAssertTrue(discovery.isHittable)
        XCTAssertTrue(favorites.isHittable)
        XCTAssertTrue(discovery.isSelected)
        XCTAssertFalse(favorites.isSelected)

        favorites.tap()
        XCTAssertTrue(favorites.isSelected)
        XCTAssertFalse(discovery.isSelected)
        XCTAssertTrue(discovery.isHittable)

        discovery.tap()
        XCTAssertTrue(discovery.isSelected)
        XCTAssertFalse(favorites.isSelected)
        XCTAssertTrue(favorites.isHittable)
    }
}
