import SwiftUI
import Core
import Platform
import UI

/// The top of the mixer: the wordmark with the equalizer, and a line of chips that shows where the sound goes:
/// one per device with the apps playing on it, plus how many apps are muted or boosted.
struct MixerHeader: View {
    let model: MixerModel

    /// Device chips that fit next to the status chips in the popover's width; the rest fold into "+N".
    private static let maxDevices = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                IconTile(symbol: "slider.vertical.3")
                Text("MixBar")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                AudioBars(signal)
            }
            chips
        }
    }

    /// Real sound moves the bars; an open but unmeasured stream only holds them up.
    private var signal: AudioBars.Signal {
        let audible = model.audibleChannels
        let loudest = audible.filter(\.isMeasured).map(\.level).max() ?? 0
        if loudest > 0.005 { return .level(loudest) }
        return audible.contains { !$0.isMeasured } ? .unknown : .silent
    }

    private var chips: some View {
        let routes = model.routes
        let shown = routes.prefix(Self.maxDevices)
        let hidden = routes.dropFirst(Self.maxDevices)
        return HStack(spacing: 6) {
            if routes.isEmpty, let output = model.output {
                // Nothing audible: where sound would go.
                DeviceChip(device: output, apps: [], nameWidth: 220)
                    .opacity(0.7)
            }
            ForEach(Array(shown)) { route in
                // One device gets room for its whole name; several share the line.
                DeviceChip(device: route.device, apps: route.apps, nameWidth: routes.count == 1 ? 170 : 84)
            }
            if !hidden.isEmpty {
                Chip { Text("+\(hidden.count)") }
                    .help(L10n.Mixer.moreRoutes(hidden.map(\.device.name).formatted(.list(type: .and))))
            }
            Spacer(minLength: 0)
            if model.boostedCount > 0 {
                Chip(tint: Palette.amber) {
                    Label("\(model.boostedCount)", systemImage: "arrow.up")
                }
                .help(L10n.Mixer.boostedCount(model.boostedCount))
                .accessibilityLabel(L10n.Mixer.boostedCount(model.boostedCount))
            }
            if model.mutedCount > 0 {
                Chip(tint: Palette.red) {
                    Label("\(model.mutedCount)", systemImage: "speaker.slash.fill")
                }
                .help(L10n.Mixer.mutedCount(model.mutedCount))
                .accessibilityLabel(L10n.Mixer.mutedCount(model.mutedCount))
            }
        }
        .animation(.snappy(duration: 0.25), value: routes.map { $0.id + $0.apps.map(\.id).joined() })
        .animation(.snappy(duration: 0.25), value: [model.boostedCount, model.mutedCount])
    }
}

/// A device with the icons of the apps playing on it.
private struct DeviceChip: View {
    let device: OutputDevice
    let apps: [Channel]
    var nameWidth: CGFloat

    private static let maxIcons = 3

    var body: some View {
        Chip {
            HStack(spacing: 5) {
                Image(systemName: device.kind.symbol)
                    .foregroundStyle(Palette.accent)
                Text(device.name)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: nameWidth, alignment: .leading)
                    .fixedSize() // as wide as the name, up to nameWidth
                if !apps.isEmpty {
                    HStack(spacing: -4) {
                        ForEach(apps.prefix(Self.maxIcons)) { app in
                            Image(nsImage: app.icon)
                                .resizable()
                                .interpolation(.high)
                                .frame(width: 15, height: 15)
                        }
                    }
                    if apps.count > Self.maxIcons {
                        Text("+\(apps.count - Self.maxIcons)")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .help(L10n.Mixer.route(device: device.name, apps: apps.map(\.name).formatted(.list(type: .and))))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(apps.isEmpty
            ? device.name
            : L10n.Mixer.route(device: device.name, apps: apps.map(\.name).formatted(.list(type: .and))))
    }
}

/// The capsule all header chips share, matching the footer buttons.
private struct Chip<Content: View>: View {
    var tint: Color?
    @ViewBuilder var content: Content

    var body: some View {
        content
            .font(.system(size: 11, weight: .medium))
            .labelStyle(ChipLabelStyle())
            .foregroundStyle(tint ?? .primary)
            .padding(.horizontal, 8)
            .frame(height: 22)
            .background(Capsule().fill((tint ?? .primary).opacity(tint == nil ? 0.06 : 0.12)))
            .overlay(Capsule().strokeBorder((tint ?? .primary).opacity(0.1)))
    }
}

private struct ChipLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 3) {
            configuration.icon.font(.system(size: 9, weight: .bold))
            configuration.title
        }
    }
}

extension DeviceKind {
    var symbol: String {
        switch self {
        case .laptop: "laptopcomputer"
        case .computer: "desktopcomputer"
        case .headphones: "headphones"
        case .airPods: "airpods"
        case .speaker: "hifispeaker.fill"
        case .display: "display"
        case .airPlay: "airplayaudio"
        case .other: "speaker.wave.2.fill"
        }
    }
}
