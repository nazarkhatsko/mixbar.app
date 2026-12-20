import SwiftUI
import Core
import Platform
import UI

/// The mixer's two tabs.
enum MixerTab: Hashable { case sound, microphone, camera }

/// The top of the mixer: the wordmark and the Sound / Microphone / Camera switch.
struct MixerHeader: View {
    @Binding var tab: MixerTab

    var body: some View {
        HStack(spacing: 10) {
            IconTile(symbol: "slider.vertical.3")
            Text("MixBar")
                .font(.system(size: 13, weight: .semibold))
                .fixedSize()
            Spacer()
            // Icons, so three tabs fit next to the wordmark in every language; the names are their labels.
            Picker(selection: $tab) {
                tabIcon("speaker.wave.2.fill", L10n.Mixer.tabSound).tag(MixerTab.sound)
                tabIcon("mic.fill", L10n.Microphone.title).tag(MixerTab.microphone)
                tabIcon("video.fill", L10n.Camera.title).tag(MixerTab.camera)
            } label: {
                EmptyView()
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
            .help(title(of: tab))
        }
    }

    private func tabIcon(_ symbol: String, _ title: String) -> some View {
        Image(systemName: symbol)
            .accessibilityLabel(title)
            .frame(width: 36)
    }

    private func title(of tab: MixerTab) -> String {
        switch tab {
        case .sound: L10n.Mixer.tabSound
        case .microphone: L10n.Microphone.title
        case .camera: L10n.Camera.title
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
