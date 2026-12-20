#!/usr/bin/env bash
# One-line installer for MixBar: downloads the latest GitHub release and installs it.
#
#   curl -fsSL https://raw.githubusercontent.com/nazarkhatsko/mixbar.app/main/scripts/remote-install.sh | bash
#
# Options (environment variables):
#   MIXBAR_VERSION=v1.2.0      install a specific release instead of the latest
#   MIXBAR_DEST=/Applications  install location (default: ~/Applications)
#   MIXBAR_REPO=owner/repo     install from a fork
#   MIXBAR_ZIP_URL=…           install from a specific .zip URL (e.g. file:// for testing)
set -euo pipefail

REPO="${MIXBAR_REPO:-nazarkhatsko/mixbar.app}"
VERSION="${MIXBAR_VERSION:-latest}"
DEST="${MIXBAR_DEST:-$HOME/Applications}"
APP_NAME="MixBar"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

info() { printf '\033[1;36m▸\033[0m %s\n' "$*"; }
fail() { printf '\033[1;31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

[[ "$(uname -s)" == "Darwin" ]] || fail "MixBar runs on macOS only."
OS="$(sw_vers -productVersion)"
MAJOR="$(echo "$OS" | cut -d. -f1)"
MINOR="$(echo "$OS" | cut -d. -f2)"
(( MAJOR > 14 || (MAJOR == 14 && MINOR >= 2) )) || fail "MixBar needs macOS 14.2 or later (you have $OS)."

if [[ "$VERSION" == "latest" ]]; then
    API="https://api.github.com/repos/$REPO/releases/latest"
else
    API="https://api.github.com/repos/$REPO/releases/tags/$VERSION"
fi

URL="${MIXBAR_ZIP_URL:-}"
if [[ -z "$URL" ]]; then
    info "Looking up the $VERSION release of ${REPO}…"
    URL="$(curl -fsSL "$API" | grep -o '"browser_download_url": *"[^"]*\.zip"' | head -n1 | sed -E 's/.*"(https[^"]+)"/\1/')" \
        || fail "Couldn't reach GitHub."
fi
[[ -n "$URL" ]] || fail "No .zip asset found in the $VERSION release of $REPO."

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

info "Downloading $(basename "$URL")…"
curl -fL --progress-bar "$URL" -o "$TMP/$APP_NAME.zip"
ditto -x -k "$TMP/$APP_NAME.zip" "$TMP"
[[ -d "$TMP/$APP_NAME.app" ]] || fail "The archive doesn't contain $APP_NAME.app."

info "Installing into ${DEST}…"
pkill -x "$APP_NAME" 2>/dev/null && sleep 0.5 || true
mkdir -p "$DEST"
rm -rf "$DEST/$APP_NAME.app"
ditto "$TMP/$APP_NAME.app" "$DEST/$APP_NAME.app"
# The build is not notarized — clear the quarantine flag so Gatekeeper doesn't block it.
xattr -dr com.apple.quarantine "$DEST/$APP_NAME.app" 2>/dev/null || true
"$LSREGISTER" -f "$DEST/$APP_NAME.app"

open "$DEST/$APP_NAME.app"

cat <<EOF

✓ MixBar is installed and running — look for the sliders icon in the menu bar.

  Click the icon       — Sound: volume and output for every app · Microphone · Camera
  Right-click the icon — About, Settings, Mute Microphone, Quit

To update, run the same command again. To uninstall:
  rm -rf "$DEST/$APP_NAME.app"
EOF
