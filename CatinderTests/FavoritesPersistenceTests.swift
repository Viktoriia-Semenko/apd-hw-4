import Foundation
import XCTest
@testable import Catinder

final class FavoritesPersistenceTests: XCTestCase {
    @MainActor
    func testRestoresCompleteCatsInInsertionOrder() async throws {
        let suite = "CatinderTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let cats = FixtureCatService.cats
        let store = FavoritesStore(defaults: defaults)
        store.add(cats[2])
        store.add(cats[0])
        store.add(cats[2])

        let restored = FavoritesStore(defaults: try XCTUnwrap(UserDefaults(suiteName: suite)))
        XCTAssertEqual(restored.cats, [cats[2], cats[0]])
    }

    @MainActor
    func testRemovalAndReaddingPersistAcrossStoreInstances() async throws {
        let suite = "CatinderTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let cats = FixtureCatService.cats
        let store = FavoritesStore(defaults: defaults)
        store.add(cats[0])
        store.add(cats[1])
        store.remove(id: cats[0].id)

        let restored = FavoritesStore(defaults: defaults)
        XCTAssertEqual(restored.cats, [cats[1]])
        restored.add(cats[0])
        XCTAssertEqual(FavoritesStore(defaults: defaults).cats, [cats[1], cats[0]])
        restored.remove(id: cats[1].id)
        restored.remove(id: cats[0].id)
        XCTAssertTrue(FavoritesStore(defaults: defaults).cats.isEmpty)
    }

    @MainActor
    func testExplicitResetClearsOnlyFavorites() async throws {
        let suite = "CatinderTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = FavoritesStore(defaults: defaults)
        store.add(FixtureCatService.cats[0])
        defaults.set("keep", forKey: "unrelated.setting")
        XCTAssertEqual(FavoritesStore(defaults: defaults).cats.count, 1)

        let resetStore = FavoritesStore(defaults: defaults, reset: true)
        XCTAssertTrue(resetStore.cats.isEmpty)
        XCTAssertTrue(FavoritesStore(defaults: defaults).cats.isEmpty)
        XCTAssertEqual(defaults.string(forKey: "unrelated.setting"), "keep")
        resetStore.add(FixtureCatService.cats[1])
        XCTAssertEqual(FavoritesStore(defaults: defaults).cats, [FixtureCatService.cats[1]])
    }

    @MainActor
    func testDefaultStoreRemainsInMemoryForIsolatedTests() async {
        let store = FavoritesStore()
        store.add(FixtureCatService.cats[0])
        XCTAssertTrue(FavoritesStore().cats.isEmpty)
    }
}
