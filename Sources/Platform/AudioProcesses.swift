import CoreAudio
import Foundation

/// A process that has opened an audio connection.
public struct AudioProcess: Equatable, Sendable {
    public let id: AudioObjectID
    public let pid: pid_t
    public let bundleID: String?
    /// Playing sound right now.
    public let isPlaying: Bool
    /// Recording from an input (the microphone) right now.
    public var isRecording = false
}

public enum AudioProcesses {
    /// Every audio process except MixBar itself.
    public static func current() -> [AudioProcess] {
        let ownPID = ProcessInfo.processInfo.processIdentifier
        let ids = (try? CA.readObjectIDs(CA.system, kAudioHardwarePropertyProcessObjectList)) ?? []
        return ids.compactMap { id in
            guard let pid = try? CA.read(id, kAudioProcessPropertyPID, initial: pid_t(-1)),
                  pid > 0, pid != ownPID else { return nil }
            let bundleID = try? CA.readString(id, kAudioProcessPropertyBundleID)
            let running = (try? CA.read(id, kAudioProcessPropertyIsRunningOutput, initial: UInt32(0))) ?? 0
            let recording = (try? CA.read(id, kAudioProcessPropertyIsRunningInput, initial: UInt32(0))) ?? 0
            return AudioProcess(
                id: id, pid: pid,
                bundleID: bundleID?.isEmpty == true ? nil : bundleID,
                isPlaying: running != 0, isRecording: recording != 0)
        }
    }
}
