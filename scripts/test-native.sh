#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
godot_bin="${GODOT_BIN:-godot}"
output="${1:?Pass a fresh absolute folder for test logs and save fixtures}"
[[ "$output" = /* ]] || exit 2
mkdir -p "$output"

run_suite() {
  local log_name="$1" pacing="$2" frames="$3" script="$4" log
  shift 4
  log="$output/$log_name.log"
  local -a args=(--headless "--$pacing-fps" 60 --quit-after "$frames"
    --log-file "$output/$log_name.engine" --script "tests/$script.gd")
  args+=(-- "$log_name" "$output/state-$log_name")
  "$godot_bin" "${args[@]}" 2>&1 | tee "$log"
  # The recovery scenario deliberately loads an invalid ConfigFile.
  if [[ "$log_name" == recovery ]]; then
    if grep -E '^(SCRIPT ERROR|ERROR):' "$log" | grep -v -E '^ERROR: ConfigFile parse error at <string>:1: Expected value,'; then return 1; fi
  elif grep -E '^(SCRIPT ERROR|ERROR):' "$log"; then
    return 1
  fi
  for marker in "$@"; do
    if ! grep -Fxq "$marker" "$log"; then
      printf 'Missing expected marker in %s: %s\n' "$log" "$marker" >&2
      return 1
    fi
  done
}

run_suite route fixed 6500 route \
  'PASS mobile parkour: 24 landings, instant jump, sprint, orbit, edge hold, recovery'
run_suite course_layout fixed 100 course_layout \
  'PASS delivery van, balloon, billboard and deployed toast clear surrounding geometry' \
  'PASS course mesh placement, lift travel and collapsing props'
run_suite opening fixed 14000 opening \
  'PASS nine forgiving walk jumps and a continuous ordinary climb to the camera'
run_suite takeoff fixed 1000 takeoff \
  'PASS immediate takeoff, arm drive, knee lift, attached boots and unchanged apex on five characters'
run_suite disc fixed 1100 disc \
  'PASS neon game disc boarding, rim, ride, interruption, cassette jump, return and bookmark isolation'
run_suite practice_review fixed 90 practice_review \
  'PASS practice miss direction, moving target and two-second limit'
run_suite district fixed 180 district \
  'PASS harbour district has wind-driven cloth, frozen pause and no extra collision' \
  'PASS night harbour choice, paused switch, safe foothold and reload'
run_suite render_policy fixed 180 render_policy \
  'PASS render policy, sustained load, cooldown and manual lock'
run_suite mobile_props fixed 180 mobile_props \
  'PASS mobile batches preserve prop geometry, shadow flags, collision and moving parts'
run_suite highlights fixed 1800 highlights \
  'PASS eight-second highlights, half speed, preserved physics, saved launch and clean restart'
run_suite airmail fixed 2300 airmail \
  'PASS paper plane chains, timed takeoff, gold formation, interruption, replay and challenge isolation'
run_suite arcade fixed 1400 arcade \
  'PASS toy car detour, staggered toast and fizzy launch' \
  'PASS billboard, bowling strike, secret room and girder return'
run_suite delivery_rescue fixed 1400 delivery_rescue \
  'PASS milk van fall, suspension, balloon lift, dryer flight and timed reset'
run_suite precision fixed 2400 precision \
  'PASS five individual landing drills, misses, offsets, pause and full rematch' \
  'PASS five precision jumps, first contacts, shortcuts, retry, perfect score and ascent isolation'
run_suite weekly fixed 2200 weekly \
  'PASS weekly dispatch, retry, stamps, independent clocks and bookmark isolation'
run_suite grip_window fixed 900 skill_routes \
  'PASS practice grip window, deterministic pull, timeout, pause and release'
run_suite rescue fixed 2000 skill_routes \
  'PASS four forecast rescues, main route directions, no-hit and independent switch'
run_suite preview fixed 90 skill_routes \
  'PASS thirteen branch previews, exits, live collapse timing and unavailable surfaces'
run_suite section_shadows fixed 900 section_shadows \
  'PASS three practice sections, fastest and clean playback, split deltas and invalid traces'
run_suite practice_ghost fixed 2500 practice_ghost \
  'PASS course cues, persistent practice unlocks, safe retries and optional personal ghost' \
  'PASS independent fastest and clean practice records survive reopening'
run_suite lost_property fixed 650 lost_property \
  'PASS lost property placements, practice isolation and persistent collection'
run_suite foley_net_resume fixed 2800 foley_net_resume \
  'PASS footsteps and hand contacts, cargo net recovery and independent ascent resume'
run_suite stance fixed 1700 stance \
  'PASS planted soles, connected ankles, one-foot edges, takeoff and moving strides'
run_suite impact max 1000 impact \
  'PASS surface sounds, impact strength, planted landing compression and immediate rebound'
run_suite branches fixed 7500 branches \
  'PASS branches, rotating fan, timed pickups, double-jump stunts, lower recovery and five characters'
run_suite turntable fixed 1300 turntable \
  'PASS turntable walk-on, rotating ride, wooden surround, tangent jumps and landing marks'
run_suite keyboard max 1100 keyboard \
  'PASS playable keyboard, white and chromatic runs, pitch, real key travel, mute and restart'
run_suite glide-guide fixed 1800 glide-guide \
  'PASS glide landing guide, midair expiry, steering, settings and unstable footing'
run_suite landing_edges fixed 1600 landing_edges \
  'PASS landing arrows on real box and mesh rims, lower rungs, moving decks and folding steps'
run_suite lift fixed 4500 lift \
  'PASS laundry lift boarding step, dock alignment, timed crossing and lower catch' \
  'PASS landing guide tracks both lift trips, open step, cycle wrap and a departing miss'
run_suite tape_measure fixed 3200 tape_measure \
  'PASS tape measure trigger, momentum shortcut, safe rewind, retry and lower catch'
run_suite toy_track fixed 1600 toy_track \
  'PASS toy track banks, coasting, braking, manual ramp jump, forecast and selective recovery'
run_suite pendulum fixed 2300 pendulum \
  'PASS pendulum boarding, full swing, girder exit, lower catch and clock housing'
run_suite spirit_level fixed 1600 spirit_level \
  'PASS spirit level loading, running shortcut, late tilt and lower turntable catch'
run_suite grips fixed 2400 grips \
  'PASS standing and moving ledge grabs, failed rolls and collapsing support' \
  'PASS reverse-stick girder recovery, single chance, deliberate drops and out-of-reach misses'
run_suite traverse fixed 2600 traverse \
  'PASS hand-over-hand girder traverse, rim end, reversal, pull-up and drop to the sheet' \
  'PASS clear climb space and independent handholds on the travelling basket'
run_suite records fixed 1500 records \
  'PASS standing height, moving basket, old saves and relaunch' \
  'PASS summit times, independent branch splits, ties, pause and relaunch'
run_suite interruption fixed 1200 interruption \
  'PASS mobile interruption holds airborne and moving-platform state until deliberate input' \
  'PASS repeated interruption freezes standing and hanging states'
run_suite camera fixed 3500 camera \
  'PASS continuous orbit keeps manual heading and a clear view on nine objects' \
  'PASS pinch zoom changes camera distance, respects obstacles and preserves heading'
run_suite grapple fixed 3200 grapple \
  'PASS awning grapple, one charge, physical landing, blocked shots and pause'

for scenario in legacy cross completion invalid identity retry recovery conflict policy fault sealed headers support; do
  run_suite "$scenario" fixed 1600 save_integrity "PASS save integrity $scenario"
done
