#!/bin/bash
# =============================================================================
# textmode-chargrid-9px.sh — QA test: the character grid takes TEXTMODE's 9 px
# cells (Rick 2026-12-14: "the character grid is rendering at 8px even when
# 9px is on"). It used to follow a TEXTMODE layer only while the Text tool
# edited it; before the first layer, and on the layer drawn on with another
# tool, it measured the font (8 wide).
#
#   1 9PX on, TEXTMODE on, no layer yet: the grid is 9 x 16
#   2 9PX off / on with no layer: 8 x 16, then 9 x 16 again
#   3 a click makes the layer (9 x 16 cells); Esc, the brush tool: still 9 x 16
#   4 9PX off / on on that layer (not being edited): 8 x 16, then 9 x 16
#
# Dump: CHARGRID w h show (GUI/DOCK); TMBC id x y w (the Text bar's TEXTMODE
# controls: 1 TEXTMODE, 8 9PX); TMG slot cols rows cw ch ...; CANVR x y w h.
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=TRUE TEXTMODE_CHAR_GRID=TRUE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: the character grid at 9 px ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
cg() { dk_settle; read -r _ CG_W CG_H CG_SHOW _ <<< "$(grep -m1 '^CHARGRID ' "$DK_DUMP")"; }
nine() { tm_ctl 8 || { fail "no 9PX (TMBC 8)"; return 1; }; click "$CX" "$CY"; wait_for 0.6 "9PX"; dk_park; cg; }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; }
cg
[[ "$CG_W $CG_H $CG_SHOW" == "9 16 1" ]] && pass "TEXTMODE on, 9PX, no layer yet: the character grid is 9 x 16" || fail "no layer: CHARGRID $CG_W $CG_H $CG_SHOW (want 9 16 1)"

# 2 9PX off / on with no layer
nine; [[ "$CG_W $CG_H" == "8 16" ]] && pass "9PX off (no layer): 8 x 16" || fail "9PX off, no layer: $CG_W x $CG_H"
nine; [[ "$CG_W $CG_H" == "9 16" ]] && pass "9PX on again (no layer): 9 x 16" || fail "9PX on, no layer: $CG_W x $CG_H"

# 3 the layer, then another tool
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 4 )) $(( CR_Y + 8 )); wait_for 0.6 "a TEXTMODE layer"
type_text "AB"; wait_for 0.4 "typed"; dk_park; dk_settle
read -r _ _ _ _ G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
cg
[[ "$G_CW $G_CH" == "9 16" && "$CG_W $CG_H" == "9 16" ]] && pass "the layer's cells 9 x 16, the grid 9 x 16" || fail "layer: cells $G_CW x $G_CH grid $CG_W x $CG_H"
key Escape; wait_for 0.6 "edit done"
key b; wait_for 0.6 "brush tool"; dk_park; cg
[[ "$CG_W $CG_H $CG_SHOW" == "9 16 1" ]] && pass "Esc, the brush tool: the grid stays 9 x 16" || fail "brush tool: CHARGRID $CG_W $CG_H $CG_SHOW (want 9 16 1)"
screenshot "textmode-chargrid-9px"

# 4 9PX on the layer, not being edited
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
nine; [[ "$CG_W $CG_H" == "8 16" ]] && pass "9PX off on the layer: 8 x 16" || fail "9PX off on the layer: $CG_W x $CG_H"
nine; [[ "$CG_W $CG_H" == "9 16" ]] && pass "9PX on on the layer: 9 x 16" || fail "9PX on on the layer: $CG_W x $CG_H"

assert_no_crash
draw_quit
