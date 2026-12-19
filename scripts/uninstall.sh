#!/usr/bin/env bash
# Removes MixBar from ~/Applications and /Applications. Per-app volumes stay in UserDefaults
# (delete them with: defaults delete local.mixbar.app).
set -euo pipefail

APP_NAME="MixBar"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

pkill -x "$APP_NAME" 2>/dev/null && sleep 0.5 || true

for dir in "$HOME/Applications" "/Applications"; do
    if [[ -d "$dir/$APP_NAME.app" ]]; then
        echo "▸ Removing $dir/$APP_NAME.app…"
        "$LSREGISTER" -u "$dir/$APP_NAME.app" 2>/dev/null || true
        rm -rf "$dir/$APP_NAME.app"
    fi
done

echo "✓ MixBar is removed. Your per-app volumes are kept."
