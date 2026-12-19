import Foundation

/// The app used to be called "Fader" (bundle ID local.fader.app): brings its per-app settings over once.
public enum LegacyMigration {
    public static let legacyDomain = "local.fader.app"
    static let migratedKey = "migratedFromFader"

    public static func run(defaults: UserDefaults = .standard,
                           legacy: UserDefaults? = UserDefaults(suiteName: legacyDomain)) {
        guard !defaults.bool(forKey: migratedKey) else { return }
        defer { defaults.set(true, forKey: migratedKey) }
        guard defaults.data(forKey: "apps") == nil,
              let old = legacy?.data(forKey: "apps") else { return }
        defaults.set(old, forKey: "apps")
    }
}
