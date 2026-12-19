import SwiftUI
import Core
import UI

/// The popover under the menu-bar icon: a slider and an output device for every app playing sound.
public struct MixerView: View {
    public static let width: CGFloat = 360

    let model: MixerModel

    public init(model: MixerModel) {
        self.model = model
    }

    public var body: some View {
        MixerScreen(model: model)
            .frame(width: Self.width)
            .retroChassis()
            .retroThemed()
    }
}

private struct MixerScreen: View {
    let model: MixerModel
    @Environment(\.appActions) private var actions
    @Environment(\.retro) private var retro

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header

            if model.channels.isEmpty {
                empty
            } else {
                VStack(spacing: 8) {
                    ForEach(model.channels) { channel in
                        ChannelRow(channel: channel, model: model)
                    }
                }
            }

            if let app = model.failedApp {
                failure(app)
            }

            footer
        }
        .padding(12)
    }

    private var header: some View {
        HStack(spacing: 8) {
            ChromeWordmark()
            Spacer()
            let playing = model.channels.filter(\.isPlaying).count
            HStack(spacing: 5) {
                Circle()
                    .fill(playing > 0 ? retro.pink : retro.groove)
                    .frame(width: 5, height: 5)
                    .shadow(color: playing > 0 ? retro.pink : .clear, radius: 3)
                LCDText(playing > 0 ? L10n.Mixer.playing(playing) : "— — —", size: 10)
            }
        }
        .padding(.horizontal, 2)
    }

    private var empty: some View {
        VStack(spacing: 8) {
            Image(systemName: "music.note")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(retro.iridescent)
            Text(L10n.Mixer.emptyTitle)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(retro.ink)
            Text(L10n.Mixer.emptyBody)
                .font(.system(size: 11))
                .foregroundStyle(retro.inkSoft)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .retroPanel()
    }

    private func failure(_ app: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(L10n.Mixer.takeoverFailed(app), systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(retro.amber)
            Text(L10n.Mixer.permissionHint)
                .font(.system(size: 11))
                .foregroundStyle(retro.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Button(L10n.Mixer.openPrivacySettings) { actions.openPrivacySettings() }
                .buttonStyle(PillButtonStyle(prominent: true))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .retroPanel()
    }

    private var footer: some View {
        HStack(spacing: 6) {
            Button(L10n.Menu.about) { actions.showAbout() }
            Spacer()
            Button(L10n.Menu.settings) { actions.openSettings() }
                .keyboardShortcut(",")
            Button(L10n.Mixer.quit) { actions.quit() }
                .keyboardShortcut("q")
        }
        .buttonStyle(PillButtonStyle())
    }
}
