import Foundation
@testable import PlatformKit
import Testing

@Suite("SecurityScopedAccess")
struct SecurityScopedAccessTests {
    @Test("operation result is returned")
    func returnsOperationResult() async {
        let url = URL(fileURLWithPath: "/tmp/test-security-scoped")
        let result = await withSecurityScopedAccess(to: url) {
            42
        }
        #expect(result == 42)
    }

    @Test("operation errors are propagated")
    func propagatesErrors() async {
        struct TestError: Error {}
        let url = URL(fileURLWithPath: "/tmp/test-security-scoped")

        await #expect(throws: TestError.self) {
            try await withSecurityScopedAccess(to: url) {
                throw TestError()
            }
        }
    }

    @Test("async operations are supported")
    func supportsAsyncOperations() async {
        let url = URL(fileURLWithPath: "/tmp/test-security-scoped")
        let result = await withSecurityScopedAccess(to: url) {
            await Task.yield()
            return "async result"
        }
        #expect(result == "async result")
    }
}
