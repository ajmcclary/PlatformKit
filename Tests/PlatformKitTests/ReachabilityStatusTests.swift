import PlatformKit
import Testing

@Suite("ReachabilityStatus")
struct ReachabilityStatusTests {
    @Test func isReachable_whenReachable_returnsTrue() {
        #expect(ReachabilityStatus.reachable(.wifi).isReachable == true)
        #expect(ReachabilityStatus.reachable(.cellular).isReachable == true)
        #expect(ReachabilityStatus.reachable(.wiredEthernet).isReachable == true)
        #expect(ReachabilityStatus.reachable(.other).isReachable == true)
    }

    @Test func isReachable_whenUnreachable_returnsFalse() {
        #expect(ReachabilityStatus.unreachable.isReachable == false)
    }

    @Test func equatable_sameCase_areEqual() {
        #expect(ReachabilityStatus.reachable(.wifi) == .reachable(.wifi))
        #expect(ReachabilityStatus.unreachable == .unreachable)
    }

    @Test func equatable_differentCase_areNotEqual() {
        #expect(ReachabilityStatus.reachable(.wifi) != .unreachable)
        #expect(ReachabilityStatus.reachable(.wifi) != .reachable(.cellular))
    }

    @Test func connectionType_rawValues_matchExpectedStrings() {
        #expect(ReachabilityStatus.ConnectionType.wifi.rawValue == "wifi")
        #expect(ReachabilityStatus.ConnectionType.cellular.rawValue == "cellular")
        #expect(ReachabilityStatus.ConnectionType.wiredEthernet.rawValue == "wiredEthernet")
        #expect(ReachabilityStatus.ConnectionType.other.rawValue == "other")
    }
}
