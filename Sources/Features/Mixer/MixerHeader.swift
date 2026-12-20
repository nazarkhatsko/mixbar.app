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
            CapsulePicker(selection: $tab, items: [
                .init(MixerTab.sound, symbol: "speaker.wave.2.fill", title: L10n.Mixer.tabSound),
                .init(MixerTab.microphone, symbol: "mic.fill", title: L10n.Microphone.title),
                .init(MixerTab.camera, symbol: "video.fill", title: L10n.Camera.title),
            ])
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
