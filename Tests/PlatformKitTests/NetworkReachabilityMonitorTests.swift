import PlatformKit
import Testing

@Suite("NetworkReachabilityMonitor")
struct NetworkReachabilityMonitorTests {
    @Test func observeReachability_emitsInitialStatus() async {
        let stream = observeReachability()
        var iterator = stream.makeAsyncIterator()
        let first = await iterator.next()
        #expect(first != nil)

        if let status = first {
            switch status {
            case let .reachable(connectionType):
                #expect(
                    [
                        ReachabilityStatus.ConnectionType.wifi,
                        .cellular,
                        .wiredEthernet,
                        .other,
                    ].contains(connectionType)
                )
            case .unreachable:
                #expect(!status.isReachable)
            }
        }
    }

    @Test func observeReachability_cancelsMonitorOnTaskCancellation() async {
        let task = Task {
            let stream = observeReachability()
            var iterator = stream.makeAsyncIterator()
            _ = await iterator.next()
        }
        task.cancel()
        await task.value
    }
}
