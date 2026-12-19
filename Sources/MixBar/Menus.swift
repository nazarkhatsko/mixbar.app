import AppKit
import UI

/// Commands the menus trigger (implemented by the app delegate).
@MainActor
@objc protocol AppCommands {
    func showAbout()
    func openPrivacySettings()
}

/// The right-click menu of the menu-bar icon.
@MainActor
enum StatusMenu {
    static func make(commands: AppCommands) -> NSMenu {
        let menu = NSMenu()
        let about = NSMenuItem(title: L10n.Menu.about, action: #selector(AppCommands.showAbout), keyEquivalent: "")
        about.target = commands
        menu.addItem(about)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: L10n.Menu.quit, action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        return menu
    }
}

/// The main menu. Gives ⌘Q and ⌘H while the popover has focus.
@MainActor
enum MainMenu {
    static func make() -> NSMenu {
        let main = NSMenu()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: L10n.Menu.about, action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: L10n.Menu.hide, action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        appMenu.addItem(withTitle: L10n.Menu.quit, action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let item = NSMenuItem()
        item.submenu = appMenu
        main.addItem(item)
        return main
    }
}
