import SwiftUI
import Core
import UI

/// An app's icon, name, output device, volume slider, level meter and mute button.
struct ChannelRow: View {
    let channel: Channel
    let model: MixerModel

    var body: some View {
        let settings = model.settings(of: channel)
        HStack(spacing: 10) {
            Image(nsImage: channel.icon)
                .resizable()
                .frame(width: 26, height: 26)
                .opacity(channel.isPlaying && !channel.isSilent ? 1 : 0.5)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(channel.name)
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(1)
                    if !channel.isPlaying || channel.isSilent {
                        Text(L10n.Mixer.paused)
                            .font(.system(size: 10))
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                    Text("\(Volume.percent(settings.volume))%")
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .foregroundStyle(settings.volume > Volume.unity ? Palette.amber : .secondary)
                        .help(settings.volume > Volume.unity ? L10n.Mixer.boosted : "")
                }

                OutputMenu(channel: channel, model: model)

                Slider(
                    value: Binding(
                        get: { Double(settings.volume) },
                        set: { model.setVolume(Float($0), for: channel) }),
                    in: Double(Volume.range.lowerBound)...Double(Volume.range.upperBound))
                    .controlSize(.small)
                    .opacity(settings.muted ? 0.4 : 1)

                LevelMeter(level: channel.level)
            }

            Button {
                model.toggleMute(channel)
            } label: {
                Image(systemName: settings.muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
            }
            .buttonStyle(IconButtonStyle(tint: settings.muted ? Palette.red : nil))
            .help(settings.muted ? L10n.Mixer.unmute : L10n.Mixer.mute)
        }
    }
}

/// A small chip with the device the app plays on; a click lists every connected device.
///
/// Grey while the app follows the system output, blue for a device picked for this app,
/// amber when that device is disconnected (the app plays on the system output meanwhile).
private struct OutputMenu: View {
    let channel: Channel
    let model: MixerModel

    var body: some View {
        let choice = model.settings(of: channel).output
        let missing = model.isOutputMissing(for: channel)
        let tint: Color = missing ? Palette.amber : choice == nil ? .secondary : Palette.blue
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
                    .font(.system(size: 10, weight: .medium))
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.system(size: 7, weight: .bold))
                    .opacity(0.7)
            }
            .foregroundStyle(tint)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(Capsule().fill(tint.opacity(0.1)))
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
