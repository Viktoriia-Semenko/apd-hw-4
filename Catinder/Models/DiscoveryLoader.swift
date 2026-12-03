@MainActor
final class DiscoveryLoader {
    private let service: any CatService
    private(set) var isLoading = false

    init(service: any CatService) {
        self.service = service
    }
    
    #if compiler(>=6.2)
    nonisolated deinit {}
    #endif

    @discardableResult
    func request(
        breedID: String? = nil,
        onStateChange: @escaping @MainActor (DiscoveryState) -> Void
    ) -> Task<Void, Never>? {
        guard !isLoading else { return nil }
        isLoading = true
        onStateChange(.loading)

        return Task { @MainActor in
            defer { isLoading = false }

            do {
                let cat = try await service.nextCat(breedID: breedID)
                onStateChange(.loaded(cat))
            } catch {
                onStateChange(.error)
            }
        }
    }
}
