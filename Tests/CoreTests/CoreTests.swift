import Foundation
import Testing
@testable import Core

// MARK: - Helpers

private func scratchDefaults() -> UserDefaults {
    UserDefaults(suiteName: "mixbar-tests-\(UUID().uuidString)")!
}

// MARK: - Volume

@Suite struct VolumeTests {
    @Test func clampsToTheSliderRange() {
        #expect(Volume.clamp(-0.2) == 0)
        #expect(Volume.clamp(0.4) == 0.4)
        #expect(Volume.clamp(3) == 1.5)
    }

    @Test func muteSilencesWithoutForgettingTheVolume() {
        #expect(Volume.gain(volume: 0.8, muted: true) == 0)
        #expect(Volume.gain(volume: 0.8, muted: false) == 0.8)
    }

    @Test func untouchedAppsKeepTheirNormalPath() {
        #expect(!Volume.needsProcessing(volume: 1, muted: false))
        #expect(Volume.needsProcessing(volume: 0.99, muted: false))
        #expect(Volume.needsProcessing(volume: 1, muted: true))
        #expect(Volume.needsProcessing(volume: 1.2, muted: false))
    }

    @Test func percentRounds() {
        #expect(Volume.percent(0.755) == 76)
        #expect(Volume.percent(1.5) == 150)
    }
}

// MARK: - Grouping

@Suite struct AppGroupingTests {
    let running = ["com.google.Chrome", "com.spotify.client", "com.apple.Music", "com.google.Chrome.app.abc"]

    @Test func helpersBelongToTheirApp() {
        #expect(AppGrouping.owner(of: "com.google.Chrome.helper.Renderer", among: running) == "com.google.Chrome")
        #expect(AppGrouping.owner(of: "com.spotify.client", among: running) == "com.spotify.client")
    }

    @Test func picksTheMostSpecificApp() {
        #expect(AppGrouping.owner(of: "com.google.Chrome.app.abc.helper", among: running) == "com.google.Chrome.app.abc")
    }

    @Test func doesNotMatchAppsThatOnlyShareAPrefix() {
        #expect(AppGrouping.owner(of: "com.apple.MusicHelper", among: running) == nil)
        #expect(AppGrouping.owner(of: "com.apple.WebKit.GPU", among: running) == nil)
    }

}

// MARK: - Rows (real processes seen on macOS 26)

@Suite struct AppRowTests {
    let apps = [
        AppGrouping.App(bundleID: "com.google.Chrome", name: "Google Chrome"),
        AppGrouping.App(bundleID: "com.apple.Safari", name: "Safari"),
        AppGrouping.App(bundleID: "com.apple.mail", name: "Mail"),
        AppGrouping.App(bundleID: "net.whatsapp.WhatsApp", name: "WhatsApp"),
    ]

    func row(_ process: AppGrouping.Process) -> AppGrouping.Row {
        AppGrouping.row(for: process, apps: apps)
    }

    @Test func systemSoundsGetOneRow() {
        #expect(row(.init(executableName: "systemsoundserverd")) == .systemSounds)
        #expect(row(.init(bundleID: "com.apple.PowerChime", executableName: "PowerChime", policy: .accessory)) == .systemSounds)
    }

    @Test func helpersAndExtensionsJoinTheirApp() {
        #expect(row(.init(bundleID: "com.google.Chrome.helper", policy: .accessory)) == .app(bundleID: "com.google.Chrome"))
        #expect(row(.init(bundleID: "net.whatsapp.WhatsApp.ServiceExtension")) == .app(bundleID: "net.whatsapp.WhatsApp"))
    }

    @Test func webKitMediaProcessJoinsTheAppThatUsesIt() {
        let safari = AppGrouping.Process(bundleID: "com.apple.WebKit.GPU", appName: "Safari Graphics and Media", policy: .accessory)
        let mail = AppGrouping.Process(bundleID: "com.apple.WebKit.GPU", appName: "Mail Graphics and Media", policy: .accessory)
        #expect(row(safari) == .app(bundleID: "com.apple.Safari"))
        #expect(row(mail) == .app(bundleID: "com.apple.mail"))
    }

    @Test func appsAndThirdPartyMenuBarAppsAreShown() {
        #expect(row(.init(bundleID: "com.spotify.client", appName: "Spotify", policy: .regular)) == .standalone)
        #expect(row(.init(bundleID: "com.example.radio", appName: "Radio", policy: .accessory)) == .standalone)
    }

    @Test func daemonsAndSystemAgentsAreHidden() {
        #expect(row(.init(bundleID: "com.apple.audiomxd")) == .hidden)
        #expect(row(.init(bundleID: "com.apple.CoreSpeech", executableName: "corespeechd")) == .hidden)
        #expect(row(.init(bundleID: "com.apple.controlcenter", appName: "Control Centre", policy: .accessory)) == .hidden)
        #expect(row(.init(bundleID: "com.apple.SiriNCService", appName: "SiriNCService", policy: .prohibited)) == .hidden)
        #expect(row(.init(executableName: "")) == .hidden)
    }
}

// MARK: - Preferences

@Suite @MainActor struct PreferencesTests {
    @Test func remembersVolumeAndMutePerApp() {
        let defaults = scratchDefaults()
        let prefs = Preferences(defaults: defaults)
        prefs.setVolume(0.4, for: "com.spotify.client")
        prefs.setMuted(true, for: "com.google.Chrome")

        let reloaded = Preferences(defaults: defaults)
        #expect(reloaded.settings(for: "com.spotify.client") == AppSettings(volume: 0.4, muted: false))
        #expect(reloaded.settings(for: "com.google.Chrome").muted)
        #expect(reloaded.settings(for: "com.apple.Music") == .default)
    }

    @Test func appsBackAtDefaultsAreForgotten() {
        let prefs = Preferences(defaults: scratchDefaults())
        prefs.setVolume(0.5, for: "x")
        prefs.setVolume(1, for: "x")
        #expect(prefs.apps.isEmpty)
    }

    @Test func clampsStoredVolume() {
        let prefs = Preferences(defaults: scratchDefaults())
        prefs.setVolume(9, for: "x")
        #expect(prefs.settings(for: "x").volume == 1.5)
    }

    @Test func remembersTheOutputPerApp() {
        let defaults = scratchDefaults()
        let speaker = OutputChoice(uid: "BT-JBL", name: "JBL Flip")
        Preferences(defaults: defaults).setOutput(speaker, for: "com.spotify.client")

        let reloaded = Preferences(defaults: defaults)
        #expect(reloaded.settings(for: "com.spotify.client").output == speaker)
        reloaded.setOutput(nil, for: "com.spotify.client")
        #expect(reloaded.apps.isEmpty)
    }

    @Test func readsSettingsSavedBeforeOutputsExisted() {
        let defaults = scratchDefaults()
        defaults.set(Data(#"{"com.spotify.client":{"volume":0.5,"muted":false}}"#.utf8), forKey: "apps")
        #expect(Preferences(defaults: defaults).settings(for: "com.spotify.client") == AppSettings(volume: 0.5))
    }
}

// MARK: - Outputs

@Suite struct OutputTests {
    let speaker = OutputChoice(uid: "BT-JBL", name: "JBL Flip")

    @Test func anOwnDeviceNeedsATapEvenAtFullVolume() {
        #expect(AppSettings(output: speaker).needsProcessing)
        #expect(!AppSettings().needsProcessing)
    }

    @Test func playsOnTheChosenDeviceWhileItIsConnected() {
        #expect(OutputChoice.resolve(speaker, connected: ["BuiltIn", "BT-JBL"], systemOutput: "BuiltIn") == "BT-JBL")
    }

    @Test func fallsBackToTheSystemOutputWhenTheDeviceIsGone() {
        #expect(OutputChoice.resolve(speaker, connected: ["BuiltIn"], systemOutput: "BuiltIn") == "BuiltIn")
        #expect(OutputChoice.resolve(nil, connected: ["BuiltIn", "BT-JBL"], systemOutput: "BuiltIn") == "BuiltIn")
    }
}

// MARK: - Migration

@Suite struct LegacyMigrationTests {
    @Test func bringsSettingsOverFromFaderOnce() {
        let defaults = scratchDefaults()
        let legacy = scratchDefaults()
        let old = Data(#"{"com.spotify.client":{"volume":0.5,"muted":false}}"#.utf8)
        legacy.set(old, forKey: "apps")

        LegacyMigration.run(defaults: defaults, legacy: legacy)
        #expect(defaults.data(forKey: "apps") == old)

        defaults.removeObject(forKey: "apps")
        LegacyMigration.run(defaults: defaults, legacy: legacy)
        #expect(defaults.data(forKey: "apps") == nil) // only once
    }

    @Test func keepsSettingsMadeInMixBar() {
        let defaults = scratchDefaults()
        let legacy = scratchDefaults()
        let current = Data(#"{"x":{"volume":0.2,"muted":true}}"#.utf8)
        defaults.set(current, forKey: "apps")
        legacy.set(Data(#"{}"#.utf8), forKey: "apps")

        LegacyMigration.run(defaults: defaults, legacy: legacy)
        #expect(defaults.data(forKey: "apps") == current)
    }
}

// MARK: - Appearance & languages

@Suite @MainActor struct AppearanceTests {
    @Test func followsTheMacUntilChosen() {
        #expect(Preferences(defaults: scratchDefaults()).appearance == .system)
    }

    @Test func remembersTheTheme() {
        let defaults = scratchDefaults()
        Preferences(defaults: defaults).appearance = .dark
        #expect(Preferences(defaults: defaults).appearance == .dark)
    }

    @Test func ignoresAnUnknownStoredTheme() {
        let defaults = scratchDefaults()
        defaults.set("sepia", forKey: "appearance")
        #expect(Preferences(defaults: defaults).appearance == .system)
    }
}

@Suite struct LanguagesTests {
    @Test func namesLanguagesInThemselves() {
        #expect(Languages.nativeName("uk") == "Українська")
        #expect(Languages.nativeName("en") == "English")
    }
}

// MARK: - Routing

@Suite struct RoutingTests {
    @Test func systemOutputFirstThenTheBusiestDevice() {
        let apps = [("Safari", "speaker"), ("Spotify", "airpods"), ("Music", "airpods"), ("Zoom", "mac"), ("Mail", nil)]
        let routes = Routing.group(apps, device: { $0.1 }, systemOutput: "mac")
        #expect(routes.map(\.device) == ["mac", "airpods", "speaker"])
        #expect(routes[1].apps.map(\.0) == ["Spotify", "Music"])
    }

    @Test func equalDevicesKeepTheirOrder() {
        let routes = Routing.group([("A", "x"), ("B", "y")], device: { $0.1 }, systemOutput: nil)
        #expect(routes.map(\.device) == ["x", "y"])
    }

    @Test func recognizesDeviceKinds() {
        #expect(DeviceKind.of(transport: .builtIn, name: "MacBook Pro Speakers") == .laptop)
        #expect(DeviceKind.of(transport: .builtIn, name: "External Headphones") == .headphones)
        #expect(DeviceKind.of(transport: .builtIn, name: "Mac mini Speakers") == .computer)
        #expect(DeviceKind.of(transport: .bluetooth, name: "Nazar's AirPods Pro") == .airPods)
        #expect(DeviceKind.of(transport: .bluetooth, name: "WH-1000XM5 Headphones") == .headphones)
        #expect(DeviceKind.of(transport: .bluetooth, name: "JBL Flip 6") == .speaker)
        #expect(DeviceKind.of(transport: .display, name: "LG UltraFine") == .display)
        #expect(DeviceKind.of(transport: .airPlay, name: "Living Room") == .airPlay)
        #expect(DeviceKind.of(transport: .usb, name: "Blue Yeti") == .speaker) // shown as a microphone among inputs
    }
}

// MARK: - Microphone

@Suite @MainActor struct MicrophoneMuteTests {
    @Test func remembersHowTheMicrophoneWasMuted() {
        let defaults = scratchDefaults()
        Preferences(defaults: defaults).microphoneMute = MicrophoneMute(uid: "BuiltInMic", restoreVolume: 0.7)
        #expect(Preferences(defaults: defaults).microphoneMute == MicrophoneMute(uid: "BuiltInMic", restoreVolume: 0.7))
    }

    @Test func forgetsItOnceUnmuted() {
        let defaults = scratchDefaults()
        Preferences(defaults: defaults).microphoneMute = MicrophoneMute(uid: "BuiltInMic")
        Preferences(defaults: defaults).microphoneMute = nil
        #expect(Preferences(defaults: defaults).microphoneMute == nil)
    }
}

// MARK: - Camera

@Suite @MainActor struct CameraMirrorTests {
    @Test func mirrorsUntilTurnedOff() {
        let defaults = scratchDefaults()
        #expect(Preferences(defaults: defaults).cameraMirrored)
        Preferences(defaults: defaults).cameraMirrored = false
        #expect(!Preferences(defaults: defaults).cameraMirrored)
    }
}
