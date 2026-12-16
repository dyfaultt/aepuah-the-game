#!/bin/zsh
# Export a separate Vibe Coder player without updating the existing application.
set -eu
cd "${0:A:h:h}"
engine="${GODOT_BIN:-$HOME/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
dest="${1:-$PWD}"
base="${2:-$dest/AEPUAH! The Game 0.16.1.app}"
out="AEPUAH! The Vibe Coder.app"
zipfile="AEPUAH-Vibe-Coder-macOS.zip"
work="$(mktemp -d "${TMPDIR:-/tmp}/vibe-build.XXXXXX")"
print "Building in $work"
"$engine" --headless --path game --import >"$work/import.log" 2>&1
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/import.log"; then exit 1; fi
if [[ -d "$base" ]]; then
  ditto "$base" "$work/$out"
  "$engine" --headless --path game --export-pack "macOS Vibe Coder" "$work/$out/Contents/Resources/AEPUAH! The Game.pck" >"$work/export.log" 2>&1
else
  "$engine" --headless --path game --export-release "macOS Vibe Coder" "$work/$out" >"$work/export.log" 2>&1
fi
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/export.log"; then exit 1; fi
plist="$work/$out/Contents/Info.plist"
plutil -replace CFBundleIdentifier -string com.dylan2.aepuah.vibecoder "$plist"
plutil -replace CFBundleDisplayName -string "AEPUAH! The Vibe Coder" "$plist"
plutil -replace CFBundleName -string "AEPUAH! The Vibe Coder" "$plist"
codesign --force --sign - --timestamp=none "$work/$out"
codesign --verify --strict --deep --verbose "$work/$out"
exe="$(plutil -extract CFBundleExecutable raw "$plist")"
"$work/$out/Contents/MacOS/$exe" --headless --quit-after 6 >"$work/launch.log" 2>&1
grep -F 'native 3D | ready' "$work/launch.log"
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/launch.log"; then exit 1; fi
ditto -c -k --keepParent "$work/$out" "$work/$zipfile"
ditto "$work/$out" "$dest/$out"
ditto "$work/$zipfile" "$dest/$zipfile"
codesign --verify --strict --deep --verbose "$dest/$out"
print "Ready in $dest"
