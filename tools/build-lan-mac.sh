#!/bin/zsh
# Reuse the existing universal 4.5.1 macOS player when the standalone
# templates are absent. Export fresh game resources from this checkout.
set -eu
cd "${0:A:h:h}"
engine="${GODOT_BIN:-$HOME/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
source_app="AEPUAH! The Game 0.16.1.app"
output="AEPUAH! Four Player LAN.app"
zipfile="AEPUAH-Four-Player-LAN-macOS.zip"
work="$(mktemp -d "${TMPDIR:-/tmp}/aepuah-build.XXXXXX")"
print "Build logs in $work"
"$engine" --headless --path game --import >"$work/import.log" 2>&1
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/import.log"; then exit 1; fi
if [[ ! -d "$source_app" ]]; then
  "$engine" --headless --path game --export-release "macOS LAN" "$work/$output" >"$work/export.log" 2>&1
else
  ditto "$source_app" "$work/$output"
  "$engine" --headless --path game --export-pack "macOS LAN" "$work/$output/Contents/Resources/AEPUAH! The Game.pck" >"$work/export.log" 2>&1
fi
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/export.log"; then exit 1; fi
plist="$work/$output/Contents/Info.plist"
plutil -replace CFBundleIdentifier -string com.dylan2.aepuah.lan "$plist"
plutil -replace CFBundleDisplayName -string "AEPUAH! Four Player LAN" "$plist"
plutil -replace NSLocalNetworkUsageDescription -string "Connect four players on the same local network to play a private match." "$plist"
codesign --force --sign - --timestamp=none "$work/$output"
codesign --verify --strict --deep --verbose "$work/$output"
executable="$(plutil -extract CFBundleExecutable raw "$plist")"
"$work/$output/Contents/MacOS/$executable" --headless --quit-after 3 >"$work/launch.log" 2>&1
grep -F 'native 3D | ready' "$work/launch.log"
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/launch.log"; then exit 1; fi
ditto -c -k --keepParent "$work/$output" "$work/$zipfile"
ditto "$work/$output" "$output"
ditto "$work/$zipfile" "$zipfile"
codesign --verify --strict --deep --verbose "$output"
print "Ready: $output and $zipfile"
