import AppKit
import Darwin
import Core

/// The row a user sees for an audio process: its settings key, name and icon.
public struct AppIdentity {
    public let key: String
    public let name: String
    public let icon: NSImage

    /// Nil for background processes that shouldn't be shown (see `AppGrouping.row`).
    /// - Parameter systemSoundsName: the localized title of the "System Sounds" row.
    @MainActor
    public static func of(_ process: AudioProcess, systemSoundsName: String) -> AppIdentity? {
        let running = NSWorkspace.shared.runningApplications
        let regular = running.filter { $0.activationPolicy == .regular }
        let own = NSRunningApplication(processIdentifier: process.pid)
        let facts = AppGrouping.Process(
            bundleID: process.bundleID,
            executableName: executableName(of: process.pid),
            appName: own?.localizedName,
            policy: own.map(policy))
        let apps = regular.compactMap { app in
            app.bundleIdentifier.map { AppGrouping.App(bundleID: $0, name: app.localizedName ?? $0) }
        }

        switch AppGrouping.row(for: facts, apps: apps) {
        case .hidden:
            return nil
        case .systemSounds:
            return AppIdentity(key: AppGrouping.systemSoundsKey, name: systemSoundsName, icon: systemSoundsIcon)
        case .app(let bundleID):
            let app = regular.first { $0.bundleIdentifier == bundleID }
            return AppIdentity(key: bundleID, name: app?.localizedName ?? bundleID, icon: app?.icon ?? fallbackIcon)
        case .standalone:
            let name = own?.localizedName ?? process.bundleID ?? "PID \(process.pid)"
            return AppIdentity(key: process.bundleID ?? "name:\(name)", name: name, icon: own?.icon ?? fallbackIcon)
        }
    }

    private static func policy(_ app: NSRunningApplication) -> AppGrouping.Policy {
        switch app.activationPolicy {
        case .regular: .regular
        case .accessory: .accessory
        default: .prohibited
        }
    }

    private static func executableName(of pid: pid_t) -> String? {
        var buffer = [CChar](repeating: 0, count: Int(MAXCOMLEN) * 2 + 1)
        guard proc_name(pid, &buffer, UInt32(buffer.count)) > 0 else { return nil }
        return String(cString: buffer)
    }

    /// The icon of System Settings → Sound.
    @MainActor private static let systemSoundsIcon: NSImage = {
        let pane = "/System/Library/PreferencePanes/Sound.prefPane"
        if FileManager.default.fileExists(atPath: pane) {
            return NSWorkspace.shared.icon(forFile: pane)
        }
        return NSImage(systemSymbolName: "speaker.wave.2.circle.fill", accessibilityDescription: nil) ?? fallbackIcon
    }()

    private static var fallbackIcon: NSImage {
        NSImage(systemSymbolName: "app.dashed", accessibilityDescription: nil) ?? NSImage()
    }
}
