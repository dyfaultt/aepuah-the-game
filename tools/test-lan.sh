#!/bin/zsh
# Optional arguments: the exported Mac app, then the Windows .pck for one
# guest. The mixed-pack check exercises game data on Mac, not a Windows OS.
set -eu
# Keep all loopback checks off the gameplay and discovery ports.
export AEPUAH_TEST_PORT_OFFSET="${AEPUAH_TEST_PORT_OFFSET:-1000}"
cd "${0:A:h:h}"
engine="${GODOT_BIN:-$HOME/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
logs="$(mktemp -d "${TMPDIR:-/tmp}/aepuah-lan.XXXXXX")"
print "LAN logs in $logs"
for suite in discovery session input; do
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
  if [[ "$bundle" == *"Four Player LAN.app" ]]; then launch_flags=(--expect-lobby); fi
fi
# Run the networked gauge with Dylan as both a guest and the host. Reuse
# the room ports only after every process in the previous group exits.
hosts=(3 0)
if [[ "${OVERDRIVE_TEST:-0}" == 1 ]]; then
  hosts=(2)
  launch_flags+=(--overdrive)
fi
failed=0
for host in "${hosts[@]}"; do
  flags=("${launch_flags[@]}")
  if [[ "$host" == 0 ]]; then flags+=(--host-dylan); fi
  heroes=("$host")
  for guest in 3 0 1 2; do
    if [[ "$guest" != "$host" ]]; then heroes+=("$guest"); fi
  done
  pids=()
  for hero in "${heroes[@]}"; do
    client=("${runner[@]}")
    if [[ $# -gt 1 && "$hero" == 1 ]]; then
      client=("$engine" --main-pack "${2:A}")
    fi
    log="$logs/host-$host-hero-$hero"
    "${client[@]}" --headless --max-fps 60 --quit-after 4200 --log-file "$log.godot" \
      --script "$PWD/tools/lan_match_test.gd" -- "$hero" "${flags[@]}" >"$log.log" 2>&1 &
    pids+=($!)
  done
  for pid in "${pids[@]}"; do
    wait "$pid" || failed=1
  done
  for hero in "${heroes[@]}"; do
    log="$logs/host-$host-hero-$hero"
    grep -E '^(OVERDRIVE |STALL |ROUND |LAN MATCH CHECKS|TIMEOUT)' "$log.log" || failed=1
    grep -q 'LAN MATCH CHECKS .*failed \[\]' "$log.log" || failed=1
  done
done
if grep -m 3 -E 'SCRIPT ERROR|^ERROR:' "$logs"/*.log; then failed=1; fi
exit "$failed"
