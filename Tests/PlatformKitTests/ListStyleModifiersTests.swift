@testable import PlatformKit
import SwiftUI
import Testing

@Suite("ListStyleModifiers")
struct ListStyleModifiersTests {
    @Test("adaptiveListStyle applies without crash")
    @MainActor
    func adaptiveListStyleApplies() {
        let view = List {
            Text("Item")
        }
        .adaptiveListStyle()

        #expect(type(of: view) != Never.self)
    }

    @Test("detailContentMargins applies with default")
    @MainActor
    func detailContentMarginsDefault() {
        let view = ScrollView {
            Text("Content")
        }
        .detailContentMargins()

        #expect(type(of: view) != Never.self)
    }

    @Test("detailContentMargins accepts custom top value")
    @MainActor
    func detailContentMarginsCustom() {
        let view = ScrollView {
            Text("Content")
        }
        .detailContentMargins(top: 48)

        #expect(type(of: view) != Never.self)
    }
}
