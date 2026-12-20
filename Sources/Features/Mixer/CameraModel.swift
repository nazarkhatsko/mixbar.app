import AVFoundation
import Observation
import Core
import Platform

/// The camera tab: the connected cameras and a preview on request.
@MainActor
@Observable
public final class CameraModel {
    public enum Access { case unknown, allowed, denied }

    public private(set) var cameras: [Camera] = []
    /// The camera to preview; the first one until the user picks another.
    public private(set) var selectedID: String?
    public private(set) var isPreviewing = false
    public private(set) var access: Access = .unknown

    public var selected: Camera? { cameras.first { $0.id == selectedID } ?? cameras.first }

    @ObservationIgnored public let preview = CameraPreview()
    @ObservationIgnored private let source = Cameras()
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private let preferences: Preferences

    /// The preview shows you as in a mirror, or as others see you. Only MixBar's preview: other apps
    /// take the picture straight from the camera.
    public var isMirrored: Bool {
        get { preferences.cameraMirrored }
        set { preferences.cameraMirrored = newValue }
    }

    public init(preferences: Preferences) {
        self.preferences = preferences
    }

    // MARK: Lifecycle

    /// Follows cameras coming and going, every second. The camera itself stays off.
    public func start() {
        guard timer == nil else { return }
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    public func stop() {
        timer?.invalidate()
        timer = nil
        stopPreview()
    }

    // MARK: Actions

    public func select(_ camera: Camera) {
        selectedID = camera.id
        if isPreviewing { preview.start(cameraID: camera.id) }
    }

    /// Asks for camera access the first time, then turns the selected camera on.
    public func startPreview() {
        Task {
            guard await Cameras.requestAccess() else {
                access = .denied
                return
            }
            access = .allowed
            guard let camera = selected else { return }
            preview.start(cameraID: camera.id)
            isPreviewing = true
        }
    }

    /// Turns the camera (and its light) off.
    public func stopPreview() {
        guard isPreviewing else { return }
        preview.stop()
        isPreviewing = false
    }

    // MARK: Polling

    private func refresh() {
        let found = source.current()
        if found != cameras { cameras = found }
        if let selectedID, !found.contains(where: { $0.id == selectedID }) {
            // The previewed camera was unplugged.
            self.selectedID = nil
            stopPreview()
        }
        let status: Access = switch Cameras.access {
        case .authorized: .allowed
        case .denied, .restricted: .denied
        default: .unknown
        }
        if status != access { access = status }
    }
}
