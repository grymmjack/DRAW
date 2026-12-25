#!/bin/bash
# =============================================================================
# new-image-palette-chips.sh — the NEW IMAGE dialog picks a picture's colours
# from the chosen palette (R4-99, Rick 2026-12-09: "if there is a palette choice
# in the system, i'd like to be able to pick from the colors in the palette. not
# just an arbitrary color picker").
#
# GUI/NEW-IMAGE NEWIMG_chips_*: the layer BG, FG / PAINT BG and the text outline
# / shadow colours open the palette's chips (the .gpl read in the dialog); the
# grid / check colours keep the full picker; MORE... opens it from the chips.
#
#   APPLE ][ LORES tile (PALETTE=APPLE2-LORES (16)):
#   - BG: 16 chips, the palette file's colours; chip 10 (orange) -> the layer BG
#   - FG: chip 13 (green) -> FG
#   - MORE...: the chips close, the full picker opens (Esc: the dialog again)
#   - GRID COLOR: no chips (the full picker)
#   - APPLE IIGS tile: APPLE2GS (16), the machine's standard 320-mode colours
#   - Esc closes the chips, the colour as it was
# Dump: <DOCK_DUMP>.newimg - NEWIMGK <open> <key> <count> |colours; NEWIMGC CHIP<i> / MORE.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE: colours from the chosen palette ==="

PC_DIR="/tmp/draw-qa-palchips-$$"
mkdir -p "$PC_DIR/data/DRAW/NEW-IMAGE-PRESETS"
PC_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$PC_DIR/data"
export DRAW_DATA_DIR="$PC_DIR/data/DRAW"
command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
draw_quit; draw_settle
draw_launch 15
wait_for 1.2 "DRAW up with a scratch data folder"
NI_F="$DK_DUMP.newimg"

ni_read() { read -r _ NI_OPEN _ _ _ NI_BG _ <<< "$(grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null)"; }
ni_xy() {
    ni_reveal "$1"
    local l; l=$(grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null)
    read -r _ _ cx cy cw ch <<< "$l"
    NX=$(( ${cx:-0} + ${cw:-0} / 2 )); NY=$(( ${cy:-0} + ${ch:-0} / 2 ))
}
ni_click() { ni_xy "$1"; click "$NX" "$NY"; wait_for 0.4 "click $1"; ni_read; }
ni_open() {
    local t; rm -f "$NI_F"; key ctrl+n; wait_for 1.0 "File > New"
    for t in 1 2 3 4 5 6 7 8 9 10 11 12; do ni_read; [[ "$NI_OPEN" == 1 ]] && break; wait_for 0.5 "dialog dump"; done
    wait_for 0.2 "settle"; ni_read
}
no_get() { grep -m1 '^NEWIMGO ' "$NI_F" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=.*\*\$" | sed "s/^$1=//; s/\*\$//"; }
pk_read() { read -r _ PK_OPEN PK_KEY PK_N PK_COLS <<< "$(grep -m1 '^NEWIMGK ' "$NI_F" 2>/dev/null)"; }
pk_chip() { echo "$PK_COLS" | tr '|' '\n' | sed '1d' | sed -n "${1}p"; } # chip N's RRGGBBAA

# the palette file's colours, as RRGGBBFF lines
PC_WANT=$(python3 -c '
import sys
for ln in open(sys.argv[1]):
    w = ln.split()
    if len(w) >= 3 and w[0].isdigit(): print("%02X%02X%02XFF" % (int(w[0]), int(w[1]), int(w[2])))' "$DRAW_ROOT/ASSETS/PALETTES/APPLE2-LORES (16).GPL" | tr '\n' '|')

ni_open
ni_click TAB1
I=$(grep -m1 '^NEWIMGT ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d' | grep -n -x -F 'APPLE ][ LORES' | head -1 | cut -d: -f1)
ni_click "LT${I:-0}"
grep -q '|APPLE2-LORES (16)$' <(grep -m1 '^NEWIMGX ' "$NI_F") && pass "APPLE ][ LORES: PALETTE APPLE2-LORES (16)" || fail "palette: $(grep -m1 '^NEWIMGX ' "$NI_F")"

# --- BG ---
ni_click BG; pk_read
[[ "$PK_OPEN $PK_KEY $PK_N" == "1 BG 16" ]] && pass "BG: the palette's 16 chips" || fail "bg chips: $(grep -m1 '^NEWIMGK ' "$NI_F")"
[[ "$(echo "$PK_COLS" | sed 's/^ *|//')|" == "$PC_WANT" ]] && pass "... the palette file's colours, in its order" || fail "chips $PK_COLS / file $PC_WANT"
screenshot "new-image-palette-chips-bg"
PC_C10=$(pk_chip 10)
ni_click CHIP10; pk_read
[[ "$PK_OPEN" == 0 && "$NI_BG" == "$PC_C10" ]] && pass "chip 10: the layer BG is $PC_C10, the chips closed" || fail "bg pick: open $PK_OPEN bg $NI_BG, wanted $PC_C10"

# --- FG ---
ni_click OPT:FG; pk_read
[[ "$PK_OPEN $PK_KEY $PK_N" == "1 FG 16" ]] && pass "FG: the chips too" || fail "fg chips: $(grep -m1 '^NEWIMGK ' "$NI_F")"
PC_C13=$(pk_chip 13)
ni_click CHIP13
[[ "$(no_get FG)" == "$PC_C13" ]] && pass "chip 13: FG $PC_C13" || fail "fg pick: [$(no_get FG)], wanted $PC_C13"

# --- Esc: closed, nothing changed ---
ni_click OPT:FG; key Escape; wait_for 0.4 "Esc"; ni_read; pk_read
[[ "$PK_OPEN" == 0 && "$NI_OPEN" == 1 && "$(no_get FG)" == "$PC_C13" ]] && pass "Esc: the chips close, FG as it was, the dialog still up" || fail "esc: chips $PK_OPEN dialog $NI_OPEN fg $(no_get FG)"

# --- MORE...: the full picker ---
ni_click BG; ni_click MORE; wait_for 0.8 "the colour picker"
screenshot "new-image-palette-chips-more" # (the picker's own modal: the dialog's dump waits for it)
key Escape; wait_for 0.8 "close the picker"; ni_read; pk_read
[[ "$PK_OPEN" == 0 && "$NI_OPEN" == 1 && "$NI_BG" == "$PC_C10" ]] && pass "MORE...: the full picker; Esc there: back in the dialog, the chips closed, BG still $PC_C10" || fail "more: chips $PK_OPEN dialog $NI_OPEN bg $NI_BG"

# --- GRID COLOR: not a colour of the picture - the full picker, no chips ---
ni_click OPT:GRID_COLOR; wait_for 0.8 "the colour picker"; ni_read; pk_read
[[ "$PK_OPEN" == 0 ]] && pass "GRID COLOR: no chips (a UI colour: the full picker)" || fail "grid colour: $(grep -m1 '^NEWIMGK ' "$NI_F")"
key Escape; wait_for 0.8 "close the picker"

# --- APPLE IIGS: starts with the machine's standard colours, not the ][ lo-res ones ---
PC_GS='000000FF|777777FF|884411FF|7722CCFF|0000FFFF|008800FF|FF7700FF|DD0000FF|FFAA99FF|FFFF00FF|00EE00FF|44DDFFFF|DDAAFFFF|7788FFFF|CCCCCCFF|FFFFFFFF'
I=$(grep -m1 '^NEWIMGT ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d' | grep -n -x -F 'APPLE IIGS' | head -1 | cut -d: -f1)
ni_click "LT${I:-0}"
grep -q '|APPLE2GS (16)$' <(grep -m1 '^NEWIMGX ' "$NI_F") && pass "APPLE IIGS: PALETTE APPLE2GS (16)" || fail "palette: $(grep -m1 '^NEWIMGX ' "$NI_F")"
ni_click BG; pk_read
[[ "$PK_OPEN $PK_N $(echo "$PK_COLS" | sed 's/^ *|//')" == "1 16 $PC_GS" ]] && pass "... its 16 standard colours" || fail "IIGS chips: $PK_OPEN $PK_N $PK_COLS"
screenshot "new-image-palette-chips-iigs"
key Escape; wait_for 0.4 "close the chips"
key Escape; wait_for 0.6 "close the dialog"
assert_no_crash

draw_quit; draw_settle
if [[ "$PC_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$PC_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf -- "${PC_DIR:?}" "$NI_F"
# (no relaunch: the runner starts every test on a fresh DRAW)
info "=== NEW IMAGE: palette chips: done ==="
