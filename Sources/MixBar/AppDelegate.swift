import AppKit
import SwiftUI
import MixerFeature
import UI

/// Wires the app together: the menu-bar icon, the menus and the mixer.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, AppCommands {
    private let app: AppEnvironment
    private var statusItem: StatusItemController?

    init(app: AppEnvironment) {
        self.app = app
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MainMenu.make()
        statusItem = StatusItemController(
            content: AnyView(MixerView(model: app.mixer).environment(app, actions: actions)),
            menu: StatusMenu.make(commands: self))
        app.mixer.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        app.mixer.stop() // give every app its normal sound back
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    var actions: AppActions {
        AppActions(
            showAbout: { [weak self] in self?.showAbout() },
            openPrivacySettings: { [weak self] in self?.openPrivacySettings() },
            quit: { NSApp.terminate(nil) })
    }

    // MARK: Commands

    @objc func showAbout() {
        statusItem?.closePopover()
        NSApp.activateForcibly()
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc func openPrivacySettings() {
        statusItem?.closePopover()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }
}
