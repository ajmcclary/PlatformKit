import Dependencies
import PlatformKit
import Testing

@Suite("NetworkReachabilityClient")
struct NetworkReachabilityClientTests {
    @Test("testValue returns finished stream")
    func valueReturnsFinishedStream() async {
        let client = NetworkReachabilityClient.testValue
        var values: [ReachabilityStatus] = []
        for await status in client.observeReachability() {
            values.append(status)
        }
        #expect(values.isEmpty)
    }

    @Test("previewValue yields reachable wifi then finishes")
    func previewValueYieldsWifiThenFinishes() async {
        let client = NetworkReachabilityClient.previewValue
        var values: [ReachabilityStatus] = []
        for await status in client.observeReachability() {
            values.append(status)
        }
        #expect(values == [.reachable(.wifi)])
    }
}
