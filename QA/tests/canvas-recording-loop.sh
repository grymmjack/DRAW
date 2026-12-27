#!/bin/bash
# =============================================================================
# canvas-recording-loop.sh — QA test: the Canvas Recording viewer's LOOP row
# (Rick 2026-12-13: "[x] Loop ___ n times | Forever", for the APNG / GIF exports).
#   1. it starts off: LOOP unticked, FOREVER chosen, the count 3 (DRAW.cfg defaults)
#   2. a click on LOOP ticks it (DRAW.cfg CANVAS_RECORDING_LOOP=TRUE)
#   3. PLAY with LOOP + FOREVER: the last frame holds 2 s and it starts again (still playing)
#   4. TIMES, then the count typed: 2 + Enter (DRAW.cfg CANVAS_RECORDING_LOOP_COUNT=2); the
#      wheel steps it; PLAY plays twice and stops
#   5. EXPORT GIF... / APNG...: the GIF's NETSCAPE2.0 count is 1 (2 plays), the APNG's
#      acTL num_plays 2; FOREVER: num_plays 0
#   6. LOOP off: an APNG plays once (num_plays 1)
#   7. the command line follows DRAW.cfg / --option: CANVAS_RECORDING_LOOP=TRUE gives a GIF
#      that loops forever (NETSCAPE count 0); LOOP_FOREVER=FALSE LOOP_COUNT=4: an APNG of 4
# The file dialogs open in $HOME (only base names are typed; every file is removed at the end).
# Dump: DOCK_DUMP + ".crecv" (CRECV x y scale bw b2w btnY btn2Y frame top pw ph fps typing
# open cbX loopY loop count forever countTyping lfX lfW tX tW fvX fvW playing plays).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=TRUE CANVAS_RECORDING_MB=64
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Canvas Recording viewer: LOOP n TIMES | FOREVER ==="

LP_DIR="$(mktemp -d /tmp/draw-qa-crecloop-XXXXXX)"
magick -size 160x120 "xc:#808080" "PNG32:$LP_DIR/pic.png"
LP_TAG="draw-qa-crecloop-$$"
lp_clean() { rm -f "$HOME/$LP_TAG"-* "$DK_DUMP.crecv"; }
lp_clean
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "$1"; }
lp_read() { local l
    hover 5 $(( VIEWPORT_H / 2 )); wait_for 0.2 "render"; hover 7 $(( VIEWPORT_H / 2 )); wait_for 0.3 "render"
    l="$(tr -d '\r' < "$DK_DUMP.crecv" 2>/dev/null)"
    read -r _ V_X V_Y _ V_BW V_B2W V_BY V_B2Y _ V_TOP _ V_PH _ _ _ _ V_LY V_LOOP V_CNT V_FOREVER V_LTYPE V_LFX V_LFW V_TX V_TW V_FVX V_FVW V_PLAYING V_PLAYS _ <<< "$l"; }
lp_click() { click $(( V_X + $1 )) $(( V_Y + V_LY + 10 )); wait_for 0.5 "$2"; }
lp_play() { click $(( V_X + 8 + V_BW + 4 + V_BW / 2 )) $(( V_Y + V_BY + 10 )); wait_for 0.2 "PLAY"; }
# a viewer export: second-row button I, then the file dialog takes NAME (cleared first)
lp_export() { local i
    click $(( V_X + 8 + (V_B2W + 4) * $1 + V_B2W / 2 )) $(( V_Y + V_B2Y + 10 )); wait_for 1.0 "viewer button $1"
    for i in $(seq 1 48); do key BackSpace; done; wait_for 0.3 "cleared"
    type_text "$2"; wait_for 0.3 "typed"; key Return Return; wait_for 2.0 "exported"; }
cfg_val() { grep -m1 "^$1=" "$DRAW_ROOT/QA/DRAW.qa.cfg" | cut -d= -f2 | tr -d '\r'; }
# APNG: acTL num_plays; GIF: the NETSCAPE2.0 loop count, or "none"
apng_plays() { python3 -c '
import struct, sys
try: d = open(sys.argv[1], "rb").read()
except OSError: print("missing"); sys.exit()
p = 8
while p + 8 <= len(d):
    ln, = struct.unpack(">I", d[p:p+4])
    if d[p+4:p+8] == b"acTL": print(struct.unpack(">II", d[p+8:p+16])[1]); sys.exit()
    p += 12 + ln
print("none")' "$1"; }
gif_loop() { python3 -c '
import sys
try: d = open(sys.argv[1], "rb").read()
except OSError: print("missing"); sys.exit()
i = d.find(b"NETSCAPE2.0")
print("none" if i < 0 else d[i + 13] | (d[i + 14] << 8))' "$1"; }

draw_quit; draw_settle
DRAW_EXTRA_ARGS="$LP_DIR/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "the picture"
assert_no_crash
key b; wait_for 0.3 "brush"
click $(( CANVAS_CX - 20 )) "$CANVAS_CY"; wait_for 0.6 "a dab"
click $(( CANVAS_CX + 20 )) "$CANVAS_CY"; wait_for 0.6 "a dab"

pcmd "View: Canvas Recording"; wait_for 1.0 "the viewer"
lp_read
if [[ -z "$V_PLAYS" ]]; then
    fail "the viewer dumped no LOOP row: [$(cat "$DK_DUMP.crecv" 2>/dev/null)]"
else
    [[ "$V_LOOP $V_FOREVER $V_CNT" == "0 1 3" ]] && pass "LOOP starts off (FOREVER chosen, count 3)" || fail "it starts loop/forever/count '$V_LOOP $V_FOREVER $V_CNT'"
    lp_click 14 "LOOP"; lp_read
    [[ "$V_LOOP" == 1 && "$(cfg_val CANVAS_RECORDING_LOOP)" == TRUE ]] && pass "a click on LOOP ticks it (DRAW.cfg TRUE)" || fail "after the click: loop '$V_LOOP', cfg '$(cfg_val CANVAS_RECORDING_LOOP)'"
    screenshot "canvas-recording-loop-forever"

    lp_play; sleep 3.2; lp_read
    [[ "$V_PLAYING" == 1 && "$V_PLAYS" -ge 2 ]] && pass "PLAY with FOREVER: past the end it starts again ($V_PLAYS passes, playing)" || fail "forever: playing '$V_PLAYING' passes '$V_PLAYS'"
    lp_play; lp_read
    [[ "$V_PLAYING" == 0 ]] && pass "PAUSE stops it" || fail "still playing after PAUSE"

    lp_click $(( V_TX + V_TW / 2 )) "TIMES"; lp_read
    [[ "$V_LOOP $V_FOREVER" == "1 0" ]] && pass "TIMES chosen" || fail "TIMES: loop/forever '$V_LOOP $V_FOREVER'"
    lp_click $(( V_LFX + V_LFW / 2 )) "the count"; lp_read
    [[ "$V_LTYPE" == 1 ]] && pass "a click on the count starts typing" || fail "count typing '$V_LTYPE'"
    type_text "2"; wait_for 0.3 "typed"; key Return; wait_for 0.4 "taken"; lp_read
    [[ "$V_CNT $V_LTYPE" == "2 0" && "$(cfg_val CANVAS_RECORDING_LOOP_COUNT)" == 2 ]] && pass "typed 2 + Enter: 2 times (DRAW.cfg 2)" || fail "typed 2: count '$V_CNT' typing '$V_LTYPE' cfg '$(cfg_val CANVAS_RECORDING_LOOP_COUNT)'"
    scroll_up $(( V_X + V_LFX + V_LFW / 2 )) $(( V_Y + V_LY + 10 )); wait_for 0.4 "wheel"; lp_read
    [[ "$V_CNT" == 3 ]] && pass "the wheel steps the count" || fail "wheel: count '$V_CNT'"
    scroll_down $(( V_X + V_LFX + V_LFW / 2 )) $(( V_Y + V_LY + 10 )); wait_for 0.4 "wheel"; lp_read
    screenshot "canvas-recording-loop-times"

    lp_play; sleep 5.5; lp_read
    [[ "$V_PLAYING" == 0 && "$V_PLAYS" == 2 ]] && pass "PLAY with 2 TIMES plays twice and stops" || fail "2 times: playing '$V_PLAYING' passes '$V_PLAYS'"

    lp_export 1 "$LP_TAG-2.gif"; lp_read
    [[ "$(gif_loop "$HOME/$LP_TAG-2.gif")" == 1 ]] && pass "EXPORT GIF... with 2 TIMES: NETSCAPE2.0 count 1 (plays twice)" || fail "GIF 2 times: loop count '$(gif_loop "$HOME/$LP_TAG-2.gif")'"
    lp_export 0 "$LP_TAG-2.apng"; lp_read
    [[ "$(apng_plays "$HOME/$LP_TAG-2.apng")" == 2 ]] && pass "EXPORT APNG... with 2 TIMES: num_plays 2" || fail "APNG 2 times: '$(apng_plays "$HOME/$LP_TAG-2.apng")'"

    lp_click $(( V_FVX + V_FVW / 2 )) "FOREVER"; lp_read
    [[ "$V_LOOP $V_FOREVER" == "1 1" && "$(cfg_val CANVAS_RECORDING_LOOP_FOREVER)" == TRUE ]] && pass "FOREVER chosen (DRAW.cfg TRUE)" || fail "FOREVER: '$V_LOOP $V_FOREVER' cfg '$(cfg_val CANVAS_RECORDING_LOOP_FOREVER)'"
    lp_export 0 "$LP_TAG-f.apng"; lp_read
    [[ "$(apng_plays "$HOME/$LP_TAG-f.apng")" == 0 ]] && pass "EXPORT APNG... with FOREVER: num_plays 0" || fail "APNG forever: '$(apng_plays "$HOME/$LP_TAG-f.apng")'"

    lp_click 14 "LOOP off"; lp_read
    [[ "$V_LOOP" == 0 ]] && pass "LOOP unticked" || fail "LOOP still '$V_LOOP'"
    lp_export 0 "$LP_TAG-1.apng"; lp_read
    lp_export 1 "$LP_TAG-1.gif"; lp_read
    [[ "$(apng_plays "$HOME/$LP_TAG-1.apng") $(gif_loop "$HOME/$LP_TAG-1.gif")" == "1 none" ]] && pass "LOOP off: the APNG plays once, the GIF has no loop" \
        || fail "LOOP off: APNG '$(apng_plays "$HOME/$LP_TAG-1.apng")' GIF '$(gif_loop "$HOME/$LP_TAG-1.gif")'"
fi
key Escape; wait_for 0.8 "closed"
key ctrl+s; wait_for 1.5 "saved"
assert_no_crash
draw_quit; draw_settle

# --- the command line: DRAW.cfg / --option -----------------------------------------------------
lp_cli() { ( cd "$DRAW_ROOT" && HOME="$LP_DIR/home" XDG_CONFIG_HOME="$LP_DIR/home/.config" APPDATA="$LP_DIR/home/.config" XDG_DATA_HOME="$LP_DIR/home/.local/share" DRAW_DATA_DIR="$LP_DIR/home/.local/share/DRAW" \
    XDG_CACHE_HOME="$LP_DIR/home/.cache" LOCALAPPDATA="$LP_DIR/home/.cache" timeout --foreground -k 5 90 "$DRAW_BIN" "$LP_DIR/pic.png" "$@" </dev/null >>"$LP_DIR/cli.txt" 2>&1 ); }
mkdir -p "$LP_DIR/home"
lp_cli --export-recording "$LP_DIR/cli.gif" --option CANVAS_RECORDING_LOOP=TRUE
[[ "$(gif_loop "$LP_DIR/cli.gif")" == 0 ]] && pass "--export-recording .gif with --option CANVAS_RECORDING_LOOP=TRUE: loops forever" || fail "CLI GIF: '$(gif_loop "$LP_DIR/cli.gif")' $(tail -1 "$LP_DIR/cli.txt")"
lp_cli --export-recording "$LP_DIR/cli.apng" --option CANVAS_RECORDING_LOOP=TRUE --option CANVAS_RECORDING_LOOP_FOREVER=FALSE --option CANVAS_RECORDING_LOOP_COUNT=4
[[ "$(apng_plays "$LP_DIR/cli.apng")" == 4 ]] && pass "--export-recording .apng, LOOP_COUNT=4: num_plays 4" || fail "CLI APNG: '$(apng_plays "$LP_DIR/cli.apng")' $(tail -1 "$LP_DIR/cli.txt")"

lp_clean; rm -rf "$LP_DIR"
# (no relaunch: the runner starts every test on a fresh DRAW)
