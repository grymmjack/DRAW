#!/bin/bash
# =============================================================================
# trackpad-layers.sh - QA test: two fingers over the LAYERS panel scroll its list, fast, slowly and
# while they glide (Rick 2027-01-01, issue #172; INPUT/TRACKPAD)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt QA_TRACKPAD=QA/.trackpad.txt TOOLTIPS_DISABLED=FALSE HELP_CARD_ENABLED=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Trackpad: the LAYERS list ==="
dk_begin
FEED="$DRAW_ROOT/QA/.trackpad.txt"
feed() { printf '%s\n' "$@" > "$FEED.new"; mv "$FEED.new" "$FEED"; local n=0; while [[ -f "$FEED" && $n -lt 100 ]]; do sleep 0.02; n=$((n + 1)); done; }
fingers() { feed "$@"; wait_real 0.5 "gesture"; dk_settle; }
hover $(( VIEWPORT_W / 2 )) $(( VIEWPORT_H / 2 ))
for i in $(seq 30); do key ctrl+shift+n; done; wait_for 1 "30 layers"; dk_settle
dk_visible layers; LX=$(( S_X + S_W / 3 )); LY=$(( S_Y + S_H / 2 ))
hover "$LX" "$LY"; wait_for 0.5 "over the list"; dk_settle
list() { snap_region $(( S_X + 20 )) $(( S_Y + S_H / 2 )) $(( S_W / 2 )) $(( S_H / 4 )) "$1"; }
list "a-start"; A="$SNAP_RESULT"; screenshot "trackpad-layers"
fingers "PAN,0,-80"; list "b-down"; B="$SNAP_RESULT"; assert_regions_differ "$A" "$B" "two fingers up: the list scrolls down"
fingers "PAN,0,80"; list "c-back"; C="$SNAP_RESULT"; assert_regions_same "$A" "$C" "and back"
for i in $(seq 20); do feed "PAN,0,-3"; done; wait_real 0.5 "slow fingers"; dk_settle
list "d-slow"; D="$SNAP_RESULT"; assert_regions_differ "$A" "$D" "slow fingers scroll it too"
fingers "GLIDE,0,-80"; list "e-glide"; E="$SNAP_RESULT"; assert_regions_differ "$D" "$E" "and it glides on"
# every part of the panel scrolls it, also right after the pointer moved there and while nothing else
# is drawn (the panel lost its place in such a frame, and the fingers moved the canvas)
org() { read -r _ OX OY _ <<< "$(grep '^CVORG ' "$DK_DUMP" | tr -d '\r')"; }
fingers "PAN,0,2000"; list "f-top"; F="$SNAP_RESULT"; org; X0=$OX; Y0=$OY; BAD=""
for f in "30 20" "30 90" "55 50" "75 35" "96 60" "50 99"; do
    read -r fx fy <<< "$f"; px=$(( S_X + S_W * fx / 100 )); py=$(( S_Y + S_H * fy / 100 ))
    hover "$px" "$py"; feed "PAN,0,0"; sleep 0.25 # (a tooltip is on its way: frames without the panels)
    feed "PAN,0,-40"; feed "PAN,0,-40"; wait_real 0.4 "fingers at $f"; dk_settle
    list "g-at"; d=$(compare -metric AE "$F" "$SNAP_RESULT" null: 2>&1); [[ "${d%%[ .]*}" -gt 20 ]] || BAD+=" [$f: list]"
    fingers "PAN,0,2000"; org; (( OX == X0 && OY == Y0 )) || { BAD+=" [$f: canvas]"; X0=$OX; Y0=$OY; }
done
[[ -z "$BAD" ]] && pass "every part of the panel scrolls the list, never the canvas" || fail "not everywhere:$BAD"
assert_no_crash
