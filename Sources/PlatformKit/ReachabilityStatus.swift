/// Network reachability state reported by the system's NWPathMonitor.
public nonisolated enum ReachabilityStatus: Equatable, Sendable {
    case reachable(ConnectionType)
    case unreachable

    public nonisolated enum ConnectionType: String, Sendable {
        case wifi
        case cellular
        case wiredEthernet
        case other
    }

    /// `true` when the status is `.reachable`, regardless of connection type.
    public var isReachable: Bool {
        if case .reachable = self {
            return true
        }
        return false
    }
}
