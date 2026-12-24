import Dependencies
import PlatformKit
import Testing

// MARK: - ClipboardClientOverrideTests

/// Uses only the public API, as a consumer's tests would, and never touches the system pasteboard.
@Suite("ClipboardClient override")
struct ClipboardClientOverrideTests {
    @Test("README example records the copied link")
    func copiesLink() async {
        let recorder = CopyRecorder()
        await withDependencies {
            $0.clipboardClient = ClipboardClient { text in
                await recorder.record(text)
            }
        } operation: {
            await ShareLink().copy("https://example.com/café/👩‍💻")
        }
        #expect(await recorder.values == ["https://example.com/café/👩‍💻"])
    }

    @Test("override receives Unicode text unchanged")
    func receivesExactUnicode() async {
        // The first two are equal as `String`s but differ in their Unicode scalars.
        let texts = ["caf\u{E9}", "cafe\u{301}", "👩‍💻🇯🇵", "مرحبا\n\t\u{0}", ""]
        let recorder = CopyRecorder()
        await withDependencies {
            $0.clipboardClient = ClipboardClient { text in
                await recorder.record(text)
            }
        } operation: {
            for text in texts {
                await ShareLink().copy(text)
            }
        }
        // Compare UTF-8 because `String` equality would hide a change of normalization.
        let received = await recorder.values.map { Array($0.utf8) }
        #expect(received == texts.map { Array($0.utf8) })
    }

    @Test("nested override ends with its operation")
    func overrideStaysScoped() async {
        let outer = CopyRecorder()
        let inner = CopyRecorder()
        await withDependencies {
            $0.clipboardClient = ClipboardClient { text in
                await outer.record(text)
            }
        } operation: {
            await ShareLink().copy("before")
            await withDependencies {
                $0.clipboardClient = ClipboardClient { text in
                    await inner.record(text)
                }
            } operation: {
                await ShareLink().copy("内側 🌸")
            }
            await ShareLink().copy("after")
        }
        #expect(await outer.values == ["before", "after"])
        #expect(await inner.values == ["内側 🌸"])
    }
}

// MARK: - ShareLink

private struct ShareLink {
    @Dependency(\.clipboardClient) var clipboard

    func copy(_ link: String) async {
        await clipboard.copy(link)
    }
}

// MARK: - CopyRecorder

private actor CopyRecorder {
    private(set) var values: [String] = []

    func record(_ text: String) {
        values.append(text)
    }
}
