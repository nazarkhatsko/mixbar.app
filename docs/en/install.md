<p align="right"><sub>🌐 <b>English</b> · <a href="../uk/install.md">Українська</a></sub></p>

<sub>[← MixBar](../../README.md) · [Guide](guide.md) · **Install** · [Troubleshooting](troubleshooting.md) · [Development](development.md)</sub>

# 🚀 Install

**Requires** macOS 14.2 or later, on Apple silicon or Intel.

## Download

1. Download **[MixBar.dmg](https://github.com/nazarkhatsko/mixbar.app/releases/latest/download/MixBar.dmg)** from the latest release.
2. Open it and drag **MixBar** into *Applications*.
3. The app isn't notarized, so open it the first time with right-click → **Open**.

If macOS still blocks it, run:

```bash
xattr -dr com.apple.quarantine /Applications/MixBar.app
```

All versions are on the [Releases](https://github.com/nazarkhatsko/mixbar.app/releases) page.

## One-line install

```bash
curl -fsSL https://raw.githubusercontent.com/nazarkhatsko/mixbar.app/main/scripts/remote-install.sh | bash
```

This installs the latest release into `~/Applications` and launches it. Run it again any time to update.

## From source

See [Development](development.md).

## Permissions

macOS asks once, when a feature first needs it:

| Permission | When | Why |
|---|---|---|
| **Audio recording** | You first move a slider | To take over that app's sound. Nothing is recorded or saved |
| **Camera** | You first press *Show Preview* | For the preview. Nothing leaves your Mac |

## Uninstall

```bash
rm -rf ~/Applications/MixBar.app /Applications/MixBar.app   # the app
defaults delete local.mixbar.app                            # your per-app volumes (optional)
```
