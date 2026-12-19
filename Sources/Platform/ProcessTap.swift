import CoreAudio
import Foundation

/// Takes over one process's sound: a Core Audio process tap captures it and mutes the original,
/// a private aggregate device plays it on the output with MixBar's gain.
///
///   app ──▶ process tap (original muted) ──▶ aggregate device IOProc ──▶ × gain ──▶ output
public final class ProcessTap {
    public let processID: AudioObjectID
    public let output: OutputDevice

    private var tapID = AudioObjectID(kAudioObjectUnknown)
    private var aggregateID = AudioObjectID(kAudioObjectUnknown)
    private var ioProcID: AudioDeviceIOProcID?
    private let queue = DispatchQueue(label: "local.mixbar.io", qos: .userInteractive)

    // Shared with the real-time thread: aligned Float stores, no locks.
    private let gainPtr = UnsafeMutablePointer<Float>.allocate(capacity: 1)
    private let peakPtr = UnsafeMutablePointer<Float>.allocate(capacity: 1)

    public var gain: Float {
        get { gainPtr.pointee }
        set { gainPtr.pointee = newValue }
    }

    /// The loudest sample since the last call, 0…1.
    public func takePeak() -> Float {
        let peak = peakPtr.pointee
        peakPtr.pointee = 0
        return min(peak, 1)
    }

    public init(processID: AudioObjectID, output: OutputDevice, gain: Float) throws {
        self.processID = processID
        self.output = output
        gainPtr.initialize(to: gain)
        peakPtr.initialize(to: 0)
        do {
            try start()
        } catch {
            stop()
            throw error
        }
    }

    deinit {
        stop()
        gainPtr.deallocate()
        peakPtr.deallocate()
    }

    public func stop() {
        if let ioProcID {
            AudioDeviceStop(aggregateID, ioProcID)
            AudioDeviceDestroyIOProcID(aggregateID, ioProcID)
            self.ioProcID = nil
        }
        if aggregateID != kAudioObjectUnknown {
            AudioHardwareDestroyAggregateDevice(aggregateID)
            aggregateID = AudioObjectID(kAudioObjectUnknown)
        }
        if tapID != kAudioObjectUnknown {
            AudioHardwareDestroyProcessTap(tapID)
            tapID = AudioObjectID(kAudioObjectUnknown)
        }
    }
}

// MARK: - Setup

extension ProcessTap {
    private func start() throws {
        // 1. Tap the process; its normal output is muted while the tap exists.
        let description = CATapDescription(stereoMixdownOfProcesses: [processID])
        description.uuid = UUID()
        description.muteBehavior = .mutedWhenTapped
        description.name = "MixBar \(processID)"

        var tap = AudioObjectID(kAudioObjectUnknown)
        try caCheck(AudioHardwareCreateProcessTap(description, &tap), "Create process tap")
        tapID = tap

        // 2. Private aggregate device: the output (also the clock) plus the tap as input.
        let aggregate: [String: Any] = [
            kAudioAggregateDeviceNameKey: "MixBar \(processID)",
            kAudioAggregateDeviceUIDKey: "local.mixbar.aggregate.\(UUID().uuidString)",
            kAudioAggregateDeviceMainSubDeviceKey: output.uid,
            kAudioAggregateDeviceIsPrivateKey: true,
            kAudioAggregateDeviceIsStackedKey: false,
            kAudioAggregateDeviceTapAutoStartKey: true,
            kAudioAggregateDeviceSubDeviceListKey: [[kAudioSubDeviceUIDKey: output.uid]],
            kAudioAggregateDeviceTapListKey: [[
                kAudioSubTapDriftCompensationKey: true,
                kAudioSubTapUIDKey: description.uuid.uuidString,
            ]],
        ]
        var device = AudioObjectID(kAudioObjectUnknown)
        try caCheck(AudioHardwareCreateAggregateDevice(aggregate as CFDictionary, &device), "Create aggregate device")
        aggregateID = device

        // 3. IOProc: tap → output, times gain. The output's own inputs (a headset mic) come first
        //    in the aggregate's input list; skip them so the microphone is never played back.
        let skip = output.inputStreamCount
        let gainPtr = self.gainPtr
        let peakPtr = self.peakPtr
        var procID: AudioDeviceIOProcID?
        try caCheck(
            AudioDeviceCreateIOProcIDWithBlock(&procID, device, queue) { _, input, _, output, _ in
                ProcessTap.render(input: input, output: output, skipInputBuffers: skip,
                                  gain: gainPtr.pointee, peak: peakPtr)
            },
            "Create IOProc")
        ioProcID = procID
        try caCheck(AudioDeviceStart(device, procID), "Start aggregate device")
    }
}

// MARK: - Real-time render

extension ProcessTap {
    /// No allocations, no locks. Samples are Float32, Core Audio's canonical format.
    /// Output channels map onto the tap's channels in turn, so a stereo tap fills any output layout.
    static func render(
        input: UnsafePointer<AudioBufferList>,
        output: UnsafeMutablePointer<AudioBufferList>,
        skipInputBuffers: Int,
        gain: Float,
        peak: UnsafeMutablePointer<Float>
    ) {
        let inList = UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: input))
        let outList = UnsafeMutableAudioBufferListPointer(output)

        for buffer in outList {
            if let data = buffer.mData { memset(data, 0, Int(buffer.mDataByteSize)) }
        }

        let firstIn = min(skipInputBuffers, inList.count)
        var inChannels = 0
        for i in firstIn..<inList.count { inChannels += Int(inList[i].mNumberChannels) }
        guard inChannels > 0 else { return }

        var loudest: Float = 0
        var outChannelBase = 0
        for outBuffer in outList {
            let outStride = Int(outBuffer.mNumberChannels)
            defer { outChannelBase += outStride }
            guard outStride > 0, let outData = outBuffer.mData?.assumingMemoryBound(to: Float.self) else { continue }
            let outFrames = Int(outBuffer.mDataByteSize) / (MemoryLayout<Float>.size * outStride)

            for outChannel in 0..<outStride {
                var source = (outChannelBase + outChannel) % inChannels
                var bufferIndex = firstIn
                while source >= Int(inList[bufferIndex].mNumberChannels) {
                    source -= Int(inList[bufferIndex].mNumberChannels)
                    bufferIndex += 1
                }
                let inBuffer = inList[bufferIndex]
                let inStride = Int(inBuffer.mNumberChannels)
                guard let inData = inBuffer.mData?.assumingMemoryBound(to: Float.self) else { continue }
                let inFrames = Int(inBuffer.mDataByteSize) / (MemoryLayout<Float>.size * inStride)

                for frame in 0..<min(outFrames, inFrames) {
                    let sample = max(-1, min(1, inData[frame * inStride + source] * gain))
                    outData[frame * outStride + outChannel] = sample
                    let magnitude = abs(sample)
                    if magnitude > loudest { loudest = magnitude }
                }
            }
        }
        if loudest > peak.pointee { peak.pointee = loudest }
    }
}
