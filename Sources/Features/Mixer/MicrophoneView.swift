import SwiftUI
import Core
import Platform
import UI

/// The microphone tab: the input device, its volume and mute, and the apps listening right now.
struct MicrophoneView: View {
    let model: MicrophoneModel
    /// The global shortcut, e.g. "⌃⌥M".
    let shortcut: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            control
            Divider()
            listeners
            Text(L10n.Microphone.shortcut(shortcut))
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
    }

    // MARK: Device, volume, mute

    private var control: some View {
        HStack(spacing: 10) {
            IconTile(symbol: model.isMuted ? "mic.slash.fill" : "mic.fill")
                .saturation(model.isMuted ? 0 : 1)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(L10n.Microphone.title)
                        .font(.system(size: 12, weight: .medium))
                    Spacer()
                    // Both texts sit in one place, so muting doesn't nudge anything.
                    ZStack(alignment: .trailing) {
                        Text(L10n.Microphone.muted)
                            .foregroundStyle(Palette.red)
                            .opacity(model.isMuted ? 1 : 0)
                        Text(model.shownVolume.map { "\(Int(($0 * 100).rounded()))%" } ?? "")
                            .foregroundStyle(.secondary)
                            .opacity(model.isMuted ? 0 : 1)
                    }
                    .font(.system(size: 11, weight: .medium).monospacedDigit())
                }

                InputMenu(model: model)

                if let volume = model.shownVolume {
                    Slider(value: Binding(get: { Double(volume) }, set: { model.setVolume(Float($0)) }), in: 0...1)
                        .controlSize(.small)
                        .opacity(model.isMuted ? 0.4 : 1)
                } else if model.device != nil {
                    Text(L10n.Microphone.noVolume)
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                }
            }

            Button {
                model.toggleMute()
            } label: {
                Image(systemName: model.isMuted ? "mic.slash.fill" : "mic.fill")
            }
            .buttonStyle(IconButtonStyle(tint: model.isMuted ? Palette.red : nil))
            .disabled(model.device == nil)
            .help(model.isMuted ? L10n.Microphone.unmute : L10n.Microphone.mute)
            .accessibilityLabel(model.isMuted ? L10n.Microphone.unmute : L10n.Microphone.mute)
        }
    }

    // MARK: Listeners

    private var listeners: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.Microphone.listeners)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
            if model.listeners.isEmpty {
                Text(L10n.Microphone.noListeners)
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
            } else {
                ForEach(model.listeners) { listener in
                    HStack(spacing: 8) {
                        Image(nsImage: listener.icon)
                            .resizable()
                            .interpolation(.high)
                            .frame(width: 18, height: 18)
                        Text(listener.name)
                            .font(.system(size: 12))
                            .lineLimit(1)
                        Spacer()
                        Group {
                            if model.isMuted {
                                // It's listening, but hears silence.
                                Image(systemName: "mic.slash.fill")
                                    .font(.system(size: 10))
                                    .foregroundStyle(Palette.red)
                            } else {
                                Circle().fill(Palette.amber).frame(width: 6, height: 6)
                            }
                        }
                        .frame(width: 14, height: 14)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .animation(.snappy(duration: 0.25), value: model.listeners.map(\.id))
    }
}

/// A chip with the microphone every app records from; a click lists every connected input.
private struct InputMenu: View {
    let model: MicrophoneModel

    var body: some View {
        Menu {
            ForEach(model.devices) { device in
                Button {
                    model.select(device)
                } label: {
                    if device.uid == model.device?.uid {
                        Label(device.name, systemImage: "checkmark")
                    } else {
                        Text(device.name)
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: model.device?.kind.inputSymbol ?? "mic.fill")
                    .font(.system(size: 8))
                Text(model.device?.name ?? L10n.Microphone.noInput)
                    .font(.system(size: 10, weight: .medium))
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.system(size: 7, weight: .bold))
                    .opacity(0.7)
            }
            .foregroundStyle(.secondary)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(Capsule().fill(Color.secondary.opacity(0.1)))
            .contentShape(Capsule())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(L10n.Microphone.deviceHelp)
    }
}

extension DeviceKind {
    /// Among inputs a "speaker" is a standalone microphone (USB, Bluetooth).
    var inputSymbol: String {
        switch self {
        case .speaker, .other, .airPlay: "mic.fill"
        default: symbol
        }
    }
}
