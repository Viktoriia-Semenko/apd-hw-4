import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let scenario = ProcessInfo.processInfo.environment["CATINDER_SCENARIO"]
        let service = FixtureCatService(failFirst: scenario == "fail-first")
        let reset = ProcessInfo.processInfo.environment["CATINDER_RESET"] == "1"
        let favoritesStore = FavoritesStore(
            defaults: .standard,
            reset: reset
        )
        let discoveryViewController = DiscoveryViewController(
            service: service,
            favoritesStore: favoritesStore,
            breedFilterStore: BreedFilterStore(defaults: .standard, reset: reset)
        )
        discoveryViewController.tabBarItem = UITabBarItem(
            title: "Discovery",
            image: UIImage(systemName: "magnifyingglass"),
            tag: 0
        )
        discoveryViewController.tabBarItem.accessibilityIdentifier = "nav.discovery"

        let favoritesViewController = FavoritesViewController(store: favoritesStore)
        favoritesViewController.tabBarItem = UITabBarItem(
            title: "Favorites",
            image: UIImage(systemName: "heart"),
            tag: 1
        )
        favoritesViewController.tabBarItem.accessibilityIdentifier = "nav.favorites"

        let tabBarController = UITabBarController()
        tabBarController.setViewControllers(
            [discoveryViewController, favoritesViewController],
            animated: false
        )
        tabBarController.selectedIndex = 0

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = tabBarController
        self.window = window
        window.makeKeyAndVisible()
    }
}
