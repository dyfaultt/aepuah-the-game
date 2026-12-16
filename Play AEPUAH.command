#!/bin/zsh
set -e
cd "${0:A:h}/game"
engine="$HOME/Applications/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
if [[ ! -d .godot/imported ]]; then "$engine" --headless --path . --import; fi
exec "$engine" --path .
