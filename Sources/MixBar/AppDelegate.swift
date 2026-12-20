import AppKit
import SwiftUI
import MixerFeature
import Platform
import SettingsFeature
import UI

/// Wires the app together: the menu-bar icon, the menus, the mixer and the Settings window.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, AppCommands {
    private let app: AppEnvironment
    private var statusItem: StatusItemController?
    private lazy var settings = StandardWindowController(title: L10n.Settings.title) { [unowned self] in
        AnyView(SettingsView().environment(app, actions: actions))
    }

    init(app: AppEnvironment) {
        self.app = app
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MainMenu.make(commands: self)
        statusItem = StatusItemController(
            content: AnyView(MixerView(model: app.mixer).environment(app, actions: actions)),
            menu: StatusMenu.make(commands: self))
        followAppearance()
        app.mixer.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        app.mixer.stop() // give every app its normal sound back
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    var actions: AppActions {
        AppActions(
            showAbout: { [weak self] in self?.showAbout() },
            openSettings: { [weak self] in self?.openSettings() },
            openPrivacySettings: { [weak self] in self?.openPrivacySettings() },
            quit: { NSApp.terminate(nil) })
    }

    // MARK: Commands

    @objc func showAbout() {
        statusItem?.closePopover()
        NSApp.activateForcibly()
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc func openSettings() {
        statusItem?.closePopover()
        settings.show()
    }

    @objc func openPrivacySettings() {
        statusItem?.closePopover()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: Appearance

    /// Applies the theme from Settings to the popover and the Settings window, now and whenever it changes.
    /// Not to `NSApp`: that would also recolor the menu-bar icon, which must match the menu bar instead.
    private func followAppearance() {
        withObservationTracking {
            let appearance = app.preferences.appearance.nsAppearance
            statusItem?.appearance = appearance
            settings.appearance = appearance
        } onChange: {
            Task { @MainActor [weak self] in self?.followAppearance() }
        }
    }
}
