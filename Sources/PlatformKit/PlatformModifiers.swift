import SwiftUI

// MARK: - Cross-Platform View Modifiers

public extension View {
    /// Applies `.navigationBarTitleDisplayMode(.inline)` on iOS and visionOS.
    /// On macOS navigation bars do not exist, so this is a no-op.
    @ViewBuilder
    func platformInlineTitle() -> some View {
        #if os(iOS) || os(visionOS)
            self.navigationBarTitleDisplayMode(.inline)
        #else
            self
        #endif
    }

    /// Applies `.navigationSubtitle(_:)` on macOS.
    /// On iOS and visionOS there is no navigation subtitle slot, so this is a no-op.
    @ViewBuilder
    func platformSubtitle(_ text: String) -> some View {
        #if os(macOS)
            self.navigationSubtitle(text)
        #else
            self
        #endif
    }

    /// Applies `.sensoryFeedback(_:trigger:)` on iOS and visionOS.
    /// macOS exclusion is intentional — Apple Silicon Macs have no haptic actuators
    /// wired to `SensoryFeedback`, so emitting feedback there is a silent no-op at
    /// best and misleading API usage at worst.
    ///
    /// - Note: Requires visionOS 26.0+. Callers targeting earlier visionOS versions
    ///   must wrap usage in `if #available(visionOS 26.0, *)` or use a local
    ///   adaptive wrapper (e.g., `AdaptiveSensoryFeedbackModifier`).
    @available(iOS 17.0, visionOS 26.0, macOS 14.0, watchOS 10.0, *)
    @ViewBuilder
    func platformSensoryFeedback<T: Equatable>(_ feedback: SensoryFeedback, trigger: T) -> some View {
        #if os(iOS) || os(visionOS)
            self.sensoryFeedback(feedback, trigger: trigger)
        #else
            self
        #endif
    }
}
