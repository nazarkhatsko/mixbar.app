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
        public static var tooltip: String { String(localized: "menu.tooltip", defaultValue: "MixBar — sound, microphone and camera") }
        public static var settings: String { String(localized: "menu.settings", defaultValue: "Settings…") }
        public static var closeWindow: String { String(localized: "menu.closeWindow", defaultValue: "Close Window") }
    }

    public enum About {
        public static var madeBy: String {
            String(localized: "about.madeBy", defaultValue: "Made over a cup of coffee by Nazar Khatsko ☕")
        }
        public static func version(_ number: String) -> String {
            String(localized: "about.version", defaultValue: "Version \(number)")
        }
        /// The button that opens the repository.
        public static var source: String { String(localized: "about.source", defaultValue: "Source on GitHub") }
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
        public static var nowPlaying: String { String(localized: "mixer.nowPlaying", defaultValue: "Playing now") }
        public static var nothingAudible: String {
            String(localized: "mixer.nothingAudible", defaultValue: "Nothing is audible right now.")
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
        public static var tabSound: String { String(localized: "mixer.tab.sound", defaultValue: "Sound") }
    }

    public enum Camera {
        public static var title: String { String(localized: "camera.title", defaultValue: "Camera") }
        public static var showPreview: String { String(localized: "camera.preview.show", defaultValue: "Show Preview") }
        public static var hidePreview: String { String(localized: "camera.preview.hide", defaultValue: "Hide") }
        public static var mirror: String { String(localized: "camera.mirror", defaultValue: "Mirror") }
        public static var mirrorHelp: String {
            String(localized: "camera.mirror.help",
                   defaultValue: "Turn off to see yourself as others in a call do. Only this preview changes.")
        }
        public static var previewNote: String {
            String(localized: "camera.preview.note", defaultValue: "The camera light is on while the preview shows.")
        }
        public static var list: String { String(localized: "camera.list", defaultValue: "Cameras") }
        public static var pickHelp: String { String(localized: "camera.pick.help", defaultValue: "Preview this camera") }
        public static var none: String { String(localized: "camera.none", defaultValue: "No camera connected.") }
        public static var denied: String {
            String(localized: "camera.denied",
                   defaultValue: "Allow MixBar in System Settings → Privacy & Security → Camera to see the preview.")
        }
    }

    public enum Microphone {
        public static var title: String { String(localized: "mic.title", defaultValue: "Microphone") }
        public static var deviceHelp: String {
            String(localized: "mic.device.help", defaultValue: "The microphone every app records from")
        }
        public static var noInput: String { String(localized: "mic.noInput", defaultValue: "No input device") }
        public static var mute: String { String(localized: "mic.mute", defaultValue: "Mute Microphone") }
        public static var unmute: String { String(localized: "mic.unmute", defaultValue: "Unmute Microphone") }
        public static var muted: String { String(localized: "mic.muted", defaultValue: "Muted") }
        public static var noVolume: String {
            String(localized: "mic.noVolume", defaultValue: "This microphone has no volume control.")
        }
        public static var listeners: String { String(localized: "mic.listeners", defaultValue: "Listening now") }
        public static var noListeners: String {
            String(localized: "mic.noListeners", defaultValue: "No app is using the microphone.")
        }
        public static var tooltipMuted: String {
            String(localized: "mic.tooltip.muted", defaultValue: "MixBar — microphone muted")
        }
    }
}
