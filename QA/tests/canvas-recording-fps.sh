#!/bin/bash
# =============================================================================
# canvas-recording-fps.sh — QA test: the Canvas Recording viewer's FPS field (Rick
# 2026-12-13: "click and type a FPS ... mousewheel, with shift and so on like other value
# inputs"). It was a button that stepped through 5 / 10 / 20 / 40 / 80 / 160.
#   1. it opens at 10
#   2. click it, type 25, Enter: 25
#   3. the wheel over it: 26; Shift+wheel: 36
#   4. a middle-click: the default, 10
#   5. click, type 7, Esc: still 10, and Esc did not close the viewer (the wheel still works)
#   6. click, type 999, click the preview: kept to the most, 240
#   7. closed and opened again: still 240 (kept for the run)
# Dump: DOCK_DUMP + ".crecv" (CRECV x y scale bw b2w btnY btn2Y frame top pw ph fps typing - 1 while typing);
# dialog px are viewport px here (the dialog's scale is the display scale).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CANVAS_RECORDING=TRUE CANVAS_RECORDING_MB=64
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Canvas Recording viewer: the FPS field ==="

FP_DIR="$(mktemp -d /tmp/draw-qa-crecfps-XXXXXX)"
magick -size 160x120 "xc:#808080" "PNG32:$FP_DIR/pic.png"
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "$1"; }
# the field's centre (FX FY), the rate (V_FPS) and whether it is being typed in (V_TYPE)
fp_read() { local x y bw by top pw ph
    hover 5 $(( VIEWPORT_H / 2 )); wait_for 0.2 "render"; hover 7 $(( VIEWPORT_H / 2 )); wait_for 0.3 "render"
    read -r _ x y _ bw _ by _ _ top pw ph V_FPS V_TYPE _ <<< "$(tr -d '\r' < "$DK_DUMP.crecv" 2>/dev/null)"
    FX=$(( x + 8 + (bw + 4) * 3 + bw / 2 )); FY=$(( y + by + 10 ))
    PX=$(( x + 8 + pw / 2 )); PY=$(( y + top + ph / 2 )); }
want() { [[ "$V_FPS" == "$1" && "$V_TYPE" == "$2" ]] && pass "$3: $V_FPS fps" || fail "$3: fps [$V_FPS] typing [$V_TYPE], wanted $1 / $2"; }

draw_quit; draw_settle; rm -f "$DK_DUMP.crecv"
DRAW_EXTRA_ARGS="$FP_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "the picture"
assert_no_crash

pcmd "View: Canvas Recording"; wait_for 1.0 "the viewer"
fp_read
if [[ -z "$V_FPS" ]]; then
    fail "the viewer wrote no FPS to its dump: [$(cat "$DK_DUMP.crecv" 2>/dev/null)]"
else
    want 10 0 "the viewer opens at the default"
    screenshot "canvas-recording-fps-field"

    click "$FX" "$FY"; wait_for 0.4 "typing"; fp_read
    want 10 1 "a click on the field starts typing"
    type_text "25"; wait_for 0.3 "typed"; key Return; wait_for 0.4 "taken"; fp_read
    want 25 0 "typed 25 + Enter"

    scroll_up "$FX" "$FY"; wait_for 0.4 "wheel"; fp_read
    want 26 0 "the wheel over the field steps it by 1"
    shift_scroll_up "$FX" "$FY"; wait_for 0.4 "Shift+wheel"; fp_read
    want 36 0 "Shift+wheel steps it by 10"

    middle_click "$FX" "$FY"; wait_for 0.4 "middle-click"; fp_read
    want 10 0 "a middle-click gives the default"

    click "$FX" "$FY"; wait_for 0.4 "typing"; type_text "7"; wait_for 0.3 "typed"
    key Escape; wait_for 0.5 "Esc"; fp_read
    want 10 0 "Esc while typing leaves the rate as it was"
    scroll_up "$FX" "$FY"; wait_for 0.4 "wheel"; fp_read
    want 11 0 "the viewer is still open after that Esc (the wheel steps it)"

    click "$FX" "$FY"; wait_for 0.4 "typing"; type_text "999"; wait_for 0.3 "typed"
    click "$PX" "$PY"; wait_for 0.4 "a click elsewhere"; fp_read
    want 240 0 "999 taken by a click elsewhere, kept to the most"

    key Escape; wait_for 0.8 "closed"
    rm -f "$DK_DUMP.crecv"
    pcmd "View: Canvas Recording"; wait_for 1.0 "the viewer again"
    fp_read
    want 240 0 "opened again, the viewer keeps the rate"
fi
key Escape; wait_for 0.8 "closed"
assert_no_crash

draw_quit; draw_settle
rm -rf "$FP_DIR" "$DK_DUMP.crecv"
# (no relaunch: the runner starts every test on a fresh DRAW)
