import Testing
#if os(macOS)
    import AppKit
#elseif os(iOS) || os(visionOS)
    import UIKit
#endif

@testable import PlatformKit

// MARK: - ClipboardServiceTests

@Suite("ClipboardService")
struct ClipboardServiceTests {
    @Test("copy sets clipboard string")
    @MainActor
    func copyText() {
        let clipboard = ClipboardRestoration()
        defer { clipboard.restore(ifTextMatches: "test string") }
        // ClipboardService is a stateless enum — verify it can be called without error
        ClipboardService.copy("test string")

        #if os(macOS)
            let result = NSPasteboard.general.string(forType: .string)
            #expect(result == "test string")
        #elseif os(iOS) || os(visionOS)
            let result = UIPasteboard.general.string
            #expect(result == "test string")
        #endif
    }

    @Test("copy overwrites previous clipboard contents")
    @MainActor
    func copyOverwrites() {
        let clipboard = ClipboardRestoration()
        defer { clipboard.restore(ifTextMatches: "second") }
        ClipboardService.copy("first")
        ClipboardService.copy("second")

        #if os(macOS)
            let result = NSPasteboard.general.string(forType: .string)
            #expect(result == "second")
        #elseif os(iOS) || os(visionOS)
            let result = UIPasteboard.general.string
            #expect(result == "second")
        #endif
    }

    @Test("copy handles empty string")
    @MainActor
    func copyEmptyString() {
        let clipboard = ClipboardRestoration()
        defer { clipboard.restore(ifTextMatches: "") }
        ClipboardService.copy("")

        #if os(macOS)
            let result = NSPasteboard.general.string(forType: .string)
            #expect(result?.isEmpty == true)
        #elseif os(iOS) || os(visionOS)
            let result = UIPasteboard.general.string
            #expect(result?.isEmpty == true)
        #endif
    }
}
