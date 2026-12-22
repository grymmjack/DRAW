#!/bin/bash
# =============================================================================
# code-view-fold.sh — QA test: folding in the QB64 SOURCE CODE panel (Rick 2026-12-22: "what about
# a collapsable comment - > 'SPRAY x, y, color ... twirl open if user wants ... like a code
# folding? ... then we can have a [x] Auto-collapse multiple statements > 20").
#   1. a spray: its pixels as PSET / LINE (no longer a comment past 24 statements), under
#      ' SPRAY (x1, y1)-(x2, y2), _RGB32(...) - and, more than 20 rows, folded: that row (flag 32,
#      a twirl 16), the rest hidden (CODEVZ row n)
#   2. a click on its arrow (the gutter left of the row): open - the rows listed; again: folded
#   3. COPY takes the folded rows too
#   4. a line: one row, no arrow
#   5. Settings > CODE: AUTO-COLLAPSE LONG STEPS unticked, OK: a second spray (not touched) is
#      listed open; the first, folded by its arrow, stays folded (a hand's choice wins)
# Dump: CODEV / CODEVR / CODEVZ (see GUI/CODE-VIEW CODEV_dump$); the .settings dump.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DRAW_STRING_PANEL=FALSE ANTIALIAS=FALSE CODE_VIEW_EXACT=FALSE
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/settings-ux-lib.sh"

D="$DK_DUMP"
DP_CODEVIEW=$(awk '$1=="CONST" && $2=="DP_CODEVIEW" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
TAB_CODE=$(awk '$1=="CONST" && $2=="SETTINGS_TAB_CODE" {print $4; exit}' "$DRAW_ROOT/GUI/SETTINGS.BI")
su_init CODE "$TAB_CODE"
dl() { grep -m1 "^$1 " "$D" | cut -d' ' -f2-; }
cv_read() { dk_settle; read -r _ C_VIS C_X C_Y C_W C_H C_RH C_RF C_RA C_SC C_NL C_FS C_LY C_LH C_BY C_HOV <<< "$(grep -m1 '^CODEV ' "$D")"; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$D")"; }
vx() { surf "$DP_CODEVIEW"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_CODEVIEW"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
rows() { grep '^CODEVR ' "$D"; }
rtext() { sed 's/^CODEVR [0-9]* [0-9]* [0-9]* //'; }
# the row (number flags text) of the last step's first row: the newest step (flag 2)
new_first() { rows | awk '$4 % 4 >= 2 { print $2, $4; exit }'; }
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.8 "filtered"; key Return; wait_for 1.0 "$1"; dk_park; dk_settle; }
cv_btn() { local bx by bw; read -r _ _ bx by bw <<< "$(grep -m1 "^CODEVB $1 " "$D")"; click "$(vx $(( bx + bw / 2 )))" "$(vy $(( by + 6 )))"; wait_for 0.8 "button $1"; dk_park; }
# a click on row R's arrow: the gutter, CODEV.x + 3 .. + max(8, rowH)
twirl() {
    cv_read
    local gw=$(( C_RH > 8 ? C_RH : 8 )) y=$(( C_LY + 1 + ($1 - C_SC - 1) * C_RH + C_RH / 2 ))
    click "$(vx $(( C_X + 3 + gw / 2 )))" "$(vy "$y")"; wait_for 0.6 "the arrow"; dk_park; cv_read
}

info "=== CODE MODE: folding ==="
dk_begin
pcmd "qb64 source code panel"

# --- 1. a spray -------------------------------------------------------------------------------
canvas_focus k; wait_for 0.3 "spray tool"
drag $(( CANVAS_CX - 20 )) "$CANVAS_CY" $(( CANVAS_CX + 20 )) $(( CANVAS_CY + 6 )); wait_for 0.6 "sprayed"; dk_park
cv_read
read -r R1 F1 <<< "$(new_first)"
T1=$(rows | awk -v r="$R1" '$2 == r' | rtext)
N1=$(grep -m1 "^CODEVZ $R1 " "$D" | cut -d' ' -f3)
info "the spray: row $R1 flags $F1 [$T1] hides '$N1'"
[[ "$T1" =~ ^\'\ SPRAY\ \([0-9-]+,\ [0-9-]+\)-\([0-9-]+,\ [0-9-]+\),\ _RGB ]] && pass "its first row: $T1" || fail "the spray's first row: '$T1'"
if (( (F1 & 48) == 48 )) && [[ -n "$N1" ]] && (( N1 >= 20 )); then
    pass "more than 20 statements: folded (flags $F1), $N1 rows hidden"
else
    fail "the spray: flags '$F1', hidden '$N1' (want folded, 20+)"
fi
grep -q 'PIXELS IN' <<< "$T1" && fail "still a PIXELS IN comment"

# --- 2. the arrow -----------------------------------------------------------------------------
A0=$C_RA
twirl "$R1"
F2=$(rows | awk -v r="$R1" '$2 == r { print $4 }')
(( (F2 & 48) == 16 && C_RA == A0 + N1 )) && pass "its arrow opens it: $C_RA rows (was $A0, +$N1)" || fail "after the arrow: flags '$F2', rows $C_RA (was $A0, hidden $N1)"
rows | awk -v r="$R1" -v n="$N1" '$2 > r && $2 <= r + n' | rtext | grep -qvE '^(PSET|LINE) \(' && fail "the open rows are not all PSET / LINE" || pass "the rows under it: PSET / LINE"
twirl "$R1"
F3=$(rows | awk -v r="$R1" '$2 == r { print $4 }')
(( (F3 & 48) == 48 && C_RA == A0 )) && pass "and again: folded ($C_RA rows)" || fail "the arrow again: flags '$F3', rows $C_RA (want $A0)"

# --- 3. COPY ------------------------------------------------------------------------------------
cv_btn 1
CLIP=$(timeout 5 xclip -o -selection clipboard 2>/dev/null)
NC=$(grep -cE '^(PSET|LINE) \(' <<< "$CLIP")
(( NC >= N1 )) && pass "COPY takes the folded rows: $NC PSET / LINE lines" || fail "COPY: $NC PSET / LINE lines (the spray hides $N1) [$(head -c 200 <<< "$CLIP")]"

# --- 4. a line: no arrow ------------------------------------------------------------------------
canvas_focus l; wait_for 0.3 "line tool"
drag $(( CANVAS_CX - 30 )) $(( CANVAS_CY + 30 )) $(( CANVAS_CX + 30 )) $(( CANVAS_CY + 34 )); wait_for 0.5 "a line"; dk_park
cv_read
read -r R4 F4 <<< "$(new_first)"
T4=$(rows | awk -v r="$R4" '$2 == r' | rtext)
[[ "$T4" == LINE* ]] && (( (F4 & 48) == 0 )) && pass "a line: one row, no arrow ($T4)" || fail "the line: flags '$F4' [$T4]"

# --- 5. the setting off -------------------------------------------------------------------------
# (another spray, not touched: the setting decides it; the first one was folded by hand - that stays)
canvas_focus k; wait_for 0.3 "spray tool"
drag $(( CANVAS_CX - 20 )) $(( CANVAS_CY - 40 )) $(( CANVAS_CX + 20 )) $(( CANVAS_CY - 34 )); wait_for 0.6 "sprayed again"; dk_park
cv_read
read -r R5 F5 <<< "$(new_first)"
(( (F5 & 48) == 48 )) && pass "a second spray: folded (flags $F5)" || fail "the second spray: flags '$F5'"
su_open || { assert_no_crash; exit 0; }
su_show CODE_VIEW_FOLD || { fail "no AUTO-COLLAPSE box"; assert_no_crash; exit 0; }
[[ "$(su_v CODE_VIEW_FOLD_ROWS)" == 20 ]] && pass "MORE THAN: 20" || fail "MORE THAN: '$(su_v CODE_VIEW_FOLD_ROWS)'"
su_click $(( BX + BH / 2 )) $(( BY + BH / 2 ))
[[ "$(su_v CODE_VIEW_FOLD)" =~ ^(FALSE|0)$ ]] && pass "AUTO-COLLAPSE LONG STEPS: unticked" || fail "AUTO-COLLAPSE after a click: '$(su_v CODE_VIEW_FOLD)'"
su_blur; park_mouse; key Return; wait_for 1.5 "OK"
cv_read
F5=$(rows | awk -v r="$R5" '$2 == r { print $4 }')
(( (F5 & 48) == 16 )) && pass "after OK the second spray is listed open (flags $F5, $C_RA rows)" || fail "after OK: the second spray's flags '$F5', $C_RA rows"
F6=$(rows | awk -v r="$R1" '$2 == r { print $4 }')
(( (F6 & 48) == 48 )) && pass "the first, folded by its arrow, stays folded (flags $F6)" || fail "the first spray after OK: flags '$F6' (folded by hand: want 48)"
cfg_has '^CODE_VIEW_FOLD=FALSE' && pass "the config: CODE_VIEW_FOLD=FALSE" || fail "the config: CODE_VIEW_FOLD='$(cfgv CODE_VIEW_FOLD)'"
screenshot "code-view-fold"
assert_no_crash
info "=== folding: done ==="
