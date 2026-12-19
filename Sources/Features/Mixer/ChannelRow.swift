import SwiftUI
import Core
import UI

/// One module of the mixer: the app's icon, name, output device, volume fader, LED meter and mute button.
struct ChannelRow: View {
    let channel: Channel
    let model: MixerModel
    @Environment(\.retro) private var retro

    var body: some View {
        let settings = model.settings(of: channel)
        let boosted = settings.volume > Volume.unity
        HStack(spacing: 10) {
            Porthole(icon: channel.icon, active: channel.isPlaying)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(channel.name)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(retro.ink)
                        .lineLimit(1)
                    if !channel.isPlaying {
                        Text(L10n.Mixer.paused)
                            .retroLabel(size: 8)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .overlay(Capsule().strokeBorder(retro.inkSoft.opacity(0.5), lineWidth: 1))
                    }
                    Spacer(minLength: 4)
                    LCDText("\(Volume.percent(settings.volume))%", warning: boosted)
                        .help(boosted ? L10n.Mixer.boosted : "")
                }

                OutputMenu(channel: channel, model: model)

                RetroSlider(
                    value: Binding(
                        get: { Double(settings.volume) },
                        set: { model.setVolume(Float($0), for: channel) }),
                    in: Double(Volume.range.lowerBound)...Double(Volume.range.upperBound),
                    unity: Double(Volume.unity),
                    dimmed: settings.muted)
                    .accessibilityLabel(channel.name)

                LEDMeter(level: channel.level)
            }

            Button {
                model.toggleMute(channel)
            } label: {
                Image(systemName: settings.muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
            }
            .buttonStyle(GelButtonStyle(color: settings.muted ? retro.pink : retro.cyan))
            .help(settings.muted ? L10n.Mixer.unmute : L10n.Mixer.mute)
            .accessibilityLabel(settings.muted ? L10n.Mixer.unmute : L10n.Mixer.mute)
        }
        .retroPanel()
    }
}

/// The app icon in a round chrome porthole.
private struct Porthole: View {
    let icon: NSImage
    let active: Bool
    @Environment(\.retro) private var retro

    var body: some View {
        ZStack {
            Circle().fill(retro.groove)
            Image(nsImage: icon)
                .resizable()
                .frame(width: 26, height: 26)
                .opacity(active ? 1 : 0.45)
                .saturation(active ? 1 : 0.2)
        }
        .frame(width: 38, height: 38)
        .overlay(Circle().strokeBorder(retro.chromeGradient, lineWidth: 2))
        .overlay(Circle().strokeBorder(retro.iridescent, lineWidth: 1).padding(2).opacity(active ? 0.9 : 0))
        .shadow(color: active && retro.isDark ? retro.cyan.opacity(0.5) : .clear, radius: 4)
    }
}

/// A small tag with the device the app plays on; a click lists every connected device.
///
/// Plain while the app follows the system output, cyan for a device picked for this app,
/// amber when that device is disconnected (the app plays on the system output meanwhile).
private struct OutputMenu: View {
    let channel: Channel
    let model: MixerModel
    @Environment(\.retro) private var retro

    var body: some View {
        let choice = model.settings(of: channel).output
        let missing = model.isOutputMissing(for: channel)
        let tint: Color = missing ? retro.amber : choice == nil ? retro.inkSoft : retro.cyan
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
            .background(Capsule().fill(tint.opacity(retro.isDark ? 0.14 : 0.12)))
            .overlay(Capsule().strokeBorder(tint.opacity(0.45), lineWidth: 1))
            .shadow(color: choice != nil && retro.isDark ? tint.opacity(0.5) : .clear, radius: 3)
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
