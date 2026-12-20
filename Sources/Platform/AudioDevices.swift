import CoreAudio
import Core

/// An audio output: speakers, headphones, a Bluetooth speaker, a monitor over HDMI…
public struct OutputDevice: Equatable, Identifiable, Sendable {
    public let id: AudioDeviceID
    /// Persistent across reconnects and restarts.
    public let uid: String
    public let name: String
    /// Input streams of the same device (a headset's microphone).
    public let inputStreamCount: Int
    /// Laptop speakers, headphones, a display… for its icon.
    public var kind: DeviceKind = .other
}

public enum AudioDevices {
    /// The output macOS currently plays through.
    public static func defaultOutput() -> OutputDevice? {
        guard let id = try? CA.read(CA.system, kAudioHardwarePropertyDefaultOutputDevice, initial: AudioDeviceID(kAudioObjectUnknown)),
              id != kAudioObjectUnknown else { return nil }
        return device(id)
    }

    /// Every connected device that can play sound, the way the Sound settings list them.
    public static func outputs() -> [OutputDevice] {
        let ids = (try? CA.readObjectIDs(CA.system, kAudioHardwarePropertyDevices)) ?? []
        return ids.compactMap { id in
            let outputs = (try? CA.readObjectIDs(id, kAudioDevicePropertyStreams, scope: kAudioObjectPropertyScopeOutput).count) ?? 0
            let selectable = (try? CA.read(id, kAudioDevicePropertyDeviceCanBeDefaultDevice,
                                           scope: kAudioObjectPropertyScopeOutput, initial: UInt32(0))) ?? 0
            guard outputs > 0, selectable != 0, let device = device(id),
                  !device.uid.hasPrefix("local.mixbar.") else { return nil } // not MixBar's own aggregates
            return device
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private static func device(_ id: AudioDeviceID) -> OutputDevice? {
        guard let uid = try? CA.readString(id, kAudioDevicePropertyDeviceUID) else { return nil }
        let name = (try? CA.readString(id, kAudioObjectPropertyName)) ?? uid
        let inputs = (try? CA.readObjectIDs(id, kAudioDevicePropertyStreams, scope: kAudioObjectPropertyScopeInput).count) ?? 0
        let transport = (try? CA.read(id, kAudioDevicePropertyTransportType, initial: UInt32(0))) ?? 0
        return OutputDevice(id: id, uid: uid, name: name, inputStreamCount: inputs,
                            kind: DeviceKind.of(transport: Self.transport(transport), name: name))
    }

    private static func transport(_ type: UInt32) -> DeviceKind.Transport {
        switch type {
        case kAudioDeviceTransportTypeBuiltIn: .builtIn
        case kAudioDeviceTransportTypeBluetooth, kAudioDeviceTransportTypeBluetoothLE: .bluetooth
        case kAudioDeviceTransportTypeUSB: .usb
        case kAudioDeviceTransportTypeHDMI, kAudioDeviceTransportTypeDisplayPort: .display
        case kAudioDeviceTransportTypeAirPlay: .airPlay
        default: .other
        }
    }
}
