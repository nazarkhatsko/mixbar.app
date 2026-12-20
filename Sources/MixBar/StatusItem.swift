import AppKit
import SwiftUI
import UI

/// The menu-bar icon: a click opens the mixer popover, a right-click opens the menu.
@MainActor
final class StatusItemController: NSObject {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let popover = NSPopover()
    private let menu: NSMenu

    init(content: AnyView, menu: NSMenu) {
        self.menu = menu
        super.init()

        let host = NSHostingController(rootView: content)
        host.sizingOptions = .preferredContentSize // the popover follows the number of apps
        popover.contentViewController = host
        popover.behavior = .transient
        popover.animates = true

        if let button = statusItem.button {
            let image = NSImage(systemSymbolName: "slider.vertical.3", accessibilityDescription: "MixBar")
            image?.isTemplate = true
            button.image = image
            button.toolTip = L10n.Menu.tooltip
            button.target = self
            button.action = #selector(clicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
    }

    /// The theme from Settings for the popover; nil follows the system. The icon itself keeps following the
    /// menu bar, which is why the theme is not set on `NSApp`.
    var appearance: NSAppearance? {
        get { popover.appearance }
        set { popover.appearance = newValue }
    }

    func closePopover() {
        popover.performClose(nil)
    }

    @objc private func clicked(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            closePopover()
            statusItem.menu = menu
            sender.performClick(nil) // shows the menu
            statusItem.menu = nil    // so the next left click opens the popover again
            return
        }
        if popover.isShown {
            closePopover()
        } else {
            NSApp.activateForcibly()
            popover.show(relativeTo: sender.bounds, of: sender, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}

/// `activate(ignoringOtherApps:)` is deprecated since macOS 14, but the cooperative `activate()` that replaced it
/// is often refused to a menu-bar app, which leaves its windows behind the app in use. Called through a protocol
/// so the one place that needs it doesn't add a deprecation warning.
@objc private protocol ForcedActivation {
    func activateIgnoringOtherApps(_ flag: Bool)
}

extension NSApplication {
    func activateForcibly() {
        unsafeBitCast(self, to: ForcedActivation.self).activateIgnoringOtherApps(true)
    }
}
