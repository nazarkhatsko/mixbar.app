import CoreAudio
import Core

/// A microphone: built in, a headset, AirPods, a USB microphone…
public struct InputDevice: Equatable, Identifiable, Sendable {
    public let id: AudioDeviceID
    /// Persistent across reconnects and restarts.
    public let uid: String
    public let name: String
    public let kind: DeviceKind
}

/// The system's input: which microphone macOS records from, its volume and mute.
///
/// Unlike outputs this is one setting for every app: macOS has no per-app input, and taps only
/// carry the sound an app plays, not the sound it records.
public enum AudioInput {
    /// The input macOS records from.
    public static func defaultInput() -> InputDevice? {
        guard let id = try? CA.read(CA.system, kAudioHardwarePropertyDefaultInputDevice, initial: AudioDeviceID(kAudioObjectUnknown)),
              id != kAudioObjectUnknown else { return nil }
        return device(id)
    }

    /// Every connected device that can record, the way the Sound settings list them.
    public static func inputs() -> [InputDevice] {
        let ids = (try? CA.readObjectIDs(CA.system, kAudioHardwarePropertyDevices)) ?? []
        return ids.compactMap { id in
            let streams = (try? CA.readObjectIDs(id, kAudioDevicePropertyStreams, scope: kAudioObjectPropertyScopeInput).count) ?? 0
            let selectable = (try? CA.read(id, kAudioDevicePropertyDeviceCanBeDefaultDevice,
                                           scope: kAudioObjectPropertyScopeInput, initial: UInt32(0))) ?? 0
            guard streams > 0, selectable != 0, let device = device(id),
                  !device.uid.hasPrefix("local.mixbar.") else { return nil } // not MixBar's own aggregates
            return device
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    /// Makes `device` the microphone for every app.
    public static func setDefault(_ device: InputDevice) {
        var address = CA.address(kAudioHardwarePropertyDefaultInputDevice)
        var id = device.id
        AudioObjectSetPropertyData(CA.system, &address, 0, nil, UInt32(MemoryLayout<AudioDeviceID>.size), &id)
    }

    // MARK: Volume

    /// 0…1, or nil when the device has no volume control (many USB microphones).
    public static func volume(of device: InputDevice) -> Float? {
        guard let element = volumeElements(of: device.id).first else { return nil }
        var address = inputAddress(kAudioDevicePropertyVolumeScalar, element)
        var value: Float32 = 0
        var size = UInt32(MemoryLayout<Float32>.size)
        guard AudioObjectGetPropertyData(device.id, &address, 0, nil, &size, &value) == noErr else { return nil }
        return value
    }

    public static func setVolume(_ volume: Float, of device: InputDevice) {
        var value = Float32(min(max(volume, 0), 1))
        for element in volumeElements(of: device.id) {
            var address = inputAddress(kAudioDevicePropertyVolumeScalar, element)
            AudioObjectSetPropertyData(device.id, &address, 0, nil, UInt32(MemoryLayout<Float32>.size), &value)
        }
    }

    // MARK: Mute

    /// The device's own mute, or nil when it has none (the built-in microphone, for one).
    public static func isMuted(_ device: InputDevice) -> Bool? {
        guard settable(device.id, kAudioDevicePropertyMute, kAudioObjectPropertyElementMain) else { return nil }
        var address = inputAddress(kAudioDevicePropertyMute, kAudioObjectPropertyElementMain)
        var value: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        guard AudioObjectGetPropertyData(device.id, &address, 0, nil, &size, &value) == noErr else { return nil }
        return value != 0
    }

    /// Returns false when the device has no mute of its own.
    @discardableResult
    public static func setMuted(_ muted: Bool, _ device: InputDevice) -> Bool {
        guard settable(device.id, kAudioDevicePropertyMute, kAudioObjectPropertyElementMain) else { return false }
        var address = inputAddress(kAudioDevicePropertyMute, kAudioObjectPropertyElementMain)
        var value: UInt32 = muted ? 1 : 0
        return AudioObjectSetPropertyData(device.id, &address, 0, nil, UInt32(MemoryLayout<UInt32>.size), &value) == noErr
    }

    // MARK: Helpers

    private static func device(_ id: AudioDeviceID) -> InputDevice? {
        guard let uid = try? CA.readString(id, kAudioDevicePropertyDeviceUID) else { return nil }
        let name = (try? CA.readString(id, kAudioObjectPropertyName)) ?? uid
        let transport = (try? CA.read(id, kAudioDevicePropertyTransportType, initial: UInt32(0))) ?? 0
        return InputDevice(id: id, uid: uid, name: name,
                           kind: DeviceKind.of(transport: AudioDevices.transport(transport), name: name))
    }

    /// The main element when the device has a master volume, else each channel.
    private static func volumeElements(of id: AudioDeviceID) -> [AudioObjectPropertyElement] {
        if settable(id, kAudioDevicePropertyVolumeScalar, kAudioObjectPropertyElementMain) {
            return [kAudioObjectPropertyElementMain]
        }
        return (1...8).map(AudioObjectPropertyElement.init).filter { settable(id, kAudioDevicePropertyVolumeScalar, $0) }
    }

    private static func settable(_ id: AudioDeviceID, _ selector: AudioObjectPropertySelector,
                                 _ element: AudioObjectPropertyElement) -> Bool {
        var address = inputAddress(selector, element)
        guard AudioObjectHasProperty(id, &address) else { return false }
        var settable: DarwinBoolean = false
        return AudioObjectIsPropertySettable(id, &address, &settable) == noErr && settable.boolValue
    }

    private static func inputAddress(_ selector: AudioObjectPropertySelector,
                                     _ element: AudioObjectPropertyElement) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: kAudioObjectPropertyScopeInput, mElement: element)
    }
}
