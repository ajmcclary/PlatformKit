import Dependencies
import Testing
#if os(macOS)
    import AppKit
#elseif os(iOS) || os(visionOS)
    import UIKit
#endif

@testable import PlatformKit

// MARK: - ClipboardClientTests

@Suite("ClipboardClient")
struct ClipboardClientTests {
    @Test("previewValue is a no-op")
    func previewValueNoOp() async {
        await ClipboardClient.previewValue.copy("ignored")
    }

    @Test("liveValue copies to system pasteboard")
    @MainActor
    func liveValueCopies() async {
        let clipboard = ClipboardRestoration()
        defer { clipboard.restore(ifTextMatches: "clipboard-client-live") }
        await ClipboardClient.liveValue.copy("clipboard-client-live")

        #if os(macOS)
            let pasted = NSPasteboard.general.string(forType: .string)
            #expect(pasted == "clipboard-client-live")
        #elseif os(iOS) || os(visionOS)
            let pasted = UIPasteboard.general.string
            #expect(pasted == "clipboard-client-live")
        #endif
    }

    @Test("clipboardClient resolves via DependencyValues")
    func resolvesViaDependencyValues() async {
        let recorder = CopyRecorder()
        await withDependencies {
            $0.clipboardClient = ClipboardClient { text in
                await recorder.record(text)
            }
        } operation: {
            @Dependency(\.clipboardClient) var clipboard
            await clipboard.copy("hello")
            await clipboard.copy("world")
        }
        let captured = await recorder.values
        #expect(captured == ["hello", "world"])
    }
}

// MARK: - CopyRecorder

private actor CopyRecorder {
    private(set) var values: [String] = []

    func record(_ text: String) {
        values.append(text)
    }
}
