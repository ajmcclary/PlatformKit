# Changelog

All notable changes to PlatformKit are documented in this file.

## [Unreleased]

- The `PlatformKit` target names `IssueReporting` as a dependency and imports it. `ClipboardClient.testValue`
  calls `unimplemented`, which that module defines; with only the re-export through `Dependencies`, a build that
  links the product dynamically (an Xcode test build of an app that uses it) failed with an undefined symbol.

## [1.0.1] - 2026-12-12

Documentation only.

- The README's sheet example passes the dismissal behaviour to `standardSheetPresentation(_:escapeDismissal:)`
  instead of chaining `escapeDismissable(_:)` after it, which installed a second Escape handler.

## [1.0.0] - 2026-12-12

First release.

- `ClipboardClient` and `ClipboardService`.
- `NetworkReachabilityClient` and `observeReachability()`.
- `withSecurityScopedAccess(to:_:)`.
- Sheet presentation, list style and platform modifiers for SwiftUI.
- `LoadingPhase` and `KeychainError`.
