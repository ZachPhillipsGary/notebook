import SwiftUI

// Platform-specific type aliases and utilities
#if os(iOS)
import UIKit
typealias PlatformColor = UIColor
typealias PlatformImage = UIImage
typealias PlatformViewController = UIViewController
#elseif os(macOS)
import AppKit
typealias PlatformColor = NSColor
typealias PlatformImage = NSImage
typealias PlatformViewController = NSViewController
#endif

// MARK: - Platform Detection
enum Platform {
    case iOS
    case macOS
    case iPadOS

    static var current: Platform {
        #if os(iOS)
        if UIDevice.current.userInterfaceIdiom == .pad {
            return .iPadOS
        }
        return .iOS
        #elseif os(macOS)
        return .macOS
        #endif
    }

    var isIPhone: Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .phone
        #else
        return false
        #endif
    }

    var isIPad: Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .pad
        #else
        return false
        #endif
    }

    var isMac: Bool {
        #if os(macOS)
        return true
        #else
        return false
        #endif
    }
}

// MARK: - Adaptive View Modifiers
extension View {
    /// Apply different modifiers based on platform
    @ViewBuilder
    func adaptiveNavigation() -> some View {
        #if os(macOS)
        self.frame(minWidth: 900, minHeight: 600)
        #else
        self
        #endif
    }

    /// Platform-specific toolbar placement
    func adaptiveToolbar<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        #if os(macOS)
        self.toolbar {
            ToolbarItemGroup(placement: .automatic) {
                content()
            }
        }
        #else
        self.toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                content()
            }
        }
        #endif
    }

    /// Adaptive sheet presentation
    @ViewBuilder
    func adaptiveSheet<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        #if os(iOS)
        self.sheet(isPresented: isPresented) {
            content()
                .presentationDetents([.medium, .large])
        }
        #else
        self.sheet(isPresented: isPresented, content: content)
        #endif
    }
}

// MARK: - Device Capabilities
struct DeviceCapabilities {
    static var supportsPencil: Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .pad
        #else
        return false
        #endif
    }

    static var supportsHandoff: Bool {
        return true
    }

    static var supportsMultiWindow: Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .pad
        #elseif os(macOS)
        return true
        #else
        return false
        #endif
    }

    static var preferredEditorLayout: EditorLayout {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .pad ? .sideBySide : .stacked
        #else
        return .sideBySide
        #endif
    }

    enum EditorLayout {
        case stacked
        case sideBySide
    }
}

// MARK: - Haptic Feedback
struct HapticManager {
    static func selection() {
        #if os(iOS)
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
        #endif
    }

    static func success() {
        #if os(iOS)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        #endif
    }

    static func error() {
        #if os(iOS)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
        #endif
    }

    static func impact(style: ImpactStyle = .medium) {
        #if os(iOS)
        let impactStyle: UIImpactFeedbackGenerator.FeedbackStyle = {
            switch style {
            case .light: return .light
            case .medium: return .medium
            case .heavy: return .heavy
            }
        }()
        let generator = UIImpactFeedbackGenerator(style: impactStyle)
        generator.impactOccurred()
        #endif
    }

    enum ImpactStyle {
        case light, medium, heavy
    }
}

// MARK: - Keyboard Shortcuts
#if os(macOS)
extension View {
    func adaptiveKeyboardShortcut(_ key: KeyEquivalent, modifiers: EventModifiers = .command) -> some View {
        self.keyboardShortcut(key, modifiers: modifiers)
    }
}
#else
extension View {
    func adaptiveKeyboardShortcut(_ key: KeyEquivalent, modifiers: EventModifiers = .command) -> some View {
        self // Keyboard shortcuts are less common on iOS
    }
}
#endif
