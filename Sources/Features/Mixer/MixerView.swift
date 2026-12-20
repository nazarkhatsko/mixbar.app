import SwiftUI
import Core
import UI

/// The popover under the menu-bar icon: a tab with a slider and an output device for every app playing
/// sound, a tab for the microphone and one for the camera.
public struct MixerView: View {
    public static let width: CGFloat = 340

    let model: MixerModel
    let microphone: MicrophoneModel
    let camera: CameraModel
    @State private var tab = MixerTab.sound
    @Environment(\.appActions) private var actions

    public init(model: MixerModel, microphone: MicrophoneModel, camera: CameraModel) {
        self.camera = camera
        self.model = model
        self.microphone = microphone
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MixerHeader(tab: $tab)
                .padding(.horizontal, 14)
            .padding(.vertical, 12)
            Divider()

            // The header stays put: the tab below fades in and the popover grows or shrinks under it.
            ZStack(alignment: .top) {
                switch tab {
                case .sound: VStack(alignment: .leading, spacing: 0) { sound }.transition(.tab)
                case .microphone: MicrophoneView(model: microphone).transition(.tab)
                case .camera: CameraView(model: camera).transition(.tab)
                }
            }
            .clipped()

            Divider()
            footer
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
        }
        .frame(width: Self.width)
    }

    @ViewBuilder
    private var sound: some View {
        if model.channels.isEmpty {
            empty
        } else {
            VStack(spacing: 14) {
                ForEach(model.channels) { channel in
                    ChannelRow(channel: channel, model: model)
                }
            }
            .padding(14)
        }

        if let app = model.failedApp {
            failure(app)
        }

        if !model.channels.isEmpty {
            Divider()
                .padding(.horizontal, 14)
            NowPlayingView(model: model)
                .padding(14)
        }
    }

    private var empty: some View {
        VStack(spacing: 6) {
            Image(systemName: "music.note")
                .font(.system(size: 22))
                .foregroundStyle(.tertiary)
            Text(L10n.Mixer.emptyTitle)
                .font(.system(size: 13, weight: .medium))
            Text(L10n.Mixer.emptyBody)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal, 14)
    }

    private func failure(_ app: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(L10n.Mixer.takeoverFailed(app), systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Palette.amber)
            Text(L10n.Mixer.permissionHint)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(L10n.Mixer.openPrivacySettings) { actions.openPrivacySettings() }
                .controlSize(.small)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10).fill(Palette.amber.opacity(0.1)))
        .padding([.horizontal, .bottom], 14)
    }

    private var footer: some View {
        HStack(spacing: 6) {
            Button { actions.showAbout() } label: {
                // Icon only, so Settings and Quit fit in every language.
                Label(L10n.Menu.about, systemImage: "info.circle")
                    .labelStyle(.iconOnly)
            }
            .help(L10n.Menu.about)
            Spacer()
            Button { actions.openSettings() } label: {
                Label(L10n.Menu.settings, systemImage: "gearshape")
            }
            .keyboardShortcut(",")
            Button { actions.quit() } label: {
                Label(L10n.Mixer.quit, systemImage: "power")
            }
            .keyboardShortcut("q")
        }
        .buttonStyle(FooterButtonStyle())
    }
}

private extension AnyTransition {
    /// The new tab fades in with its own animation, while its height changes at once: the popover animates
    /// to that height by itself, its top (and the header) staying put.
    static var tab: AnyTransition {
        .asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.2)), removal: .identity)
    }
}
