import AppKit
import SwiftUI

/// A titled window with SwiftUI content, created on first show and kept for reuse.
///
/// MixBar stays a menu-bar app while it's open, with no Dock icon: turning into a regular app over an app
/// in full screen made macOS switch the user to the desktop.
@MainActor
final class StandardWindowController: NSObject, NSWindowDelegate {
    private let title: String
    private let chromeless: Bool
    private let content: () -> AnyView
    private var window: NSWindow?

    /// `chromeless`: no title bar or minimize and zoom buttons, the content running up to the top (About).
    init(title: String, chromeless: Bool = false, content: @escaping () -> AnyView) {
        self.title = title
        self.chromeless = chromeless
        self.content = content
    }

    var isVisible: Bool { window?.isVisible ?? false }

    /// The theme from Settings; nil follows the system.
    var appearance: NSAppearance? {
        didSet { window?.appearance = appearance }
    }

    func show() {
        let window = self.window ?? makeWindow()
        if !window.isVisible {
            // Open on the display the user is working on, not wherever the window was last time.
            center(window, on: NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main)
        }
        // Take focus first: ordered front while MixBar was still inactive, the window stayed behind the app in use.
        NSApp.activateForcibly()
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = title
        if chromeless {
            window.styleMask.insert(.fullSizeContentView)
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isMovableByWindowBackground = true
            window.standardWindowButton(.miniaturizeButton)?.isHidden = true
            window.standardWindowButton(.zoomButton)?.isHidden = true
        }
        window.isReleasedWhenClosed = false
        window.contentViewController = NSHostingController(rootView: content())
        window.delegate = self
        window.appearance = appearance
        // Come to the Space in use instead of switching the user back to the one it was first opened on,
        // including the Space of an app in full screen (Safari, Claude…), which plain windows can't join.
        window.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        self.window = window
        return window
    }

    private func center(_ window: NSWindow, on screen: NSScreen?) {
        guard let visible = screen?.visibleFrame else { return window.center() }
        let size = window.frame.size
        window.setFrameOrigin(NSPoint(x: visible.midX - size.width / 2, y: visible.midY - size.height / 2))
    }
}
