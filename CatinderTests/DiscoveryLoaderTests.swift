import XCTest
@testable import Catinder

final class DiscoveryLoaderTests: XCTestCase {
    @MainActor
    func testRequestsCycleThroughFixtureCats() async throws {
        let loader = DiscoveryLoader(service: FixtureCatService())
        var states: [DiscoveryState] = []

        for index in [0, 1, 2, 0] {
            states.removeAll()
            let task = try XCTUnwrap(loader.request { states.append($0) })
            XCTAssertEqual(states, [.loading])
            await task.value
            XCTAssertEqual(states, [.loading, .loaded(FixtureCatService.cats[index])])
            XCTAssertFalse(loader.isLoading)
        }
    }

    @MainActor
    func testOverlappingRequestIsRejected() async throws {
        let loader = DiscoveryLoader(service: FixtureCatService())
        var states: [DiscoveryState] = []

        let first = try XCTUnwrap(loader.request { states.append($0) })
        XCTAssertTrue(loader.isLoading)
        XCTAssertNil(loader.request { _ in XCTFail("Overlapping request was accepted") })
        await first.value
        XCTAssertEqual(states, [.loading, .loaded(FixtureCatService.cats[0])])
        XCTAssertFalse(loader.isLoading)

        states.removeAll()
        let next = try XCTUnwrap(loader.request { states.append($0) })
        await next.value
        XCTAssertEqual(states, [.loading, .loaded(FixtureCatService.cats[1])])
    }

    @MainActor
    func testFailureAllowsRetryOnSameService() async throws {
        let loader = DiscoveryLoader(service: FixtureCatService(failFirst: true))
        var states: [DiscoveryState] = []

        let first = try XCTUnwrap(loader.request { states.append($0) })
        await first.value
        XCTAssertEqual(states, [.loading, .error])
        XCTAssertFalse(loader.isLoading)

        states.removeAll()
        let retry = try XCTUnwrap(loader.request { states.append($0) })
        await retry.value
        XCTAssertEqual(states, [.loading, .loaded(FixtureCatService.cats[0])])
        XCTAssertFalse(loader.isLoading)
    }
}
