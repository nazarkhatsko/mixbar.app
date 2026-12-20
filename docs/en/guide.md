<sub>[← MixBar](../../README.md) · **Guide** · [Install](install.md) · [Troubleshooting](troubleshooting.md) · [Development](development.md) · [Українська](../uk/guide.md)</sub>

# 📖 Guide

## The mixer

Click the sliders icon in the menu bar. You see every app that is playing sound, or has played since MixBar started:

- **Bars in the header:** dance with the loudest app MixBar controls and settle into dots when it goes quiet. Other apps aren't measured: macOS only says their audio stream is open, which many apps keep open while paused, so for them the bars stand still at half height. An app measured silent for 2 seconds shows as *paused* and leaves the device chips.
- **Chips under the title:** where the sound goes. One chip per device with the icons of the apps playing on it (hover for the full list), the system output when nothing plays, and counters for muted (red) and boosted (amber) apps.
- **Slider:** 0% is silent, 100% is unchanged, up to 150% boosts a quiet app. The percentage turns amber above 100%.
- **Meter:** how loud the app is right now. It shows once MixBar controls the app's sound.
- **Device** (the chip under the app's name): where this app plays. Click it to pick a device of its own, for example Spotify on a Bluetooth speaker and Safari on the MacBook speakers. Grey means *System Output*: the app follows whatever macOS plays through. Blue means a device picked for this app. If the device disconnects, the app moves to the system output and goes back once the device returns.
- **Speaker button:** mute or unmute the app. The slider keeps its position.

Right-click the icon for *About*, *Settings* and *Quit*.

## Settings

Open *Settings…* from the mixer's footer or the right-click menu (⌘,):

- **Appearance:** *Auto* follows your Mac, or pick *Light* or *Dark* for MixBar alone.
- **App language:** English or Ukrainian. *Automatic* uses your Mac's language. A new language takes effect after *Restart Now*.

## How it works

Apps you never touched play exactly as before. When you move an app's slider away from 100% (or mute it), MixBar takes over that app's sound with a Core Audio *process tap*. It mutes the original, applies your volume and plays the result on the same output. When you quit MixBar, every app gets its normal sound back.

Browsers and Electron apps play sound from helper processes. MixBar shows them under the app you know, with one slider.

## Remembered settings

Volumes, mute and output devices are saved per app. The next time the app plays sound, MixBar applies them right away.

When you switch the output (for example, connect AirPods), MixBar follows it automatically.
