#!/bin/bash
# =============================================================================
# panel-scale-half-setting.sh — QA test: Settings > PANELS > IN-BETWEEN SIZES
# (PANEL_HALF_FILTER; Rick 2026-12-31): how a panel at 1.5x looks.
#   - a fresh DRAW is on SHARP (2)
#   - SMOOTH (1), OK: the cfg says SMOOTH; started again, the MyPaint palette at 1.5x is softer
#   - SHARP again: the first picture is back
# (OK clears the run's pinned DISPLAY_SCALE and saves the window that gives, so pictures are compared
#  after a relaunch with the run's own config plus the line OK saved)
#
# Dump: <dump>.settings (SETUXV PANELS PANEL_HALF_FILTER=n), PSURF 11.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE MYPAINT_PANEL=TRUE MYPAINT_PANEL_SCALE=1.5 MYPAINT_BRUSH= MYPAINT_SET=Classic MYPAINT_CELL=48
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== Settings > PANELS > IN-BETWEEN SIZES ==="
su_init PANELS 3

head_snap() { # LABEL: the palette's header -> SNAP_RESULT
    dk_park; dk_settle
    read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH _ <<< "$(grep '^PSURF 11 ' "$DK_DUMP")"
    snap_region "$S_VX" "$S_VY" "$S_VW" 30 "$1"
}
pick() { # VALUE FRACTION LABEL: a segment, then OK
    su_open
    if su_show PANEL_HALF_FILTER; then
        su_click $(( BX + BW * $2 / 100 )) $(( BY + BH / 2 ))
        [[ "$(su_v PANEL_HALF_FILTER)" == "$1" ]] && pass "$3 chosen" || fail "$3: the value is '$(su_v PANEL_HALF_FILTER)' (want $1)"
        [[ "$1" == 1 ]] && screenshot "half-setting-page"
    else fail "no PANEL_HALF_FILTER box"; fi
    park_mouse; key Return; wait_for 1.5 "OK"
}

again() { # DRAW anew, with the config the last OK saved
    screenshot "$1-live"
    local l; l="$(tr -d '\r' < "$QA_CFG" | grep -m1 '^PANEL_HALF_FILTER=')"
    draw_quit; rm -f "$DK_DUMP"
    { grep -v '^PANEL_HALF_FILTER=' <<< "$CFG0"; echo "$l"; } > "$QA_CFG"
    draw_launch 15; dk_begin
}
CFG0="$(tr -d '\r' < "$QA_CFG")"

dk_begin
head_snap half-first; A=$SNAP_RESULT
[[ "$S_K" == 1.5 ]] && pass "the palette is at 1.5x" || fail "the palette's scale is '$S_K'"
su_open
[[ "$(su_v PANEL_HALF_FILTER)" == 2 ]] && pass "a fresh DRAW: SHARP" || fail "a fresh DRAW: '$(su_v PANEL_HALF_FILTER)' (want 2)"
park_mouse; key Escape; wait_for 1.0 "cancel"

pick 1 45 SMOOTH
cfg_has "^PANEL_HALF_FILTER=SMOOTH" && pass "saved: SMOOTH" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^PANEL_HALF_FILTER')"
again half-smooth
head_snap half-smooth; B=$SNAP_RESULT
assert_regions_differ "$A" "$B" "SMOOTH: the panel is softer"

pick 2 10 SHARP
cfg_has "^PANEL_HALF_FILTER=SHARP" && pass "saved: SHARP" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^PANEL_HALF_FILTER')"
again half-sharp
head_snap half-sharp; C=$SNAP_RESULT
assert_regions_same "$A" "$C" "SHARP: the first picture is back"
assert_no_crash
info "=== Settings > PANELS > IN-BETWEEN SIZES: done ==="
