#!/bin/bash
# =============================================================================
# canvas-recording-open-export.sh — QA test: the Canvas Recording viewer's OPEN AFTER EXPORT
# checkbox (Rick 2026-12-13: "[x] Open after export (to use the default association)").
#   1. it starts off (CANVAS_RECORDING_OPEN_EXPORT=FALSE)
#   2. a click turns it on - and it is saved in DRAW.cfg
#   3. on: EXPORT APNG... opens the file it wrote; EXPORT PNGS... opens the first file
#   4. off again: EXPORT GIF... opens nothing
# A QA run does not start an app: DRAW writes the path it would open to DOCK_DUMP +
# ".crecopen" (CREC_open_export). The file dialogs open in $HOME (only base names are typed;
# every file is removed at the end).
# Dump: DOCK_DUMP + ".crecv" (CRECV x y scale bw b2w btnY btn2Y frame top pw ph fps typing
# open cbX); dialog px are viewport px here (the dialog's scale is the display scale).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=TRUE CANVAS_RECORDING_MB=64
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Canvas Recording viewer: OPEN AFTER EXPORT ==="

OE_DIR="$(mktemp -d /tmp/draw-qa-crecopen-XXXXXX)"
magick -size 160x120 "xc:#808080" "PNG32:$OE_DIR/pic.png"
OE_TAG="draw-qa-crecopen-$$"
OE_APNG="$OE_TAG-anim.apng"; OE_GIF="$OE_TAG-anim.gif"; OE_SEQ="$OE_TAG-seq.png"
oe_clean() { rm -f "$HOME/$OE_TAG"-* "$DK_DUMP.crecv" "$DK_DUMP.crecopen"; }
oe_clean
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "$1"; }
oe_read() { local l
    hover 5 $(( VIEWPORT_H / 2 )); wait_for 0.2 "render"; hover 7 $(( VIEWPORT_H / 2 )); wait_for 0.3 "render"
    l="$(tr -d '\r' < "$DK_DUMP.crecv" 2>/dev/null)"
    read -r _ V_X V_Y _ V_BW V_B2W V_BY V_B2Y _ V_TOP _ V_PH _ _ V_OPEN V_CBX _ <<< "$l"; }
oe_box() { click $(( V_X + V_CBX + 6 )) $(( V_Y + V_TOP + V_PH + 1 + 11 )); wait_for 0.5 "checkbox"; }
# a viewer export: second-row button I, then the file dialog takes NAME (cleared first)
oe_export() { local i
    click $(( V_X + 8 + (V_B2W + 4) * $1 + V_B2W / 2 )) $(( V_Y + V_B2Y + 10 )); wait_for 1.0 "viewer button $1"
    for i in $(seq 1 48); do key BackSpace; done; wait_for 0.3 "cleared"
    type_text "$2"; wait_for 0.3 "typed"; key Return Return; wait_for 2.0 "exported"; }
opened() { # the file DRAW opened, as a POSIX path ([Windows] it names C:\Users\... - $HOME is /c/Users/...)
    local o; o=$(tr -d '\r' < "$DK_DUMP.crecopen" 2>/dev/null)
    if [[ -n "$o" ]] && command -v cygpath >/dev/null 2>&1; then cygpath -u "$o"; else printf '%s' "$o"; fi; }
cfg_val() { grep -m1 '^CANVAS_RECORDING_OPEN_EXPORT=' "$DRAW_ROOT/QA/DRAW.qa.cfg" | cut -d= -f2 | tr -d '\r'; }

draw_quit; draw_settle
DRAW_EXTRA_ARGS="$OE_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "the picture"
assert_no_crash
key b; wait_for 0.3 "brush"
click $(( CANVAS_CX - 20 )) "$CANVAS_CY"; wait_for 0.6 "a dab"
click $(( CANVAS_CX + 20 )) "$CANVAS_CY"; wait_for 0.6 "a dab"

pcmd "View: Canvas Recording"; wait_for 1.0 "the viewer"
oe_read
if [[ -z "$V_CBX" ]]; then
    fail "the viewer dumped no checkbox: [$(cat "$DK_DUMP.crecv" 2>/dev/null)]"
else
    [[ "$V_OPEN" == 0 ]] && pass "OPEN AFTER EXPORT starts off" || fail "it starts '$V_OPEN'"
    oe_box; oe_read
    [[ "$V_OPEN" == 1 ]] && pass "a click turns it on" || fail "after a click: '$V_OPEN'"
    [[ "$(cfg_val)" == TRUE ]] && pass "and DRAW.cfg has it (CANVAS_RECORDING_OPEN_EXPORT=TRUE)" || fail "DRAW.cfg: '$(cfg_val)'"
    screenshot "canvas-recording-open-export-on"

    oe_export 0 "$OE_APNG"
    [[ -s "$HOME/$OE_APNG" && "$(opened)" == "$HOME/$OE_APNG" ]] && pass "EXPORT APNG... opens the file it wrote" || fail "APNG: written $( [[ -s "$HOME/$OE_APNG" ]] && echo yes || echo no), opened [$(opened)]"
    rm -f "$DK_DUMP.crecopen"
    oe_export 2 "$OE_SEQ"
    [[ "$(opened)" == "$HOME/$OE_TAG-seq_0001.png" && -s "$HOME/$OE_TAG-seq_0001.png" ]] && pass "EXPORT PNGS... opens the first file" || fail "PNGS: opened [$(opened)]"
    rm -f "$DK_DUMP.crecopen"

    oe_read; oe_box; oe_read
    [[ "$V_OPEN" == 0 && "$(cfg_val)" == FALSE ]] && pass "a second click turns it off (DRAW.cfg FALSE)" || fail "after the second click: '$V_OPEN', cfg '$(cfg_val)'"
    oe_export 1 "$OE_GIF"
    [[ -s "$HOME/$OE_GIF" && -z "$(opened)" ]] && pass "off: EXPORT GIF... writes the file and opens nothing" || fail "GIF off: written $( [[ -s "$HOME/$OE_GIF" ]] && echo yes || echo no), opened [$(opened)]"
fi
key Escape; wait_for 0.8 "closed"
assert_no_crash

draw_quit; draw_settle
oe_clean; rm -rf "$OE_DIR"
# (no relaunch: the runner starts every test on a fresh DRAW)
