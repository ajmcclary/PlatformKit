#if os(macOS)
    import AppKit
#elseif os(iOS) || os(visionOS)
    import UIKit
#endif

// MARK: - ClipboardRestoration

/// Keep live clipboard integration tests from leaving fixture text in the user's clipboard.
@MainActor
final class ClipboardRestoration {
    #if os(macOS)
        private let items: [NSPasteboardItem] = (NSPasteboard.general.pasteboardItems ?? []).map { original in
            let copy = NSPasteboardItem()
            for type in original.types {
                if let data = original.data(forType: type) {
                    copy.setData(data, forType: type)
                }
            }
            return copy
        }
    #elseif os(iOS) || os(visionOS)
        private let items = UIPasteboard.general.items
    #endif

    func restore(ifTextMatches fixture: String) {
        #if os(macOS)
            guard NSPasteboard.general.string(forType: .string) == fixture else {
                return
            }
            NSPasteboard.general.clearContents()
            NSPasteboard.general.writeObjects(items)
        #elseif os(iOS) || os(visionOS)
            guard UIPasteboard.general.string == fixture else {
                return
            }
            UIPasteboard.general.items = items
        #endif
    }
}
