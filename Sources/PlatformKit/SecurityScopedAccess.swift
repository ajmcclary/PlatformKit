import Foundation

/// Executes an async operation with security-scoped access to a URL.
///
/// Calls `startAccessingSecurityScopedResource()` before the operation
/// and guarantees `stopAccessingSecurityScopedResource()` is called
/// afterward via `defer`, even if the operation throws.
///
/// ```swift
/// let data = await withSecurityScopedAccess(to: bookmarkURL) {
///     try Data(contentsOf: bookmarkURL)
/// }
/// ```
///
/// - Parameters:
///   - url: The security-scoped URL to access.
///   - operation: The async throwing operation to perform while access is granted.
/// - Returns: The result of the operation.
public func withSecurityScopedAccess<T>(
    to url: URL,
    _ operation: @Sendable () async throws -> T
) async rethrows -> T {
    let accessing = url.startAccessingSecurityScopedResource()
    defer {
        if accessing {
            url.stopAccessingSecurityScopedResource()
        }
    }
    return try await operation()
}
