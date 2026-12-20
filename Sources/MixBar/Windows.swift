import AppKit
import SwiftUI

/// A titled window with SwiftUI content, created on first show and kept for reuse.
/// While it's open, MixBar gets a Dock icon and ⌘Tab like a regular app.
@MainActor
final class StandardWindowController: NSObject, NSWindowDelegate {
    private let title: String
    private let content: () -> AnyView
    private var window: NSWindow?

    init(title: String, content: @escaping () -> AnyView) {
        self.title = title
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
        // Order matters: become a regular app, take focus, and only then bring the window up.
        // Ordered front while MixBar was still inactive, the window stayed behind the app in use.
        NSApp.setActivationPolicy(.regular)
        NSApp.activateForcibly()
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
    }

    func windowWillClose(_ notification: Notification) {
        // Back to a menu-bar-only app once the window is gone.
        DispatchQueue.main.async { NSApp.setActivationPolicy(.accessory) }
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = title
        window.isReleasedWhenClosed = false
        window.contentViewController = NSHostingController(rootView: content())
        window.delegate = self
        window.appearance = appearance
        // Come to the Space in use instead of switching the user back to the one it was first opened on.
        window.collectionBehavior = [.moveToActiveSpace]
        self.window = window
        return window
    }

    private func center(_ window: NSWindow, on screen: NSScreen?) {
        guard let visible = screen?.visibleFrame else { return window.center() }
        let size = window.frame.size
        window.setFrameOrigin(NSPoint(x: visible.midX - size.width / 2, y: visible.midY - size.height / 2))
    }
}
