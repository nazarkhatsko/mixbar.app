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

/// How MixBar muted the microphone, so it can give it back: on unmute, on quit, or at the next launch
/// after a crash.
public struct MicrophoneMute: Codable, Equatable, Sendable {
    public var uid: String
    /// The volume to put back when the device has no mute of its own and was turned down to 0 instead.
    public var restoreVolume: Float?

    public init(uid: String, restoreVolume: Float? = nil) {
        self.uid = uid
        self.restoreVolume = restoreVolume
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
        static let microphoneMute = "microphoneMute"
        static let cameraMirrored = "cameraMirrored"
    }

    @ObservationIgnored private let defaults: UserDefaults

    /// Per-app settings by app key (see `AppIdentity`). Apps at their defaults aren't stored.
    public private(set) var apps: [String: AppSettings]

    /// Light, dark or following the Mac.
    public var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Key.appearance) } }

    /// The camera preview shows you as in a mirror (true, the default) or as others see you.
    public var cameraMirrored: Bool { didSet { defaults.set(cameraMirrored, forKey: Key.cameraMirrored) } }

    /// Set while MixBar keeps the microphone muted.
    public var microphoneMute: MicrophoneMute? {
        didSet { defaults.set(microphoneMute.flatMap { try? JSONEncoder().encode($0) }, forKey: Key.microphoneMute) }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        apps = defaults.data(forKey: Key.apps)
            .flatMap { try? JSONDecoder().decode([String: AppSettings].self, from: $0) } ?? [:]
        appearance = defaults.string(forKey: Key.appearance).flatMap(Appearance.init(rawValue:)) ?? .system
        cameraMirrored = defaults.object(forKey: Key.cameraMirrored) as? Bool ?? true
        microphoneMute = defaults.data(forKey: Key.microphoneMute)
            .flatMap { try? JSONDecoder().decode(MicrophoneMute.self, from: $0) }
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
