import AppKit
import Observation
import Core
import Platform
import UI

/// An app recording from the microphone right now.
public struct Listener: Identifiable, Equatable {
    public let id: String
    public let name: String
    public let icon: NSImage
}

/// The microphone tab: the input device, its volume, a mute for every app, and who is listening.
///
/// One setting for the whole Mac: macOS has no per-app input. Muting uses the device's own mute where it
/// has one, else turns its volume down to 0 and puts it back on unmute, on quit, or at the next launch.
@MainActor
@Observable
public final class MicrophoneModel {
    public private(set) var device: InputDevice?
    public private(set) var devices: [InputDevice] = []
    /// 0…1, nil when the device has no volume control.
    public private(set) var volume: Float?
    public private(set) var listeners: [Listener] = []
    public var isMuted: Bool { preferences.microphoneMute != nil }
    /// The volume to show: while muted by turning it down to 0, the volume it goes back to,
    /// so the slider keeps its position like an app's slider does.
    public var shownVolume: Float? { preferences.microphoneMute?.restoreVolume ?? volume }

    @ObservationIgnored private let preferences: Preferences
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var identities: [pid_t: AppIdentity?] = [:]

    public init(preferences: Preferences) {
        self.preferences = preferences
    }

    // MARK: Lifecycle

    /// Gives back a microphone left muted by a crash, then follows devices and listeners every second.
    public func start() {
        guard timer == nil else { return }
        if preferences.microphoneMute != nil { unmute() }
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    /// Gives the microphone back on quit: a muted microphone nobody can see would be a trap.
    public func stop() {
        timer?.invalidate()
        timer = nil
        if isMuted { unmute() }
    }

    // MARK: Actions

    public func select(_ device: InputDevice) {
        AudioInput.setDefault(device)
        refresh()
    }

    /// Changing the volume of a muted microphone unmutes it.
    public func setVolume(_ volume: Float) {
        guard let device else { return }
        if isMuted { unmute() }
        AudioInput.setVolume(volume, of: device)
        self.volume = AudioInput.volume(of: device)
    }

    public func toggleMute() {
        if isMuted { unmute() } else { mute() }
        refresh()
    }

    // MARK: Mute

    private func mute() {
        guard let device else { return }
        if AudioInput.setMuted(true, device) {
            preferences.microphoneMute = MicrophoneMute(uid: device.uid)
        } else if let volume = AudioInput.volume(of: device) {
            preferences.microphoneMute = MicrophoneMute(uid: device.uid, restoreVolume: volume)
            AudioInput.setVolume(0, of: device)
        }
    }

    private func unmute() {
        guard let mute = preferences.microphoneMute else { return }
        preferences.microphoneMute = nil
        // The device may be gone (unplugged headset): then there is nothing to give back.
        guard let device = AudioInput.inputs().first(where: { $0.uid == mute.uid }) else { return }
        if let volume = mute.restoreVolume {
            AudioInput.setVolume(volume, of: device)
        } else {
            AudioInput.setMuted(false, device)
        }
    }

    // MARK: Polling

    private func refresh() {
        let connected = AudioInput.inputs()
        if connected != devices { devices = connected }
        let current = AudioInput.defaultInput()

        if let record = preferences.microphoneMute {
            if current?.uid != record.uid {
                // Another microphone was picked: keep the mute on it, and give the old one back.
                unmute()
                if current != nil { device = current; mute() }
            } else if let current, unmutedElsewhere(current, record) {
                // Unmuted in System Settings or by the device itself.
                preferences.microphoneMute = nil
            }
        }

        if current != device { device = current }
        let level = current.flatMap(AudioInput.volume(of:))
        if level != volume { volume = level }
        updateListeners()
    }

    private func unmutedElsewhere(_ device: InputDevice, _ mute: MicrophoneMute) -> Bool {
        if mute.restoreVolume != nil { return (AudioInput.volume(of: device) ?? 0) > 0.001 }
        return AudioInput.isMuted(device) == false
    }

    private func updateListeners() {
        let processes = AudioProcesses.current()
        let alive = Set(processes.map(\.pid))
        identities = identities.filter { alive.contains($0.key) }

        var seen = Set<String>()
        var found: [Listener] = []
        for process in processes where process.isRecording {
            guard let identity = identity(of: process), seen.insert(identity.key).inserted else { continue }
            found.append(Listener(id: identity.key, name: identity.name, icon: identity.icon))
        }
        found.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        if found.map(\.id) != listeners.map(\.id) { listeners = found }
    }

    private func identity(of process: AudioProcess) -> AppIdentity? {
        if let known = identities[process.pid] { return known }
        let identity = AppIdentity.of(process, systemSoundsName: L10n.Mixer.systemSounds)
        identities[process.pid] = identity
        return identity
    }
}
