import Foundation

/// Errors raised by Keychain operations.
///
/// One error type for every Keychain wrapper an app has, so callers handle a
/// single surface. A wrapper that only reports raw `OSStatus` values uses
/// `.unexpectedStatus`.
public nonisolated enum KeychainError: Error, LocalizedError, Sendable {
    case itemNotFound
    case duplicateItem
    case unexpectedStatus(OSStatus)
    case invalidData
    case encodingFailed

    public var errorDescription: String? {
        switch self {
        case .itemNotFound:
            "Item not found in Keychain"
        case .duplicateItem:
            "Item already exists in Keychain"
        case let .unexpectedStatus(status):
            "Keychain error: \(status)"
        case .invalidData:
            "Invalid data format"
        case .encodingFailed:
            "Failed to encode data"
        }
    }
}
