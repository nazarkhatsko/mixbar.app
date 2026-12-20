import AppKit
import SwiftUI
import MixerFeature
import Platform
import SettingsFeature
import UI

/// Wires the app together: the menu-bar icon, the menus, the mixer and the Settings window.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuItemValidation, AppCommands {
    private let app: AppEnvironment
    private var statusItem: StatusItemController?
    private lazy var settings = StandardWindowController(title: L10n.Settings.title) { [unowned self] in
        AnyView(SettingsView().environment(app, actions: actions))
    }
    private lazy var about = StandardWindowController(title: L10n.Menu.about, chromeless: true) {
        let info = Bundle.main.infoDictionary ?? [:]
        // The localized NSHumanReadableCopyright from InfoPlist.strings holds the tagline.
        let tagline = Bundle.main.object(forInfoDictionaryKey: "NSHumanReadableCopyright") as? String ?? ""
        return AnyView(AboutView(
            icon: NSApp.applicationIconImage,
            version: info["CFBundleShortVersionString"] as? String ?? "",
            tagline: tagline,
            repository: Self.repository))
    }

    init(app: AppEnvironment) {
        self.app = app
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MainMenu.make(commands: self)
        let mixer = MixerView(model: app.mixer, microphone: app.microphone, camera: app.camera)
        statusItem = StatusItemController(
            content: AnyView(mixer.environment(app, actions: actions)),
            menu: StatusMenu.make(commands: self))
        followAppearance()
        app.mixer.start()
        app.microphone.start()
        app.camera.start()
        followMicrophone()
    }

    func applicationWillTerminate(_ notification: Notification) {
        app.mixer.stop() // give every app its normal sound back
        app.microphone.stop() // and the microphone
        app.camera.stop()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    var actions: AppActions {
        AppActions(
            showAbout: { [weak self] in self?.showAbout() },
            openSettings: { [weak self] in self?.openSettings() },
            openPrivacySettings: { [weak self] in self?.openPrivacySettings() },
            openCameraSettings: { [weak self] in self?.openCameraSettings() },
            quit: { NSApp.terminate(nil) })
    }

    // MARK: Commands

    @objc func showAbout() {
        statusItem?.closePopover()
        about.show()
    }

    static let repository = URL(string: "https://github.com/nazarkhatsko/mixbar.app")!

    @objc func openSettings() {
        statusItem?.closePopover()
        settings.show()
    }

    @objc func toggleMicrophone() {
        app.microphone.toggleMute()
    }

    func validateMenuItem(_ item: NSMenuItem) -> Bool {
        if item.action == #selector(toggleMicrophone) {
            item.title = app.microphone.isMuted ? L10n.Microphone.unmute : L10n.Microphone.mute
            return app.microphone.device != nil
        }
        return true
    }

    func openCameraSettings() {
        statusItem?.closePopover()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc func openPrivacySettings() {
        statusItem?.closePopover()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: Microphone

    /// Shows a muted microphone on the menu-bar icon, so it's visible with the popover closed.
    private func followMicrophone() {
        withObservationTracking {
            statusItem?.microphoneMuted = app.microphone.isMuted
        } onChange: {
            Task { @MainActor [weak self] in self?.followMicrophone() }
        }
    }

    // MARK: Appearance

    /// Applies the theme from Settings to the popover and the Settings and About windows, now and whenever it changes.
    /// Not to `NSApp`: that would also recolor the menu-bar icon, which must match the menu bar instead.
    private func followAppearance() {
        withObservationTracking {
            let appearance = app.preferences.appearance.nsAppearance
            statusItem?.appearance = appearance
            settings.appearance = appearance
            about.appearance = appearance
        } onChange: {
            Task { @MainActor [weak self] in self?.followAppearance() }
        }
    }
}
