import SwiftUI
import Core
import Platform
import UI

/// The Settings window: theme and interface language.
public struct SettingsView: View {
    public init() {}

    public var body: some View {
        SettingsScreen()
            .frame(width: 440)
            .fixedSize(horizontal: false, vertical: true)
            .retroChassis()
            .retroThemed()
    }
}

private struct SettingsScreen: View {
    @Environment(Preferences.self) private var preferences
    @Environment(InterfaceLanguage.self) private var interfaceLanguage
    @Environment(\.retro) private var retro

    var body: some View {
        @Bindable var preferences = preferences

        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ChromeWordmark(size: 15)
                Spacer()
                Label(L10n.Settings.sectionInterface, systemImage: "paintbrush.pointed.fill")
                    .retroLabel()
            }
            .padding(.horizontal, 2)

            VStack(spacing: 0) {
                row(L10n.Settings.appearance) {
                    RetroSegmentedPicker(selection: $preferences.appearance,
                                         options: Appearance.allCases.map { ($0, $0.title) })
                }
                divider
                row(L10n.Settings.appLanguage) { languageMenu }

                if interfaceLanguage.needsRelaunch {
                    divider
                    HStack {
                        Label(L10n.Settings.restartNeeded, systemImage: "arrow.clockwise.circle.fill")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(retro.ink)
                        Spacer()
                        Button(L10n.Settings.restart) { interfaceLanguage.relaunch() }
                            .buttonStyle(PillButtonStyle(prominent: true))
                    }
                    .padding(.vertical, 8)
                }
            }
            .retroPanel(padding: 12)

            Text(L10n.Settings.footer)
                .font(.system(size: 11))
                .foregroundStyle(retro.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 4)
        }
        .padding(16)
    }

    private func row<Control: View>(_ title: String, @ViewBuilder control: () -> Control) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(retro.ink)
            Spacer()
            control()
        }
        .padding(.vertical, 8)
    }

    private var divider: some View {
        Rectangle()
            .fill(LinearGradient(colors: [retro.bevelDark.opacity(0.5), retro.bevelLight.opacity(0.6)],
                                 startPoint: .top, endPoint: .bottom))
            .frame(height: 2)
    }

    /// Automatic (the Mac's language) or one of the languages in the bundle.
    private var languageMenu: some View {
        let current = interfaceLanguage.override
        let automatic = L10n.Settings.appLanguageSystem(Languages.nativeName(interfaceLanguage.systemLanguage))
        return Menu {
            Button {
                interfaceLanguage.set(nil)
            } label: {
                item(automatic, selected: current == nil)
            }
            Divider()
            ForEach(interfaceLanguage.available, id: \.self) { code in
                Button {
                    interfaceLanguage.set(code)
                } label: {
                    item(Languages.nativeName(code), selected: current == code)
                }
            }
        } label: {
            HStack(spacing: 6) {
                LCDText(current.map(Languages.nativeName) ?? automatic, size: 10.5)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(retro.inkSoft)
            }
            .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .accessibilityLabel(L10n.Settings.appLanguage)
    }

    @ViewBuilder
    private func item(_ title: String, selected: Bool) -> some View {
        if selected { Label(title, systemImage: "checkmark") } else { Text(title) }
    }
}
