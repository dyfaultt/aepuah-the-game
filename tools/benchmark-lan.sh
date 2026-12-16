#!/bin/zsh
# One visible viewport at a time. The simulated opponents use real local sockets.
set -eu
cd "${0:A:h:h}"
engine="${GODOT_BIN:-$HOME/Applications/Godot.app/Contents/MacOS/Godot}"
runner=("$engine" --path game)
if [[ $# -gt 0 && "$1" == *.app ]]; then
  bundle="${1:A}"
  name="$(plutil -extract CFBundleExecutable raw "$bundle/Contents/Info.plist")"
  runner=("$bundle/Contents/MacOS/$name")
  shift
fi
out="$(mktemp -d "${TMPDIR:-/tmp}/aepuah-lan-fps.XXXXXX")"
print "LAN benchmark in $out"
roles=(solo host guest)
if [[ -n "${ROLE:-}" ]]; then roles=("$ROLE"); fi
for role in "${roles[@]}"; do
  [[ "$role" == (solo|host|guest) ]] || exit 2
  heroes=(2)
  if [[ "$role" != solo ]]; then heroes=(2 0 1 3); fi
  pids=()
  for hero in "${heroes[@]}"; do
    flags=(--headless --max-fps 60)
    if [[ "$hero" == 2 ]]; then flags=(--windowed --resolution "${RESOLUTION:-1280x720}"); fi
    "${runner[@]}" "${flags[@]}" --audio-driver Dummy --log-file "$out/$role-$hero.godot" --script "$PWD/tools/lan_benchmark.gd" -- "$role" "$hero" "$out" "$@" >"$out/$role-$hero.log" 2>&1 &
    pids+=($!)
  done
  failed=0
  for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
  grep -E '^BENCH ' "$out/$role-2.log" || failed=1
  if grep -m 2 -E 'SCRIPT ERROR|^ERROR:|BENCH TIMEOUT' "$out/$role-"*.log; then failed=1; fi
  if [[ $failed == 1 || ! -f "$out/$role.png" ]]; then exit 1; fi
done
