#!/bin/bash
# =============================================================================
# dock-handle-dwell.sh — QA test: a docked panel's drag handle shows its grip /
# outline only after the pointer has rested on it PANEL_HANDLE_DWELL ms
# (CFG.PANEL_HANDLE_DWELL_MS, Settings > Panels > Docks > HANDLE DWELL). Passing
# over a handle on the way to the menus no longer flashes it (Rick 2026-12-22).
# The handle drags before the grip shows, too.
# QA-SYNC is off: a synced wait would sit out the dwell (DOCK_grip_busy% counts
# as not settled), and this test has to look before the dwell ends - and with it
# off snap_region sleeps 1 s first, so the early looks are QA_SNAP_NOW=1.
# QA-SYNC: off
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt PANEL_HANDLE_DWELL=2500
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Dock: handle dwell Test ==="

OPTLIST=$( cd "$DRAW_ROOT" && timeout 15 "$DRAW_BIN" --options-list 2>/dev/null )
if grep -qE '^\s*PANEL_HANDLE_DWELL\s+=\s+300\b' <<< "$OPTLIST"; then
    pass "PANEL_HANDLE_DWELL is a config option, default 300 ms"
else
    fail "PANEL_HANDLE_DWELL missing from --options-list (or its default is not 300): $(grep PANEL_HANDLE <<< "$OPTLIST")"
fi

dk_begin
dk_check "start"

dk_grab_point drawer
HX=$(( GX - 15 )); HY=$(( GY - 2 ))
# the handle's far end, well away from the pointer: a frame that only presents
# the pointer's rect left it out (Rick 2026-12-22: the grip showed only around
# the pointer until the next input)
FX=$(( P_HX + P_HW - 24 )); FY=$P_HY
dk_park; sleep 1.0
snap_region "$HX" "$HY" 30 5 "handle-idle"; IDLE="$SNAP_RESULT"
snap_region "$FX" "$FY" 16 3 "handle-far-idle"; FAR_IDLE="$SNAP_RESULT"

info "Pass over the drawer's handle: no grip inside the dwell"
hover "$GX" "$GY"; sleep 0.5
QA_SNAP_NOW=1 snap_region "$HX" "$HY" 30 5 "handle-early"; EARLY="$SNAP_RESULT"
assert_regions_same "$IDLE" "$EARLY" "0.5 s on the handle (dwell 2.5 s): no grip yet" 0

info "Rest on it past the dwell: the grip shows"
sleep 2.4
QA_SNAP_NOW=1 snap_region "$HX" "$HY" 30 5 "handle-dwelt"; DWELT="$SNAP_RESULT"
assert_regions_differ "$IDLE" "$DWELT" "2.5 s+ resting on the handle: its grip shows"
QA_SNAP_NOW=1 snap_region "$FX" "$FY" 16 3 "handle-far-dwelt"; FAR_DWELT="$SNAP_RESULT"
assert_regions_differ "$FAR_IDLE" "$FAR_DWELT" "... the whole grip, its far end too ($(( FX - GX )) px from the pointer), with no input since"

info "Leave and come back: the dwell starts over"
dk_park; sleep 0.6
QA_SNAP_NOW=1 snap_region "$HX" "$HY" 30 5 "handle-left"; LEFT="$SNAP_RESULT"
assert_regions_same "$IDLE" "$LEFT" "off the handle: the grip is gone" 0
hover "$GX" "$GY"; sleep 0.5
QA_SNAP_NOW=1 snap_region "$HX" "$HY" 30 5 "handle-early-2"; EARLY2="$SNAP_RESULT"
assert_regions_same "$IDLE" "$EARLY2" "back on the handle: no grip until the dwell is over again" 0

info "The handle drags before its grip shows"
dk_park; sleep 0.5
dk_move drawer edge-left
dk_expect_side drawer 1
dk_check "the drawer moved by its handle, grip or not"
assert_no_crash
info "=== Dock: handle dwell Test PASSED ==="
