#!/bin/bash
# =============================================================================
# textmode-fill-gradient.sh — QA test: the Fill tool's GRADIENT style on a TEXTMODE layer
# (Rick's doc "DRAW text mode gradients and patterns"; TOOLS/TM-GRAD-RUN TGRX_fill_press%,
# PLANS/TEXTMODE-GRADIENTS.md).
#   1 an ANSI 80x25 layer, FG red (4) / BG blue (1); a wall of brush cells down col 40
#   2 the Fill tool: the Tool Options bar has STYLE SOLID / GRADIENT; GRADIENT saved
#     (SELBARF's last field 1)
#   3 a drag in the left half from col 0 to col 39: the flood (cols 0-39) gets the shade
#     ramp - col 0 space on red, col 39 full block in blue -, the wall and the right half
#     untouched
#   4 Ctrl+Z takes the whole fill back in one step (the wall stays)
#   5 a click (no drag) in the right half: the ramp across the flood's own box (cols 41-79)
#   6 SOLID again: a click fills the way it did before (no gradient)
# Dump: TMCR row |cells (code FG BG hex, "...." never written); SELBARC / SELBARF; TGRX.
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE SELECTION_BAR=TRUE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=COLORS ANTIALIAS=FALSE FILL_CONTIGUOUS=TRUE FILL_TOLERANCE=0 FILL_TEXTMODE_STOP=BOTH FILL_TEXTMODE_PUT=BOTH TEXTMODE_GRADIENT=SHAPE=LINEAR,REPEAT=CLAMP,REVERSE=FALSE,CURVE=NONE,RULE=NONE,EDGE=0,COLORS=FGBG,MEASURE=FALSE,MODE=FILL
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

ROW_H=14 # THEME.TEXT_BAR_ROW_HEIGHT (the stock theme)
ID_Y0=195 # GUI/SEL-BAR.BI: SBC_FL_Y0 (SOLID, +1 GRADIENT, +2 PATTERN)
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
settle() { wait_for "${1:-0.5}" "${2:-settle}"; dk_park; dk_settle; }
sf_style() { local a; read -r -a a <<< "$(grep -m1 '^SELBARF ' "$DK_DUMP")"; echo "${a[17]}"; }
sbc() { C_ID=""; read -r _ C_ID C_X C_Y C_W _ <<< "$(grep -m1 "^SELBARC $1 " "$DK_DUMP")"; [[ -n "$C_ID" ]]; }
sb_click() { if sbc "$1"; then click $(( C_X + C_W / 2 )) $(( C_Y + ROW_H / 2 )); settle 0.5 "$2"; else fail "no control $1 ($2) on the bar"; fi; }
row() { local l; l=$(grep -m1 "^TMCR $1 " "$DK_DUMP"); echo "${l#*|}"; }
cellv() { local r; r=$(row "$2"); echo "${r:$(( $1 * 4 )):4}"; }
rep() { local i out=""; for (( i = 0; i < $2; i++ )); do out+="$1"; done; echo "$out"; }
cell_px() { # COL ROW -> CX CY: the middle of that 8 x 16 cell on screen
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    CX=$(( CR_X + ($1 * 8 + 4) * CR_W / CV_W )); CY=$(( CR_Y + ($2 * 16 + 8) * CR_H / CV_H ))
}

info "=== TEXTMODE FILL GRADIENT ==="
dk_begin
key t; settle 0.6 "text tool"
l=$(grep -m1 '^TMBC 1 ' "$DK_DUMP"); read -r _ _ bx by bw <<< "$l"
[[ -n "$l" ]] && { click $(( bx + bw / 2 )) $(( by + 6 )); settle 0.6 "TEXTMODE on"; } || fail "no TEXTMODE toggle on the Text bar"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle 0.8 "a TEXTMODE layer"
read -r _ _ G_COLS G_ROWS G_CW G_CH G_KIND _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
[[ "$G_COLS $G_ROWS $G_CW $G_CH $G_KIND" == "80 25 8 16 1" ]] && pass "an ANSI 80x25 layer of 8 x 16 cells" || { fail "the layer: TMG '$(grep -m1 '^TMG ' "$DK_DUMP")'"; exit 0; }
txp_click PAL4; txp_click PAL1 right
read -r _ K_FG K_BG <<< "$(grep -m1 '^TMK ' "$DK_DUMP")"
[[ "$K_FG $K_BG" == "4 1" ]] && pass "FG red, BG blue" || fail "FG / BG: $K_FG $K_BG"
key Escape; settle 0.5 "edit done"

# --- 1 the wall ----------------------------------------------------------------------------
key b; settle 0.5 "brush tool"
cell_px 40 0; X1=$CX; Y1=$CY; cell_px 40 24
drag "$X1" "$Y1" "$CX" "$CY"; settle 0.8 "the wall"
W0=$(cellv 40 0); W24=$(cellv 40 24)
if [[ "$W0" != "...." && "$W24" != "...." && "$(cellv 39 12)" == "...." && "$(cellv 41 12)" == "...." ]]; then
    pass "a wall down col 40 ($W0)"
else
    fail "the wall: col 40 [$W0 $W24] col 39 [$(cellv 39 12)] col 41 [$(cellv 41 12)]"
fi
WALL=$(for r in 0 6 12 18 24; do cellv 40 $r; done | tr -d '\n')

# --- 2 the bar -----------------------------------------------------------------------------
key f; settle 0.5 "fill tool"
if sbc $ID_Y0 && sbc $(( ID_Y0 + 1 )); then pass "the fill's Tool Options: STYLE SOLID + GRADIENT"; else fail "no STYLE chips: [$(grep '^SELBARC ' "$DK_DUMP" | awk '{print $2}' | tr '\n' ' ')]"; fi
[[ "$(sf_style)" == 0 ]] && pass "SOLID to start" || fail "style: $(sf_style)"
sb_click $(( ID_Y0 + 1 )) "STYLE GRADIENT"
[[ "$(sf_style)" == 1 ]] && pass "GRADIENT chosen" || fail "style after the click: $(sf_style)"
grep -q '^FILL_TEXTMODE_STYLE=GRADIENT' "$QA_CFG" && pass "the style is saved" || fail "saved: $(grep '^FILL_TEXTMODE_STYLE' "$QA_CFG")"

# --- 3 the drag ----------------------------------------------------------------------------
cell_px 0 12; X1=$CX; Y1=$CY; cell_px 39 12
drag "$X1" "$Y1" "$CX" "$CY"; settle 0.8 "the gradient fill"
L="$(cellv 0 12) $(cellv 39 12) $(cellv 0 0) $(cellv 39 24)"
[[ "$L" == "2014 DB14 2014 DB14" ]] && pass "the flood: col 0 space on red, col 39 full block in blue, every row" || fail "left half: $L"
M="$(cellv 10 5) $(cellv 20 5) $(cellv 30 5)"
[[ "$M" == "B014 B114 B214" ]] && pass "the shades between (10 / 20 / 30 = steps 1..3)" || fail "between: $M"
NOW=$(for r in 0 6 12 18 24; do cellv 40 $r; done | tr -d '\n')
[[ "$NOW" == "$WALL" ]] && pass "the wall untouched" || fail "the wall changed: $NOW"
[[ "$(row 12 | cut -c165-)" == "$(rep .... 39)" ]] && pass "the right half untouched" || fail "right half: $(row 12 | cut -c165-200)"
screenshot "textmode-fill-gradient-left"

# --- 4 one undo step -----------------------------------------------------------------------
key ctrl+z; settle 0.6 "undo"
[[ "$(cellv 0 12)$(cellv 39 0)$(cellv 20 24)" == "............" ]] && pass "Ctrl+Z takes the fill back" || fail "after Ctrl+Z: $(cellv 0 12) $(cellv 39 0) $(cellv 20 24)"
NOW=$(for r in 0 6 12 18 24; do cellv 40 $r; done | tr -d '\n')
[[ "$NOW" == "$WALL" ]] && pass "the wall stays (one step)" || fail "the wall after Ctrl+Z: $NOW (was $WALL)"

# --- 5 a click, no drag --------------------------------------------------------------------
cell_px 60 12; click "$CX" "$CY"; settle 0.8 "a click"
R="$(cellv 41 12) $(cellv 79 12) $(cellv 41 0) $(cellv 79 24)"
[[ "$R" == "2014 DB14 2014 DB14" ]] && pass "a click: the ramp across the flood's box (cols 41-79)" || fail "right half: $R"
[[ "$(cellv 0 12)" == "...." ]] && pass "the left half untouched" || fail "left: $(cellv 0 12)"
key ctrl+z; settle 0.6 "undo"

# --- 6 SOLID again -------------------------------------------------------------------------
sb_click $ID_Y0 "STYLE SOLID"
[[ "$(sf_style)" == 0 ]] && pass "SOLID again" || fail "style: $(sf_style)"
cell_px 60 12; click "$CX" "$CY"; settle 0.8 "a solid fill"
S="$(cellv 41 12) $(cellv 79 12) $(cellv 60 0)"
read -r a b c <<< "$S"
[[ "$a" != "...." && "$a" == "$b" && "$b" == "$c" ]] && pass "SOLID: every flood cell alike ($a)" || fail "solid: $S"
assert_no_crash
