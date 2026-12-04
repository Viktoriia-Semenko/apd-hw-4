import Foundation

@MainActor
final class FavoritesStore {
    private static let storageKey = "catinder.favorites.v1"
    private let defaults: UserDefaults?
    private(set) var cats: [Cat] = []

    init(defaults: UserDefaults? = nil, reset: Bool = false) {
        self.defaults = defaults
        if reset {
            defaults?.removeObject(forKey: Self.storageKey)
        }
        if let data = defaults?.data(forKey: Self.storageKey),
           let saved = try? JSONDecoder().decode([Cat].self, from: data) {
            cats = saved
        }
    }

    #if compiler(>=6.2)
    nonisolated deinit {}
    #endif

    func add(_ cat: Cat) {
        guard !cats.contains(where: { $0.id == cat.id }) else { return }
        cats.append(cat)
        persist()
    }

    func remove(id: String) {
        guard cats.contains(where: { $0.id == id }) else { return }
        cats.removeAll { $0.id == id }
        persist()
    }

    private func persist() {
        guard let defaults, let data = try? JSONEncoder().encode(cats) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }
}
