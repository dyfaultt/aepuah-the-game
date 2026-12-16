#!/bin/zsh
set -eu
cd "${0:A:h:h}"
engine="$HOME/Applications/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
logs="$(mktemp -d "${TMPDIR:-/tmp}/aepuah-tests.XXXXXX")"
print "Build logs in $logs"
"$engine" --headless --path game --import >"$logs/import.log" 2>&1
"$engine" --headless --path game --fixed-fps 60 --script ../tools/locations_test.gd --quit-after 120 >"$logs/locations.log" 2>&1
grep -E '^LOCATION CHECKS [0-9]+ failed \[\]' "$logs/locations.log"
"$engine" --headless --path game --fixed-fps 60 --script ../tools/playtest.gd --quit-after 12500 >"$logs/controls.log" 2>&1
grep -F "Tested character 3. Issues so far []" "$logs/controls.log"
"$engine" --headless --path game --fixed-fps 60 --script ../tools/combat_test.gd --quit-after 100 >"$logs/combat.log" 2>&1
grep -E '^COMBAT CHECKS [0-9]+ failed \[\]' "$logs/combat.log"
"$engine" --headless --path game --fixed-fps 60 --script ../tools/avatar_test.gd --quit-after 30 >"$logs/avatar.log" 2>&1
grep -E '^AVATAR CHECKS [0-9]+ failed \[\]' "$logs/avatar.log"
"$engine" --headless --path game --fixed-fps 60 --script ../tools/effects_test.gd --quit-after 100 >"$logs/effects.log" 2>&1
grep -E '^EFFECT POOLS [0-9]+ failed \[\]' "$logs/effects.log"
for suite in anatomy maps fabric loot pet flight summons upgrades twister air_fx guard chapter_input standings weave motion stride health trip healing traversal target surfaces web dylan_pose duel; do
  limit=180
  if [[ "$suite" == surfaces ]]; then limit=960; fi
  "$engine" --headless --path game --fixed-fps 60 --script "../tools/${suite}_test.gd" --quit-after "$limit" >"$logs/$suite.log" 2>&1
  grep -E '^(ANATOMY|MAPS|FABRIC|LOOT|PET|FLIGHT|SUMMON|UPGRADE|TWISTER|AIR FX|GUARD|CHAPTER INPUT|STANDINGS|WEAVE|MOTION|STRIDE|HEALTH|TRIP|HEALING|TRAVERSAL|TARGET|SURFACES|WEB|DYLAN POSE|DUEL) CHECKS [0-9]+ failed \[\]' "$logs/$suite.log"
done
for scene in hit_chain_test combo_timing combo_practice_test combo_meter_test combo_escape_test; do
  "$engine" --headless --path game --fixed-fps 60 --script "../tools/$scene.gd" --quit-after 12500 >"$logs/$scene.log" 2>&1
  grep -E '^(HIT CHAIN|TIMING|COMBO LAB|COMBO METER|COMBO ESCAPE) CHECKS [0-9]+( trials=[0-9]+)? failed \[\]' "$logs/$scene.log"
done
for scene in practice_test practice_launch duel_practice duel_rates pendulum_probe pendulum_rates pendulum_chain dylan_route; do
  "$engine" --headless --path game --fixed-fps 60 --script "../tools/$scene.gd" --quit-after 2700 >"$logs/$scene.log" 2>&1
  grep -E '^(PRACTICE|PRACTICE LAUNCH|DUEL PRACTICE|DUEL RATE|SWING PROBE|PENDULUM RATE|PENDULUM|ROUTE) CHECKS [0-9]+ failed \[\]' "$logs/$scene.log"
done
"$engine" --headless --path game --fixed-fps 60 --script ../tools/ultimate_photos.gd --quit-after 140 >"$logs/ultimate.log" 2>&1
grep -E '^ULTIMATE CHECKS [0-9]+ failed \[\]' "$logs/ultimate.log"
"$engine" --headless --path game --fixed-fps 60 --quit-after 95000 -- --verify >"$logs/rounds.log" 2>&1
grep -F "ALL FOUR MATCHES COMPLETE" "$logs/rounds.log"
if grep -m 2 -E 'SCRIPT ERROR|^ERROR:' "$logs"/*.log; then exit 1; fi
"$engine" --headless --path game --export-release macOS >"$logs/export.log" 2>&1
if grep -E 'SCRIPT ERROR|^ERROR:' "$logs/export.log"; then exit 1; fi
codesign --verify --deep --verbose 'AEPUAH! The Game 0.16.1.app'
