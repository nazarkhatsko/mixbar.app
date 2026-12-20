<p align="right"><sub>🌐 <b>English</b> · <a href="../uk/development.md">Українська</a></sub></p>

<sub>[← MixBar](../../README.md) · [Guide](guide.md) · [Install](install.md) · [Troubleshooting](troubleshooting.md) · **Development**</sub>

# 🛠 Development

## Build from source

You need Xcode 16 or later. Build with **Xcode 26**, as CI and releases do, to get the Liquid Glass tab switch on macOS 26.

```bash
git clone https://github.com/nazarkhatsko/mixbar.app.git
cd mixbar.app
make install
```

| Command | What it does |
|---|---|
| `make install` | Build, install into `~/Applications` and launch |
| `make run` | Build and run from `build/` |
| `make build` | Build `build/MixBar.app` |
| `make test` | Run the unit tests and check the translations |
| `make package` | Release ZIP + DMG in `build/dist/` |
| `make uninstall` | Remove the app (per-app volumes are kept) |
| `make clean` | Delete build caches; run it after moving the project folder |

Environment variables: `CONFIG=debug`, `VERSION=1.2.0`, `ARCHS="arm64 x86_64"`, `SIGN_IDENTITY="Developer ID Application: …"`, `DEST=/Applications`.

The app is signed with the hardened runtime and the audio-input and camera entitlements ([`MixBar.entitlements`](../../Resources/MixBar.entitlements)); without them macOS silently gives it no sound to tap and no camera.

## Architecture

A Swift package in layers; each module depends only on the ones above it.

```
Core ─────────────┐
  ├── Platform    │
  └── UI          │
        └── Features/Mixer, Features/Settings
              └── MixBar (the app)
```

| Module | What's inside |
|---|---|
| `Core` | Volume math, per-app settings, preferences. Foundation only, unit-tested |
| `Platform` | Core Audio and AVFoundation: audio processes, devices, the microphone, cameras, `ProcessTap` |
| `UI` | Strings (`L10n`), palette, shared controls |
| `Features/Mixer` | `MixerModel`, `MicrophoneModel`, `CameraModel` and the mixer with its three tabs |
| `Features/Settings` | The Settings and About windows |
| `MixBar` | `AppDelegate`, `AppEnvironment`, the menu-bar icon, menus and windows |

### The audio path

```
app ──▶ process tap (original muted) ──▶ private aggregate device ──▶ IOProc × gain ──▶ output
```

The IOProc runs on a real-time thread: no allocations, locks or Swift runtime calls that can block. An app is taken over only when its settings need it; every other app keeps its normal audio path.

## 🌐 Translating

Every string lives under a stable key in [`Strings.swift`](../../Sources/UI/Strings.swift), with English as the default. To add a language, for example Spanish:

1. Copy `Resources/en.lproj` to `Resources/es.lproj` and translate `Localizable.strings` and `InfoPlist.strings`. Keep `%@` as it is.
2. Add `es` to `CFBundleLocalizations` in [`Info.plist`](../../Resources/Info.plist).
3. Run `make strings` to list missing keys.

The language then shows up in *Settings → App language*.

## Releases

- [`ci.yml`](../../.github/workflows/ci.yml) runs the tests and builds on every push to `main` and every pull request.
- [`release.yml`](../../.github/workflows/release.yml) runs on a `v*` tag and attaches `MixBar.dmg`, `MixBar-<version>.dmg`, `MixBar-<version>.zip` and `SHA256SUMS.txt`.

```bash
git tag -a v1.2.0 -m "MixBar 1.2.0"
git push origin v1.2.0
```

## Commit messages

[Conventional Commits](https://www.conventionalcommits.org/): `<type>(<scope>): <subject>`, English, imperative, at most 72 characters — `feat(mixer): pick an output device per app`, `fix(audio): …`, `docs: …`. One logical change per commit; `main` must always build and pass `make test`.
