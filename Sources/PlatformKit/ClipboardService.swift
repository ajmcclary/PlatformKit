import Foundation
#if os(iOS) || os(visionOS)
    import UIKit
#elseif os(macOS)
    import AppKit
#endif

// MARK: - ClipboardService

/// Centralized clipboard service for copying text to the system clipboard.
///
/// Wraps platform-specific clipboard APIs (`NSPasteboard` on macOS,
/// `UIPasteboard` on iOS/visionOS) behind a single static method.
///
/// ```swift
/// ClipboardService.copy("Hello, World!")
/// ```
public enum ClipboardService {
    /// Copy text to the system clipboard.
    /// - Parameter text: The text to copy.
    @MainActor
    public static func copy(_ text: String) {
        #if os(iOS) || os(visionOS)
            UIPasteboard.general.string = text
        #elseif os(macOS)
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
        #endif
    }
}
