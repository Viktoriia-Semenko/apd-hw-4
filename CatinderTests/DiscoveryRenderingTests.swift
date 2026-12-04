import XCTest
import UIKit
@testable import Catinder

final class DiscoveryRenderingTests: XCTestCase {
    @MainActor
    func testLoadingHidesCatAndDisablesActions() async throws {
        let controller = DiscoveryViewController(
            service: RenderingOnlyCatService(),
            favoritesStore: FavoritesStore(),
            automaticallyLoads: false
        )
        controller.loadViewIfNeeded()

        let indicator = try XCTUnwrap(element("cat.loading", in: controller.view) as? UIActivityIndicatorView)
        let image = try XCTUnwrap(element("cat.image", in: controller.view) as? UIImageView)
        let name = try XCTUnwrap(element("cat.name", in: controller.view) as? UILabel)
        let next = try XCTUnwrap(element("cat.next", in: controller.view) as? UIButton)
        let favorite = try XCTUnwrap(element("cat.favorite", in: controller.view) as? UIButton)
        let retry = try XCTUnwrap(element("cat.retry", in: controller.view) as? UIButton)
        let error = try XCTUnwrap(element("cat.error", in: controller.view) as? UILabel)

        controller.render(.loaded(FixtureCatService.cats[0]))
        controller.render(.loading)

        XCTAssertTrue(indicator.isAnimating)
        XCTAssertFalse(indicator.isHidden)
        XCTAssertTrue(image.isHidden)
        XCTAssertNil(image.image)
        XCTAssertTrue(name.isHidden)
        XCTAssertNil(name.accessibilityValue)
        XCTAssertTrue(error.isHidden)
        for button in [next, favorite, retry] {
            XCTAssertTrue(button.isHidden)
            XCTAssertFalse(button.isEnabled)
        }
    }

    @MainActor
    func testLoadedRendersFixtureAndAccessibilityValue() async throws {
        let controller = DiscoveryViewController(
            service: RenderingOnlyCatService(),
            favoritesStore: FavoritesStore(),
            automaticallyLoads: false
        )
        controller.loadViewIfNeeded()
        let cat = FixtureCatService.cats[1]
        controller.render(.loaded(cat))

        let indicator = try XCTUnwrap(element("cat.loading", in: controller.view) as? UIActivityIndicatorView)
        let image = try XCTUnwrap(element("cat.image", in: controller.view) as? UIImageView)
        let name = try XCTUnwrap(element("cat.name", in: controller.view) as? UILabel)
        let next = try XCTUnwrap(element("cat.next", in: controller.view) as? UIButton)
        let favorite = try XCTUnwrap(element("cat.favorite", in: controller.view) as? UIButton)
        let retry = try XCTUnwrap(element("cat.retry", in: controller.view) as? UIButton)
        let error = try XCTUnwrap(element("cat.error", in: controller.view) as? UILabel)

        XCTAssertFalse(indicator.isAnimating)
        XCTAssertTrue(indicator.isHidden)
        XCTAssertFalse(image.isHidden)
        XCTAssertNotNil(image.image)
        XCTAssertFalse(name.isHidden)
        XCTAssertEqual(name.text, cat.id.capitalized)
        XCTAssertEqual(name.accessibilityValue, cat.id)
        XCTAssertTrue(error.isHidden)
        XCTAssertTrue(retry.isHidden)
        XCTAssertFalse(retry.isEnabled)
        for button in [next, favorite] {
            XCTAssertFalse(button.isHidden)
            XCTAssertTrue(button.isEnabled)
        }
    }

    @MainActor
    func testErrorShowsOnlyRetryActionAndClearsPreviousCat() async throws {
        let controller = DiscoveryViewController(
            service: RenderingOnlyCatService(),
            favoritesStore: FavoritesStore(),
            automaticallyLoads: false
        )
        controller.loadViewIfNeeded()
        controller.render(.loaded(FixtureCatService.cats[0]))
        controller.render(.error)

        let indicator = try XCTUnwrap(element("cat.loading", in: controller.view) as? UIActivityIndicatorView)
        let image = try XCTUnwrap(element("cat.image", in: controller.view) as? UIImageView)
        let name = try XCTUnwrap(element("cat.name", in: controller.view) as? UILabel)
        let next = try XCTUnwrap(element("cat.next", in: controller.view) as? UIButton)
        let favorite = try XCTUnwrap(element("cat.favorite", in: controller.view) as? UIButton)
        let retry = try XCTUnwrap(element("cat.retry", in: controller.view) as? UIButton)
        let error = try XCTUnwrap(element("cat.error", in: controller.view) as? UILabel)

        XCTAssertFalse(indicator.isAnimating)
        XCTAssertTrue(indicator.isHidden)
        XCTAssertTrue(image.isHidden)
        XCTAssertTrue(name.isHidden)
        XCTAssertNil(name.accessibilityValue)
        XCTAssertFalse(error.isHidden)
        XCTAssertFalse(retry.isHidden)
        XCTAssertTrue(retry.isEnabled)
        for button in [next, favorite] {
            XCTAssertTrue(button.isHidden)
            XCTAssertFalse(button.isEnabled)
        }
    }

    @MainActor
    func testFavoriteActionSavesCurrentCatWithoutAdvancingOrDuplicating() async throws {
        let store = FavoritesStore()
        let controller = DiscoveryViewController(
            service: RenderingOnlyCatService(),
            favoritesStore: store,
            automaticallyLoads: false
        )
        controller.loadViewIfNeeded()
        let cat = FixtureCatService.cats[0]
        controller.render(.loaded(cat))

        let favorite = try XCTUnwrap(element("cat.favorite", in: controller.view) as? UIButton)
        favorite.sendActions(for: .touchUpInside)
        favorite.sendActions(for: .touchUpInside)

        XCTAssertEqual(store.cats, [cat])
        XCTAssertEqual(controller.state, .loaded(cat))

        controller.render(.loading)
        favorite.sendActions(for: .touchUpInside)
        XCTAssertEqual(store.cats, [cat])
        XCTAssertEqual(controller.state, .loading)
    }

    @MainActor
    func testFavoriteAppearanceTracksCurrentCatAndSharedStore() async throws {
        let store = FavoritesStore()
        let controller = DiscoveryViewController(
            service: RenderingOnlyCatService(),
            favoritesStore: store,
            automaticallyLoads: false
        )
        controller.loadViewIfNeeded()
        let milo = FixtureCatService.cats[0]
        let luna = FixtureCatService.cats[1]
        let favorite = try XCTUnwrap(element("cat.favorite", in: controller.view) as? UIButton)

        controller.render(.loaded(milo))
        XCTAssertEqual(favorite.configuration?.title, "Favorite")
        XCTAssertEqual(favorite.configuration?.image, UIImage(systemName: "heart"))
        favorite.sendActions(for: .touchUpInside)
        XCTAssertEqual(favorite.configuration?.title, "Favorited")
        XCTAssertEqual(favorite.configuration?.image, UIImage(systemName: "heart.fill"))
        XCTAssertEqual(favorite.configuration?.baseForegroundColor, UIColor.systemRed)
        XCTAssertEqual(favorite.accessibilityValue, "Saved")
        XCTAssertTrue(favorite.isEnabled)
        favorite.sendActions(for: .touchUpInside)
        XCTAssertEqual(store.cats, [milo])

        controller.render(.loaded(luna))
        XCTAssertEqual(favorite.configuration?.title, "Favorite")
        XCTAssertEqual(favorite.configuration?.image, UIImage(systemName: "heart"))
        controller.render(.loaded(milo))
        XCTAssertEqual(favorite.configuration?.title, "Favorited")

        store.remove(id: milo.id)
        controller.beginAppearanceTransition(true, animated: false)
        controller.endAppearanceTransition()
        XCTAssertEqual(favorite.configuration?.title, "Favorite")
        XCTAssertEqual(favorite.configuration?.image, UIImage(systemName: "heart"))
        XCTAssertEqual(favorite.accessibilityValue, "Not saved")
        XCTAssertEqual(controller.state, .loaded(milo))
    }

    @MainActor
    private func element(_ identifier: String, in view: UIView) -> UIView? {
        if view.accessibilityIdentifier == identifier { return view }
        for subview in view.subviews {
            if let match = element(identifier, in: subview) { return match }
        }
        return nil
    }
}

@MainActor
private struct RenderingOnlyCatService: CatService {
    func nextCat(breedID: String?) async throws -> Cat {
        XCTFail("Rendering tests must not request cats")
        throw FixtureFailure.unavailable
    }
}
