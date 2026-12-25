#!/bin/bash
# =============================================================================
# textmode-panel-find.sh — QA test: FIND at the top of the TEXTMODE panel (Rick
# 2026-12-25: 'type "rot" and only ROTATE is left, whichever section it is in').
#   1. it is there with every section closed; the letters go into it, not on the layer
#   2. "rot" leaves the ROTATE button of BLOCK, under BLOCK's header, though BLOCK is closed
#   3. a found button works; a group keeps its name (canvas -> CANVAS + its sizes)
#   4. nothing found says so; Enter keeps what is found, Esc shows everything again and the
#      layer is still being edited; the next letter goes on the layer - once
#   5. a found section's header goes to the section: FIND empty, the section open
#   6. X empties it
# Dump: TXPF x y w h typing |words; TXPC / TXP as in textmode-panel.sh.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_PANEL=TRUE ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

DP_TEXTMODE=$(awk '$1=="CONST" && $2=="DP_TEXTMODE" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
txp_read() {
    dk_settle; read -r _ T_VIS T_X T_Y T_W T_H T_SC T_CH T_VY T_VH T_COLS T_HOV T_OPEN <<< "$(grep -m1 '^TXP ' "$DK_DUMP")"; T_OPEN=${T_OPEN#|}
    read -r _ F_X F_Y F_W F_H F_TY F_Q <<< "$(grep -m1 '^TXPF ' "$DK_DUMP")"; F_Q=${F_Q#|}
}
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$DK_DUMP")"; }
vx() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
codes() { awk '$1=="TXPC" && $11!="-" {printf "%s ", $11}' "$DK_DUMP"; }
labels() { grep '^TXPC ' "$DK_DUMP" | cut -d'|' -f2 | tr '\n' ' '; }
cclick() { # CODE
    local l; l=$(awk -v c="$1" '$1=="TXPC" && $11==c {print; exit}' "$DK_DUMP")
    [[ -n "$l" ]] || { fail "no control $1"; return 1; }
    read -r _ _ C_X C_Y C_W C_H _ <<< "$l"
    click "$(vx $(( C_X + C_W / 2 )))" "$(vy $(( C_Y + C_H / 2 )))"; wait_for 0.5 "click $1"; dk_park; txp_read
}
find_type() { click "$(vx $(( F_X + F_W / 2 )))" "$(vy $(( F_Y + F_H / 2 )))"; wait_for 0.3 "in FIND"; key ctrl+a; type_text "$1"; wait_for 0.5 "typed $1"; dk_settle; txp_read; }
cell() { grep -m1 '^TMC ' "$DK_DUMP"; } # the cursor's cell

info "=== TEXTMODE panel: FIND ==="
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
read -r _ _ bx by bw _ <<< "$(grep -m1 '^TMBC 1 ' "$DK_DUMP")"
click $(( bx + bw / 2 )) $(( by + 6 )); wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_park
txp_read
[[ -n "$F_Y" ]] && (( F_Y > T_Y && F_Y + F_H <= T_VY )) && pass "FIND is above the sections (y $F_Y, sections from $T_VY)" || { fail "no FIND (TXPF '$F_Y', view $T_VY)"; exit 0; }
screenshot "textmode-find-empty"
N_ALL=$(codes | wc -w); C0=$(cell); OPEN0=$T_OPEN

# --- rot ---
find_type "rot"
[[ "$F_Q" == ROT && "$F_TY" == 1 ]] && pass "FIND has the letters ($F_Q)" || fail "FIND '$F_Q' typing '$F_TY' after typing rot"
[[ "$(cell)" == "$C0" ]] && pass "and the layer does not" || fail "the layer's cursor moved: $(cell) (was $C0)"
read -r H1 B1 REST <<< "$(codes)"
[[ "$H1" == SEC:BLOCK && -n "$B1" && "$(labels)" == *[Rr][Oo][Tt]* ]] && pass "ROTATE is there under BLOCK, a closed section ($(codes))" || fail "found '$(codes)' [$(labels)]"
[[ -z "${REST// /}" ]] && pass "and nothing else" || fail "more than ROTATE: '$(codes)' [$(labels)]"
[[ "$T_OPEN" == "$OPEN0" ]] && pass "the open sections are as they were" || fail "open: $OPEN0 -> $T_OPEN"
screenshot "textmode-find-rot"

# --- a group keeps its name; a found button works ---
find_type "canvas"
[[ "$(labels)" == *CANVAS*80X25* && "$(codes)" == *CANVAS1* ]] && pass "canvas: the group with its name ($(labels))" || fail "canvas: '$(codes)' [$(labels)]"
find_type "swap"
read -r _ FG0 BG0 _ <<< "$(grep -m1 '^TMK ' "$DK_DUMP")"
cclick SWAP
read -r _ FG1 BG1 _ <<< "$(grep -m1 '^TMK ' "$DK_DUMP")"
[[ "$FG1" == "$BG0" && "$BG1" == "$FG0" && "$FG0" != "$BG0" ]] && pass "the found SWAP swaps FG and BG ($FG0 $BG0 -> $FG1 $BG1)" || fail "SWAP: TMK $FG0 $BG0 -> $FG1 $BG1"
[[ "$F_TY" == 0 && "$F_Q" == SWAP ]] && pass "the click ended the typing, what was found stays" || fail "typing '$F_TY' FIND '$F_Q' after the click"

# --- nothing; Enter; Esc ---
find_type "zzz"
[[ "$(codes)" == "FOUNDNONE " ]] && pass "zzz: it says so [$(labels)]" || fail "zzz: '$(codes)'"
find_type "ice"
key Return; wait_for 0.4 "Enter"; dk_settle; txp_read
[[ "$F_TY" == 0 && "$F_Q" == ICE ]] && pass "Enter: done typing, still ICE" || fail "Enter: typing '$F_TY' FIND '$F_Q'"
find_type "ice"
key Escape; wait_for 0.4 "Esc"; dk_settle; txp_read
[[ "$F_TY" == 0 && -z "$F_Q" && "$(codes | wc -w)" == "$N_ALL" ]] && pass "Esc: everything is back ($N_ALL controls)" || fail "Esc: typing '$F_TY' FIND '$F_Q', $(codes | wc -w) controls of $N_ALL"
[[ "$(cell)" == "$C0" ]] && pass "the layer is still edited, its cursor where it was" || fail "the cursor: $(cell) (was $C0)"
type_text "a"; wait_for 0.5 "a letter"; dk_settle
R0T=$(grep -m1 '^TMR 0 ' "$DK_DUMP" | cut -d'|' -f2)
[[ "$R0T" == a.* || "$R0T" == a ]] && pass "the next letter goes on the layer, once (row 0: ${R0T:0:6})" || fail "after one letter row 0 is '${R0T:0:20}'"

# --- a section's header goes there ---
txp_read; find_type "export"
[[ "$(codes)" == *SEC:FILE* ]] || fail "export: no FILE header in '$(codes)'"
cclick SEC:FILE
[[ -z "$F_Q" && ",$T_OPEN," == *",FILE,"* ]] && pass "FILE's header: FIND is empty and FILE open ($T_OPEN)" || fail "FILE's header: FIND '$F_Q', open '$T_OPEN'"

# --- X ---
find_type "ice"
click "$(vx $(( F_X + F_W - 6 )))" "$(vy $(( F_Y + F_H / 2 )))"; wait_for 0.4 "X"; dk_park; txp_read
[[ -z "$F_Q" ]] && pass "X empties it" || fail "X: FIND '$F_Q'"
assert_no_crash
info "=== TEXTMODE panel: FIND done ==="
