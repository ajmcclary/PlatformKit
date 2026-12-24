import Dependencies
import Foundation
import IssueReporting

// MARK: - ClipboardClient

/// TCA-controllable wrapper around `ClipboardService` for use inside reducer effects.
///
/// View-side accessibility actions and context menus may continue to call
/// `ClipboardService.copy(_:)` directly; only reducers must route through this client
/// so that tests and previews can override the side effect. Overriding the client does not
/// intercept direct calls to `ClipboardService`.
///
/// Read the client with `@Dependency(\.clipboardClient)`. Which implementation you get depends on
/// the context: ``liveValue`` in a running app, ``previewValue`` in Xcode previews and ``testValue``
/// in tests.
public nonisolated struct ClipboardClient: Sendable {
    /// Copies the given text to the system pasteboard.
    ///
    /// Callable from any actor. It returns no result, so a caller cannot tell whether the text
    /// reached the pasteboard. See ``ClipboardService/copy(_:)`` for what the live client does on
    /// each platform, including tvOS, where it does nothing.
    public var copy: @Sendable (String) async -> Void

    /// Creates a client from a replacement for ``copy``, usually to record text in a test.
    ///
    /// - Parameter copy: Receives the text the caller passed. It is `@Sendable` and is not isolated
    ///   to the main actor, so keep any state it changes in an actor or other synchronized storage.
    public init(copy: @escaping @Sendable (String) async -> Void) {
        self.copy = copy
    }
}

// MARK: DependencyKey

extension ClipboardClient: DependencyKey {
    /// Forwards the text unchanged to ``ClipboardService/copy(_:)`` on the main actor, replacing the
    /// contents of the user's pasteboard.
    public nonisolated static var liveValue: ClipboardClient {
        ClipboardClient { text in await ClipboardService.copy(text) }
    }
}

// MARK: TestDependencyKey

extension ClipboardClient: TestDependencyKey {
    /// Reports a test failure when ``copy`` is called, and leaves the pasteboard alone.
    ///
    /// A test that expects a copy must override `clipboardClient`.
    public nonisolated static var testValue: ClipboardClient {
        ClipboardClient(
            copy: unimplemented("ClipboardClient.copy")
        )
    }

    /// Discards the text, so previews never change the pasteboard.
    public nonisolated static var previewValue: ClipboardClient {
        ClipboardClient { _ in }
    }
}

// MARK: DependencyValues

public extension DependencyValues {
    /// The client that features use to copy text.
    ///
    /// Override it with `withDependencies(_:operation:)` to observe copies without touching the
    /// system pasteboard. The override applies to that operation only.
    var clipboardClient: ClipboardClient {
        get { self[ClipboardClient.self] }
        set { self[ClipboardClient.self] = newValue }
    }
}
