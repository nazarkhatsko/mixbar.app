import Foundation
import Observation

/// What the user set for one app.
public struct AppSettings: Codable, Equatable, Sendable {
    public var volume: Float
    public var muted: Bool
    /// The device this app plays on, or nil to follow the system output.
    public var output: OutputChoice?

    public init(volume: Float = Volume.unity, muted: Bool = false, output: OutputChoice? = nil) {
        self.volume = volume
        self.muted = muted
        self.output = output
    }

    public static let `default` = AppSettings()

    public var gain: Float { Volume.gain(volume: volume, muted: muted) }
    /// MixBar has to take over the app's sound: changed volume, muted, or a device of its own.
    public var needsProcessing: Bool { output != nil || Volume.needsProcessing(volume: volume, muted: muted) }
}

/// An output device picked for one app.
public struct OutputChoice: Codable, Equatable, Sendable {
    /// Core Audio's persistent device UID.
    public var uid: String
    /// Shown while the device is disconnected.
    public var name: String

    public init(uid: String, name: String) {
        self.uid = uid
        self.name = name
    }

    /// The UID to play on: the chosen device while it's connected, else the system output.
    public static func resolve(_ choice: OutputChoice?, connected: some Sequence<String>, systemOutput: String?) -> String? {
        if let choice, connected.contains(choice.uid) { return choice.uid }
        return systemOutput
    }
}

/// The app's color theme.
public enum Appearance: String, CaseIterable, Identifiable, Sendable {
    case system, light, dark
    public var id: String { rawValue }
}

/// User preferences, stored in UserDefaults. Every key the app writes lives here.
@MainActor
@Observable
public final class Preferences {
    private enum Key {
        static let apps = "apps"
        static let appearance = "appearance"
    }

    @ObservationIgnored private let defaults: UserDefaults

    /// Per-app settings by app key (see `AppIdentity`). Apps at their defaults aren't stored.
    public private(set) var apps: [String: AppSettings]

    /// Light, dark or following the Mac.
    public var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Key.appearance) } }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        apps = defaults.data(forKey: Key.apps)
            .flatMap { try? JSONDecoder().decode([String: AppSettings].self, from: $0) } ?? [:]
        appearance = defaults.string(forKey: Key.appearance).flatMap(Appearance.init(rawValue:)) ?? .system
    }

    public func settings(for app: String) -> AppSettings {
        apps[app] ?? .default
    }

    public func setVolume(_ volume: Float, for app: String) {
        var settings = settings(for: app)
        settings.volume = Volume.clamp(volume)
        save(settings, for: app)
    }

    public func setMuted(_ muted: Bool, for app: String) {
        var settings = settings(for: app)
        settings.muted = muted
        save(settings, for: app)
    }

    /// Nil follows the system output.
    public func setOutput(_ output: OutputChoice?, for app: String) {
        var settings = settings(for: app)
        settings.output = output
        save(settings, for: app)
    }

    private func save(_ settings: AppSettings, for app: String) {
        apps[app] = settings == .default ? nil : settings
        if let data = try? JSONEncoder().encode(apps) {
            defaults.set(data, forKey: Key.apps)
        }
    }
}
