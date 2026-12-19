import SwiftUI
import Core
import MixerFeature
import UI

/// The composition root: creates every shared object once and hands it to the screens.
/// Nothing else in the app creates models or stores.
@MainActor
final class AppEnvironment {
    let preferences: Preferences
    let mixer: MixerModel

    init(preferences: Preferences) {
        self.preferences = preferences
        mixer = MixerModel(preferences: preferences)
    }

    /// The real app: the user's settings.
    static func live() -> AppEnvironment {
        AppEnvironment(preferences: Preferences())
    }
}

extension View {
    /// Injects the app's actions into a screen.
    @MainActor
    func environment(_ app: AppEnvironment, actions: AppActions) -> some View {
        environment(\.appActions, actions)
    }
}
