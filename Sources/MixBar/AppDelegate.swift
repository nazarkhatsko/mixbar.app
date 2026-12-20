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
        NSApp.activateForcibly()
        // The tagline goes into the credits, right under the version, so the copyright slot at the bottom stays empty.
        NSApp.orderFrontStandardAboutPanel(options: [.credits: Self.credits, NSApplication.AboutPanelOptionKey(rawValue: "Copyright"): ""])
    }

    static let repository = URL(string: "https://github.com/nazarkhatsko/mixbar.app")!

    /// Under the version in the About window: the tagline, who made it, and a link to the source.
    private static var credits: NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.paragraphSpacing = 6
        let tagline: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 11, weight: .medium),
            .foregroundColor: NSColor.labelColor,
            .paragraphStyle: paragraph,
        ]
        let base: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 11),
            .foregroundColor: NSColor.secondaryLabelColor,
            .paragraphStyle: paragraph,
        ]

        let credits = NSMutableAttributedString()
        // The localized NSHumanReadableCopyright from InfoPlist.strings.
        if let line = Bundle.main.object(forInfoDictionaryKey: "NSHumanReadableCopyright") as? String {
            credits.append(NSAttributedString(string: line + "\n", attributes: tagline))
        }
        credits.append(NSAttributedString(string: L10n.About.madeBy + "\n", attributes: base))
        // The description itself is the link; hovering shows the address.
        var link = base
        link[.link] = repository
        link[.toolTip] = repository.absoluteString
        credits.append(NSAttributedString(string: L10n.About.openSource, attributes: link))
        return credits
    }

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
