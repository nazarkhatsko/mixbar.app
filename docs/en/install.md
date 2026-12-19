<sub>[← MixBar](../../README.md) · [Guide](guide.md) · **Install** · [Troubleshooting](troubleshooting.md) · [Development](development.md) · [Українська](../uk/install.md)</sub>

# 🚀 Install

MixBar needs **macOS 14.2** or later.

## Disk image

1. Download [**MixBar.dmg**](https://github.com/nazarkhatsko/mixbar.app/releases/latest/download/MixBar.dmg).
2. Open it and drag MixBar into *Applications*.
3. The app is not notarized. If macOS blocks it, right-click MixBar → **Open**, or run:

```bash
xattr -dr com.apple.quarantine /Applications/MixBar.app
```

## Terminal

```bash
curl -fsSL https://raw.githubusercontent.com/nazarkhatsko/mixbar.app/main/scripts/remote-install.sh | bash
```

Run the same command again to update. Options: `MIXBAR_VERSION=v1.2.0`, `MIXBAR_DEST=/Applications`.

## From source

```bash
git clone https://github.com/nazarkhatsko/mixbar.app.git
cd mixbar.app
make install
```

## Permission

The first time you move a slider, macOS asks to allow **audio recording**. MixBar needs it to take over an app's sound. Nothing is recorded or saved.

## Uninstall

```bash
make uninstall
```

or delete `MixBar.app`. Per-app volumes stay in `local.mixbar.app` preferences: `defaults delete local.mixbar.app` removes them.
