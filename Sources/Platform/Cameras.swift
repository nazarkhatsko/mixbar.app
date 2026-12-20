import AVFoundation

/// A camera: built in, an iPhone through Continuity Camera, a USB webcam…
public struct Camera: Equatable, Identifiable, Sendable {
    public enum Kind: Sendable { case builtIn, iPhone, external }

    /// AVFoundation's unique ID, stable across reconnects.
    public let id: String
    public let name: String
    public let kind: Kind
}

/// The connected cameras.
@MainActor
public final class Cameras {
    private let discovery = AVCaptureDevice.DiscoverySession(
        deviceTypes: [.builtInWideAngleCamera, .external, .continuityCamera],
        mediaType: .video, position: .unspecified)

    public init() {}

    public func current() -> [Camera] {
        discovery.devices.map { Camera(id: $0.uniqueID, name: $0.localizedName, kind: kind(of: $0)) }
    }

    public static var access: AVAuthorizationStatus {
        AVCaptureDevice.authorizationStatus(for: .video)
    }

    /// Asks once; later calls return the answer the user gave.
    public static func requestAccess() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }

    private func kind(of device: AVCaptureDevice) -> Camera.Kind {
        switch device.deviceType {
        case .builtInWideAngleCamera: return .builtIn
        case .continuityCamera: return .iPhone
        default:
            // An iPhone can also show up as an external camera, named "<Name>'s iPhone Camera".
            return device.localizedName.localizedCaseInsensitiveContains("iPhone") ? .iPhone : .external
        }
    }
}

/// A live picture from one camera, for a preview layer. The camera (and its green light) is on only
/// between `start` and `stop`.
public final class CameraPreview: @unchecked Sendable {
    public let session = AVCaptureSession()
    /// AVCaptureSession blocks while it starts and stops, so it runs on a queue of its own.
    private let queue = DispatchQueue(label: "local.mixbar.camera")

    public init() {
        session.sessionPreset = .medium
    }

    public func start(cameraID: String) {
        queue.async { [session] in
            session.beginConfiguration()
            session.inputs.forEach(session.removeInput)
            if let device = AVCaptureDevice(uniqueID: cameraID),
               let input = try? AVCaptureDeviceInput(device: device),
               session.canAddInput(input) {
                session.addInput(input)
            }
            session.commitConfiguration()
            if !session.isRunning { session.startRunning() }
        }
    }

    public func stop() {
        queue.async { [session] in
            if session.isRunning { session.stopRunning() }
            session.inputs.forEach(session.removeInput)
        }
    }
}
