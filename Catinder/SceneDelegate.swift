import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let discoveryViewController = DiscoveryViewController()
        discoveryViewController.tabBarItem = UITabBarItem(
            title: "Discovery",
            image: UIImage(systemName: "magnifyingglass"),
            tag: 0
        )
        discoveryViewController.tabBarItem.accessibilityIdentifier = "nav.discovery"

        let favoritesViewController = FavoritesViewController()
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
