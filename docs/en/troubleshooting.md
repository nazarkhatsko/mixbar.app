<sub>[← MixBar](../../README.md) · [Guide](guide.md) · [Install](install.md) · **Troubleshooting** · [Development](development.md) · [Українська](../uk/troubleshooting.md)</sub>

# 🩺 Troubleshooting

### “Couldn't control the sound of …”

MixBar has no permission to capture app audio. Open **System Settings → Privacy & Security → Screen & System Audio Recording** and turn MixBar on (the mixer's *Open Settings…* button goes there). Then move the slider again.

### The slider moves but nothing changes

- The app may not be playing right now: rows marked *paused* show apps that played earlier.
- Try quitting and reopening MixBar. Taps are rebuilt from scratch.

### What is “System Sounds”?

Alerts and interface sounds (an error beep, a sent message, the charger sound) come from macOS's own sound processes. MixBar groups them into one row, so you can make alerts quieter than your music. Other background system processes are hidden.

### An app I expect is missing

MixBar lists an app once it has played sound. Background helpers without a window are hidden unless they belong to an app you have open: Safari's and Mail's web audio, for example, shows under Safari and Mail.

### An app is silent after MixBar crashed

macOS gives the sound back once MixBar's process ends. If an app stays silent, quit and reopen that app.

### macOS asks for the permission after every build

Builds from `scripts/build.sh` are signed with a stable identifier, so the permission survives rebuilds. If it keeps asking, remove MixBar from the list in Privacy & Security and allow it once more.
