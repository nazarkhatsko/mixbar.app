import AppKit
import Core

MainActor.assumeIsolated {
    LegacyMigration.run() // per-app settings from the app's old name, "Fader"

    let app = NSApplication.shared
    let delegate = AppDelegate(app: .live())
    app.delegate = delegate
    app.setActivationPolicy(.accessory) // lives in the menu bar: no Dock icon
    withExtendedLifetime(delegate) {
        app.run()
    }
}
