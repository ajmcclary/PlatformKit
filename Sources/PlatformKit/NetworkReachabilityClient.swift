import Dependencies

// MARK: - NetworkReachabilityClient

/// Dependency client for observing network reachability changes.
///
/// Wraps ``observeReachability()`` behind a closure-based client so each
/// consumer can inject test or preview values via swift-dependencies.
public nonisolated struct NetworkReachabilityClient: Sendable {
    /// Returns an `AsyncStream` of ``ReachabilityStatus`` values from the system's NWPathMonitor.
    public var observeReachability: @Sendable () -> AsyncStream<ReachabilityStatus>

    /// Creates a network reachability client.
    /// - Parameter observeReachability: A closure that returns a reachability status stream.
    public init(observeReachability: @escaping @Sendable () -> AsyncStream<ReachabilityStatus>) {
        self.observeReachability = observeReachability
    }
}

// MARK: DependencyKey

private nonisolated func _liveObserveReachability() -> AsyncStream<ReachabilityStatus> {
    observeReachability()
}

// MARK: DependencyKey

extension NetworkReachabilityClient: DependencyKey {
    /// Live implementation backed by a real NWPathMonitor.
    public static let liveValue = NetworkReachabilityClient(
        observeReachability: _liveObserveReachability
    )

    /// Test implementation that immediately finishes the stream.
    public static let testValue = NetworkReachabilityClient {
        AsyncStream { continuation in
            continuation.finish()
        }
    }

    /// Preview implementation that emits a single `.reachable(.wifi)` then finishes.
    public static let previewValue = NetworkReachabilityClient {
        AsyncStream { $0.yield(.reachable(.wifi)); $0.finish() }
    }
}

public extension DependencyValues {
    /// The current network reachability client.
    var networkReachability: NetworkReachabilityClient {
        get { self[NetworkReachabilityClient.self] }
        set { self[NetworkReachabilityClient.self] = newValue }
    }
}
