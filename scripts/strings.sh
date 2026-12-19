#!/usr/bin/env bash
# Checks the translations: every key in Sources/UI/Strings.swift must be in each
# Resources/<lang>.lproj/Localizable.strings (and nothing else), with the same placeholders
# as English, and every .strings file must parse.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

keys() { grep -o '^"[^"]*"' "$1" | tr -d '"' | sort; }
placeholders() { sed -n "s/^\"$2\" = \"\(.*\)\";$/\1/p" "$1" | grep -o '%[@a-z]*' | sort | tr '\n' ' '; }

SOURCE_KEYS="$(grep -o 'localized: "[^"]*"' Sources/UI/Strings.swift | cut -d'"' -f2 | sort)"
EN="Resources/en.lproj/Localizable.strings"
status=0

for file in Resources/*.lproj/*.strings; do
    plutil -lint -s "$file" || status=1
done

for file in Resources/*.lproj/Localizable.strings; do
    lang="$(basename "$(dirname "$file")" .lproj)"
    missing="$(comm -23 <(echo "$SOURCE_KEYS") <(keys "$file"))"
    extra="$(comm -13 <(echo "$SOURCE_KEYS") <(keys "$file"))"
    [[ -n "$missing" ]] && { echo "✗ $lang: missing keys:"; echo "$missing" | sed 's/^/    /'; status=1; }
    [[ -n "$extra" ]] && { echo "✗ $lang: keys not in Strings.swift:"; echo "$extra" | sed 's/^/    /'; status=1; }
    for key in $(keys "$file"); do
        if [[ "$(placeholders "$file" "$key")" != "$(placeholders "$EN" "$key")" ]]; then
            echo "✗ $lang: placeholders differ from English in \"$key\""
            status=1
        fi
    done
    [[ $status -eq 0 ]] && echo "✓ $lang: $(keys "$file" | wc -l | tr -d ' ') strings"
done

if ! grep -q "<string>uk</string>" Resources/Info.plist; then
    echo "✗ Info.plist: CFBundleLocalizations doesn't list every language"; status=1
fi
for dir in Resources/*.lproj; do
    lang="$(basename "$dir" .lproj)"
    grep -q "<string>$lang</string>" Resources/Info.plist || { echo "✗ Info.plist: add $lang to CFBundleLocalizations"; status=1; }
done

exit $status
