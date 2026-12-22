#!/bin/bash
# =============================================================================
# code-view.sh — QA test: CODE MODE, the QB64 SOURCE CODE panel (GUI/CODE-VIEW;
# Rick 2026-12-22: "a CODE MODE inspector - where it just keeps showing QB64PE source
# as the user draws statement by statement" / "line, circle, etc. pset, paint").
#   1. View > QB64 SOURCE CODE shows a docked panel: COPY / CLEAR / SHOW ALL, no rows
#   2. a line, a box, an ellipse, a fill, a dot: LINE / LINE .. B / CIRCLE / PAINT /
#      PSET rows at the canvas coordinates drawn, the newest step lit (its rows only)
#   3. the lit row's background is CODEV_NEW_BG (a pixel of it)
#   4. undo: the newest rows are redo rows (dimmed), the step before is lit; redo back
#   5. a new layer: a ' LAYER: row before what is drawn on it, the other layer's dimmed
#   6. COPY: the statements (not the redo rows) are on the clipboard
#   7. CLEAR: no rows; the next line lists alone; SHOW ALL: everything again
#   8. the statements listed are QB64: a program made of them passes qb64pe -z
# Dump: CODEV vis x y w h rowH rowsFit rowsAll scroll newLast fromSeq listY listH btnY
# hover; CODEVB b x y w; CODEVR row record flags text (flags 1 redo, 2 newest,
# 4 another layer, 8 a layer row); all its units.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CODE_VIEW_PANEL=TRUE ANTIALIAS=FALSE DRAW_STRING_PANEL=FALSE
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

D="$DK_DUMP"
DP_CODEVIEW=$(awk '$1=="CONST" && $2=="DP_CODEVIEW" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
QB64PE_BIN="${QB64PE:-$HOME/git/qb64pe/qb64pe}"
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
# the flags of the first row whose text matches the ERE (empty: none)
# (the ERE goes in through ENVIRON: -v would eat its backslashes)
row_fl() { RE="$1" rows | RE="$1" awk '{ t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); if (t ~ ENVIRON["RE"]) { print $4; exit } }'; }
# the row number of the first row whose text matches the ERE
row_no() { rows | RE="$1" awk '{ t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); if (t ~ ENVIRON["RE"]) { print $2; exit } }'; }
cv_btn() { # B (1 COPY, 2 CLEAR, 3 SHOW ALL)
    local bx by bw
    read -r _ _ bx by bw <<< "$(grep -m1 "^CODEVB $1 " "$D")"
    click "$(vx $(( bx + bw / 2 )))" "$(vy $(( by + 6 )))"; wait_for 0.8 "button $1"; dk_park
}
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.8 "filtered"; key Return; wait_for 1.0 "$1"; dk_park; dk_settle; }
pix() {
    snap_region "$1" "$2" 1 1 "px-$3" >&2
    magick "$SNAP_RESULT" -format '%[fx:int(255*p{0,0}.r+.5)],%[fx:int(255*p{0,0}.g+.5)],%[fx:int(255*p{0,0}.b+.5)]' info: 2>/dev/null
}

info "=== CODE MODE: the QB64 SOURCE CODE panel ==="
dk_begin

# --- 1. the panel -----------------------------------------------------------------------
cv_read
(( C_VIS != 0 && C_W > 0 && C_H > 0 )) && pass "the panel shows (${C_W}x$C_H at $C_X,$C_Y)" || fail "the panel is not shown (CODEV '$C_VIS')"
dk_docked codeview && pass "docked (slot $P_SLOT)" || fail "not docked [$(grep -m1 '^P codeview ' "$D")]"
(( $(grep -c '^CODEVB ' "$D") == 6 )) && pass "6 buttons" || fail "$(grep -c '^CODEVB ' "$D") buttons"
(( C_RA == 0 )) && pass "a new document: no rows" || fail "$C_RA rows at the start [$(rows | head -3 | tr '\n' '|')]"
screenshot "code-view"

# --- 2. a line, a box, an ellipse, a fill, a dot ---------------------------------------------
canvas
info "canvas at $CX,$CY zoom $ZM%"
key l; wait_for 0.3 "line tool"
cdrag 20 20 60 40; cv_read
F=$(row_fl '^LINE \(20, 20\)-\(60, 40\), _RGB32\([0-9]+, [0-9]+, [0-9]+\)$')
[[ "$F" == 2 ]] && pass "a line: LINE (20, 20)-(60, 40), lit" || fail "a line: flags '$F' [$(rows | tr '\n' '|')]"
key r; wait_for 0.3 "rect tool"
cdrag 80 20 120 60; cv_read
F=$(row_fl '^LINE \(80, 20\)-\(120, 60\), _RGB32\([0-9, ]+\), B$')
[[ "$F" == 2 ]] && pass "a box: LINE (80, 20)-(120, 60), c, B, lit" || fail "a box: flags '$F' [$(rows | tr '\n' '|')]"
F=$(row_fl '^LINE \(20, 20\)-\(60, 40\)')
[[ "$F" == 0 ]] && pass "the line is not lit any more" || fail "the line's flags '$F'"
key c; wait_for 0.3 "ellipse tool"
cdrag 140 20 180 60; cv_read
F=$(row_fl '^CIRCLE \([0-9.]+, [0-9.]+\), [0-9.]+, _RGB32\([0-9, ]+\)')
[[ "$F" == 2 ]] && pass "an ellipse: CIRCLE, lit [$(rows | grep -m1 ' CIRCLE ' | cut -d' ' -f5-)]" || fail "an ellipse: flags '$F' [$(rows | tr '\n' '|')]"
key f; wait_for 0.3 "fill tool"
cclick 100 40; cv_read
# (DRAW keeps the seed it filled from: the left end of the clicked row inside the box)
F=$(row_fl '^PAINT \([0-9]+, 40\), _RGB32\([0-9, ]+\)$'); PX=$(rows | grep -m1 ' PAINT (' | sed 's/.*PAINT (\([0-9]*\),.*/\1/')
[[ "$F" == 2 ]] && (( PX > 80 && PX < 120 )) && pass "a fill: PAINT (x, 40) inside the box (x $PX), lit, no border (the box's own colour)" || fail "a fill: flags '$F', x '$PX' [$(rows | tr '\n' '|')]"
key d; wait_for 0.3 "dot tool"
cclick 200 80; cv_read
F=$(row_fl '^PSET \(200, 80\), _RGB32\([0-9, ]+\)$')
[[ "$F" == 2 ]] && pass "a dot: PSET (200, 80), lit" || fail "a dot: flags '$F' [$(rows | tr '\n' '|')]"
(( $(rows | awk '$4 == 2' | wc -l) == 1 )) && pass "only the newest step is lit" || fail "lit rows: $(rows | awk '$4 == 2' | wc -l)"
(( C_NL == C_RA )) && pass "the list follows the newest step (row $C_NL of $C_RA)" || fail "newLast $C_NL of $C_RA"
info "rows: $(rows | cut -d' ' -f4- | tr '\n' '|')"
screenshot "code-view-drawn"

# --- 3. the lit row's colour --------------------------------------------------------------
cv_read
NR=$(( C_NL - 1 - C_SC ))
if (( NR >= 0 && NR < C_RF )); then
    P=$(pix "$(vx $(( C_X + C_W - 12 )))" "$(vy $(( C_LY + 1 + NR * C_RH + C_RH / 2 )))" newbg)
    [[ "$P" == "0,0,170" ]] && pass "the newest row is CODEV_NEW_BG (0,0,170)" || fail "the newest row's pixel '$P', not 0,0,170"
else
    fail "the newest row ($C_NL) is not in view (scroll $C_SC, $C_RF fit)"
fi

# --- 4. undo / redo ------------------------------------------------------------------------
key ctrl+z; wait_for 0.6 "undo"; cv_read
F=$(row_fl '^PSET \(200, 80\)'); G=$(row_fl '^PAINT \([0-9]+, 40\)')
[[ "$F" == 1 && "$G" == 2 ]] && pass "undo: the dot is a redo row, the fill lit" || fail "undo: dot flags '$F', fill '$G'"
key ctrl+y; wait_for 0.6 "redo"; cv_read
F=$(row_fl '^PSET \(200, 80\)')
[[ "$F" == 2 ]] && pass "redo: the dot lit again" || fail "redo: dot flags '$F'"

# --- 5. a new layer -----------------------------------------------------------------------
pcmd "new layer"
key l; wait_for 0.3 "line tool"
cdrag 10 150 100 150; cv_read
LR=$(row_no '^LINE \(10, 150\)-\(100, 150\)')
# the nearest layer row above it
PREV=$(rows | awk -v r="${LR:-0}" '$2 < r && $4 % 16 >= 8 { t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); last = t } END { print last }')
[[ -n "$LR" && "$PREV" == "' LAYER: Layer 2" ]] && pass "a ' LAYER: Layer 2 row above the new layer's line" || fail "the layer row above the line: '$PREV' (line row '$LR') [$(rows | tr '\n' '|')]"
F=$(row_fl '^LINE \(20, 20\)-\(60, 40\)')
[[ "$F" == 4 ]] && pass "the first layer's rows are dimmed (another layer)" || fail "the first line's flags '$F'"

# --- 6. COPY -----------------------------------------------------------------------------
key ctrl+z; wait_for 0.6 "undo the layer line"; cv_read
cv_btn 1
CLIP=$(timeout 5 xclip -o -selection clipboard 2>/dev/null)
if [[ -z "$CLIP" ]]; then
    fail "COPY: the clipboard is empty"
else
    grep -q '^LINE (20, 20)-(60, 40), _RGB32' <<< "$CLIP" && grep -q '^PSET (200, 80)' <<< "$CLIP" && pass "COPY: the statements are on the clipboard ($(wc -l <<< "$CLIP") lines)" || fail "COPY: '$(head -c 300 <<< "$CLIP")'"
    grep -q '^LINE (10, 150)' <<< "$CLIP" && fail "COPY: the redo row came along" || pass "COPY: no redo rows"
fi
key ctrl+y; wait_for 0.6 "redo the layer line"

# --- 7. CLEAR / SHOW ALL ------------------------------------------------------------------
cv_read; ALL=$C_RA
cv_btn 2; cv_read
(( C_RA == 0 && C_FS > 0 )) && pass "CLEAR: no rows (from sequence $C_FS)" || fail "CLEAR: $C_RA rows, fromSeq $C_FS"
cdrag 10 170 60 190; cv_read
(( C_RA == 2 )) && [[ "$(row_fl '^LINE \(10, 170\)-\(60, 190\)')" == 2 ]] && pass "after CLEAR the next line lists alone (a layer row + it)" || fail "after CLEAR: $C_RA rows [$(rows | tr '\n' '|')]"
cv_btn 3; cv_read
(( C_RA == ALL + 1 && C_FS == 0 )) && pass "SHOW ALL: the whole history again ($C_RA rows)" || fail "SHOW ALL: $C_RA rows (want $(( ALL + 1 ))), fromSeq $C_FS"
screenshot "code-view-all"

# --- 8. it is QB64 --------------------------------------------------------------------------
if [[ -x "$QB64PE_BIN" ]]; then
    T=$(mktemp -d)
    { echo "SCREEN _NEWIMAGE(320, 200, 32)"; rows | awk '$4 % 2 == 0 { t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); print t }'; echo "SLEEP"; } > "$T/cv.bas"
    if (cd "$T" && timeout 180 "$QB64PE_BIN" -x -z cv.bas -o cv > cv.log 2>&1); then
        pass "a program of the listed statements passes qb64pe -z ($(wc -l < "$T/cv.bas") lines)"
    else
        fail "qb64pe -z rejects the statements: $(grep -a -m2 -i 'error\|caused' "$T/cv.log" | sed 's/\x1b\[[0-9;]*m//g' | tr '\n' '|')"
        info "the program: $T/cv.bas"; T=""
    fi
    [[ -n "$T" ]] && rm -rf "$T"
else
    info "no qb64pe at $QB64PE_BIN: the compile check skipped"
fi
