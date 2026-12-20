import SwiftUI
import UI

/// The About window: the icon, name and version, the tagline, who made it, and a link to the source.
public struct AboutView: View {
    let icon: NSImage
    let version: String
    let tagline: String
    let repository: URL

    @Environment(\.openURL) private var openURL

    public init(icon: NSImage, version: String, tagline: String, repository: URL) {
        self.icon = icon
        self.version = version
        self.tagline = tagline
        self.repository = repository
    }

    public var body: some View {
        VStack(spacing: 0) {
            Image(nsImage: icon)
                .resizable()
                .frame(width: 96, height: 96)
                .shadow(color: .black.opacity(0.18), radius: 10, y: 5)
                .padding(.bottom, 14)

            Text("MixBar")
                .font(.system(size: 22, weight: .bold))
            Text(L10n.About.version(version))
                .font(.system(size: 11, weight: .medium).monospacedDigit())
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Capsule().fill(.primary.opacity(0.07)))
                .padding(.top, 6)

            Text(tagline)
                .font(.system(size: 13, weight: .medium))
                .multilineTextAlignment(.center)
                .padding(.top, 16)
            Text(L10n.About.madeBy)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 4)

            Button { openURL(repository) } label: {
                Label(L10n.About.source, systemImage: "chevron.left.forwardslash.chevron.right")
            }
            .buttonStyle(FooterButtonStyle())
            .help(repository.absoluteString)
            .padding(.top, 18)
        }
        .fixedSize()
        .padding(.horizontal, 36)
        .padding(.top, 28)
        .padding(.bottom, 24)
        .frame(minWidth: 300)
    }
}
