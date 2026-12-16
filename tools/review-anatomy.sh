#!/bin/zsh
# Compare the current working cast with the 0.13 baseline. Write to a new
# folder so an experiment cannot overwrite the published comparison.
set -eu
cd "${0:A:h:h}"
engine="$HOME/Applications/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
baseline="${1:-versions/0.13/game}"
current="${2:-game}"
dir="$(mktemp -d "${TMPDIR:-/tmp}/aepuah-anatomy.XXXXXX")"
mkdir -p "$dir/images" "$dir/tools"
cp tools/anatomy_review.gd "$dir/tools/"
for tag in before after;do
  src="$baseline"
  if [[ "$tag" == after ]]; then src="$current"; fi
  dest="$dir/$tag/game"
  mkdir -p "$dest"
  rsync -a --exclude .godot/ "$src/" "$dest/"
  cp tools/cast_review.gd "$dest/studio_review.gd"
  "$engine" --headless --path "$dest" --import >"$dir/$tag-import.log" 2>&1
  "$engine" --path "$dest" --fixed-fps 60 --audio-driver Dummy --quit-after 600 \
    --resolution 960x720 --script ../../tools/anatomy_review.gd -- "$dir/images" "$tag" >"$dir/$tag.log" 2>&1
  if grep -E 'SCRIPT ERROR|^ERROR:' "$dir/$tag"*.log; then exit 1; fi
  for slot in 0 1 2 3; do
    for view in bends face figure; do
      [[ -s "$dir/images/$tag$slot-$view.jpg" ]] || { print "Missing $tag$slot-$view.jpg";exit 1; }
    done
  done
done
print "Review images in $dir/images"
