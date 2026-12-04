@MainActor
final class FavoritesStore {
    private(set) var cats: [Cat] = []

    #if compiler(>=6.2)
    nonisolated deinit {}
    #endif

    func add(_ cat: Cat) {
        guard !cats.contains(where: { $0.id == cat.id }) else { return }
        cats.append(cat)
    }

    func remove(id: String) {
        cats.removeAll { $0.id == id }
    }
}
