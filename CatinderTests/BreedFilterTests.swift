import Foundation
import XCTest
@testable import Catinder

final class BreedFilterTests: XCTestCase {
    @MainActor
    func testFilterMapsToFixtureArguments() async {
        XCTAssertEqual(BreedFilter.allCases, [.all, .tabby, .siamese])
        XCTAssertNil(BreedFilter.all.breedID)
        XCTAssertEqual(BreedFilter.tabby.breedID, "tabby")
        XCTAssertEqual(BreedFilter.siamese.breedID, "siamese")
    }

    @MainActor
    func testSelectionPersistsAndResetRestoresAll() async throws {
        let suite = "CatinderBreedTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("keep", forKey: "unrelated")
        var store = BreedFilterStore(defaults: defaults)
        XCTAssertEqual(store.selection, .all)
        store.select(.tabby)
        XCTAssertEqual(BreedFilterStore(defaults: defaults).selection, .tabby)
        store.select(.siamese)
        XCTAssertEqual(BreedFilterStore(defaults: defaults).selection, .siamese)
        XCTAssertEqual(BreedFilterStore(defaults: defaults, reset: true).selection, .all)
        XCTAssertEqual(BreedFilterStore(defaults: defaults).selection, .all)
        XCTAssertEqual(defaults.string(forKey: "unrelated"), "keep")
        XCTAssertEqual(BreedFilterStore().selection, .all)
    }

    @MainActor
    func testLoaderPreservesIndependentFixtureSequences() async throws {
        let loader = DiscoveryLoader(service: FixtureCatService())
        let sequence: [(BreedFilter, String)] = [
            (.all, "milo"), (.tabby, "milo"), (.tabby, "leo"),
            (.siamese, "luna"), (.siamese, "luna"), (.tabby, "milo"),
            (.all, "luna"), (.all, "leo")
        ]
        for (filter, expectedID) in sequence {
            var states: [DiscoveryState] = []
            let task = try XCTUnwrap(loader.request(breedID: filter.breedID) { states.append($0) })
            await task.value
            let expected = try XCTUnwrap(FixtureCatService.cats.first { $0.id == expectedID })
            XCTAssertEqual(states, [.loading, .loaded(expected)])
        }
    }
}
