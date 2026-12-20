import SwiftUI

/// Things the screens can ask the app to do (screens never know about windows or NSApp).
public struct AppActions {
    public var showAbout: @MainActor () -> Void
    public var openSettings: @MainActor () -> Void
    public var openPrivacySettings: @MainActor () -> Void
    public var openCameraSettings: @MainActor () -> Void
    public var quit: @MainActor () -> Void

    public init(showAbout: @escaping @MainActor () -> Void,
                openSettings: @escaping @MainActor () -> Void,
                openPrivacySettings: @escaping @MainActor () -> Void,
                openCameraSettings: @escaping @MainActor () -> Void,
                quit: @escaping @MainActor () -> Void) {
        self.showAbout = showAbout
        self.openSettings = openSettings
        self.openPrivacySettings = openPrivacySettings
        self.openCameraSettings = openCameraSettings
        self.quit = quit
    }

    public static let none = AppActions(showAbout: {}, openSettings: {}, openPrivacySettings: {}, openCameraSettings: {},
                                        quit: {})
}

extension EnvironmentValues {
    /// App-level actions.
    @Entry public var appActions: AppActions = .none
}
