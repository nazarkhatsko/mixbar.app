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

    /// An app-style icon for System Sounds: a white speaker on a rose tile, drawn at any size so it stays sharp.
    @MainActor static let systemSoundsIcon: NSImage = {
        let symbol = NSImage(systemSymbolName: "speaker.wave.2.fill", accessibilityDescription: nil)
        let image = NSImage(size: NSSize(width: 64, height: 64), flipped: false) { bounds in
            // The tile sits inside the canvas with the same margin as a macOS app icon.
            let tile = bounds.insetBy(dx: bounds.width * 0.1, dy: bounds.height * 0.1)
            let radius = tile.width * 0.225
            let shape = NSBezierPath(roundedRect: tile, xRadius: radius, yRadius: radius)

            NSGraphicsContext.saveGraphicsState()
            let shadow = NSShadow()
            shadow.shadowColor = NSColor.black.withAlphaComponent(0.25)
            shadow.shadowOffset = NSSize(width: 0, height: -tile.height * 0.02)
            shadow.shadowBlurRadius = tile.height * 0.04
            shadow.set()
            NSColor.black.setFill()
            shape.fill()
            NSGraphicsContext.restoreGraphicsState()

            NSGradient(
                starting: NSColor(srgbRed: 1.00, green: 0.42, blue: 0.53, alpha: 1),
                ending: NSColor(srgbRed: 0.90, green: 0.16, blue: 0.34, alpha: 1))?
                .draw(in: shape, angle: -90)
            // A soft gloss along the top edge.
            NSGradient(colors: [NSColor.white.withAlphaComponent(0.22), NSColor.white.withAlphaComponent(0)])?
                .draw(in: shape, angle: -90)

            guard let symbol else { return true }
            let config = NSImage.SymbolConfiguration(pointSize: tile.height * 0.42, weight: .semibold)
                .applying(.init(paletteColors: [.white]))
            guard let glyph = symbol.withSymbolConfiguration(config) else { return true }
            let size = glyph.size
            glyph.draw(in: NSRect(x: tile.midX - size.width / 2, y: tile.midY - size.height / 2,
                                  width: size.width, height: size.height))
            return true
        }
        return image
    }()

    private static var fallbackIcon: NSImage {
        NSImage(systemSymbolName: "app.dashed", accessibilityDescription: nil) ?? NSImage()
    }
}
