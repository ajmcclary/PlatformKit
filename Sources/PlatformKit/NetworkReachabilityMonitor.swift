import Network

/// Returns an AsyncStream of reachability status changes.
/// Each call creates an independent NWPathMonitor instance.
/// The monitor is cancelled automatically when the stream's task is cancelled.
public nonisolated func observeReachability() -> AsyncStream<ReachabilityStatus> {
    AsyncStream { continuation in
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "platform-kit.reachability")

        monitor.pathUpdateHandler = { path in
            let status: ReachabilityStatus = if path.status == .satisfied {
                .reachable(path.connectionType)
            } else {
                .unreachable
            }
            continuation.yield(status)
        }

        continuation.onTermination = { _ in
            monitor.cancel()
        }

        monitor.start(queue: queue)
    }
}

private extension NWPath {
    var connectionType: ReachabilityStatus.ConnectionType {
        if usesInterfaceType(.wifi) {
            .wifi
        } else if usesInterfaceType(.cellular) {
            .cellular
        } else if usesInterfaceType(.wiredEthernet) {
            .wiredEthernet
        } else {
            .other
        }
    }
}
