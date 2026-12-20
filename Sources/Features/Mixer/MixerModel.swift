import AppKit
import CoreAudio
import Observation
import Core
import Platform
import UI

/// One row of the mixer: an app and all of its audio processes.
public struct Channel: Identifiable {
    /// The settings key (see `AppGrouping.key`).
    public let id: String
    public let name: String
    public let icon: NSImage
    public var processIDs: [AudioObjectID]
    public var isPlaying: Bool
    /// 0…1, only while MixBar controls the app's sound.
    public var level: Float = 0
    /// MixBar controls the app's sound, so `level` is real.
    public var isMeasured = false
    /// Measured and quiet for a while. macOS reports an app as playing while its audio stream is open,
    /// which many apps keep open when paused (Spotify, browsers); only a measured app can be known silent.
    public var isSilent = false
}

/// A device and the audible apps playing on it, for the mixer header.
public struct Route: Identifiable {
    public let device: OutputDevice
    public let apps: [Channel]
    public var id: String { device.uid }
}

/// State and logic of the mixer: which apps play sound, and taking over the ones the user
/// turned up or down or sent to a device of their own.
@MainActor
@Observable
public final class MixerModel {
    public private(set) var channels: [Channel] = []
    /// The system output.
    public private(set) var output: OutputDevice?
    /// Every connected output device, for the per-app device menu.
    public private(set) var outputs: [OutputDevice] = []
    /// The last app MixBar couldn't take over (usually: no audio recording permission).
    public private(set) var failedApp: String?

    @ObservationIgnored public let preferences: Preferences
    @ObservationIgnored private var taps: [AudioObjectID: ProcessTap] = [:]
    /// Nil for background processes that aren't shown.
    @ObservationIgnored private var identities: [pid_t: AppIdentity?] = [:]
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var tick = 0
    /// Timer ticks since each measured channel was last heard.
    @ObservationIgnored private var quietTicks: [String: Int] = [:]
    /// How long a measured app stays quiet before it counts as silent: 2 s at 20 Hz.
    private static let silenceTicks = 40

    public init(preferences: Preferences) {
        self.preferences = preferences
    }

    // MARK: Lifecycle

    /// Starts watching audio processes: meters at 20 Hz, the process list every second.
    public func start() {
        guard timer == nil else { return }
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.onTimer() }
        }
    }

    /// Gives every app its normal sound back.
    public func stop() {
        timer?.invalidate()
        timer = nil
        removeAllTaps()
    }

    // MARK: Actions

    public func settings(of channel: Channel) -> AppSettings {
        preferences.settings(for: channel.id)
    }

    public func setVolume(_ volume: Float, for channel: Channel) {
        preferences.setVolume(volume, for: channel.id)
        apply(channel)
    }

    public func toggleMute(_ channel: Channel) {
        preferences.setMuted(!settings(of: channel).muted, for: channel.id)
        apply(channel)
    }

    /// Plays the app on `device`, or on the system output when nil.
    public func setOutput(_ device: OutputDevice?, for channel: Channel) {
        preferences.setOutput(device.map { OutputChoice(uid: $0.uid, name: $0.name) }, for: channel.id)
        apply(channel)
    }

    /// The device the channel plays on right now.
    public func currentOutput(of channel: Channel) -> OutputDevice? {
        let uid = OutputChoice.resolve(settings(of: channel).output, connected: outputs.map(\.uid), systemOutput: output?.uid)
        return outputs.first { $0.uid == uid } ?? output
    }

    /// The app has its own device, but it's disconnected: it plays on the system output meanwhile.
    public func isOutputMissing(for channel: Channel) -> Bool {
        guard let choice = settings(of: channel).output else { return false }
        return !outputs.contains { $0.uid == choice.uid }
    }

    // MARK: Summary

    /// Apps that play, aren't muted and aren't measured silent.
    public var audibleChannels: [Channel] {
        channels.filter { $0.isPlaying && !$0.isSilent && !settings(of: $0).muted }
    }

    /// Where the audible apps play, system output first.
    public var routes: [Route] {
        let devices = Dictionary(outputs.map { ($0.uid, $0) }, uniquingKeysWith: { a, _ in a })
        return Routing.group(audibleChannels, device: { self.currentOutput(of: $0)?.uid }, systemOutput: output?.uid)
            .compactMap { route in
                guard let device = devices[route.device] ?? (route.device == output?.uid ? output : nil) else { return nil }
                return Route(device: device, apps: route.apps)
            }
    }

    public var mutedCount: Int { channels.filter { settings(of: $0).muted }.count }
    public var boostedCount: Int {
        channels.filter { let s = settings(of: $0); return !s.muted && s.volume > Volume.unity + 0.001 }.count
    }

    // MARK: Taps

    /// Pushes the channel's gain and device to its taps. Taps are created once the app leaves 100%
    /// or gets a device of its own, and rebuilt when its device changes (a tap is bound to one device).
    private func apply(_ channel: Channel) {
        let settings = settings(of: channel)
        let target = currentOutput(of: channel)
        for id in channel.processIDs {
            if let tap = taps[id], tap.output != target {
                taps.removeValue(forKey: id)?.stop()
            }
            if let tap = taps[id] {
                tap.gain = settings.gain
            } else if settings.needsProcessing, let target {
                do {
                    taps[id] = try ProcessTap(processID: id, output: target, gain: settings.gain)
                    if failedApp == channel.name { failedApp = nil }
                } catch {
                    failedApp = channel.name
                }
            }
        }
    }

    private func removeAllTaps() {
        taps.values.forEach { $0.stop() }
        taps.removeAll()
    }

    // MARK: Polling

    private func onTimer() {
        tick += 1
        if tick % 20 == 0 { refresh() }
        updateLevels()
    }

    private func updateLevels() {
        for index in channels.indices {
            let channel = channels[index]
            let peaks = channel.processIDs.compactMap { taps[$0]?.takePeak() }
            let measured = !peaks.isEmpty
            let peak = peaks.max() ?? 0
            let level = max(peak, channel.level * 0.85)
            let shown = level < 0.005 ? 0 : level

            let quiet = measured && peak < 0.001 ? (quietTicks[channel.id] ?? 0) + 1 : 0
            quietTicks[channel.id] = quiet
            let silent = quiet >= Self.silenceTicks

            if shown != channel.level { channels[index].level = shown }
            if measured != channel.isMeasured { channels[index].isMeasured = measured }
            if silent != channel.isSilent { channels[index].isSilent = silent }
        }
    }

    private func refresh() {
        // Devices come and go (Bluetooth, AirPlay, HDMI). `apply` below moves every tap
        // onto its app's device, or onto the system output when that device is gone.
        let device = AudioDevices.defaultOutput()
        if device != output { output = device }
        let connected = AudioDevices.outputs()
        if connected != outputs { outputs = connected }

        let processes = AudioProcesses.current()
        let alive = Set(processes.map(\.id))
        for id in taps.keys where !alive.contains(id) {
            taps.removeValue(forKey: id)?.stop()
        }
        let alivePIDs = Set(processes.map(\.pid))
        identities = identities.filter { alivePIDs.contains($0.key) }

        // An app stays listed once it has played, for as long as its process lives.
        let listed = Set(channels.flatMap(\.processIDs))
        var byKey: [String: Channel] = [:]
        for process in processes where process.isPlaying || listed.contains(process.id) || taps[process.id] != nil {
            guard let identity = identity(of: process) else { continue }
            if var channel = byKey[identity.key] {
                channel.processIDs.append(process.id)
                channel.isPlaying = channel.isPlaying || process.isPlaying
                byKey[identity.key] = channel
            } else {
                let previous = channels.first { $0.id == identity.key }
                byKey[identity.key] = Channel(
                    id: identity.key, name: identity.name, icon: identity.icon,
                    processIDs: [process.id], isPlaying: process.isPlaying, level: previous?.level ?? 0,
                    isMeasured: previous?.isMeasured ?? false, isSilent: previous?.isSilent ?? false)
            }
        }
        quietTicks = quietTicks.filter { byKey[$0.key] != nil }
        channels = byKey.values.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        channels.forEach(apply) // new processes of a turned-down app, remembered volumes
    }

    private func identity(of process: AudioProcess) -> AppIdentity? {
        if let known = identities[process.pid] { return known }
        let identity = AppIdentity.of(process, systemSoundsName: L10n.Mixer.systemSounds)
        identities[process.pid] = identity
        return identity
    }
}
