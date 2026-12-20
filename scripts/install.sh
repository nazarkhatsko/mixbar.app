#!/usr/bin/env bash
# Builds and installs MixBar into ~/Applications (or DEST=/Applications ./scripts/install.sh) and launches it.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${DEST:-$HOME/Applications}"
APP_NAME="MixBar"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

"$ROOT/scripts/build.sh"

echo "▸ Stopping the running $APP_NAME (if any)…"
pkill -x "$APP_NAME" 2>/dev/null || true
sleep 0.5

echo "▸ Installing into ${DEST}…"
mkdir -p "$DEST"
rm -rf "$DEST/$APP_NAME.app"
ditto "$ROOT/build/$APP_NAME.app" "$DEST/$APP_NAME.app"

echo "▸ Registering the app…"
"$LSREGISTER" -u "$ROOT/build/$APP_NAME.app" 2>/dev/null || true # avoid a duplicate in Spotlight / Open With
"$LSREGISTER" -f "$DEST/$APP_NAME.app"

open "$DEST/$APP_NAME.app"

cat <<EOF

✓ MixBar is installed and running — look for the sliders icon in the menu bar.

  Click the icon       — Sound: volume and output for every app · Microphone · Camera
  Right-click the icon — About, Settings, Mute Microphone, Quit

The first time you move a slider, macOS asks to allow audio recording: MixBar needs it
to take over the app's sound. Change it later in System Settings → Privacy & Security
→ Screen & System Audio Recording.
EOF
