#!/bin/bash
# =============================================================================
# code-view-canvas.sh — QA test: CODE MODE, canvas <-> code (GUI/CODE-VIEW, PLANS/CODE-MODE.md
# phase 4; Rick 2026-12-22: "a CODE MODE inspector - where it just keeps showing QB64PE
# source as the user draws statement by statement").
#   1. hover a row: its step is outlined on the canvas (CODEVO = the record and the shape's
#      corners; the canvas round it changes); a dot's row: the pixels it changed
#   2. the pointer off the rows: no outline, the canvas as it was
#   3. click an older row: the history goes back to that step (later rows are redo rows)
#   4. right-click a row: the menu (Go to This Step / Copy This Line / Copy All / Clear /
#      Show All / Exact / Save .BAS); Go to This Step goes forward again
#   5. Copy This Line puts that row's statement on the clipboard
#   6. Exact in the menu is checked when EXACT is on
# Dump: CODEV ...; CODEVO olRec x1 y1 x2 y2 historyCurrent; CODEVB b x y w;
# CODEVR row record flags text (flags 1 redo, 2 newest); DMENU / DMENUR the menu.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CODE_VIEW_PANEL=TRUE ANTIALIAS=FALSE DRAW_STRING_PANEL=FALSE
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

D="$DK_DUMP"
DP_CODEVIEW=$(awk '$1=="CONST" && $2=="DP_CODEVIEW" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
dl() { grep -m1 "^$1 " "$D" | cut -d' ' -f2-; }
cv_read() { dk_settle; read -r _ C_VIS C_X C_Y C_W C_H C_RH C_RF C_RA C_SC C_NL C_FS C_LY C_LH C_BY C_HOV <<< "$(grep -m1 '^CODEV ' "$D")"
            read -r _ O_REC O_X1 O_Y1 O_X2 O_Y2 O_CUR <<< "$(grep -m1 '^CODEVO ' "$D")"; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$D")"; }
vx() { surf "$DP_CODEVIEW"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_CODEVIEW"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
canvas() { dk_settle; read -r CX CY _ _ <<< "$(dl CANVR)"; read -r ZM _ <<< "$(dl VIEW)"; }
cv() { awk -v cx="$1" -v cy="$2" -v X="$CX" -v Y="$CY" -v z="$ZM" 'BEGIN { printf "%d %d", X + (cx + 0.5) * z / 100, Y + (cy + 0.5) * z / 100 }'; }
cdrag() { local a b c d; read -r a b <<< "$(cv "$1" "$2")"; read -r c d <<< "$(cv "$3" "$4")"; drag "$a" "$b" "$c" "$d"; wait_for 0.5 "drawn"; dk_park; }
cclick() { local a b; read -r a b <<< "$(cv "$1" "$2")"; click "$a" "$b"; wait_for 0.5 "clicked"; dk_park; }
rows() { grep '^CODEVR ' "$D"; }
row_no() { rows | RE="$1" awk '{ t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); if (t ~ ENVIRON["RE"]) { print $2; exit } }'; }
row_rec() { rows | awk -v r="$1" '$2 == r { print $3; exit }'; }
row_fl() { rows | awk -v r="$1" '$2 == r { print $4; exit }'; }
row_txt() { rows | awk -v r="$1" '$2 == r { t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); print t; exit }'; }
# row R's middle, on the screen
row_xy() { cv_read; RX=$(vx $(( C_X + 24 ))); RY=$(vy $(( C_LY + 1 + ($1 - 1 - C_SC) * C_RH + C_RH / 2 ))); }
# the canvas box (x1 y1 x2 y2, canvas px) as a screen region: snap it
menu_read() { read -r _ M_OPEN M_PANEL _ M_X M_Y M_W M_N <<< "$(grep -m1 '^DMENU ' "$D")"; }
# (the snapshot's file in the variable named $5)
csnap() { local a b c d; read -r a b <<< "$(cv "$1" "$2")"; read -r c d <<< "$(cv "$3" "$4")"; snap_region "$a" "$b" $(( c - a )) $(( d - b )) "$5"; printf -v "$5" '%s' "$SNAP_RESULT"; }

info "=== CODE MODE: canvas <-> code ==="
dk_begin
canvas
info "canvas at $CX,$CY zoom $ZM%"

key l; wait_for 0.3 "line tool"; cdrag 20 20 60 40
key r; wait_for 0.3 "rect tool"; cdrag 80 20 120 60
key d; wait_for 0.3 "dot tool"; cclick 200 80
cv_read
LR=$(row_no '^LINE \(20, 20\)-\(60, 40\)'); BR=$(row_no '^LINE \(80, 20\)-\(120, 60\).*, B$'); PR=$(row_no '^PSET \(200, 80\)')
[[ -n "$LR" && -n "$BR" && -n "$PR" ]] && pass "three steps listed (rows $LR $BR $PR)" || fail "rows: line '$LR' box '$BR' dot '$PR' [$(rows | tr '\n' '|')]"
LREC=$(row_rec "$LR"); BREC=$(row_rec "$BR"); PREC=$(row_rec "$PR")
(( O_REC == 0 )) && pass "no row hovered: nothing outlined" || fail "outlined record $O_REC with no row hovered"

# --- 1. hover a row --------------------------------------------------------------------------
csnap 10 10 70 50 SN_PLAIN
row_xy "$LR"; hover "$RX" "$RY"; wait_for 0.5 "hover the line row"; cv_read
(( O_REC == LREC && O_X1 == 20 && O_Y1 == 20 && O_X2 == 60 && O_Y2 == 40 )) && pass "hover the line's row: record $LREC outlined at (20, 20)-(60, 40)" || fail "hover the line's row: CODEVO $O_REC $O_X1 $O_Y1 $O_X2 $O_Y2 (want $LREC 20 20 60 40)"
csnap 10 10 70 50 SN_OUT
assert_regions_differ "$SN_PLAIN" "$SN_OUT" "the outline shows round the line on the canvas"
screenshot "code-view-canvas-outline"
row_xy "$PR"; hover "$RX" "$RY"; wait_for 0.5 "hover the dot row"; cv_read
(( O_REC == PREC && O_X1 == 200 && O_Y1 == 80 && O_X2 == 200 && O_Y2 == 80 )) && pass "hover the dot's row: the pixel it changed (200, 80)" || fail "hover the dot's row: CODEVO $O_REC $O_X1 $O_Y1 $O_X2 $O_Y2 (want $PREC 200 80 200 80)"

# --- 2. off the rows ----------------------------------------------------------------------------
dk_park; wait_for 0.5 "parked"; cv_read
(( O_REC == 0 )) && pass "the pointer off the rows: no outline" || fail "off the rows: record $O_REC still outlined"
csnap 10 10 70 50 SN_AFTER
assert_regions_same "$SN_PLAIN" "$SN_AFTER" "the canvas as it was without the outline"

# --- 3. click an older row ------------------------------------------------------------------------
row_xy "$LR"; click "$RX" "$RY"; wait_for 0.8 "click the line row"; dk_park; cv_read
(( O_CUR == LREC )) && pass "click the line's row: the history is at its step ($LREC)" || fail "click the line's row: current $O_CUR (want $LREC)"
[[ "$(row_fl "$LR")" == 2 && "$(row_fl "$BR")" == 1 && "$(row_fl "$PR")" == 1 ]] && pass "the line lit, the box and the dot redo rows" || fail "flags: line $(row_fl "$LR") box $(row_fl "$BR") dot $(row_fl "$PR")"

# --- 4. right-click: the menu, Go to This Step --------------------------------------------------------
row_xy "$PR"; right_click "$RX" "$RY"; wait_for 0.6 "the menu"; dk_settle
menu_read
if [[ "$M_OPEN" == -1 ]] && dk_menu_has 9201 && dk_menu_has 9202 && dk_menu_has 9203 && dk_menu_has 9204 && dk_menu_has 9205 && dk_menu_has 9206 && dk_menu_has 9207; then
    pass "right-click a row: its menu (7 commands)"
    screenshot "code-view-canvas-menu"
    dk_pick 9201 "Go to This Step"; cv_read
    (( O_CUR == PREC )) && pass "Go to This Step: forward to the dot ($PREC)" || fail "Go to This Step: current $O_CUR (want $PREC)"
else
    fail "right-click: menu open '$M_OPEN' [$(grep '^DMENUR ' "$D" | tr '\n' '|')]"
    key Escape
fi

# --- 5. Copy This Line ------------------------------------------------------------------------------
BT=$(row_txt "$BR")
row_xy "$BR"; right_click "$RX" "$RY"; wait_for 0.6 "the menu"; dk_settle; menu_read
if dk_menu_has 9202; then
    dk_pick 9202 "Copy This Line"
    CLIP=$(timeout 5 xclip -o -selection clipboard 2>/dev/null)
    [[ -n "$BT" && "$CLIP" == "$BT" ]] && pass "Copy This Line: '$CLIP'" || fail "Copy This Line: clipboard '$CLIP', row '$BT'"
else
    fail "no Copy This Line in the menu"; key Escape
fi

# --- 6. Exact checked ---------------------------------------------------------------------------------
row_xy "$BR"; right_click "$RX" "$RY"; wait_for 0.6 "the menu"; dk_settle; menu_read
EX=$(awk '$1=="DMENUR" && $3==9206 {print $6; exit}' "$D")
dk_pick 9206 "Exact"; cv_read
grep -q '^CODEVB 4 ' "$D" || fail "no EXACT button in the dump"
# (EXACT lists the steps pixel by pixel: the list scrolled to its end - right-click its last row)
row_xy "$C_RA"; right_click "$RX" "$RY"; wait_for 0.6 "the menu again"; dk_settle; menu_read
EX2=$(awk '$1=="DMENUR" && $3==9206 {print $6; exit}' "$D")
info "Exact row flags: before '$EX', after '$EX2'"
[[ "$EX2" == -1 && "$EX" == 0 ]] && pass "Exact from the menu: checked now" || fail "Exact's flags: before '$EX', after '$EX2'"
key Escape; wait_for 0.4 "menu closed"
