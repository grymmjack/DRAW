#!/bin/bash
# =============================================================================
# mypaint-settings.sh — QA test: the MyPaint Brush Settings panel (GUI/MYPAINT-SET;
# Rick 2026-11-18: MyPaint's Freehand panel - "make it a panel similar to pen control,
# ok? so it can be docked") and the universal value input on its sliders ("mousewheel
# +/-1 and if shift held +/-10 as well as middle click and double click on slider to
# reset - middle click on value box to reset, double click to edit").
#   1. View > MyPaint Brush Settings shows a docked panel of 8 settings and a sample stroke
#   2. the wheel on OPAQUE: +1 a notch, Shift +10; a middle-click resets it
#   3. a click low on the slider sets it, its name turns yellow, the sample changes; a double-click
#      on the name = its own value
#   4. a number is typed in PRESSURE's box (80); [ and ] typed there are not DRAW's keys
#   5. OPAQUE typed 0: a MyPaint stroke paints nothing; RESET: it paints again
#   6. SHOW IT ALONG THE BOTTOM: side by side in a row; SHOW IT IN A COLUMN: back
#   7. the command hides the panel
# Dump: MPS vis x y w h cols inRow typing; MPSS k value reset changed shown; MPSC id x y w h.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE MYPAINT_PANEL=FALSE MYPAINT_SETTINGS=TRUE MYPAINT_SETTINGS_SCALE=0 MYPAINT_BRUSH= MYPAINT_SIZE=0 MYPAINT_SIZE_FROM_BRUSH=TRUE MYPAINT_MOUSE_PRESSURE=50 MYPAINT_TWIST=0 ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

mps_read() { read -r _ S_VIS S_X S_Y S_W S_H S_COLS S_ROW S_TYPE <<< "$(grep -m1 '^MPS ' "$DK_DUMP")"; }
mpss() { read -r _ _ K_V K_D K_C K_T <<< "$(grep -m1 "^MPSS $1 " "$DK_DUMP")"; }
mps_val() { dk_settle; mpss "$1"; echo "$K_V"; }
mps_box() { BX=""; read -r _ _ BX BY BW BH <<< "$(grep -m1 "^MPSC $1 " "$DK_DUMP")"; [[ -n "$BX" ]] || fail "no $1 on the panel"; }
mps_at() { mps_box "$1"; TX=$(( BX + 2 + (BW - 5) * $2 / 100 )); TY=$(( BY + BH / 2 )); } # ID FRAC(0..100)
mps_click() { mps_at "$1" 50; click "$TX" "$TY"; wait_for 0.5 "$1"; dk_park; dk_settle; }
mps_type() { mps_at "N_$1" 25; click "$TX" "$TY"; wait_for 0.3 "in $1"; key ctrl+a; type_text "$2"; key Return; wait_for 0.5 "$1 = $2"; dk_park; }
stroke_shot() { mps_box STROKE; snap_region "$BX" "$BY" "$BW" "$BH" "$1"; }
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "$1"; dk_park; dk_settle; }
myp_read() { read -r _ T_TOOL T_ACT T_READY T_STROKES T_STEPS _ <<< "$(grep -m1 '^MYP ' "$DK_DUMP")"; }

info "=== MyPaint Brush Settings ==="
dk_begin
# the tool first: choosing it shows the MyPaint brushes too, which moves the canvas
pcmd "MyPaint Brush Tool"

# --- 1. the panel ---------------------------------------------------------------------
mps_read
(( S_VIS != 0 && S_W > 0 && S_H > 0 )) && pass "the panel shows (${S_W}x$S_H at $S_X,$S_Y, $S_COLS column(s))" || fail "the panel is not shown (MPS '$S_VIS' ${S_W}x$S_H)"
N=$(grep -c '^MPSS ' "$DK_DUMP")
(( N == 8 )) && pass "8 settings" || fail "$N settings (want 8)"
mps_box PLACE
(( BY > S_Y && BY + BH <= S_Y + S_H )) && pass "its last button is inside the panel" || fail "PLACE at y $BY + $BH, panel $S_Y..$(( S_Y + S_H ))"
stroke_shot "mps-stroke0"; ST0="$SNAP_RESULT"
C=$(magick "$ST0" -format %k info:)
(( C > 8 )) && pass "the sample stroke is painted ($C colors)" || fail "the sample stroke: $C colors"
screenshot "mypaint-settings-panel"

# --- 2. the wheel and the middle button on OPAQUE ------------------------------------------
O0=$(mps_val 2); mpss 2; OD=$K_D
info "OPAQUE $O0 (its reset: $OD)"
mps_at S_OPAQUE 50
scroll_down "$TX" "$TY"; wait_for 0.4 "wheel down"
O1=$(mps_val 2)
(( O1 == O0 - 1 )) && pass "the wheel down: OPAQUE $O0 -> $O1" || fail "wheel down: $O0 -> $O1 (want $(( O0 - 1 )))"
shift_scroll_down "$TX" "$TY"; wait_for 0.4 "shift wheel down"
O2=$(mps_val 2)
(( O2 == O1 - 10 )) && pass "Shift + the wheel: 10 a notch ($O1 -> $O2)" || fail "shift wheel: $O1 -> $O2 (want $(( O1 - 10 )))"
middle_click "$TX" "$TY"; wait_for 0.4 "middle click"
O3=$(mps_val 2)
(( O3 == OD )) && pass "a middle-click resets it ($O3)" || fail "middle-click: $O3 (want $OD)"

# --- 3. a click sets it, a double-click resets ---------------------------------------------
mps_at S_OPAQUE 10
click "$TX" "$TY"; wait_for 0.5 "click the slider low"; dk_park
O4=$(mps_val 2); mpss 2
(( O4 < OD - 30 )) && pass "a click on the slider sets it ($O4)" || fail "click on the slider: $O4 (reset $OD)"
(( K_C != 0 )) && pass "its name is yellow" || fail "its name is not marked"
stroke_shot "mps-stroke1"; assert_regions_differ "$ST0" "$SNAP_RESULT" "the sample stroke follows"
screenshot "mypaint-settings-changed"
sleep 0.5
mps_at L_OPAQUE 30
double_click "$TX" "$TY"; wait_for 0.5 "double-click the name"; dk_park
O5=$(mps_val 2)
(( O5 == OD )) && pass "a double-click on the name: its own value ($O5)" || fail "double-click on the name: $O5 (want $OD)"

# --- 4. a number typed in its box ----------------------------------------------------
Z0=$(mps_val 1)
mps_at N_PRESSURE 25; click "$TX" "$TY"; wait_for 0.3 "in the box"; mps_read
(( S_TYPE != 0 )) && pass "the box has the keyboard" || fail "a click in the box: no keyboard"
key ctrl+a; type_text "80]"; key Return; wait_for 0.6 "typed"; dk_park
P1=$(mps_val 7)
(( P1 == 80 )) && pass "PRESSURE typed: 80" || fail "PRESSURE after typing: '$P1' (want 80)"
[[ "$(mps_val 1)" == "$Z0" ]] && pass "a ] typed there does not change the brush size" || fail "SIZE $Z0 -> $(mps_val 1)"

# --- 5. OPAQUE 0 paints nothing; RESET paints again ---------------------------------------
mps_type OPAQUE 0
O6=$(mps_val 2)
(( O6 == 0 )) && pass "OPAQUE typed 0.0" || fail "OPAQUE after typing 0: '$O6'"
RX=$(( CANVAS_CX - 60 )); RY=$(( CANVAS_CY - 20 ))
snap_region "$RX" "$RY" 120 40 "mps-before"; BEFORE="$SNAP_RESULT"
drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 40 )) "$CANVAS_CY"; wait_for 0.6 "stroke at opaque 0"
dk_park; dk_settle
snap_region "$RX" "$RY" 120 40 "mps-opaque0"
D0=$(qa_px_diff "$BEFORE" "$SNAP_RESULT")
myp_read
(( D0 == 0 && T_STROKES >= 1 )) && pass "OPAQUE 0: the stroke ($T_STROKES) painted nothing" || fail "OPAQUE 0: $D0 px changed (strokes '$T_STROKES')"
key ctrl+z; wait_for 0.5 "undo the empty stroke"
mps_click RESET
O7=$(mps_val 2); P2=$(mps_val 7)
(( O7 == OD && P2 == 50 )) && pass "RESET: OPAQUE $O7, PRESSURE $P2 (as the brush was made)" || fail "after RESET: OPAQUE $O7 (want $OD), PRESSURE $P2 (want 50)"
drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 40 )) "$CANVAS_CY"; wait_for 0.6 "stroke after reset"
dk_park; dk_settle
snap_region "$RX" "$RY" 120 40 "mps-reset"
D1=$(qa_px_diff "$BEFORE" "$SNAP_RESULT") # (changed px: AE is weighted on ImageMagick 7.1.2)
(( D1 > 40 )) && pass "after RESET the stroke paints ($D1 px)" || fail "after RESET only $D1 px changed"
screenshot "mypaint-settings-stroke"

# --- 6. along the bottom, and back ---------------------------------------------------------
mps_click PLACE; wait_for 0.6 "moved"; dk_settle; mps_read
(( S_ROW != 0 && S_COLS > 1 )) && pass "ALONG THE BOTTOM: a row, $S_COLS side by side" || fail "along the bottom: row $S_ROW, $S_COLS columns"
mps_box PLACE; (( BY + BH <= S_Y + S_H )) && pass "... all of it shows" || fail "PLACE at $BY + $BH, panel $S_Y..$(( S_Y + S_H ))"
screenshot "mypaint-settings-row"
mps_click PLACE; wait_for 0.6 "moved"; dk_settle; mps_read
(( S_ROW == 0 && S_COLS == 1 )) && pass "IN A COLUMN: back" || fail "in a column: row $S_ROW, $S_COLS columns"

# --- 7. hide ---------------------------------------------------------------------------------
pcmd "View: MyPaint Brush Settings"
mps_read
(( S_VIS == 0 )) && pass "the command hides the panel" || fail "still shown after the command (MPS '$S_VIS')"
assert_no_crash
