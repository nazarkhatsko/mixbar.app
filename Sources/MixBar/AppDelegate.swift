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
        followAppearance()
        NSApp.mainMenu = MainMenu.make(commands: self)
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

    /// Applies the theme from Settings now and whenever it changes (the popover and every window follow `NSApp`).
    private func followAppearance() {
        withObservationTracking {
            NSApp.appearance = app.preferences.appearance.nsAppearance
        } onChange: {
            Task { @MainActor [weak self] in self?.followAppearance() }
        }
    }
}
