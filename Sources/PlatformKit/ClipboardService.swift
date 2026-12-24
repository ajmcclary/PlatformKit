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
/// `UIPasteboard` on iOS/visionOS) behind a single static method. tvOS has no
/// system pasteboard, so there the method compiles but does nothing.
///
/// Calls always reach the real pasteboard, in tests too. Use ``ClipboardClient``
/// where a test or preview needs to replace the copy.
///
/// ```swift
/// ClipboardService.copy("Hello, World!")
/// ```
public enum ClipboardService {
    /// Copy text to the system clipboard, replacing its current contents.
    ///
    /// The method does not report failure. On tvOS it does nothing, so hide copy
    /// controls there instead of confirming a copy that did not happen.
    ///
    /// - Parameter text: The text to copy. An empty string also replaces the
    ///   current contents.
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
