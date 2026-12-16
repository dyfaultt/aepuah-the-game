#!/bin/zsh
# Run from the project root. The default rebuilds the entire comparison.
# For one rig use e.g. tools/review-wardrobe.sh after 2
set -eu
cd "${0:A:h:h}"
engine="$HOME/Applications/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
out="$PWD/previews/wardrobe"
dir="$(mktemp -d "${TMPDIR:-/tmp}/wardrobe.XXXXXX")"
print "Review logs and raw frames in $dir"
mkdir -p "$out/frames" "$dir/tools"
cp tools/{wardrobe_review,wardrobe_campus,wardrobe_play}.gd "$dir/tools/"
mode=${1:-both}
which_actor=${2:-all}
for prefix in before after; do
  [[ "$mode" == both || "$mode" == "$prefix" ]] || continue
  src=game
  if [[ "$prefix" == before ]]; then src=versions/0.12/game; fi
  folder="$dir/$prefix"
  mkdir -p "$folder/film"
  cp -R "$src" "$folder/game"
  cp tools/cast_review.gd "$folder/game/studio_review.gd"
  "$engine" --headless --path "$folder/game" --import >"$folder/import.log" 2>&1
  render=("$engine" --path "$folder/game" --fixed-fps 60 --audio-driver Dummy --quit-after 1800)
  if [[ "$which_actor" == all ]]; then
    "${render[@]}" --resolution 1920x1080 --script ../../tools/wardrobe_review.gd -- 0 "$prefix" "$out" lineup >"$folder/group.log" 2>&1
    grep '^LINEUP ' "$folder/group.log"
  fi
  for slot in {0..3}; do
    [[ "$which_actor" == all || "$slot" == "$which_actor" ]] || continue
    log="$folder/$slot.log"
    run=("${render[@]}" --resolution 960x720 --script ../../tools/wardrobe_review.gd -- "$slot" "$prefix$slot")
    "${run[@]}" "$out/frames" >"$log" 2>&1
    grep '^STUDIO ' "$log"
    if [[ "$mode" == both && "$which_actor" == all ]]; then
      "${run[@]}" "$folder/film" film >>"$log" 2>&1
      grep '^FILM ' "$log"
    fi
  done
  if [[ "$prefix" == after ]]; then
    "${render[@]}" --resolution 1760x990 --script ../../tools/wardrobe_campus.gd -- "$out" >"$folder/campus.log" 2>&1
    grep '^CAMPUS ' "$folder/campus.log"
    if [[ "$mode" == both && "$which_actor" == all ]]; then
      "${render[@]}" --resolution 1280x720 --script ../../tools/wardrobe_play.gd -- "$folder/play" >"$folder/play.log" 2>&1
      grep '^PLAY ' "$folder/play.log"
    fi
  fi
  if grep -E 'SCRIPT ERROR|^ERROR:' "$folder"/*.log; then exit 1; fi
done
if [[ "$mode" == both && "$which_actor" == all ]]; then
  swift tools/encode-wardrobe.swift "$dir/before/film" "$dir/after/film" "$dir/Movement.mp4"
  swift tools/encode-wardrobe.swift --chase "$dir/after/play" "$dir/Play.mp4"
  cp "$dir/after/play/play2-0178.jpg" "$out/chase.jpg"
  cp "$dir/Movement.mp4" "$dir/Play.mp4" "$out/"
fi
