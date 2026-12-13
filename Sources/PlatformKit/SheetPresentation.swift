// MARK: - Sheet Presentation
//
// One sheet presentation system for every screen of an app.
// Usage:
//   .standardSheetPresentation(.form)
//   .standardSheetPresentation(.viewer)
//   .standardSheetPresentation(
//       .form,
//       escapeDismissal: .conditional(canDismiss: { !isDirty }, onAttemptDismiss: { showAlert = true })
//   )
//   .escapeDismissable(.disabled)   // only on a view that does not use standardSheetPresentation

import SwiftUI

// MARK: - SheetDismissalBehavior

/// Defines how a sheet responds to the Escape key.
///
/// Following Apple HIG, sheets should support keyboard dismissal where appropriate.
/// | Behavior | When to Use |
/// |----------|-------------|
/// | `.immediate` | Viewers, pickers, simple confirmations (default) |
/// | `.conditional` | Editors with unsaved changes, forms with validation |
/// | `.disabled` | Terminal (where Escape sends ESC byte to container) |
public nonisolated enum SheetDismissalBehavior: Sendable {
    /// Dismiss immediately on Escape (default for viewers/pickers)
    case immediate

    /// Check condition first; if cannot dismiss, call the handler
    /// - Parameters:
    ///   - canDismiss: Returns true if sheet can be dismissed
    ///   - onAttemptDismiss: Called when dismiss is blocked (e.g., show confirmation)
    case conditional(canDismiss: @MainActor @Sendable () -> Bool, onAttemptDismiss: @MainActor @Sendable () -> Void)

    /// Escape does not dismiss (e.g., Terminal where ESC is meaningful)
    case disabled
}

// MARK: - Escape Dismissable Modifier

#if os(macOS) || os(iOS) || os(visionOS)

    /// View modifier that handles Escape key dismissal.
    /// Uses a hidden button with keyboard shortcut to capture Escape even when TextFields are focused.
    struct EscapeDismissableModifier: ViewModifier {
        let behavior: SheetDismissalBehavior

        @Environment(\.dismiss) private var dismiss

        func body(content: Content) -> some View {
            content
                .background {
                    // Hidden button that captures Escape key via keyboard shortcut
                    // This works even when a TextField has focus
                    if case .disabled = behavior {
                        EmptyView()
                    } else {
                        Button("") {
                            handleEscape()
                        }
                        .keyboardShortcut(.escape, modifiers: [])
                        .opacity(0)
                        .frame(width: 0, height: 0)
                        .allowsHitTesting(false)
                    }
                }
        }

        private func handleEscape() {
            switch behavior {
            case .immediate:
                dismiss()

            case let .conditional(canDismiss, onAttemptDismiss):
                if canDismiss() {
                    dismiss()
                } else {
                    onAttemptDismiss()
                }

            case .disabled:
                break
            }
        }
    }

#else

    /// No-op modifier for platforms without keyboard support.
    struct EscapeDismissableModifier: ViewModifier {
        let behavior: SheetDismissalBehavior

        func body(content: Content) -> some View {
            content
        }
    }

#endif

public extension View {
    /// Adds Escape key dismissal handling to a sheet.
    ///
    /// - Parameter behavior: How the sheet responds to Escape. Defaults to `.immediate`.
    func escapeDismissable(_ behavior: SheetDismissalBehavior = .immediate) -> some View {
        modifier(EscapeDismissableModifier(behavior: behavior))
    }
}

// MARK: - SheetType

/// Defines the type of sheet content to determine appropriate detent policy.
///
/// Detent Policy:
/// | Sheet Type | Detents | Rationale |
/// |------------|---------|-----------|
/// | Read-only viewers | `.medium, .large` | Flexible viewing |
/// | Forms/Editors | `.large` only | Needs full space |
/// | Action confirmations | `.medium` | Quick interaction |
/// | Pickers | `.medium` | Selection-focused |
public nonisolated enum SheetType: Sendable {
    /// Read-only content viewers (YAML, logs, details)
    case viewer

    /// Forms and editors requiring full screen
    case form

    /// Quick confirmation dialogs
    case confirmation

    /// Selection pickers
    case picker
}

// MARK: - Sheet Presentation Modifier

#if os(iOS) || os(visionOS)

    /// View modifier for standardized sheet presentation on iOS and visionOS.
    /// On iOS 26+, partial-height sheets automatically get Liquid Glass background.
    struct StandardSheetPresentationModifier: ViewModifier {
        let type: SheetType
        let allowDismissGesture: Bool
        let escapeDismissal: SheetDismissalBehavior

        func body(content: Content) -> some View {
            // iOS 26+ automatically applies Liquid Glass to partial-height sheets.
            // No explicit .presentationBackground needed - the system handles it.
            // For forms/lists, hide scroll content background to reveal the glass.
            content
                .presentationDetents(detents)
                .presentationDragIndicator(dragIndicator)
                .interactiveDismissDisabled(!allowDismissGesture)
                .escapeDismissable(escapeDismissal)
                .glassSheetBackgroundIfAvailable()
        }

        private var detents: Set<PresentationDetent> {
            switch type {
            case .viewer:
                [.medium, .large]

            case .form:
                [.large]

            case .confirmation:
                [.medium]

            case .picker:
                [.medium]
            }
        }

        private var dragIndicator: Visibility {
            switch type {
            case .viewer:
                .visible

            case .form:
                .hidden

            case .confirmation:
                .visible

            case .picker:
                .visible
            }
        }
    }

    public extension View {
        /// Applies standardized sheet presentation based on content type.
        /// On iOS 26+, includes Liquid Glass presentation background.
        ///
        /// Usage:
        /// ```swift
        /// .sheet(isPresented: $showYAML) {
        ///     YAMLViewerSheet(...)
        ///         .standardSheetPresentation(.viewer)
        /// }
        /// ```
        ///
        /// - Parameters:
        ///   - type: The type of sheet content
        ///   - allowDismissGesture: Whether to allow swipe-to-dismiss (default: true)
        ///   - escapeDismissal: How the sheet responds to Escape key (default: .immediate)
        func standardSheetPresentation(
            _ type: SheetType,
            allowDismissGesture: Bool = true,
            escapeDismissal: SheetDismissalBehavior = .immediate
        ) -> some View {
            modifier(StandardSheetPresentationModifier(
                type: type,
                allowDismissGesture: allowDismissGesture,
                escapeDismissal: escapeDismissal
            ))
        }

        /// Configures sheet for Liquid Glass appearance (iOS 26+).
        ///
        /// iOS 26 sheets automatically get Liquid Glass at partial heights.
        /// For forms/lists in sheets, this hides the scroll content background to reveal glass.
        func glassSheetBackground() -> some View {
            self.scrollContentBackground(.hidden)
        }

        /// Applies glass sheet background on iOS 26+, no-op on earlier versions.
        ///
        /// Hides scroll content background so the system Liquid Glass effect shows through
        /// behind Forms and Lists in sheets.
        @ViewBuilder
        func glassSheetBackgroundIfAvailable() -> some View {
            if #available(iOS 26.0, visionOS 26.0, *) {
                self.scrollContentBackground(.hidden)
            } else {
                self
            }
        }
    }

#else

    /// macOS doesn't support presentation detents, but does support escape dismissal
    public extension View {
        /// Applies escape dismissal on macOS (detents are not available).
        func standardSheetPresentation(
            _: SheetType,
            allowDismissGesture _: Bool = true,
            escapeDismissal: SheetDismissalBehavior = .immediate
        ) -> some View {
            escapeDismissable(escapeDismissal)
        }
    }

#endif

// MARK: - ConfirmationSheet

/// A standardized confirmation sheet for destructive or important actions.
///
/// All styling parameters have sensible system-color defaults. Clients can pass
/// their own design token values at the call site for customization.
///
/// ```swift
/// .confirmationSheet(
///     isPresented: $showDeleteConfirmation,
///     title: "Delete Pod",
///     message: "Are you sure you want to delete this pod?",
///     confirmTitle: "Delete",
///     confirmRole: .destructive,
///     onConfirm: { deletePod() }
/// )
/// ```
public struct ConfirmationSheet: View {
    let title: String
    let message: String
    let confirmTitle: String
    let confirmRole: ButtonRole?
    let onConfirm: () -> Void

    // Parameterized styling
    var iconName: String
    var iconColor: Color
    var messageColor: Color
    var spacing: CGFloat
    var headerSpacing: CGFloat
    var actionSpacing: CGFloat
    var maxWidth: CGFloat

    @Environment(\.dismiss) private var dismiss

    /// Creates a confirmation sheet with parameterized styling.
    ///
    /// - Parameters:
    ///   - title: The dialog title.
    ///   - message: The dialog message.
    ///   - confirmTitle: Label for the confirm button.
    ///   - confirmRole: Button role for the confirm action (e.g., `.destructive`).
    ///   - iconName: SF Symbol name. Defaults to role-based icon.
    ///   - iconColor: Icon color. Defaults to role-based color.
    ///   - messageColor: Message text color. Defaults to `.secondary`.
    ///   - spacing: Vertical spacing between sections. Defaults to `24`.
    ///   - headerSpacing: Spacing within the header. Defaults to `8`.
    ///   - actionSpacing: Spacing between action buttons. Defaults to `16`.
    ///   - maxWidth: Maximum width of the sheet. Defaults to `320`.
    ///   - onConfirm: Called when the user confirms.
    public init(
        title: String,
        message: String,
        confirmTitle: String,
        confirmRole: ButtonRole? = nil,
        iconName: String? = nil,
        iconColor: Color? = nil,
        messageColor: Color = .secondary,
        spacing: CGFloat = 24,
        headerSpacing: CGFloat = 8,
        actionSpacing: CGFloat = 16,
        maxWidth: CGFloat = 320,
        onConfirm: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.confirmTitle = confirmTitle
        self.confirmRole = confirmRole
        self.iconName = iconName ?? (confirmRole == .destructive
            ? "exclamationmark.triangle.fill"
            : "questionmark.circle.fill")
        self.iconColor = iconColor ?? (confirmRole == .destructive ? .orange : .blue)
        self.messageColor = messageColor
        self.spacing = spacing
        self.headerSpacing = headerSpacing
        self.actionSpacing = actionSpacing
        self.maxWidth = maxWidth
        self.onConfirm = onConfirm
    }

    public var body: some View {
        VStack(spacing: spacing) {
            // Header
            VStack(spacing: headerSpacing) {
                Image(systemName: iconName)
                    .font(.largeTitle)
                    .foregroundStyle(iconColor)

                Text(title)
                    .font(.headline)

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(messageColor)
                    .multilineTextAlignment(.center)
            }

            // Actions
            HStack(spacing: actionSpacing) {
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(.bordered)

                Button(confirmTitle, role: confirmRole) {
                    onConfirm()
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(spacing)
        .frame(maxWidth: maxWidth)
    }
}

public extension View {
    /// Presents a standardized confirmation sheet.
    ///
    /// - Parameters:
    ///   - isPresented: Binding controlling sheet visibility.
    ///   - title: The dialog title.
    ///   - message: The dialog message.
    ///   - confirmTitle: Label for the confirm button.
    ///   - confirmRole: Button role for the confirm action.
    ///   - iconName: SF Symbol name override.
    ///   - iconColor: Icon color override.
    ///   - messageColor: Message text color override.
    ///   - spacing: Vertical spacing between sections.
    ///   - headerSpacing: Spacing within the header.
    ///   - actionSpacing: Spacing between action buttons.
    ///   - maxWidth: Maximum width of the sheet.
    ///   - onConfirm: Called when the user confirms.
    func confirmationSheet(
        isPresented: Binding<Bool>,
        title: String,
        message: String,
        confirmTitle: String,
        confirmRole: ButtonRole? = nil,
        iconName: String? = nil,
        iconColor: Color? = nil,
        messageColor: Color = .secondary,
        spacing: CGFloat = 24,
        headerSpacing: CGFloat = 8,
        actionSpacing: CGFloat = 16,
        maxWidth: CGFloat = 320,
        onConfirm: @escaping () -> Void
    ) -> some View {
        sheet(isPresented: isPresented) {
            ConfirmationSheet(
                title: title,
                message: message,
                confirmTitle: confirmTitle,
                confirmRole: confirmRole,
                iconName: iconName,
                iconColor: iconColor,
                messageColor: messageColor,
                spacing: spacing,
                headerSpacing: headerSpacing,
                actionSpacing: actionSpacing,
                maxWidth: maxWidth,
                onConfirm: onConfirm
            )
            #if os(iOS) || os(visionOS)
            .standardSheetPresentation(.confirmation)
            #endif
        }
    }
}
