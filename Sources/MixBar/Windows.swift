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

    func show() {
        let window = self.window ?? makeWindow()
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
        // The content draws its own chassis under a transparent title bar.
        let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable, .fullSizeContentView],
                              backing: .buffered, defer: false)
        window.title = title
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.contentViewController = NSHostingController(rootView: content())
        window.delegate = self
        window.center()
        self.window = window
        return window
    }
}
