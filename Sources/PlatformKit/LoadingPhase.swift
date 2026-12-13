import Foundation

public nonisolated enum LoadingPhase: Equatable, Sendable {
    case idle
    case loading
    case loaded
    case error(String)

    public var isLoading: Bool {
        self == .loading
    }

    public var isLoaded: Bool {
        self == .loaded
    }

    public var errorMessage: String? {
        if case let .error(message) = self {
            message
        } else {
            nil
        }
    }
}
