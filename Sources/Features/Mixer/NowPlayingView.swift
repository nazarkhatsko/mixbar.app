import SwiftUI
import Core
import Platform
import UI

/// The status under the apps on the Sound tab, like "Listening now" on the Microphone tab:
/// an equalizer that moves with what is heard, and each device with the apps playing on it.
struct NowPlayingView: View {
    let model: MixerModel

    private static let maxIcons = 4

    var body: some View {
        let routes = model.routes
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.Mixer.nowPlaying)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                AudioBars(signal)
            }
            if routes.isEmpty {
                Text(L10n.Mixer.nothingAudible)
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
            } else {
                ForEach(routes) { route in
                    row(route)
                }
            }
        }
        .animation(.snappy(duration: 0.25), value: routes.map { $0.id + $0.apps.map(\.id).joined() })
    }

    private func row(_ route: Route) -> some View {
        let apps = route.apps.map(\.name).formatted(.list(type: .and))
        return HStack(spacing: 8) {
            Image(systemName: route.device.kind.symbol)
                .font(.system(size: 12))
                .foregroundStyle(Palette.accent)
                .frame(width: 18)
            Text(route.device.name)
                .font(.system(size: 12))
                .lineLimit(1)
            Spacer()
            HStack(spacing: -4) {
                ForEach(route.apps.prefix(Self.maxIcons)) { app in
                    Image(nsImage: app.icon)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 18, height: 18)
                }
            }
            if route.apps.count > Self.maxIcons {
                Text("+\(route.apps.count - Self.maxIcons)")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
        .help(L10n.Mixer.route(device: route.device.name, apps: apps))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L10n.Mixer.route(device: route.device.name, apps: apps))
    }

    /// Real sound moves the bars; an open but unmeasured stream only holds them up.
    private var signal: AudioBars.Signal {
        let audible = model.audibleChannels
        let loudest = audible.filter(\.isMeasured).map(\.level).max() ?? 0
        if loudest > 0.005 { return .level(loudest) }
        return audible.contains { !$0.isMeasured } ? .unknown : .silent
    }
}
