import Foundation

/// What kind of thing an output device is, for its icon in the mixer header.
public enum DeviceKind: Equatable, Sendable {
    case laptop, computer, headphones, airPods, speaker, display, airPlay, other

    /// How a device is connected (Core Audio's transport type, without Core Audio).
    public enum Transport: Equatable, Sendable {
        case builtIn, bluetooth, usb, display, airPlay, other
    }

    /// Guesses the kind from the connection and the name macOS shows, e.g. "MacBook Pro Speakers",
    /// "External Headphones", "Nazar's AirPods Pro", "LG UltraFine".
    public static func of(transport: Transport, name: String) -> DeviceKind {
        let name = name.lowercased()
        let wearable = ["headphone", "headset", "buds", "beats", "навушник"].contains { name.contains($0) }
        switch transport {
        case .builtIn:
            if wearable { return .headphones }
            return name.contains("macbook") ? .laptop : .computer
        case .bluetooth, .usb:
            if name.contains("airpods") { return .airPods }
            return wearable ? .headphones : .speaker
        case .display: return .display
        case .airPlay: return .airPlay
        case .other: return wearable ? .headphones : .other
        }
    }
}

/// Which apps play on which device: the "where does the sound go" line of the mixer header.
public enum Routing {
    /// Groups `apps` by the UID of the device each one plays on (apps without one are left out).
    /// The system output comes first, then the busiest devices; apps keep their order within a group.
    public static func group<App>(
        _ apps: [App], device: (App) -> String?, systemOutput: String?
    ) -> [(device: String, apps: [App])] {
        var order: [String] = []
        var byDevice: [String: [App]] = [:]
        for app in apps {
            guard let uid = device(app) else { continue }
            if byDevice[uid] == nil { order.append(uid) }
            byDevice[uid, default: []].append(app)
        }
        let ranked = order.enumerated().sorted { a, b in
            let (ua, ub) = (a.element, b.element)
            if (ua == systemOutput) != (ub == systemOutput) { return ua == systemOutput }
            let (ca, cb) = (byDevice[ua]!.count, byDevice[ub]!.count)
            return ca != cb ? ca > cb : a.offset < b.offset
        }
        return ranked.map { (device: $0.element, apps: byDevice[$0.element]!) }
    }
}
