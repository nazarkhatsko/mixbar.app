import SwiftUI
import Core
import Platform
import UI

/// The Settings window: theme and interface language.
public struct SettingsView: View {
    @Environment(Preferences.self) private var preferences
    @Environment(InterfaceLanguage.self) private var interfaceLanguage

    private static let automatic = "auto"

    public init() {}

    public var body: some View {
        @Bindable var preferences = preferences

        Form {
            Section {
                Picker(L10n.Settings.appearance, selection: $preferences.appearance) {
                    ForEach(Appearance.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                }
                .pickerStyle(.segmented)

                Picker(L10n.Settings.appLanguage, selection: interfaceChoice) {
                    Text(L10n.Settings.appLanguageSystem(Languages.nativeName(interfaceLanguage.systemLanguage)))
                        .tag(Self.automatic)
                    Divider()
                    ForEach(interfaceLanguage.available, id: \.self) { Text(Languages.nativeName($0)).tag($0) }
                }

                if interfaceLanguage.needsRelaunch {
                    HStack {
                        Label(L10n.Settings.restartNeeded, systemImage: "arrow.clockwise.circle.fill")
                            .foregroundStyle(Palette.blue)
                        Spacer()
                        Button(L10n.Settings.restart) { interfaceLanguage.relaunch() }
                            .buttonStyle(.borderedProminent)
                    }
                }
            } header: {
                Label(L10n.Settings.sectionInterface, systemImage: "paintbrush")
            } footer: {
                Text(L10n.Settings.footer)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// The interface-language picker: `automatic` or a language code.
    private var interfaceChoice: Binding<String> {
        Binding(get: { interfaceLanguage.override ?? Self.automatic },
                set: { interfaceLanguage.set($0 == Self.automatic ? nil : $0) })
    }
}
