#!/bin/bash
# =============================================================================
# pen-control-panel.sh — QA test: the Pen Control panel's tabs (Rick
# 2026-11-17: stabilization like Lazy Nezumi; Pen Pressure renamed Pen Control)
#   1 the panel opens on PRESSURE; the tab strip switches to SMOOTHING
#   2 SMOOTH POSITION, a mode chip (EMA) and the AMOUNT slider set and save
#     PEN_STAB / PEN_STAB_MODE / PEN_STAB_AMOUNT
#   3 SPEED: SPEED SCALING saves PEN_SPEED; the graph redraws (dim -> lit curve)
#   4 the tab survives a restart (PEN_PANEL_TAB)
#   6 a number typed in its box (2026-12-25, the controls are a UX form): saved when
#     Enter leaves it, held to its range; a tool's key goes to the number meanwhile
#   7 the graph's dots: TIP dragged along the bottom, CURVE up / down; double-click
#   8 RESET: the shown tab's values only
#   5 the command palette's "Pen Control: Next Smoothing Mode" steps the mode
# Dump (native px): PENPL inRow panelW panelH ...; PENPC ctl x0 x1 y tx0 tx1;
# PENPN ctl x y w h value; PENPD tipX tipY curveX curveY; PENPR x y w h (RESET);
# PENPT tab tabH hint(4) graph(4) readout(3) subX pad; WIN pen x y w h.
# (the keys under test stay out of QA-OPTIONS: --option values are never saved)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt PEN_PANEL_VISIBLE=1 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

pp_read() {
    read -r _ PL_ROW PL_W PL_H _ <<< "$(grep -m1 '^PENPL ' "$DK_DUMP")"
    read -r _ _ WX WY WW WH _ <<< "$(grep -m1 '^WIN pen ' "$DK_DUMP")"
    read -r _ PT_TAB PT_TABH _ _ _ _ SG_X0 SG_Y0 SG_X1 SG_Y1 _ _ _ PT_SUBX PT_PAD <<< "$(grep -m1 '^PENPT ' "$DK_DUMP")"
}
pc() { read -r _ _ C_X0 C_X1 C_Y C_TX0 C_TX1 <<< "$(awk -v c="$1" '$1=="PENPC" && $2==c' "$DK_DUMP")"; }
vx() { echo $(( WX + $1 * WW / PL_W )); } # native -> viewport
vy() { echo $(( WY + $1 * WH / PL_H )); }
cfgv() { grep -m1 "^$1=" "$QA_CFG" | cut -d= -f2 | tr -d '[:space:]'; }
pclick() { click "$(vx "$1")" "$(vy "$2")"; wait_for 0.5 "click"; dk_park; dk_settle; pp_read; }
seg() { # CTL I N - click segment I (0-based) of N in a tab strip / mode row
    local x0 h
    pc "$1"
    if (( $1 == 24 )); then x0=$C_X0; h=$PT_TABH; elif (( $1 == 25 )); then x0=$C_X0; h=6; else x0=$(( C_X0 + PT_SUBX - PT_PAD )); h=6; fi
    pclick $(( x0 + (C_X1 - x0 + 1) * (2 * $2 + 1) / (2 * $3) )) $(( C_Y + h / 2 ))
}
box() { pc "$1"; pclick $(( C_X0 + 3 )) $(( C_Y + 4 )); } # a checkbox

info "=== Pen Control panel: tabs ==="
dk_begin
dk_settle; pp_read
if [[ -z "$PL_W" || -z "$PT_TAB" ]]; then fail "no PENPL / PENPT line (is the Pen Control panel up?)"; assert_no_crash; exit 0; fi
[[ "$PT_TAB" == 0 ]] && pass "the panel opens on PRESSURE" || fail "PENPT tab=$PT_TAB at start"

# --- 1: SMOOTHING ------------------------------------------------------------------
seg 24 1 4
[[ "$PT_TAB" == 1 ]] && pass "the tab strip switches to SMOOTHING" || fail "tab=$PT_TAB after clicking SMOOTHING"
[[ "$(cfgv PEN_PANEL_TAB)" == 1 ]] && pass "PEN_PANEL_TAB=1 saved" || fail "PEN_PANEL_TAB=$(cfgv PEN_PANEL_TAB)"
screenshot "pen-control-smoothing"

# --- 2: smoothing on, EMA, amount ------------------------------------------------------
box 10
[[ "$(cfgv PEN_STAB)" == TRUE ]] && pass "SMOOTH POSITION turns smoothing on" || fail "PEN_STAB=$(cfgv PEN_STAB)"
seg 11 2 4
[[ "$(cfgv PEN_STAB_MODE)" == 3 ]] && pass "the EMA chip picks Exponential MA" || fail "PEN_STAB_MODE=$(cfgv PEN_STAB_MODE)"
pc 12
dk_drag "$(vx $(( C_TX0 + 2 )))" "$(vy $(( C_Y + 3 )))" "$(vx $(( C_TX1 + 2 )))" "$(vy $(( C_Y + 3 )))" 6; dk_park; dk_settle
A=$(cfgv PEN_STAB_AMOUNT)
(( ${A:-0} >= 95 )) && pass "the AMOUNT slider drags to the top ($A)" || fail "PEN_STAB_AMOUNT=$A after a drag to the right end"

# --- 3: SPEED ------------------------------------------------------------------------
seg 24 2 4
[[ "$PT_TAB" == 2 ]] && pass "the tab strip switches to SPEED" || fail "tab=$PT_TAB after clicking SPEED"
snap_region "$(vx $(( SG_X0 + 2 )))" "$(vy $(( SG_Y0 + 2 )))" $(( (SG_X1 - SG_X0 - 4) * WW / PL_W )) $(( (SG_Y1 - SG_Y0 - 4) * WH / PL_H )) "speed-graph-off"; G0=$SNAP_RESULT
box 19
[[ "$(cfgv PEN_SPEED)" == TRUE ]] && pass "SPEED SCALING turns speed scaling on" || fail "PEN_SPEED=$(cfgv PEN_SPEED)"
snap_region "$(vx $(( SG_X0 + 2 )))" "$(vy $(( SG_Y0 + 2 )))" $(( (SG_X1 - SG_X0 - 4) * WW / PL_W )) $(( (SG_Y1 - SG_Y0 - 4) * WH / PL_H )) "speed-graph-on"; G1=$SNAP_RESULT
assert_regions_differ "$G0" "$G1" "the speed graph's curve lights up with speed scaling on"
screenshot "pen-control-speed"

# --- 4: the tab survives a restart ---------------------------------------------------------
draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "DRAW up again"
dk_begin; pp_read
[[ "$PT_TAB" == 2 ]] && pass "the SPEED tab is still up after a restart" || fail "tab=$PT_TAB after a restart"

# --- 5: the command palette ------------------------------------------------------------------
park_mouse; key question; wait_for 1.0 "palette"
type_text "next smoothing mode"; wait_for 2.0 "filtered"
key Return; wait_for 1.0 "ran"
dk_settle
[[ "$(cfgv PEN_STAB_MODE)" == 4 ]] && pass "Next Smoothing Mode steps EMA -> Inertia" || fail "PEN_STAB_MODE=$(cfgv PEN_STAB_MODE) after Next Smoothing Mode"

# --- 6: MOUSE (mouse expression) -------------------------------------------------------------
seg 24 3 4
[[ "$PT_TAB" == 3 ]] && pass "the tab strip switches to MOUSE" || fail "tab=$PT_TAB after clicking MOUSE"
seg 25 2 4
[[ "$(cfgv PEN_MOUSE)" == 2 ]] && pass "the SPEED chip picks speed mouse expression" || fail "PEN_MOUSE=$(cfgv PEN_MOUSE)"
box 30
[[ "$(cfgv PEN_MOUSE_INVERT)" == TRUE ]] && pass "FAST = HEAVY swaps the speed curve" || fail "PEN_MOUSE_INVERT=$(cfgv PEN_MOUSE_INVERT)"
screenshot "pen-control-mouse"
park_mouse; key question; wait_for 1.0 "palette"
type_text "next mouse expression"; wait_for 2.0 "filtered"
key Return; wait_for 1.0 "ran"
dk_settle
[[ "$(cfgv PEN_MOUSE)" == 3 ]] && pass "Next Mouse Expression Mode steps SPEED -> WHEEL" || fail "PEN_MOUSE=$(cfgv PEN_MOUSE) after Next Mouse Expression Mode"
# --- 7: numbers typed ---------------------------------------------------------------------------
pn() { read -r _ _ N_X N_Y N_W N_H N_V <<< "$(awk -v c="$1" '$1=="PENPN" && $2==c' "$DK_DUMP")"; }
ptype() { # CTL TEXT: type it over what is in the box, Enter
    pn "$1"; click "$(vx $(( N_X + N_W / 2 )))" "$(vy $(( N_Y + N_H / 2 )))"; wait_for 0.3 "in the box"
    key ctrl+a; type_text "$2"; key Return; wait_for 0.4 "typed"; dk_settle; pp_read
}
seg 24 0 4
box 1; [[ "$(cfgv PEN_PRESSURE)" == TRUE ]] || box 1
ptype 9 12
[[ "$(cfgv PEN_TIP_THRESHOLD)" == 12 ]] && pass "TIP typed: 12" || fail "PEN_TIP_THRESHOLD=$(cfgv PEN_TIP_THRESHOLD) after typing 12"
ptype 8 2.5
[[ "$(cfgv PEN_PRESSURE_CURVE)" == 250 ]] && pass "CURVE typed: 2.5" || fail "PEN_PRESSURE_CURVE=$(cfgv PEN_PRESSURE_CURVE) after typing 2.5"
pn 9; click "$(vx $(( N_X + N_W / 2 )))" "$(vy $(( N_Y + N_H / 2 )))"; wait_for 0.3 "in the box"; key ctrl+a; type_text "7"
seg 24 1 4; seg 24 0 4
[[ "$(cfgv PEN_TIP_THRESHOLD)" == 7 ]] && pass "a click elsewhere ends the typing: TIP 7" || fail "PEN_TIP_THRESHOLD=$(cfgv PEN_TIP_THRESHOLD) after typing 7 and clicking a tab"
ptype 9 90
pn 9
[[ "$(cfgv PEN_TIP_THRESHOLD)" == 50 && "$N_V" == 50 ]] && pass "a number past the range stops at 50, in the box too" || fail "TIP 90: cfg $(cfgv PEN_TIP_THRESHOLD), box '$N_V'"
screenshot "pen-control-numbers"

# --- 8: the graph's dots ---------------------------------------------------------------------------
pd() { read -r _ D_TX D_TY D_CX D_CY <<< "$(grep -m1 '^PENPD ' "$DK_DUMP")"; }
pd; dk_drag "$(vx "$D_TX")" "$(vy "$D_TY")" "$(vx $(( D_TX - 30 )))" "$(vy "$D_TY")" 6; dk_park; dk_settle; pp_read
T=$(cfgv PEN_TIP_THRESHOLD)
(( ${T:-50} < 45 )) && pass "the bottom dot dragged left lowers TIP ($T)" || fail "PEN_TIP_THRESHOLD=$T after dragging its dot left"
pd; C1=$(cfgv PEN_PRESSURE_CURVE)
dk_drag "$(vx "$D_CX")" "$(vy "$D_CY")" "$(vx "$D_CX")" "$(vy $(( D_CY - 12 )))" 6; dk_park; dk_settle; pp_read
C=$(cfgv PEN_PRESSURE_CURVE)
(( ${C:-999} < C1 )) && pass "the middle dot dragged up bends the curve up ($C1 -> $C)" || fail "PEN_PRESSURE_CURVE=$C (was $C1) after dragging its dot up"
pn 8
awk -v v="$N_V" -v c="$C" 'BEGIN { exit !(int(v * 100 + 0.5) == c) }' && pass "its number follows ($N_V)" || fail "CURVE box '$N_V' for $C"
pd; double_click "$(vx "$D_CX")" "$(vy "$D_CY")"; wait_for 0.5 "default"; dk_park; dk_settle; pp_read
[[ "$(cfgv PEN_PRESSURE_CURVE)" == 100 ]] && pass "a double-click on the dot: CURVE back to 1.00" || fail "PEN_PRESSURE_CURVE=$(cfgv PEN_PRESSURE_CURVE) after a double-click on its dot"

# --- 9: RESET ---------------------------------------------------------------------------------------
A=$(cfgv PEN_STAB_AMOUNT)
read -r _ R_X R_Y R_W R_H <<< "$(grep -m1 '^PENPR ' "$DK_DUMP")"
pclick $(( R_X + R_W / 2 )) $(( R_Y + R_H / 2 ))
[[ "$(cfgv PEN_TIP_THRESHOLD)" != "$T" ]] && pass "RESET: TIP back to its default ($(cfgv PEN_TIP_THRESHOLD))" || fail "RESET left PEN_TIP_THRESHOLD=$T"
[[ "$(cfgv PEN_STAB_AMOUNT)" == "$A" ]] && pass "RESET left the other tabs alone" || fail "RESET changed PEN_STAB_AMOUNT $A -> $(cfgv PEN_STAB_AMOUNT)"
screenshot "pen-control-reset"
assert_no_crash
info "=== Pen Control panel done ==="
