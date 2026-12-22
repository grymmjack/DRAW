#!/bin/bash
# =============================================================================
# textmode-gradient.sh — QA test: TEXTMODE gradients (Rick's doc "DRAW text mode
# gradients and patterns"; TOOLS/TM-GRAD + TM-GRAD-RUN, PLANS/TEXTMODE-GRADIENTS.md).
#   1 an ANSI 80x25 layer, FG red (4) / BG blue (1): GRADIENT > ACROSS lays the shade
#     ramp over the whole grid, left to right - 10 cells of space on red, 20 of light,
#     medium, dark shade (blue on red), 10 full blocks in blue; Ctrl+Z takes it back
#   2 GRADIENT armed (Alt+G), a drag on the grid from cell 20 to cell 60 of row 12: the
#     bands follow the drag (cell 10 / 30 / 40 / 50 / 70 = steps 0..4), every row alike
#   3 a marked block (Shift+arrows), G arms it, ACROSS: only the block's cells change -
#     cols 5-14: 0 1 1 1 2 2 3 3 3 4; Esc turns GRADIENT off
#   4 RADIAL across the grid: the middle space on red, the corners full blue, cells as
#     far left and right of the middle alike
#   5 legality, no iCE: FG light red (12) - a bright BG - the steps swap to inverse glyphs
#     (space on 12 -> full block in 12 on blue, light shade -> dark shade ...)
#   6 MEASURED on: the ramp's ends stay
# Dump: TMCR row |cells (code FG BG hex), TGRX armed drag laid steps shape rep reverse
# curve gamma*10 rule edge colors measure mode |ramp; TXP / TXPC (the panel).
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=GRADIENT,COLORS ANTIALIAS=FALSE TEXTMODE_GRADIENT=SHAPE=LINEAR,REPEAT=CLAMP,REVERSE=FALSE,CURVE=NONE,RULE=NONE,EDGE=0,COLORS=FGBG,MEASURE=FALSE,MODE=FILL
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

DP_TEXTMODE=$(awk '$1=="CONST" && $2=="DP_TEXTMODE" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
txp_read() { dk_settle; read -r _ T_VIS T_X T_Y T_W T_H T_SC T_CH T_VY T_VH T_COLS T_HOV T_OPEN <<< "$(grep -m1 '^TXP ' "$DK_DUMP")"; T_OPEN=${T_OPEN#|}; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$DK_DUMP")"; }
vx() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
txc() { local l; l=$(awk -v c="$1" '$1=="TXPC" && $11==c {print; exit}' "$DK_DUMP"); [[ -n "$l" ]] || return 1; read -r _ _ C_X C_Y C_W C_H C_VIS C_ON C_DIS _ <<< "$l"; }
txp_click() { # CODE [right]
    txp_read
    if ! txc "$1"; then fail "no control $1 in the panel"; return 1; fi
    local n=0 dir
    while [[ "$C_VIS" != -1 && $n -lt 30 ]]; do
        if (( C_Y > T_VY )); then dir=down; else dir=up; fi
        "scroll_$dir" "$(vx $(( T_X + T_W / 2 )))" "$(vy $(( T_VY + T_VH / 2 )))"; sleep 0.25; txp_read; txc "$1"; n=$(( n + 1 ))
    done
    if [[ "$C_VIS" != -1 ]]; then fail "control $1 is not in view"; return 1; fi
    local x y; x=$(vx $(( C_X + C_W / 2 ))); y=$(vy $(( C_Y + C_H / 2 )))
    if [[ "${2:-}" == right ]]; then right_click "$x" "$y"; else click "$x" "$y"; fi
    wait_for 0.6 "click $1"; dk_park; dk_settle
}
row() { local l; l=$(grep -m1 "^TMCR $1 " "$DK_DUMP"); echo "${l#*|}"; }       # ROW -> all its cells (4 chars each)
cellv() { local r; r=$(row "$2"); echo "${r:$(( $1 * 4 )):4}"; }                 # COL ROW -> its 4 chars
codes() { local r i out=""; r=$(row "$1"); for (( i = $2; i < $2 + $3; i++ )); do out+="${r:$(( i * 4 )):2} "; done; echo "${out% }"; }
rep() { local i out=""; for (( i = 0; i < $2; i++ )); do out+="$1"; done; echo "$out"; }
tgrx() { read -r _ G_ARMED G_DRAG G_LAID G_STEPS G_SHAPE G_REP G_REV G_CURVE G_GAM G_RULE G_EDGE G_COLORS G_MEAS G_MODE G_RAMP <<< "$(grep -m1 '^TGRX ' "$DK_DUMP")"; }
cell_px() { # COL ROW -> CX CY: the middle of that 8 x 16 cell on screen
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    CX=$(( CR_X + ($1 * 8 + 4) * CR_W / CV_W )); CY=$(( CR_Y + ($2 * 16 + 8) * CR_H / CV_H ))
}

info "=== TEXTMODE GRADIENT ==="
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
l=$(grep -m1 '^TMBC 1 ' "$DK_DUMP"); read -r _ _ bx by bw <<< "$l"
[[ -n "$l" ]] && { click $(( bx + bw / 2 )) $(( by + 6 )); wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; } || fail "no TEXTMODE toggle on the Text bar"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_park; dk_settle
read -r _ _ G_COLS G_ROWS G_CW G_CH G_KIND G_ICE _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
[[ "$G_COLS $G_ROWS $G_CW $G_CH $G_KIND" == "80 25 8 16 1" ]] && pass "an ANSI 80x25 layer of 8 x 16 cells" || { fail "the layer: TMG '$(grep -m1 '^TMG ' "$DK_DUMP")'"; exit 0; }
[[ "$G_ICE" == 0 ]] || fail "iCE is on to start ($G_ICE)"
txp_read; [[ ",$T_OPEN," == *",GRADIENT,"* ]] && pass "the GRADIENT section is open" || fail "sections open: $T_OPEN"
txc GRAD && pass "GRADIENT is on the panel" || fail "no GRADIENT chip"
txp_click PAL4; txp_click PAL1 right
read -r _ K_FG K_BG <<< "$(grep -m1 '^TMK ' "$DK_DUMP")"
[[ "$K_FG $K_BG" == "4 1" ]] && pass "FG red, BG blue" || fail "FG / BG: $K_FG $K_BG"

# --- 1 ACROSS ------------------------------------------------------------------------------
txp_click GAPPLY
WANT="$(rep 2014 10)$(rep B014 20)$(rep B114 20)$(rep B214 20)$(rep DB14 10)"
[[ "$(row 0)" == "$WANT" ]] && pass "ACROSS: the shade ramp left to right, 10 / 20 / 20 / 20 / 10" || fail "row 0: $(row 0)"
[[ "$(row 24)" == "$WANT" ]] && pass "every row alike" || fail "row 24: $(row 24)"
tgrx; [[ "$G_STEPS" == 5 && "$G_LAID" == 1 ]] && pass "5 steps, laid once" || fail "TGRX: steps $G_STEPS laid $G_LAID"
screenshot "textmode-gradient-across"
key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle
[[ "$(row 0)" == "$(rep .... 80)" ]] && pass "Ctrl+Z takes it back" || fail "after Ctrl+Z row 0: $(row 0 | cut -c1-40)"

# --- 2 the drag ----------------------------------------------------------------------------
key alt+g; wait_for 0.6 "GRADIENT armed"; dk_park; dk_settle
tgrx; [[ "$G_ARMED" == -1 ]] && pass "Alt+G arms GRADIENT" || fail "armed: $G_ARMED"
cell_px 20 12; X1=$CX; Y1=$CY; cell_px 60 12
drag "$X1" "$Y1" "$CX" "$CY"; wait_for 0.8 "the drag"; dk_park; dk_settle
D="$(cellv 10 12) $(cellv 30 12) $(cellv 40 12) $(cellv 50 12) $(cellv 70 12)"
[[ "$D" == "2014 B014 B114 B214 DB14" ]] && pass "the drag: cells 10 / 30 / 40 / 50 / 70 = steps 0..4" || fail "the drag: $D"
D0="$(cellv 10 0) $(cellv 30 0) $(cellv 40 0) $(cellv 50 0) $(cellv 70 0)"
[[ "$D0" == "$D" ]] && pass "row 0 alike (linear)" || fail "row 0: $D0"
tgrx; [[ "$G_DRAG" == 0 && "$G_LAID" == 2 && "$G_ARMED" == -1 ]] && pass "laid, still armed" || fail "TGRX: drag $G_DRAG laid $G_LAID armed $G_ARMED"
key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle
[[ "$(row 12)" == "$(rep .... 80)" ]] && pass "Ctrl+Z takes the drag back" || fail "after Ctrl+Z row 12: $(row 12 | cut -c1-40)"
# (a slanted drag: Shift = level, Ctrl+Shift = the angle snap, as the Line tool)
tilt() { # KEYS... held
    local k; for k in "$@"; do raw_key down "$k"; sleep 0.1; done
    cell_px 20 11; mouse_down "$CX" "$CY"; cell_px 40 13; hover "$CX" "$CY"; sleep 0.2; cell_px 60 15; hover "$CX" "$CY"; sleep 0.4
    mouse_up 1; sleep 0.1; for k in "$@"; do raw_key up "$k"; done; wait_for 0.8 "a slanted drag $*"; dk_park; dk_settle
}
tilt; [[ "$(row 0)" != "$(row 24)" ]] && pass "a slanted drag: the bands slant" || fail "slanted: rows 0 and 24 alike"
key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle
for how in "shift" "ctrl shift"; do
    tilt $how
    [[ "$(row 0)" == "$(row 24)" && "$(cellv 10 12) $(cellv 40 12) $(cellv 70 12)" == "2014 B114 DB14" ]] && pass "$how: level" || fail "$how: row 0 $(row 0 | cut -c1-80) row 24 $(row 24 | cut -c1-80)"
    key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle
done
key Escape; wait_for 0.5 "GRADIENT off"; dk_park; dk_settle
tgrx; [[ "$G_ARMED" == 0 ]] && pass "Esc turns GRADIENT off" || fail "armed after Esc: $G_ARMED"
grep -q '^TMG ' "$DK_DUMP" && pass "still editing (Esc did not end it)" || fail "the editing ended"

# --- 3 a block -----------------------------------------------------------------------------
cell_px 5 15; click "$CX" "$CY"; wait_for 0.5 "cursor"; dk_park; dk_settle
for i in 1 2 3 4 5 6 7 8 9; do key shift+Right; done
key shift+Down shift+Down; wait_for 0.5 "marked"; dk_park; dk_settle
key g; wait_for 0.5 "G"; dk_park; dk_settle
tgrx; [[ "$G_ARMED" == -1 ]] && pass "G on a block arms GRADIENT" || fail "armed: $G_ARMED"
txp_click GAPPLY
B="$(codes 15 5 10)"
[[ "$B" == "20 B0 B0 B0 B1 B1 B2 B2 B2 DB" ]] && pass "ACROSS the block: 0 1 1 1 2 2 3 3 3 4" || fail "block row 15: $B"
[[ "$(codes 17 5 10)" == "$B" ]] && pass "its last row alike" || fail "row 17: $(codes 17 5 10)"
O="$(cellv 4 15)$(cellv 15 15)$(cellv 5 14)$(cellv 5 18)"
[[ "$O" == "................" ]] && pass "nothing outside the block" || fail "outside: $O"
key Escape; wait_for 0.4 "off"; key Escape; wait_for 0.4 "deselect"; dk_park; dk_settle
key ctrl+z; wait_for 0.5 "undo"; dk_park; dk_settle

# --- 4 RADIAL ------------------------------------------------------------------------------
txp_click GSHAPE1
txp_click GAPPLY
R="$(cellv 39 12) $(cellv 0 0) $(cellv 79 24) $(cellv 20 12) $(cellv 59 12)"
read -r a b c d e <<< "$R"
[[ "${a:0:2} ${b:0:2} ${c:0:2}" == "20 DB DB" ]] && pass "RADIAL: the middle space on red, the corners full blue" || fail "radial: $R"
[[ "$d" == "$e" && "$d" != "$a" ]] && pass "cells as far left and right of the middle alike ($d)" || fail "radial sides: $d / $e"
txp_click GSHAPE0

# --- 5 legality ----------------------------------------------------------------------------
txp_click PAL12
txp_click GAPPLY
L="$(cellv 0 0) $(cellv 15 0) $(cellv 35 0) $(cellv 55 0) $(cellv 79 0)"
[[ "$L" == "DBC1 B2C1 B1C1 B0C1 DB10" ]] && pass "no iCE: a bright BG swaps to inverse glyphs (DBC1 B2C1 B1C1 B0C1 DB10)" || fail "legality: $L"
grep -q '^TMG ' "$DK_DUMP" && { read -r _ _ _ _ _ _ _ G_ICE _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; [[ "$G_ICE" == 0 ]] && pass "iCE still off" || fail "iCE turned on ($G_ICE)"; }

# --- 6 MEASURED -----------------------------------------------------------------------
txp_click GMEAS
tgrx; [[ "$G_MEAS" == -1 ]] && pass "MEASURED on" || fail "measure: $G_MEAS"
txp_click GAPPLY
[[ "$(cellv 0 0) $(cellv 79 0)" == "DBC1 DB10" ]] && pass "MEASURED: the ramp's ends stay" || fail "measured ends: $(cellv 0 0) $(cellv 79 0)"
[[ "$G_RAMP" == "|20B0B1B2DB" ]] && pass "the ANSI ramp (20 B0 B1 B2 DB)" || fail "ramp $G_RAMP"
screenshot "textmode-gradient-legal"
assert_no_crash
