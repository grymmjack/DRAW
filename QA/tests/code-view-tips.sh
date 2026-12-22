#!/bin/bash
# =============================================================================
# code-view-tips.sh — QA test: CODE MODE, a row's tooltip (GUI/CODE-VIEW CODEV_tip_at%).
#   1. a short row (a line): the tooltip names the step - "LINE - UNDO STEP n"
#   2. a row too long for the panel (a text layer with a long line typed: its _PRINTSTRING)
#      is cut on the panel (".."), and its tooltip starts with the whole statement
# Dump: CODEV ...; CODEVR row record flags text; TIP active source idx |text (its lines
# joined by " / ").
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=FALSE HELP_CARD_ENABLED=FALSE CODE_VIEW_PANEL=TRUE ANTIALIAS=FALSE DRAW_STRING_PANEL=FALSE
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

D="$DK_DUMP"
DP_CODEVIEW=$(awk '$1=="CONST" && $2=="DP_CODEVIEW" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
dl() { grep -m1 "^$1 " "$D" | cut -d' ' -f2-; }
cv_read() { dk_settle; read -r _ C_VIS C_X C_Y C_W C_H C_RH C_RF C_RA C_SC C_NL C_FS C_LY C_LH C_BY C_HOV <<< "$(grep -m1 '^CODEV ' "$D")"; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$D")"; }
vx() { surf "$DP_CODEVIEW"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_CODEVIEW"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
canvas() { dk_settle; read -r CX CY _ _ <<< "$(dl CANVR)"; read -r ZM _ <<< "$(dl VIEW)"; }
cv() { awk -v cx="$1" -v cy="$2" -v X="$CX" -v Y="$CY" -v z="$ZM" 'BEGIN { printf "%d %d", X + (cx + 0.5) * z / 100, Y + (cy + 0.5) * z / 100 }'; }
cdrag() { local a b c d; read -r a b <<< "$(cv "$1" "$2")"; read -r c d <<< "$(cv "$3" "$4")"; drag "$a" "$b" "$c" "$d"; wait_for 0.5 "drawn"; dk_park; }
cclick() { local a b; read -r a b <<< "$(cv "$1" "$2")"; click "$a" "$b"; wait_for 0.5 "clicked"; dk_park; }
rows() { grep '^CODEVR ' "$D"; }
row_no() { rows | RE="$1" awk '{ t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); if (t ~ ENVIRON["RE"]) { print $2; exit } }'; }
row_txt() { rows | awk -v r="$1" '$2 == r { t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); print t; exit }'; }
row_xy() { cv_read; RX=$(vx $(( C_X + 24 ))); RY=$(vy $(( C_LY + 1 + ($1 - 1 - C_SC) * C_RH + C_RH / 2 ))); }
tip_row() { # R -> TIP_ACT TIP_TXT (its first line) after resting on row R
    local l
    row_xy "$1"; hover "$RX" "$RY"; wait_for 0.3 "rest"; hover $(( RX + 1 )) "$RY"; wait_for 2.0 "tooltip delay"
    dk_settle
    l=$(grep -m1 '^TIP ' "$D"); read -r _ TIP_ACT _ <<< "$l"
    TIP_TXT=""; [[ "$l" == *"|"* ]] && TIP_TXT=${l#*|}
}

info "=== CODE MODE: a row's tooltip ==="
dk_begin
canvas

# --- 1. a short row -----------------------------------------------------------------------
key l; wait_for 0.3 "line tool"; cdrag 20 20 60 40
LR=$(row_no '^LINE \(20, 20\)-\(60, 40\)')
tip_row "$LR"
(( TIP_ACT != 0 )) && [[ "$TIP_TXT" == *"UNDO STEP"* && "$TIP_TXT" != LINE\ \(* ]] && pass "a short row's tooltip names the step: '$TIP_TXT'" || fail "a short row's tooltip: '$TIP_ACT' [$TIP_TXT]"
dk_park; wait_for 0.5 "tip gone"

# --- 2. a long row ----------------------------------------------------------------------------
cv_read
COLS=$(( (C_W - 10 - 6) / 8 )) # (about: CODEV_cols% - the scroll strip and the font's width)
key t; wait_for 0.3 "text tool"
cclick 4 150
# (in chunks: typed all at once, keys go missing - how many land does not matter, only that
# the line ends up longer than the panel shows)
for (( i = 0; i < COLS / 10 + 3; i++ )); do type_text "ABCDEFGHIJ"; wait_for 0.3 "typed"; done
dk_park; cv_read
PR=$(row_no '^_PRINTSTRING \([0-9]+, [0-9]+\), "[A-J]+"$')
FULL=$(row_txt "${PR:-0}")
[[ -n "$PR" ]] && (( ${#FULL} > COLS )) && pass "the long line's row: ${#FULL} characters (the panel shows about $COLS)" || fail "no _PRINTSTRING row longer than $COLS [$(rows | tail -4 | tr '\n' '|')]"
tip_row "${PR:-1}"
(( TIP_ACT != 0 )) && [[ -n "$FULL" && "$TIP_TXT" == "$FULL / "* ]] && pass "its tooltip starts with the whole statement" || fail "the long row's tooltip: '$TIP_ACT' [$TIP_TXT], row [$FULL]"
screenshot "code-view-tips-long"
key Escape; wait_for 0.4 "text done"
