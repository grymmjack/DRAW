#!/bin/bash
# =============================================================================
# textmode-transition.sh — QA test: TEXTMODE transitions (PLANS/QB-HERITAGE.md
# stage 4: "explode, implode, wipe, dissolve, slide, palette fade").
#   1. a .bin page, a window on a layer over it (FRAME: DOUBLE + Alt+W)
#   2. ANIM > TRANSITION TO FRAMES...: EXPLODE, OPEN HOLD CLOSE, 6 steps = 13
#      frames; OPENING = 7; 4 steps = 5; WIPE DOWN
#   3. MAKE FRAMES: a new document of 5 frames of 80 x 25; frame 1 the page alone,
#      frame 3 the window's top rows wiped in, frame 5 the window with its shadow
#   4. EXPORT ANSIMATION: BETWEEN WIPE adds 3 frames between two (5 -> 17), 2
#      steps 1 (-> 9); CANCEL leaves Settings as they were
# Dumps: <dump>.artw (the windows: QA/art-window-lib.sh), TMCR row |cells (char FG BG), TMHG, ANIM.
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_TAB=BLOCK ANTIALIAS=FALSE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 ANSIMATION_FX=NONE ANSIMATION_FX_DIR=RIGHT ANSIMATION_FX_STEPS=4
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== TEXTMODE transitions ==="

TR="/tmp/draw-qa-trfx-$$"; mkdir -p "$TR"
python3 - "$TR/page.bin" <<'PY'
import struct, sys
body = b"".join(bytes([65 + (c + r) % 26, 0x17]) for r in range(25) for c in range(80))
sauce = b"SAUCE00" + b" " * 75 + b"20261221" + struct.pack("<I", len(body)) + bytes([5, 40]) + bytes(8) + bytes([0, 0]) + bytes(22)
open(sys.argv[1], "wb").write(body + b"\x1a" + sauce[:128])
PY
draw_quit; draw_settle; rm -f "$AW_DUMPF"
export DRAW_EXTRA_ARGS="$TR/page.bin"
draw_launch 15; wait_for 1.5 "a page opened"; DRAW_EXTRA_ARGS=""

source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
cell_px() { # COL ROW -> CX CY the middle of that 8 x 16 cell on screen
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    CX=$(( CR_X + ($1 * 8 + 4) * CR_W / CV_W )); CY=$(( CR_Y + ($2 * 16 + 8) * CR_H / CV_H ))
}
mark() { local x y; cell_px "$1" "$2"; x=$CX; y=$CY; cell_px "$3" "$4"; drag "$x" "$y" "$CX" "$CY"; wait_for 0.4 "a block marked"; dk_settle; }
pal_cmd() { park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
frames() { aw_s 1 | sed -n 's/^\([0-9]*\) FRAME.*/\1/p'; }
trd() { aw_read; R_ST=$(aw_v STYLE); R_DIR=$(aw_v WAY); R_WAY=$(aw_v SHOW); R_STEPS=$(aw_v STEPS); R_N=$(frames); }
trd_s() { echo "$R_ST $R_DIR $R_WAY $R_STEPS $R_N [$(aw_s 1)] $(aw_err)"; }
fcells() { # FRAME ROW COL N: cells of that frame of the sheet (the current layer)
    local sc l; read -r _ _ G_COLS _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"; sc=$(( G_COLS / 80 ))
    l=$(grep -m1 "^TMCR $(( ($1 - 1) / sc * 25 + $2 )) " "$DK_DUMP"); l=${l#*|}
    echo "${l:$(( ((($1 - 1) % sc) * 80 + $3) * 4 )):$(( $4 * 4 ))}"
}

dk_begin
key t; wait_for 0.5 "text tool"; dk_park; dk_settle
cell_px 14 2; click "$CX" "$CY"; wait_for 0.6 "the page is edited"; dk_park; dk_settle
txp_click NEWLAYER
mark 14 3 23 6 # (columns under 9 lie under the LAYERS panel)
txp_click FRAME2; txp_click FRAMEIT
key alt+w; wait_for 0.4 "shadow"; key Escape; wait_for 0.3 "let go"; key Escape; wait_for 0.4 "editing done"; dk_settle

# --- the dialog -----------------------------------------------------------------
pal_cmd "transition to frames"; aw_wait TRANSITION_TO_FRAMES; dk_settle; trd
[[ "$AW_ON $R_ST $R_WAY $R_STEPS $R_N" == "1 EXPLODE BOTH 6 13" ]] && pass "TRANSITION TO FRAMES: EXPLODE, open + hold + close in 6 steps = 13 frames" || fail "dialog: $(trd_s)"
[[ "$(aw_s 1)" == *"LAYER UNDER IT"* ]] && pass "the screen: the page layer under the window" || fail "summary: $(aw_s 1)"
aw_click SHOW_OPEN; trd
[[ "$R_WAY $R_N" == "OPEN 7" ]] && pass "OPENING: 7 frames" || fail "open: $(trd_s)"
aw_type STEPS 4; aw_click STYLE_WIPE; aw_click WAY_DOWN; trd
[[ "$R_ST $R_DIR $R_STEPS $R_N" == "WIPE DOWN 4 5" ]] && pass "WIPE DOWN, 4 steps: 5 frames" || fail "wipe: $(trd_s)"
screenshot "textmode-transition-dialog"
aw_click OK; wait_for 1.0 "asked"; key Return; wait_for 1.0 "made"; dk_settle

# --- the frames ------------------------------------------------------------------
read -r _ A_ON A_N _ A_FW A_FH _ <<< "$(grep -m1 '^ANIM ' "$DK_DUMP")"
[[ "$A_ON $A_N $A_FW $A_FH" == "-1 5 640 400" ]] && pass "a new document: 5 frames of 80 x 25" || fail "ANIM: [$(grep -m1 '^ANIM ' "$DK_DUMP")]"
F1=$(fcells 1 3 14 1); F3=$(fcells 3 3 14 1); F3B=$(fcells 3 6 14 1); F5=$(fcells 5 6 23 1); F5S=$(fcells 5 7 16 1)
[[ "$F1" == 5271 ]] && pass "frame 1: the page alone" || fail "frame 1 row 3 col 14: $F1"
[[ "$F3" == C9?? && "$F3B" == 5571 ]] && pass "frame 3: the window's top rows wiped in, its bottom not yet" || fail "frame 3: $F3 / $F3B"
[[ "$F5" == BC?? && "$F5S" == 5880 ]] && pass "frame 5: the whole window, the page dimmed under its shadow" || fail "frame 5: $F5 / $F5S"
screenshot "textmode-transition-frames"

# --- EXPORT ANSIMATION: a transition between frames ----------------------------------
pal_cmd "export ansimation"; aw_wait EXPORT_ANSIMATION; dk_settle; aw_read
[[ "$(aw_v RNG) $(frames) $(aw_v FX)" == "ALL 5 NONE" ]] && pass "EXPORT ANSIMATION: 5 frames, no transition" || fail "export window: $(aw_v RNG) $(frames) $(aw_v FX)"
aw_click FX_WIPE
[[ "$(frames)" == 17 ]] && pass "BETWEEN WIPE: 3 frames between two (17)" || fail "wipe between: $(frames) $(aw_v FX)"
aw_type STEPS 2
[[ "$(frames)" == 9 ]] && pass "2 steps: one between two (9)" || fail "2 steps: $(frames)"
screenshot "textmode-transition-export"
aw_click CANCEL; dk_settle; pal_cmd "export ansimation"; aw_wait EXPORT_ANSIMATION
[[ "$(aw_v FX) $(aw_v STEPS)" == "NONE 4" ]] && pass "CANCEL: Settings as they were" || fail "after cancel: $(aw_v FX) $(aw_v STEPS)"
key Escape; wait_for 0.5 "closed"
assert_no_crash
draw_quit
rm -rf "$TR"
