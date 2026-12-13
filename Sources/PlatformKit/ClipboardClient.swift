import Dependencies
import Foundation
import IssueReporting

// MARK: - ClipboardClient

/// TCA-controllable wrapper around `ClipboardService` for use inside reducer effects.
///
/// View-side accessibility actions and context menus may continue to call
/// `ClipboardService.copy(_:)` directly; only reducers must route through this client
/// so that tests and previews can override the side effect.
public nonisolated struct ClipboardClient: Sendable {
    /// Copies the given text to the system pasteboard.
    public var copy: @Sendable (String) async -> Void

    public init(copy: @escaping @Sendable (String) async -> Void) {
        self.copy = copy
    }
}

// MARK: DependencyKey

extension ClipboardClient: DependencyKey {
    public nonisolated static var liveValue: ClipboardClient {
        ClipboardClient { text in await ClipboardService.copy(text) }
    }
}

// MARK: TestDependencyKey

extension ClipboardClient: TestDependencyKey {
    public nonisolated static var testValue: ClipboardClient {
        ClipboardClient(
            copy: unimplemented("ClipboardClient.copy")
        )
    }

    public nonisolated static var previewValue: ClipboardClient {
        ClipboardClient { _ in }
    }
}

// MARK: DependencyValues

public extension DependencyValues {
    var clipboardClient: ClipboardClient {
        get { self[ClipboardClient.self] }
        set { self[ClipboardClient.self] = newValue }
    }
}
