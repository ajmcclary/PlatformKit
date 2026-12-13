# PlatformKit

Cross-platform SwiftUI and system helpers, written once so that an app for several Apple platforms does not
repeat the same `#if os(...)` blocks in every feature.

- **`ClipboardClient`** copies text to the system pasteboard. It is a
  [swift-dependencies](https://github.com/pointfreeco/swift-dependencies) client, so a test replaces it.
  `ClipboardService.copy(_:)` is the same call without the dependency.
- **`NetworkReachabilityClient`** and **`observeReachability()`** give an `AsyncStream<ReachabilityStatus>` of the
  network path: reachable or not, and over which kind of connection.
- **`withSecurityScopedAccess(to:_:)`** runs an operation with access to a security-scoped URL and always gives the
  access back.
- **`standardSheetPresentation(_:)`**, **`escapeDismissable(_:)`** and **`confirmationSheet`** give sheets the same
  detents, Escape-key behaviour and confirmation layout everywhere.
- **`adaptiveListStyle()`**, **`detailContentMargins(top:)`** and the platform modifiers pick the right list style and
  margins per platform.
- **`LoadingPhase`** is an idle, loading, loaded or error state for a screen, and **`KeychainError`** is one error
  type for Keychain wrappers.

## Requirements

- Swift 6.3+ (Swift 6 language mode)
- macOS 15+, iOS 18+, visionOS 2+, tvOS 26+

## Installation

```swift
dependencies: [
    .package(url: "https://github.com/ajmcclary/PlatformKit.git", from: "1.0.0"),
],
targets: [
    .target(
        name: "MyFeature",
        dependencies: [
            .product(name: "PlatformKit", package: "PlatformKit"),
        ]
    ),
]
```

## Usage

```swift
import Dependencies
import PlatformKit

struct ShareLink {
    @Dependency(\.clipboardClient) var clipboard

    func copy(_ link: String) async {
        await clipboard.copy(link)
    }
}
```

In a test, replace the client and record what was copied:

```swift
await withDependencies {
    $0.clipboardClient = ClipboardClient { text in
        await recorder.record(text)
    }
} operation: {
    await ShareLink().copy("https://example.com")
}
```

Sheets:

```swift
.sheet(isPresented: $isEditing) {
    EditorView()
        .standardSheetPresentation(
            .form,
            escapeDismissal: .conditional(
                canDismiss: { !isDirty },
                onAttemptDismiss: { showAlert = true }
            )
        )
}
```

`standardSheetPresentation` installs the Escape handler itself, so pass the
dismissal behaviour to it. Use `escapeDismissable(_:)` on its own only for a
view that does not also use `standardSheetPresentation`.

## Testing

```bash
swift test
```

## License

MIT. See [LICENSE](LICENSE).
