import SwiftUI
import Core
import UI

/// The popover under the menu-bar icon: a slider and an output device for every app playing sound.
public struct MixerView: View {
    public static let width: CGFloat = 340

    let model: MixerModel
    @Environment(\.appActions) private var actions

    public init(model: MixerModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
            Divider()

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

            Divider()
            footer
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
        }
        .frame(width: Self.width)
    }

    private var header: some View {
        HStack(spacing: 10) {
            IconTile(symbol: "slider.vertical.3")
            Text("MixBar")
                .font(.system(size: 13, weight: .semibold))
            Spacer()
            // Muted apps still "play", but nothing is heard from them.
            let audible = model.channels.filter { $0.isPlaying && !model.settings(of: $0).muted }
            AudioBars(level: audible.map(\.level).max() ?? 0, isPlaying: !audible.isEmpty)
            let playing = model.channels.filter(\.isPlaying).count
            if playing > 0 {
                Text(L10n.Mixer.playing(playing))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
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
                Label(L10n.Menu.about, systemImage: "info.circle")
            }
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
