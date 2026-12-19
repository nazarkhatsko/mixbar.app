import Foundation

/// Decides which row of the mixer an audio process belongs to.
///
/// Core Audio reports every process that opened an audio connection: apps, their helpers
/// (browsers, Electron), WebKit's media process, and many system daemons. The user should see
/// the apps they know, one "System Sounds" row, and nothing else.
public enum AppGrouping {
    /// The key under which the "System Sounds" row stores its settings.
    public static let systemSoundsKey = "system.sounds"

    /// Processes that play alerts and interface sounds.
    static let systemSoundProcesses: Set<String> = [
        "systemsoundserverd",       // alerts, interface sounds
        "com.apple.PowerChime",     // the charger sound
    ]

    /// How macOS lists a running app.
    public enum Policy: Sendable {
        case regular     // in the Dock
        case accessory   // menu-bar apps and agents
        case prohibited  // background-only
    }

    /// What MixBar knows about a process.
    public struct Process: Sendable {
        public var bundleID: String?
        /// The executable's name, e.g. "systemsoundserverd".
        public var executableName: String?
        /// The name from NSRunningApplication, e.g. "Safari Graphics and Media".
        public var appName: String?
        /// Nil when the process isn't an app macOS knows about (daemons).
        public var policy: Policy?

        public init(bundleID: String? = nil, executableName: String? = nil, appName: String? = nil, policy: Policy? = nil) {
            self.bundleID = bundleID
            self.executableName = executableName
            self.appName = appName
            self.policy = policy
        }
    }

    /// A running app with a Dock icon.
    public struct App: Sendable {
        public var bundleID: String
        public var name: String

        public init(bundleID: String, name: String) {
            self.bundleID = bundleID
            self.name = name
        }
    }

    public enum Row: Equatable, Sendable {
        /// Shown under a running app (the process itself or one of its helpers).
        case app(bundleID: String)
        /// The shared "System Sounds" row.
        case systemSounds
        /// A menu-bar app shown under its own name.
        case standalone
        /// A background daemon: not shown.
        case hidden
    }

    public static func row(for process: Process, apps: [App]) -> Row {
        if [process.executableName, process.bundleID].contains(where: { $0.map(systemSoundProcesses.contains) == true }) {
            return .systemSounds
        }
        // "com.google.Chrome.helper.Renderer" → Chrome
        if let bundleID = process.bundleID, let owner = owner(of: bundleID, among: apps.map(\.bundleID)) {
            return .app(bundleID: owner)
        }
        // WebKit's media process: "Safari Graphics and Media" → Safari
        if let name = process.appName,
           let owner = apps.filter({ name.hasPrefix($0.name + " ") }).max(by: { $0.name.count < $1.name.count }) {
            return .app(bundleID: owner.bundleID)
        }
        switch process.policy {
        case .regular:
            return .standalone
        case .accessory where process.bundleID.map { !$0.hasPrefix("com.apple.") } ?? false:
            return .standalone // third-party menu-bar players
        default:
            return .hidden
        }
    }

    /// The bundle ID of the app that owns a process: the process itself,
    /// or the longest app ID it extends with a dot.
    public static func owner(of processBundleID: String, among appBundleIDs: some Sequence<String>) -> String? {
        appBundleIDs
            .filter { processBundleID == $0 || processBundleID.hasPrefix($0 + ".") }
            .max { $0.count < $1.count }
    }
}
