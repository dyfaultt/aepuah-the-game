#!/bin/zsh
# Reuse the existing universal 4.5.1 macOS player when the standalone
# templates are absent. Export fresh game resources from this checkout.
set -eu
cd "${0:A:h:h}"
engine="${GODOT_BIN:-$HOME/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
source_app="${SOURCE_APP:-AEPUAH! The Game 0.16.1.app}"
output="AEPUAH! Four Player LAN.app"
zipfile="AEPUAH-Four-Player-LAN-macOS.zip"
work="$(mktemp -d "${TMPDIR:-/tmp}/aepuah-build.XXXXXX")"
print "Build logs in $work"
mkdir "$work/game"
app="$work/game/$output"
"$engine" --headless --path game --import >"$work/import.log" 2>&1
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/import.log"; then exit 1; fi
if [[ ! -d "$source_app" ]]; then
  "$engine" --headless --path game --export-release "macOS LAN" "$app" >"$work/export.log" 2>&1
else
  ditto --norsrc --noextattr --noacl "$source_app" "$app"
  "$engine" --headless --path game --export-pack "macOS LAN" "$app/Contents/Resources/AEPUAH! The Game.pck" >"$work/export.log" 2>&1
fi
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/export.log"; then exit 1; fi
plist="$app/Contents/Info.plist"
plutil -replace CFBundleIdentifier -string com.dylan2.aepuah.lan "$plist"
plutil -replace LSApplicationCategoryType -string public.app-category.games "$plist"
plutil -replace CFBundleDisplayName -string "AEPUAH! Four Player LAN" "$plist"
plutil -replace NSLocalNetworkUsageDescription -string "Find friends and play together on the same local network." "$plist"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --deep --verbose "$app"
executable="$(plutil -extract CFBundleExecutable raw "$plist")"
"$app/Contents/MacOS/$executable" --headless --quit-after 3 >"$work/launch.log" 2>&1
grep -F 'native 3D | ready' "$work/launch.log"
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/launch.log"; then exit 1; fi
zsh tools/package-lan.sh "$work/game" "$work/$zipfile"
ditto "$app" "$output"
ditto "$work/$zipfile" "$zipfile"
codesign --verify --strict --deep --verbose "$output"
print "Ready: $output and $zipfile"
