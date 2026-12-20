<sub>[← MixBar](../../README.md) · [Guide](guide.md) · [Install](install.md) · [Troubleshooting](troubleshooting.md) · **Development** · [Українська](../uk/development.md)</sub>

# 🛠 Development

## Build from source

You need Xcode 16 or later for Swift Testing; MixBar runs on macOS 14.2 and later. Build with Xcode 26, as CI and releases do, to get the Liquid Glass tab switch on macOS 26; older Xcode draws a plain capsule instead.

```bash
git clone https://github.com/nazarkhatsko/mixbar.app.git
cd mixbar.app
make install
```

| Command | What it does |
|---|---|
| `make install` | Build, install into `~/Applications` and launch |
| `make build` | Build `build/MixBar.app` |
| `make run` | Build and run from `build/` |
| `make test` | Run the unit tests |
| `make package` | Release ZIP + DMG in `build/dist/` |
| `make uninstall` | Remove the app (per-app volumes are kept) |
| `make clean` | Delete build caches. Run it after moving the project folder |

Environment variables: `CONFIG=debug`, `VERSION=1.2.0`, `ARCHS="arm64 x86_64"`, `SIGN_IDENTITY="Developer ID Application: …"`, `DEST=/Applications`.

## Releases

- **CI:** [`ci.yml`](../../.github/workflows/ci.yml) runs the tests and builds every push to `main` and every pull request.
- **Release:** [`release.yml`](../../.github/workflows/release.yml) runs when a `v*` tag is pushed or a release is published. It builds a universal app and attaches `MixBar.dmg`, `MixBar-<version>.dmg`, `MixBar-<version>.zip` and `SHA256SUMS.txt`.

```bash
git tag v0.1.0
git push origin v0.1.0
```

## 🌐 Translating MixBar

Every string lives under a stable key in [`Strings.swift`](../../Sources/UI/Strings.swift); the English text is the default. To add an interface language, for example Spanish:

1. Copy `Resources/en.lproj` to `Resources/es.lproj`.
2. Translate the values in `Localizable.strings` and `InfoPlist.strings`. Keep `%@` as it is.
3. Add `es` to `CFBundleLocalizations` in [`Resources/Info.plist`](../../Resources/Info.plist).
4. Run `make strings`: it lists missing keys and `%@` that don't match English.

The new language shows up in *Settings → App language* by itself.

## Architecture

MixBar is a Swift package split into layers. Each module depends only on the layers above it, so the model knows nothing about AppKit and a screen knows nothing about windows.

```
Core ─────────────┐
  ├── Platform    │
  └── UI          │
        └── Features/Mixer, Features/Settings
              └── MixBar (the app)
```

| Module | What's inside |
|---|---|
| `Core` | Volume math, per-app settings and the theme (`Preferences`), language names, grouping helper processes under their app. Foundation only, unit-tested |
| `Platform` | Core Audio: audio processes, output and input devices (`AudioInput`: default microphone, volume, mute), cameras and the camera preview (`Cameras`, `CameraPreview`), `ProcessTap` (tap → aggregate device → gain → output), app names and icons, the interface language override (`InterfaceLanguage`) |
| `UI` | Strings (`L10n`), palette, level meter, buttons, environment values |
| `Features/Mixer` | `MixerModel` (which apps play, taking them over), `MicrophoneModel` (input device, mute, who is listening), `CameraModel` (cameras and the preview) and the mixer screen with its Sound, Microphone and Camera tabs |
| `Features/Settings` | The Settings window (theme and app language) and the About window |
| `MixBar` | `main.swift`, `AppDelegate`, the composition root (`AppEnvironment`), the menu-bar icon, menus and the Settings and About windows |

### The audio path

```
app ──▶ process tap (original muted) ──▶ private aggregate device ──▶ IOProc × gain ──▶ output
```

The IOProc runs on a real-time thread: no allocations, no locks. Gain and peak level are shared through plain `Float` pointers.
