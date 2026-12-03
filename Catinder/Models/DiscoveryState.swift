enum DiscoveryState: Equatable {
    case loading
    case loaded(Cat)
    case error
}
