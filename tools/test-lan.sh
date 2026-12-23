#!/bin/zsh
# Optional arguments: the exported Mac app, then the Windows .pck for one
# guest. The mixed-pack check exercises game data on Mac, not a Windows OS.
set -eu
export AEPUAH_LAN_TEST=1
cd "${0:A:h:h}"
engine="${GODOT_BIN:-$HOME/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
logs="$(mktemp -d "${TMPDIR:-/tmp}/aepuah-lan.XXXXXX")"
print "LAN logs in $logs"
for suite in discovery session input motion video map pickups; do
  "$engine" --headless --path game --script "../tools/lan_${suite}_test.gd" >"$logs/$suite.log" 2>&1
  grep -E 'LAN .* CHECKS .* failed \[\]' "$logs/$suite.log"
done
# Release builds buffer output until exit. Discovery lets the guests find
# the host as soon as it is ready, regardless of process startup order.
runner=("$engine" --path game)
launch_flags=()
if [[ $# -gt 0 ]]; then
  bundle="${1:A}"
  executable="$(plutil -extract CFBundleExecutable raw "$bundle/Contents/Info.plist")"
  runner=("$bundle/Contents/MacOS/$executable")
  if [[ "$bundle" != *"The Vibe Coder.app" ]]; then launch_flags=(--expect-lobby); fi
fi
# The first digit hosts. Test practice, a duel without Dylan J, a trio
# without Iggy and full rooms with Dylan J on either side of the connection.
# Wait for each group to exit before reusing the discovery and game ports.
failed=0
rosters=(2 32 302 3012 0312)
if [[ "${OVERDRIVE_TEST:-0}" == 1 ]]; then
  rosters=(2301)
  launch_flags+=(--overdrive)
fi
for roster in "${rosters[@]}"; do
  heroes=("${(@s::)roster}")
  mixed_guest="${heroes[2]:-}"
  pids=()
  for hero in "${heroes[@]}"; do
    client=("${runner[@]}")
    if [[ $# -gt 1 && "$hero" == "$mixed_guest" ]]; then
      client=("$engine" --main-pack "${2:A}")
    fi
    log="$logs/roster-$roster-hero-$hero"
    "${client[@]}" --headless --max-fps 60 --quit-after 4200 --log-file "$log.godot" \
      --script "$PWD/tools/lan_match_test.gd" -- "$hero" "--heroes=$roster" "${launch_flags[@]}" >"$log.log" 2>&1 &
    pids+=($!)
  done
  for pid in "${pids[@]}"; do
    wait "$pid" || failed=1
  done
  for hero in "${heroes[@]}"; do
    log="$logs/roster-$roster-hero-$hero"
    grep -E '^(OVERDRIVE |STALL |ROUND |LAN MATCH CHECKS|TIMEOUT)' "$log.log" || failed=1
    grep -q 'LAN MATCH CHECKS .*failed \[\]' "$log.log" || failed=1
  done
done
if grep -m 3 -E 'SCRIPT ERROR|^ERROR:|above the MTU' "$logs"/*.log; then failed=1; fi
exit "$failed"
