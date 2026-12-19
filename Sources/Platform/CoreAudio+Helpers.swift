import CoreAudio
import Foundation

public struct CoreAudioError: Error, CustomStringConvertible {
    public let status: OSStatus
    public let operation: String
    public var description: String { "\(operation) failed (OSStatus \(status))" }
}

func caCheck(_ status: OSStatus, _ operation: String) throws {
    guard status == noErr else { throw CoreAudioError(status: status, operation: operation) }
}

/// Thin wrappers around AudioObjectGetPropertyData.
enum CA {
    static let system = AudioObjectID(kAudioObjectSystemObject)

    static func address(
        _ selector: AudioObjectPropertySelector,
        scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal
    ) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    }

    static func read<T: BitwiseCopyable>(
        _ object: AudioObjectID,
        _ selector: AudioObjectPropertySelector,
        scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal,
        initial: T
    ) throws -> T {
        var addr = address(selector, scope: scope)
        var size = UInt32(MemoryLayout<T>.size)
        var value = initial
        try caCheck(AudioObjectGetPropertyData(object, &addr, 0, nil, &size, &value), "Read property \(selector)")
        return value
    }

    static func readObjectIDs(
        _ object: AudioObjectID,
        _ selector: AudioObjectPropertySelector,
        scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal
    ) throws -> [AudioObjectID] {
        var addr = address(selector, scope: scope)
        var size: UInt32 = 0
        try caCheck(AudioObjectGetPropertyDataSize(object, &addr, 0, nil, &size), "Size of property \(selector)")
        var ids = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.stride)
        guard !ids.isEmpty else { return [] }
        try caCheck(AudioObjectGetPropertyData(object, &addr, 0, nil, &size, &ids), "Read property \(selector)")
        return Array(ids.prefix(Int(size) / MemoryLayout<AudioObjectID>.stride))
    }

    static func readString(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector) throws -> String {
        var addr = address(selector)
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        var value: Unmanaged<CFString>?
        _ = try withUnsafeMutablePointer(to: &value) { ptr in
            try caCheck(AudioObjectGetPropertyData(object, &addr, 0, nil, &size, ptr), "Read string \(selector)")
        }
        guard let value else { throw CoreAudioError(status: -1, operation: "Empty string \(selector)") }
        return value.takeRetainedValue() as String
    }
}
