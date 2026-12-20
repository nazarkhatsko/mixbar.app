import SwiftUI
import Core
import MixerFeature
import Platform
import UI

/// The composition root: creates every shared object once and hands it to the screens.
/// Nothing else in the app creates models or stores.
@MainActor
final class AppEnvironment {
    let preferences: Preferences
    let interfaceLanguage: InterfaceLanguage
    let mixer: MixerModel
    let microphone: MicrophoneModel
    let camera: CameraModel

    init(preferences: Preferences, interfaceLanguage: InterfaceLanguage) {
        self.preferences = preferences
        self.interfaceLanguage = interfaceLanguage
        mixer = MixerModel(preferences: preferences)
        microphone = MicrophoneModel(preferences: preferences)
        camera = CameraModel(preferences: preferences)
    }

    /// The real app: the user's settings.
    static func live() -> AppEnvironment {
        AppEnvironment(preferences: Preferences(), interfaceLanguage: InterfaceLanguage())
    }
}

extension View {
    /// Injects the app's objects and actions into a screen.
    @MainActor
    func environment(_ app: AppEnvironment, actions: AppActions) -> some View {
        environment(app.preferences)
            .environment(app.interfaceLanguage)
            .environment(\.appActions, actions)
    }
}
