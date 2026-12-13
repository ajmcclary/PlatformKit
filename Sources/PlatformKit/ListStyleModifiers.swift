import SwiftUI

// MARK: - Adaptive List Style

public extension View {
    /// Applies platform-adaptive list styling:
    /// - visionOS: `.sidebar` for spatial interface
    /// - macOS: `.inset` with no top margin
    /// - iPad: `.sidebar` with compact section spacing
    /// - iPhone: `.insetGrouped` per HIG recommendations
    @ViewBuilder
    func adaptiveListStyle() -> some View {
        #if os(visionOS)
            self.listStyle(.sidebar)
        #elseif os(macOS)
            self.listStyle(.inset)
                .contentMargins(.top, 0, for: .scrollContent)
        #elseif os(iOS)
            AdaptiveListStyleView { self }
        #else
            self.listStyle(.plain)
        #endif
    }
}

#if os(iOS)
    private struct AdaptiveListStyleView<Content: View>: View {
        @Environment(\.horizontalSizeClass) private var horizontalSizeClass
        @ViewBuilder let content: () -> Content

        var body: some View {
            if horizontalSizeClass == .compact {
                content()
                    .listStyle(.insetGrouped)
                    .listSectionSpacing(.compact)
            } else {
                content()
                    .listStyle(.sidebar)
                    .listSectionSpacing(.compact)
            }
        }
    }
#endif

// MARK: - Detail Content Margins

public extension View {
    /// Adds top content margin on macOS so detail ScrollView content
    /// starts below the Liquid Glass toolbar instead of behind it.
    ///
    /// - Parameter top: The top margin in points. Defaults to `32`.
    @ViewBuilder
    func detailContentMargins(top: CGFloat = 32) -> some View {
        #if os(macOS)
            self.contentMargins(.top, top, for: .scrollContent)
        #else
            self
        #endif
    }
}
