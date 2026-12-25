#!/bin/bash
# =============================================================================
# actions-reorder.sh — QA test: steps and actions put in order in the Actions palette (Rick
# 2026-12-25: "yes add drag to reorder steps").
#   1. a step dragged above another: a line shows where, let go it is there, and in the file
#   2. let go off the panel: nothing moves
#   3. DOWN / UP move the selected step; past its action's end it goes on into the next action
#   4. an action dragged above another takes its steps along
#   5. a set stays (UP / DOWN greyed), a plain click moves nothing
# Dump: ACTPM node before (a row being dragged); the rest as in actions-palette.sh.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ACTIONS_PANEL=TRUE ANTIALIAS=FALSE ACTIONS_DIR=QA/.actions-qa-order
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

ACTDIR="$DRAW_ROOT/QA/.actions-qa-order"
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
setf() { tr -d '\r' < "$SETF"; } # (the file as text: QB64-PE's PRINT # may end lines CRLF)
ren_read() { dk_settle; N_NODE=""; read -r _ N_NODE N_X N_Y N_W N_H N_T <<< "$(grep -m1 '^ACTPN ' "$DK_DUMP")"; N_T=${N_T#|}; }
ap_dbl() { # ROW: a double-click on its name
    local ry dep; ap_reveal "$1"; ap_read
    ry=$(( A_LY + 1 + ($1 - 1 - A_SC) * A_RH + A_RH / 2 )); dep=$(awk -v r="$1" '$1=="ACTPR" && $2==r {print $4; exit}' "$DK_DUMP")
    double_click "$(vx $(( A_X + 50 + dep * 10 )))" "$(vy "$ry")"; wait_for 0.5 "double-click on row $1"; dk_park; ren_read
}

order() { dk_settle; awk '$1=="ACTPR" { nm=$0; sub(/^ACTPR +[-0-9]+ +[-0-9]+ +[-0-9]+ +[-0-9]+ +[-0-9]+ +[-0-9]+ +[-0-9]+ /, "", nm); printf "%s%s", (n++ ? "|" : ""), nm }' "$DK_DUMP"; }
rowy() { echo "$(vy $(( A_LY + 1 + ($1 - 1 - A_SC) * A_RH + $2 )))"; } # ROW PX: that far into the row (viewport)
ap_drag() { # FROM-ROW TO-ROW PX [off]: drag row FROM's name to PX into row TO ("off": then out of the panel)
    local x1 y1 x2 y2; ap_read
    x1=$(vx $(( A_X + 80 ))); y1=$(rowy "$1" $(( A_RH / 2 ))); x2=$x1; y2=$(rowy "$2" "$3")
    [[ -n "${4:-}" ]] && { x2=$CANVAS_CX; y2=$CANVAS_CY; }
    mouse_down "$x1" "$y1"; qa_frames 2 0.2
    hover "$x1" $(( y1 + (y2 > y1 ? 6 : -6) )); qa_frames 2 0.2
    hover "$x2" "$y2"; qa_frames 4 0.4
    DRAGGED=$(grep -m1 '^ACTPM ' "$DK_DUMP" | cut -d' ' -f2-); screenshot "actions-reorder-drag"
    mouse_up; wait_for 0.6 "let go"; dk_park; ap_read
}

info "=== Actions palette: steps in order ==="
dk_begin
rm -rf "$ACTDIR"; mkdir -p "$ACTDIR"
printf '%s\n' "SET 1 1 Default Actions" "ACTION 1 1 First" "STEP 1803 1 0 one" "STEP 1804 1 0 two" "STEP 2009 1 0 three" "PARAM LEVELS=4" \
    "ACTION 1 1 Second" "STEP 2008 1 0 four" > "$SETF"
ap_menu 9109 "Reload Action Sets"; ap_read
O0="Default Actions|First|one|two|three|Second|four"
[[ "$(order)" == "$O0" ]] && pass "the list: $O0" || { fail "the list: $(order)"; exit 0; }

# --- 1. a step above another ---
ap_drag 5 3 2
[[ "$DRAGGED" == "5 3" ]] && pass "dragging: node 5 would go before node 3" || fail "ACTPM [$DRAGGED]"
[[ "$(order)" == "Default Actions|First|three|one|two|Second|four" ]] && pass "three is above one" || fail "order: $(order)"
[[ "$A_SEL" == 3 ]] && pass "and still selected" || fail "selected $A_SEL"
[[ "$(setf | grep -A4 '^ACTION 1 1 First' | tr '\n' '/')" == "ACTION 1 1 First/STEP 2009 1 0 three/PARAM LEVELS=4/STEP 1803 1 0 one/STEP 1804 1 0 two/" ]] && pass "the file has it, with its values" || fail "file: $(setf | grep -v '^#' | tr '\n' '/')"

# --- 2. let go off the panel ---
ap_drag 3 6 4 off
[[ "$(order)" == "Default Actions|First|three|one|two|Second|four" ]] && pass "let go off the panel: nothing moves" || fail "off: $(order)"

# --- 3. UP / DOWN --- (rows: set 1, First 2, three 3 + its values 4, one 5, two 6, Second 7, four 8)
ap_find three 2; ap_click "$R_ROW" name; ap_btn 9
[[ "$(order)" == "Default Actions|First|one|three|two|Second|four" ]] && pass "DOWN: one place" || fail "down: $(order)"
ap_btn 9; ap_btn 9
[[ "$(order)" == "Default Actions|First|one|two|Second|three|four" ]] && pass "DOWN from the end: the first step of the next action" || fail "down into Second: $(order)"
ap_btn 8
[[ "$(order)" == "Default Actions|First|one|two|three|Second|four" ]] && pass "UP: back at the end of First" || fail "up: $(order)"

# --- 4. an action with its steps ---
ap_find Second 1; ap_drag "$R_ROW" 2 2
[[ "$(order)" == "Default Actions|Second|four|First|one|two|three" ]] && pass "an action dragged up takes its steps along" || fail "action: $(order)"
[[ "$(setf | grep -c '^ACTION')" == 2 && "$(setf | grep '^ACTION' | head -1)" == "ACTION 1 1 Second" ]] && pass "the file too" || fail "file: $(setf | grep '^ACTION' | tr '\n' '/')"

# --- 5. a set; a click ---
ap_click 1 name; ap_btn 8; ap_btn 9; ap_drag 1 4 4
[[ "$(order)" == "Default Actions|Second|four|First|one|two|three" ]] && pass "a set stays where it is" || fail "set: $(order)"
ap_click 3 name; ap_click 5 name
[[ "$(order)" == "Default Actions|Second|four|First|one|two|three" && "$A_SEL" != 0 ]] && pass "clicks move nothing" || fail "click: $(order)"
rm -rf "$ACTDIR"
assert_no_crash
info "=== Actions palette: order done ==="
