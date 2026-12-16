#!/bin/zsh
# Cross-export on the Mac with the Godot 4.5.1 Windows x86_64 release template.
set -eu
cd "${0:A:h:h}"
engine="${GODOT_BIN:-$HOME/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
name="AEPUAH-Vibe-Coder"
dest="${1:-$PWD}"
zipfile="$name-Windows-x64.zip"
work="$(mktemp -d "${TMPDIR:-/tmp}/aepuah-win.XXXXXX")"
print "Build logs in $work"
mkdir "$work/game"
"$engine" --headless --path game --import >"$work/import.log" 2>&1
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/import.log"; then exit 1; fi
if ! "$engine" --headless --path game --export-release "Windows Vibe Coder" "$work/game/$name.exe" >"$work/export.log" 2>&1; then
  tail -20 "$work/export.log"
  exit 1
fi
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/export.log"; then exit 1; fi
file "$work/game/$name.exe" | grep -E 'PE32\+.*x86-64'
# Smoke-test the exported pack with the local engine. Running the .exe
# itself requires Windows.
"$engine" --headless --main-pack "$work/game/$name.pck" --quit-after 3 >"$work/launch.log" 2>&1
grep -F 'native 3D | ready' "$work/launch.log"
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/launch.log"; then exit 1; fi
(cd "$work/game" && zip -qr "$work/$zipfile" .)
unzip -tq "$work/$zipfile"
cp "$work/$zipfile" "$dest/$zipfile"
print "Ready in $dest"
