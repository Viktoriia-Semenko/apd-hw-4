import Foundation

enum BreedFilter: String, CaseIterable {
    case all
    case tabby
    case siamese

    var title: String { rawValue.capitalized }
    var breedID: String? { self == .all ? nil : rawValue }
}

struct BreedFilterStore {
    private static let storageKey = "catinder.breed.v1"
    private let defaults: UserDefaults?
    private(set) var selection: BreedFilter = .all

    init(defaults: UserDefaults? = nil, reset: Bool = false) {
        self.defaults = defaults
        if reset {
            defaults?.removeObject(forKey: Self.storageKey)
        }
        if let rawValue = defaults?.string(forKey: Self.storageKey),
           let filter = BreedFilter(rawValue: rawValue) {
            selection = filter
        }
    }

    mutating func select(_ filter: BreedFilter) {
        selection = filter
        defaults?.set(filter.rawValue, forKey: Self.storageKey)
    }
}
