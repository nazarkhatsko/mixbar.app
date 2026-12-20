<p align="right"><sub>🌐 <b>English</b> · <a href="../uk/troubleshooting.md">Українська</a></sub></p>

<sub>[← MixBar](../../README.md) · [Guide](guide.md) · [Install](install.md) · **Troubleshooting** · [Development](development.md)</sub>

# 🩺 Troubleshooting

### “Couldn't control the sound of …”

MixBar isn't allowed to capture app audio. Open **System Settings → Privacy & Security → Screen & System Audio Recording** (the *Open Settings…* button in the mixer takes you there), turn MixBar on and move the slider again.

### The slider moves but nothing changes

- The app may not be playing right now: rows marked *paused* played earlier.
- Quit and reopen MixBar to set everything up from scratch.

### An app is missing

An app shows up once it plays sound. Background helpers show under the app they belong to — Safari's web audio under Safari.

### An app stays silent after MixBar crashed

macOS gives the sound back when MixBar quits. If an app is still silent, quit and reopen that app.

### The microphone stays muted

Open MixBar again: it unmutes the microphone at launch. Or unmute it on the *Microphone* tab.

### The camera preview says access is denied

Open **System Settings → Privacy & Security → Camera** (the button in the preview takes you there) and turn MixBar on. If MixBar isn't in the list, reset the permission and press *Show Preview* again:

```bash
tccutil reset Camera local.mixbar.app
```

### macOS says the app is damaged or from an unidentified developer

The app isn't notarized. Right-click MixBar → **Open**, or run:

```bash
xattr -dr com.apple.quarantine /Applications/MixBar.app
```
