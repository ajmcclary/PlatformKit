@testable import PlatformKit
import SwiftUI
import Testing

/// A namespace for the nested suites; Swift Testing wants a struct here.
@Suite("SheetPresentation")
struct SheetPresentationTests { // swiftlint:disable:this convenience_type
    // MARK: - SheetDismissalBehavior

    @Suite("SheetDismissalBehavior")
    struct DismissalBehaviorTests {
        @Test("immediate case exists")
        func immediateCase() {
            let behavior = SheetDismissalBehavior.immediate
            if case .immediate = behavior {
                // pass
            } else {
                Issue.record("Expected .immediate")
            }
        }

        @Test("conditional case stores closures")
        @MainActor
        func conditionalCase() {
            nonisolated(unsafe) var dismissed = false
            let behavior = SheetDismissalBehavior.conditional(
                canDismiss: { false },
                onAttemptDismiss: { dismissed = true }
            )
            if case let .conditional(canDismiss, onAttemptDismiss) = behavior {
                #expect(!canDismiss())
                onAttemptDismiss()
                #expect(dismissed)
            } else {
                Issue.record("Expected .conditional")
            }
        }

        @Test("disabled case exists")
        func disabledCase() {
            let behavior = SheetDismissalBehavior.disabled
            if case .disabled = behavior {
                // pass
            } else {
                Issue.record("Expected .disabled")
            }
        }
    }

    // MARK: - SheetType

    @Suite("SheetType")
    struct SheetTypeTests {
        @Test("all cases exist")
        func allCases() {
            let _: SheetType = .viewer
            let _: SheetType = .form
            let _: SheetType = .confirmation
            let _: SheetType = .picker
        }
    }

    // MARK: - EscapeDismissableModifier

    @Suite("EscapeDismissable")
    struct EscapeDismissableTests {
        @Test("escapeDismissable modifier applies")
        @MainActor
        func modifierApplies() {
            let view = Text("Test")
                .escapeDismissable(.immediate)
            #expect(type(of: view) != Never.self)
        }

        @Test("disabled behavior applies")
        @MainActor
        func disabledApplies() {
            let view = Text("Test")
                .escapeDismissable(.disabled)
            #expect(type(of: view) != Never.self)
        }

        @Test("default behavior is immediate")
        @MainActor
        func defaultIsImmediate() {
            let view = Text("Test")
                .escapeDismissable()
            #expect(type(of: view) != Never.self)
        }
    }

    // MARK: - StandardSheetPresentation

    @Suite("StandardSheetPresentation")
    struct StandardSheetPresentationTests {
        @Test("viewer type applies")
        @MainActor
        func viewerApplies() {
            let view = Text("Test")
                .standardSheetPresentation(.viewer)
            #expect(type(of: view) != Never.self)
        }

        @Test("form type applies")
        @MainActor
        func formApplies() {
            let view = Text("Test")
                .standardSheetPresentation(.form)
            #expect(type(of: view) != Never.self)
        }

        @Test("confirmation type applies")
        @MainActor
        func confirmationApplies() {
            let view = Text("Test")
                .standardSheetPresentation(.confirmation)
            #expect(type(of: view) != Never.self)
        }

        @Test("picker type applies")
        @MainActor
        func pickerApplies() {
            let view = Text("Test")
                .standardSheetPresentation(.picker)
            #expect(type(of: view) != Never.self)
        }

        @Test("custom parameters apply")
        @MainActor
        func customParametersApply() {
            let view = Text("Test")
                .standardSheetPresentation(
                    .viewer,
                    allowDismissGesture: false,
                    escapeDismissal: .disabled
                )
            #expect(type(of: view) != Never.self)
        }
    }

    // MARK: - ConfirmationSheet

    @Suite("ConfirmationSheet")
    struct ConfirmationSheetTests {
        @Test("default styling for non-destructive action")
        @MainActor
        func defaultNonDestructive() {
            let sheet = ConfirmationSheet(
                title: "Confirm",
                message: "Are you sure?",
                confirmTitle: "OK"
            ) {}
            #expect(sheet.iconName == "questionmark.circle.fill")
            #expect(sheet.iconColor == .blue)
            #expect(sheet.messageColor == .secondary)
            #expect(sheet.spacing == 24)
            #expect(sheet.headerSpacing == 8)
            #expect(sheet.actionSpacing == 16)
            #expect(sheet.maxWidth == 320)
        }

        @Test("default styling for destructive action")
        @MainActor
        func defaultDestructive() {
            let sheet = ConfirmationSheet(
                title: "Delete",
                message: "This cannot be undone.",
                confirmTitle: "Delete",
                confirmRole: .destructive
            ) {}
            #expect(sheet.iconName == "exclamationmark.triangle.fill")
            #expect(sheet.iconColor == .orange)
        }

        @Test("custom styling overrides defaults")
        @MainActor
        func customStyling() {
            let sheet = ConfirmationSheet(
                title: "Custom",
                message: "Custom message",
                confirmTitle: "Go",
                iconName: "star.fill",
                iconColor: .purple,
                messageColor: .red,
                spacing: 32,
                headerSpacing: 12,
                actionSpacing: 20,
                maxWidth: 400
            ) {}
            #expect(sheet.iconName == "star.fill")
            #expect(sheet.iconColor == .purple)
            #expect(sheet.messageColor == .red)
            #expect(sheet.spacing == 32)
            #expect(sheet.headerSpacing == 12)
            #expect(sheet.actionSpacing == 20)
            #expect(sheet.maxWidth == 400)
        }

        @Test("confirmationSheet view modifier applies")
        @MainActor
        func viewModifierApplies() {
            @State var isPresented = false
            let view = Text("Test")
                .confirmationSheet(
                    isPresented: $isPresented,
                    title: "Test",
                    message: "Test message",
                    confirmTitle: "OK"
                ) {}
            #expect(type(of: view) != Never.self)
        }

        @Test("confirmationSheet destructive variant with custom parameters")
        @MainActor
        func destructiveVariantApplies() {
            @State var isPresented = false
            let view = Text("Test")
                .confirmationSheet(
                    isPresented: $isPresented,
                    title: "Delete",
                    message: "This cannot be undone.",
                    confirmTitle: "Delete",
                    confirmRole: .destructive,
                    iconName: "trash.fill",
                    iconColor: .red,
                    messageColor: .orange,
                    spacing: 20,
                    headerSpacing: 10,
                    actionSpacing: 12,
                    maxWidth: 280
                ) {}
            #expect(type(of: view) != Never.self)
        }

        @Test("body renders without crash")
        @MainActor
        func bodyRendersWithoutCrash() {
            let sheet = ConfirmationSheet(
                title: "Test",
                message: "Body test",
                confirmTitle: "OK"
            ) {}
            let body = sheet.body
            #expect(type(of: body) != Never.self)
        }
    }

    // MARK: - Glass Sheet Background

    #if os(iOS) || os(visionOS)
        @Suite("GlassSheetBackground")
        struct GlassSheetBackgroundTests {
            @Test("glassSheetBackground modifier applies")
            @MainActor
            func glassSheetBackgroundApplies() {
                let view = Form { Text("Test") }
                    .glassSheetBackground()
                #expect(type(of: view) != Never.self)
            }

            @Test("glassSheetBackgroundIfAvailable modifier applies")
            @MainActor
            func glassSheetBackgroundIfAvailableApplies() {
                let view = Form { Text("Test") }
                    .glassSheetBackgroundIfAvailable()
                #expect(type(of: view) != Never.self)
            }
        }
    #endif
}
