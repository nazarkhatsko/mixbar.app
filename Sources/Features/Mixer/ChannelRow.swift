import SwiftUI
import Core
import UI

/// One panel of the mixer: the app's icon, name, output device, volume fader, level meter and mute button.
struct ChannelRow: View {
    let channel: Channel
    let model: MixerModel
    @Environment(\.neon) private var neon

    var body: some View {
        let settings = model.settings(of: channel)
        let boosted = settings.volume > Volume.unity
        HStack(spacing: 10) {
            Porthole(icon: channel.icon, active: channel.isPlaying)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(channel.name)
                        .font(.system(size: 13, weight: .heavy))
                        .italic()
                        .foregroundStyle(neon.ink)
                        .lineLimit(1)
                    if !channel.isPlaying {
                        Text(L10n.Mixer.paused)
                            .neonLabel(size: 8)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .overlay(Capsule().strokeBorder(neon.inkSoft.opacity(0.5), lineWidth: 1))
                    }
                    Spacer(minLength: 4)
                    NeonReadout("\(Volume.percent(settings.volume))%", warning: boosted)
                        .help(boosted ? L10n.Mixer.boosted : "")
                }

                OutputMenu(channel: channel, model: model)

                NeonSlider(
                    value: Binding(
                        get: { Double(settings.volume) },
                        set: { model.setVolume(Float($0), for: channel) }),
                    in: Double(Volume.range.lowerBound)...Double(Volume.range.upperBound),
                    unity: Double(Volume.unity),
                    dimmed: settings.muted)
                    .accessibilityLabel(channel.name)

                NeonMeter(level: channel.level)
            }

            Button {
                model.toggleMute(channel)
            } label: {
                Image(systemName: settings.muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
            }
            .buttonStyle(NeonRingButtonStyle(color: settings.muted ? neon.pink : neon.cyan))
            .help(settings.muted ? L10n.Mixer.unmute : L10n.Mixer.mute)
            .accessibilityLabel(settings.muted ? L10n.Mixer.unmute : L10n.Mixer.mute)
        }
        .neonPanel(lit: channel.isPlaying)
    }
}

/// The app icon in a neon ring that lights up while the app plays.
private struct Porthole: View {
    let icon: NSImage
    let active: Bool
    @Environment(\.neon) private var neon

    var body: some View {
        ZStack {
            Circle().fill(neon.well)
            Image(nsImage: icon)
                .resizable()
                .frame(width: 26, height: 26)
                .opacity(active ? 1 : 0.45)
                .saturation(active ? 1 : 0.2)
        }
        .frame(width: 38, height: 38)
        .overlay(Circle().strokeBorder(active ? AnyShapeStyle(neon.tube) : AnyShapeStyle(neon.inkSoft.opacity(0.4)),
                                       lineWidth: 1.5))
        .neonGlow(neon.pink, radius: active ? 4 : 0)
    }
}

/// A small tag with the device the app plays on; a click lists every connected device.
///
/// Plain while the app follows the system output, cyan for a device picked for this app,
/// amber when that device is disconnected (the app plays on the system output meanwhile).
private struct OutputMenu: View {
    let channel: Channel
    let model: MixerModel
    @Environment(\.neon) private var neon

    var body: some View {
        let choice = model.settings(of: channel).output
        let missing = model.isOutputMissing(for: channel)
        let tint: Color = missing ? neon.orange : choice == nil ? neon.inkSoft : neon.cyan
        let title = choice.map { missing ? L10n.Mixer.disconnected($0.name) : $0.name }
            ?? model.currentOutput(of: channel)?.name
            ?? L10n.Mixer.noOutput

        Menu {
            Button {
                model.setOutput(nil, for: channel)
            } label: {
                item(L10n.Mixer.followSystem(model.output?.name ?? L10n.Mixer.noOutput), selected: choice == nil)
            }
            Divider()
            ForEach(model.outputs) { device in
                Button {
                    model.setOutput(device, for: channel)
                } label: {
                    item(device.name, selected: choice?.uid == device.uid)
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: missing ? "exclamationmark.triangle.fill" : "hifispeaker.fill")
                    .font(.system(size: 8))
                Text(title)
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.system(size: 7, weight: .heavy))
                    .opacity(0.7)
            }
            .foregroundStyle(tint)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(Capsule().fill(tint.opacity(neon.isDark ? 0.14 : 0.12)))
            .overlay(Capsule().strokeBorder(tint.opacity(0.45), lineWidth: 1))
            .shadow(color: choice != nil && neon.isDark ? tint.opacity(0.5) : .clear, radius: 3)
            .contentShape(Capsule())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(L10n.Mixer.outputHelp)
    }

    @ViewBuilder
    private func item(_ title: String, selected: Bool) -> some View {
        if selected { Label(title, systemImage: "checkmark") } else { Text(title) }
    }
}
