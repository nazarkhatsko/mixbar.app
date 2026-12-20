import Foundation

/// Every user-facing string, in one place.
///
/// Keys are stable, semantic identifiers (`mixer.empty`); the English text is the default value.
/// Translations live in `Resources/<lang>.lproj/Localizable.strings`. To add an interface language,
/// see docs/en/development.md.
public enum L10n {
    public enum Menu {
        public static var about: String { String(localized: "menu.about", defaultValue: "About MixBar") }
        public static var hide: String { String(localized: "menu.hide", defaultValue: "Hide MixBar") }
        public static var quit: String { String(localized: "menu.quit", defaultValue: "Quit MixBar") }
        public static var tooltip: String { String(localized: "menu.tooltip", defaultValue: "MixBar — volume mixer") }
        public static var settings: String { String(localized: "menu.settings", defaultValue: "Settings…") }
        public static var closeWindow: String { String(localized: "menu.closeWindow", defaultValue: "Close Window") }
    }

    public enum About {
        public static var madeBy: String {
            String(localized: "about.madeBy", defaultValue: "Made over a cup of coffee by Nazar Khatsko ☕")
        }
        /// A link to the repository.
        public static var openSource: String {
            String(localized: "about.openSource", defaultValue: "An open-source project")
        }
    }

    public enum Settings {
        public static var title: String { String(localized: "settings.title", defaultValue: "Settings") }
        public static var sectionInterface: String { String(localized: "settings.section.interface", defaultValue: "Interface") }
        public static var appearance: String { String(localized: "settings.appearance", defaultValue: "Appearance") }
        public static var appearanceSystem: String { String(localized: "settings.appearance.system", defaultValue: "Auto") }
        public static var appearanceLight: String { String(localized: "settings.appearance.light", defaultValue: "Light") }
        public static var appearanceDark: String { String(localized: "settings.appearance.dark", defaultValue: "Dark") }
        public static var appLanguage: String { String(localized: "settings.appLanguage", defaultValue: "App language") }
        public static func appLanguageSystem(_ current: String) -> String {
            String(localized: "settings.appLanguage.system", defaultValue: "Automatic (\(current))")
        }
        public static var footer: String {
            String(localized: "settings.footer",
                   defaultValue: "Auto follows your Mac's appearance. By default MixBar uses your Mac's language.")
        }
        public static var restartNeeded: String { String(localized: "settings.restartNeeded", defaultValue: "Restart MixBar to switch the language.") }
        public static var restart: String { String(localized: "settings.restart", defaultValue: "Restart Now") }
    }

    public enum Mixer {
        public static var noOutput: String { String(localized: "mixer.noOutput", defaultValue: "No output device") }
        public static var emptyTitle: String { String(localized: "mixer.empty.title", defaultValue: "Nothing is playing") }
        public static var emptyBody: String {
            String(localized: "mixer.empty.body", defaultValue: "Play something in any app and it shows up here.")
        }
        public static var mute: String { String(localized: "mixer.mute", defaultValue: "Mute") }
        public static var unmute: String { String(localized: "mixer.unmute", defaultValue: "Unmute") }
        public static var boosted: String { String(localized: "mixer.boosted", defaultValue: "Boosted above 100%") }
        public static func route(device: String, apps: String) -> String {
            String(localized: "mixer.route", defaultValue: "Playing on \(device): \(apps)")
        }
        public static func moreRoutes(_ devices: String) -> String {
            String(localized: "mixer.route.more", defaultValue: "Also playing on: \(devices)")
        }
        public static func mutedCount(_ count: Int) -> String {
            String(localized: "mixer.mutedCount", defaultValue: "Muted: \(count)")
        }
        public static func boostedCount(_ count: Int) -> String {
            String(localized: "mixer.boostedCount", defaultValue: "Boosted above 100%: \(count)")
        }
        public static var outputHelp: String { String(localized: "mixer.output.help", defaultValue: "Output device for this app") }
        public static func followSystem(_ device: String) -> String {
            String(localized: "mixer.output.followSystem", defaultValue: "System Output (\(device))")
        }
        public static func disconnected(_ device: String) -> String {
            String(localized: "mixer.output.disconnected", defaultValue: "\(device) — not connected")
        }
        public static var systemSounds: String { String(localized: "mixer.systemSounds", defaultValue: "System Sounds") }
        public static var paused: String { String(localized: "mixer.paused", defaultValue: "paused") }
        public static func takeoverFailed(_ app: String) -> String {
            String(localized: "mixer.takeoverFailed", defaultValue: "Couldn't control the sound of \(app).")
        }
        public static var permissionHint: String {
            String(localized: "mixer.permissionHint",
                   defaultValue: "Allow MixBar in System Settings → Privacy & Security → Screen & System Audio Recording.")
        }
        public static var openPrivacySettings: String {
            String(localized: "mixer.openPrivacySettings", defaultValue: "Open Settings…")
        }
        public static var quit: String { String(localized: "mixer.quit", defaultValue: "Quit") }
    }
}
