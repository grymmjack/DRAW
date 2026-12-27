#!/bin/bash
# =============================================================================
# actions-rename.sh — QA test: the Actions palette's names and values in its rows (Rick
# 2026-12-25, docked panels: "Rename in the row"; "The values of a step are under it").
#   1. a recorded Posterize has its values in a line under its name; a step without any has none
#   2. a double-click on a name: a field in the row with the name in it, all marked; the letters
#      go there and no tool changes; Enter keeps it - saved in the set's file
#   3. Esc keeps the old name; a click elsewhere keeps the new one
#   4. RENAME: the selected step; a click on its values selects the step
#   5. no name at all: it says so and the field stays
#   6. a set cannot take another set's name
# Dump: ACTPV row node |values, ACTPN node x y w h |typed; the rest as in actions-palette.sh.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ACTIONS_PANEL=TRUE ANTIALIAS=FALSE ACTIONS_DIR=QA/.actions-qa-rename
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/fx-window-lib.sh"

ACTDIR="$DRAW_ROOT/QA/.actions-qa-rename"
SETF="$ACTDIR/Default Actions.dact"
DP_ACTIONS=$(awk '$1=="CONST" && $2=="DP_ACTIONS" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
ap_read() { dk_settle; read -r _ A_VIS A_X A_Y A_W A_H A_RH A_RF A_RA A_SC A_SEL A_REC A_PLAY A_LY A_LH A_RUN A_SKIP A_HALT A_BFAIL <<< "$(grep -m1 '^ACTP ' "$DK_DUMP")"; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$DK_DUMP")"; }
vx() { surf "$DP_ACTIONS"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_ACTIONS"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
# (seven fields spelled out, not ( +[-0-9]+){7}: mawk before 1.3.4-20200717 - Debian 12 /
# Ubuntu's awk - has no regex intervals, so the name never matched there)
# ap_find NAME [DEPTH]: R_ROW / R_NODE / R_DEP / R_ON / R_DLG / R_OPEN / R_CMD of the first row named NAME
ap_find() {
    R_ROW=""; R_NODE=""; R_DEP=""; R_ON=x; R_DLG=x; R_OPEN=x; R_CMD=x; read -r _ R_ROW R_NODE R_DEP R_ON R_DLG R_OPEN R_CMD _ <<< "$(awk -v n="$1" -v d="${2:-}" '$1=="ACTPR" { nm=$0; sub(/^ACTPR +[-0-9]+ +[-0-9]+ +[-0-9]+ +[-0-9]+ +[-0-9]+ +[-0-9]+ +[-0-9]+ /, "", nm); if (nm==n && (d=="" || $4==d)) { print; exit } }' "$DK_DUMP")"
    [[ -n "$R_ROW" ]]
}
# ap_reveal ROW: wheel the list until row ROW is on screen (the list follows the selection)
ap_reveal() {
    local i
    for i in 1 2 3 4 5 6 7 8; do
        ap_read
        if (( $1 - 1 < A_SC )); then scroll_up "$(vx $(( A_X + 60 )))" "$(vy $(( A_LY + 4 )))"
        elif (( $1 > A_SC + A_RF )); then scroll_down "$(vx $(( A_X + 60 )))" "$(vy $(( A_LY + 4 )))"
        else return 0; fi
        wait_for 0.3 "list scroll"; dk_park
    done
}
# ap_click ROW PART: click a part of row ROW (name / on / dlg / fold)
ap_click() {
    if [[ -z "$1" ]]; then fail "ap_click: no such row (ap_find missed)"; return 1; fi
    ap_reveal "$1"
    ap_read
    local ry=$(( A_LY + 1 + ($1 - 1 - A_SC) * A_RH + A_RH / 2 )) dep x
    dep=$(awk -v r="$1" '$1=="ACTPR" && $2==r {print $4; exit}' "$DK_DUMP")
    case $2 in
        on)   x=$(( A_X + 9 )) ;;
        dlg)  x=$(( A_X + 21 )) ;;
        fold) x=$(( A_X + 33 + dep * 10 )) ;;
        *)    x=$(( A_X + 50 + dep * 10 )) ;;
    esac
    click "$(vx "$x")" "$(vy "$ry")"; wait_for 0.6 "row $1 $2"; dk_park
}
ap_btn() { # B (1 STOP 2 REC 3 PLAY 4 NEW SET 5 NEW ACTION 6 DELETE 7 RENAME)
    local bx by bw
    ap_read
    read -r _ _ bx by bw <<< "$(grep -m1 "^ACTPB $1 " "$DK_DUMP")"
    click "$(vx $(( bx + bw / 2 )))" "$(vy $(( by + A_RH / 2 + 1 )))"; wait_for 0.8 "button $1"; dk_park
}
ap_menu() { # VALUE LABEL [ROW]: right-click (on row ROW, else the list's top) and pick VALUE
    [[ -n "${3:-}" ]] && ap_reveal "$3"
    ap_read
    local ry=$(( A_LY + 4 ))
    [[ -n "${3:-}" ]] && ry=$(( A_LY + 1 + ($3 - 1 - A_SC) * A_RH + A_RH / 2 ))
    right_click "$(vx $(( A_X + A_W / 2 )))" "$(vy "$ry")"; wait_for 0.6 "actions menu"; dk_settle
    read -r _ M_OPEN M_PANEL _ M_X M_Y M_W M_N <<< "$(grep -m1 '^DMENU ' "$DK_DUMP")"
    if dk_menu_has "$1"; then dk_pick "$1" "$2"; else fail "its menu has no '$2' [$(grep '^DMENUR ' "$DK_DUMP" | tr '\n' '|')]"; key Escape; fi
    dk_park; dk_settle
}
ap_name() { wait_for 1.0 "the name box"; key ctrl+a; type_text "$1"; wait_for 0.3 "typed"; key Return Return; wait_for 1.0 "named"; dk_park; dk_settle; }
setf() { tr -d '\r' < "$SETF"; } # (the file as text: QB64-PE's PRINT # may end lines CRLF)
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "$1"; dk_park; dk_settle; }
ren_read() { dk_settle; N_NODE=""; read -r _ N_NODE N_X N_Y N_W N_H N_T <<< "$(grep -m1 '^ACTPN ' "$DK_DUMP")"; N_T=${N_T#|}; }
ap_dbl() { # ROW: a double-click on its name
    local ry dep; ap_reveal "$1"; ap_read
    ry=$(( A_LY + 1 + ($1 - 1 - A_SC) * A_RH + A_RH / 2 )); dep=$(awk -v r="$1" '$1=="ACTPR" && $2==r {print $4; exit}' "$DK_DUMP")
    double_click "$(vx $(( A_X + 50 + dep * 10 )))" "$(vy "$ry")"; wait_for 0.5 "double-click on row $1"; dk_park; ren_read
}

info "=== Actions palette: rename in the row, values under a step ==="
dk_begin
rm -rf "$ACTDIR"; ap_menu 9109 "Reload Action Sets"; ap_read
[[ -f "$SETF" ]] || { fail "no starter set"; exit 0; }

# --- 1. values ---
ap_find "Default Actions" 0; ap_click "$R_ROW" name
ap_btn 5; ap_name "QA One"
pcmd "Posterize..."; fx_read; fx_reset; key Return; # (it opens with the values used last)
wait_for 1.0 "posterized"; dk_park
pcmd "Invert"; ap_btn 1; ap_read
ap_find "Posterize..." 2; P_ROW=$R_ROW; P_NODE=$R_NODE
V=$(grep -m1 "^ACTPV $(( P_ROW + 1 )) $P_NODE |" "$DK_DUMP" | cut -d'|' -f2)
[[ "$V" == *"LEVELS 4"* && "$V" == *"DITHER OFF"* && "$V" == *"STRENGTH 50"* ]] && pass "Posterize's values are the line under it ($V)" || fail "no values under row $P_ROW [$(grep '^ACTPV ' "$DK_DUMP" | tr '\n' '/')]"
ap_find "Invert" 2
grep -q "^ACTPV [0-9]* $R_NODE " "$DK_DUMP" && fail "Invert has a values line" || pass "Invert has none"
screenshot "actions-values"

# --- 2. double-click, type, Enter ---
ap_find "QA One" 1; NODE=$R_NODE; ap_dbl "$R_ROW"
[[ "$N_NODE" == "$NODE" && "$N_T" == "QA One" ]] && pass "a double-click: the name's field in its row ($N_W wide)" || fail "field: node '$N_NODE' (want $NODE) '$N_T'"
screenshot "actions-rename-field"
snap_region $(( CANVAS_CX - 20 )) $(( CANVAS_CY - 20 )) 41 41 "canvas0"; C0="$SNAP_RESULT"
type_text "big neon"; wait_for 0.4 "typed"; ren_read
[[ "$N_T" == "big neon" ]] && pass "all of it was marked: the letters replace it" || fail "typed '$N_T'"
key Return; wait_for 0.6 "Enter"; ren_read
[[ -z "$N_NODE" ]] && ap_find "big neon" 1 && [[ "$R_NODE" == "$NODE" ]] && pass "Enter keeps it" || fail "after Enter: field '$N_NODE' [$(grep '^ACTPR ' "$DK_DUMP" | cut -d' ' -f3,9- | tr '\n' '|')]"
setf | grep -q '^ACTION 1 1 big neon$' && pass "and the set's file has it" || fail "file: $(setf | grep '^ACTION' | tr '\n' '|')"
snap_region $(( CANVAS_CX - 20 )) $(( CANVAS_CY - 20 )) 41 41 "canvas1"
assert_regions_same "$C0" "$SNAP_RESULT" "no letter ran a command"

# --- 3. Esc; a click elsewhere ---
ap_find "big neon" 1; ap_dbl "$R_ROW"; type_text "nope"; key Escape; wait_for 0.5 "Esc"; ren_read
[[ -z "$N_NODE" ]] && ap_find "big neon" 1 && pass "Esc: the old name" || fail "Esc: field '$N_NODE'"
ap_dbl "$R_ROW"; type_text "small neon"; wait_for 0.3 "typed"
ap_find "Default Actions" 0; ap_click "$R_ROW" name; ren_read
[[ -z "$N_NODE" ]] && ap_find "small neon" 1 && pass "a click on another row keeps the new name" || fail "a click elsewhere: field '$N_NODE'"

# --- 4. RENAME on a step, selected by its values line ---
ap_find "Posterize..." 2; ap_reveal $(( R_ROW + 1 )); ap_read
click "$(vx $(( A_X + 70 )))" "$(vy $(( A_LY + 1 + (R_ROW - A_SC) * A_RH + A_RH / 2 )))"; wait_for 0.6 "its values"; dk_park; ap_read
[[ "$A_SEL" == "$R_NODE" ]] && pass "a click on the values selects the step" || fail "selected $A_SEL (want $R_NODE)"
ap_btn 7; ren_read
[[ "$N_NODE" == "$R_NODE" && "$N_T" == "Posterize..." ]] && pass "RENAME opens the field on it" || fail "RENAME: node '$N_NODE' '$N_T'"
type_text "four levels"; key Return; wait_for 0.5 "Enter"; dk_settle
setf | grep -A1 '^STEP 2009 1 0 four levels$' | grep -q '^PARAM LEVELS=4' && pass "the step has its name and keeps its values" || fail "file: $(setf | grep '^STEP' | tr '\n' '|')"

# --- 5. nothing typed ---
ap_btn 7; key BackSpace; key Return; wait_for 0.5 "Enter on nothing"; ren_read
[[ -n "$N_NODE" ]] && pass "no name: the field stays" || fail "no name: the field went"
key Escape; wait_for 0.4 "Esc"; ap_find "four levels" 2 && pass "Esc: it is still 'four levels'" || fail "the step's name is gone"

# --- 6. two sets ---
ap_btn 4; ap_name "QA Other"
ap_find "QA Other" 0; ap_dbl "$R_ROW"; type_text "Default Actions"; key Return; wait_for 0.5 "Enter"; ren_read
[[ -n "$N_NODE" ]] && pass "another set's name: refused, the field stays" || fail "a set took another set's name"
key Escape; wait_for 0.4 "Esc"; ap_find "QA Other" 0 && pass "it is still QA Other" || fail "QA Other is gone"
screenshot "actions-rename-end"
rm -rf "$ACTDIR"
assert_no_crash
info "=== Actions palette: rename done ==="
