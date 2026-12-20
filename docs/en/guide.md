<p align="right"><sub>🌐 <b>English</b> · <a href="../uk/guide.md">Українська</a></sub></p>

<sub>[← MixBar](../../README.md) · **Guide** · [Install](install.md) · [Troubleshooting](troubleshooting.md) · [Development](development.md)</sub>

# 📖 Guide

Click the sliders icon in the menu bar to open the mixer. The switch at the top picks a tab: 🔊 **Sound**, 🎙 **Microphone** or 📷 **Camera**. Right-click the icon for *About MixBar*, *Settings…*, *Mute Microphone* and *Quit MixBar*.

## 🔊 Sound

Every app that plays sound gets its own row.

| Control | What it does |
|---|---|
| **Slider** | 0 % is silent, 100 % is unchanged, up to 150 % boosts a quiet app (the number turns amber) |
| **Device** chip | Where this app plays. Grey follows the system output; pick a device to send just this app there, e.g. Spotify to a Bluetooth speaker |
| **Speaker button** | Mute or unmute the app; the slider keeps its place |
| **Meter** | How loud the app is right now |

**Playing now**, under the apps, shows each device with the apps playing on it. An app that has been silent for a few seconds is marked *paused*.

## 🎙 Microphone

The microphone is one setting for the whole Mac: macOS has no per-app input.

| Control | What it does |
|---|---|
| **Device** chip | The microphone every app records from |
| **Slider** | Input volume (hidden for microphones that have none) |
| **Microphone button** | Mute or unmute it for every app. The menu-bar icon turns into a crossed-out microphone while it's muted |

**Listening now** shows the apps recording right now, such as Zoom or a browser tab in a call. Quitting MixBar always unmutes the microphone.

## 📷 Camera

Check how you look before a call.

| Control | What it does |
|---|---|
| **Show Preview** | Turns the camera on. The camera light is on while you see it; *Hide*, another tab or closing the mixer turns it off |
| **Mirror** | On: you as in a mirror. Off: as others in a call see you. Changes only this preview |
| **Cameras** | With more than one (built in, iPhone, USB), click the one to preview |

## ⚙️ Settings

Open from the mixer's footer or with ⌘,.

- **Appearance:** *Auto* follows your Mac, or pick *Light* or *Dark*.
- **App language:** English or Ukrainian; *Automatic* follows your Mac.

## 💡 Good to know

- **Apps you never touched play exactly as before.** MixBar steps in only when you change an app's volume, mute it or pick its device, and gives every app its normal sound back when it quits.
- **Your settings stick.** Volume, mute and device are remembered per app and applied the next time it plays.
- **Helpers are grouped.** Browsers and Electron apps play through helper processes; they show as one row under the app you know.
- **System Sounds** is one row for alerts and interface sounds, so they can be quieter than your music.
