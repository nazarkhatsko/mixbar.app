// swift-tools-version:6.0
import PackageDescription

// Layers (each depends only on the ones above it):
//
//   Core             volume math, per-app settings, app grouping — Foundation only, unit-tested
//   Platform         macOS integrations: Core Audio processes, devices, process taps, app identity
//   UI               design system, strings, environment values — SwiftUI, no app state
//   Features/*       one module per screen: Mixer, Settings
//   MixBar            the app: composition root, status item, menus
let package = Package(
    name: "MixBar",
    platforms: [.macOS("14.2")],
    products: [
        .executable(name: "MixBar", targets: ["MixBar"]),
    ],
    targets: [
        .target(name: "Core"),
        .target(name: "Platform", dependencies: ["Core"]),
        .target(name: "UI", dependencies: ["Core"]),
        .target(name: "MixerFeature", dependencies: ["Core", "Platform", "UI"], path: "Sources/Features/Mixer"),
        .target(name: "SettingsFeature", dependencies: ["Core", "Platform", "UI"], path: "Sources/Features/Settings"),
        .executableTarget(
            name: "MixBar",
            dependencies: ["Core", "Platform", "UI", "MixerFeature", "SettingsFeature"]
        ),
        .testTarget(name: "CoreTests", dependencies: ["Core"]),
    ],
    swiftLanguageModes: [.v5]
)
