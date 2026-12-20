import AppKit
import UI

/// Commands the menus trigger (implemented by the app delegate).
@MainActor
@objc protocol AppCommands {
    func showAbout()
    func openSettings()
    func openPrivacySettings()
    func toggleMicrophone()
}

/// The right-click menu of the menu-bar icon.
@MainActor
enum StatusMenu {
    static func make(commands: AppCommands) -> NSMenu {
        let menu = NSMenu()
        menu.addItem(command(L10n.Menu.about, #selector(AppCommands.showAbout), key: "", target: commands))
        menu.addItem(command(L10n.Menu.settings, #selector(AppCommands.openSettings), key: ",", target: commands))
        menu.addItem(.separator())
        // Titled Mute or Unmute when the menu opens (see AppDelegate.validateMenuItem); the shortcut is global.
        let microphone = command(L10n.Microphone.mute, #selector(AppCommands.toggleMicrophone),
                                 key: GlobalHotKey.microphone.menuKey, target: commands)
        microphone.keyEquivalentModifierMask = GlobalHotKey.microphone.menuModifiers
        menu.addItem(microphone)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: L10n.Menu.quit, action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        return menu
    }
}

/// The main menu. Gives ⌘, ⌘W ⌘H ⌘Q while the popover or the Settings window has focus.
@MainActor
enum MainMenu {
    static func make(commands: AppCommands) -> NSMenu {
        let main = NSMenu()
        let appMenu = NSMenu()
        appMenu.addItem(command(L10n.Menu.about, #selector(AppCommands.showAbout), key: "", target: commands))
        appMenu.addItem(.separator())
        appMenu.addItem(command(L10n.Menu.settings, #selector(AppCommands.openSettings), key: ",", target: commands))
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: L10n.Menu.closeWindow, action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        appMenu.addItem(withTitle: L10n.Menu.hide, action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        appMenu.addItem(withTitle: L10n.Menu.quit, action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let item = NSMenuItem()
        item.submenu = appMenu
        main.addItem(item)
        return main
    }
}

@MainActor
private func command(_ title: String, _ action: Selector, key: String, target: AppCommands) -> NSMenuItem {
    let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
    item.target = target
    return item
}
