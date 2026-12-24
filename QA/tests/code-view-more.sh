#!/bin/bash
# =============================================================================
# code-view-more.sh — QA test: CODE MODE phase 2 (PLANS/CODE-MODE.md): the QB64 SOURCE CODE
# panel's rows for brush strokes, text, a moved layer and DRAW STRING layers.
#   1. a brush stroke: its points (CODEV_stroke_seg from PAINT_on) as LINE segments, points on a
#      straight line merged - a straight drag is one LINE, lit
#   3. the Move tool moving the whole layer: ' MOVE BY (dx, dy) and the picture moved
#      (_COPYIMAGE / CLS / _PUTIMAGE) - its after image is the before one shifted
#   4. a new DRAW STRING layer: one DRAW (its start and values written in)
#   5. the DRAW STRING layer moved (its X / Y changed: a code step): the first DRAW is a comment
#      (DRAWN AGAIN BELOW), the new one a DRAW, lit
#   6. a text layer typed into (no undo step): under its NEW LAYER row its text now -
#      _PRINTMODE _KEEPBACKGROUND, COLOR, _PRINTSTRING "HI" where it was clicked
#   7. everything listed passes qb64pe -z
# Dump: CODEV / CODEVB / CODEVR (see code-view.sh).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CODE_VIEW_PANEL=TRUE ANTIALIAS=FALSE DRAW_STRING_PANEL=FALSE
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/inspector-lib.sh"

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

info "=== CODE MODE: strokes, text, moves, DRAW strings ==="
dk_begin
canvas
info "canvas at $CX,$CY zoom $ZM%"
lit() { rows | awk '$4 % 4 >= 2 { t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); print t }'; }

# --- 1. a brush stroke ----------------------------------------------------------------------
key b; wait_for 0.3 "brush tool"
cdrag 20 30 100 30; cv_read
L=$(lit)
if [[ $(wc -l <<< "$L") == 1 && "$L" =~ ^LINE\ \(2[0-9],\ 30\)-\(([0-9]+),\ 30\),\ _RGB32 ]] && (( BASH_REMATCH[1] >= 90 )); then
    pass "a straight brush stroke: one LINE ($L)"
else
    fail "a brush stroke: lit rows [$(tr '\n' '|' <<< "$L")]"
fi

# --- 3. the whole layer moved -------------------------------------------------------------
key v; wait_for 0.3 "move tool"
cdrag 60 30 70 35; cv_read
L=$(lit)
if grep -q "^' MOVE BY (10, 5)$" <<< "$L" && grep -q '^MOVE_IMG& = _COPYIMAGE(_DEST)$' <<< "$L" && grep -q '^_PUTIMAGE (10, 5), MOVE_IMG&$' <<< "$L"; then
    pass "a move: ' MOVE BY (10, 5) and the picture moved"
else
    fail "a move: lit rows [$(tr '\n' '|' <<< "$L")]"
fi
key Escape; wait_for 0.4 "move done"

# --- 4. a DRAW STRING layer --------------------------------------------------------------
pcmd "new draw string layer"; insp_tab HISTORY; cv_read
L=$(lit)
D1=$(grep -m1 '^DRAW "' <<< "$L")
[[ -n "$D1" ]] && pass "a new DRAW STRING layer: $D1" || fail "a DRAW STRING layer: lit rows [$(tr '\n' '|' <<< "$L")]"

# --- 5. moved: drawn again ------------------------------------------------------------------
key v; wait_for 0.3 "move tool"
read -r LX LY _ <<< "$(grep -m1 '^CLAY ' "$D" | awk '{print $5, $6}')"
cdrag 160 100 170 104; cv_read
L=$(lit)
D2=$(grep -m1 '^DRAW "' <<< "$L")
OLD=$(rows | grep -c "(DRAWN AGAIN BELOW)")
[[ -n "$D2" && "$D2" != "$D1" ]] && pass "moved: a new DRAW, lit ($D2)" || fail "moved: lit rows [$(tr '\n' '|' <<< "$L")]"
(( OLD >= 1 )) && pass "the first DRAW is a comment now (DRAWN AGAIN BELOW)" || fail "no DRAWN AGAIN BELOW row [$(rows | cut -d' ' -f5- | tr '\n' '|')]"
(( $(rows | grep -c ' DRAW "') == 1 )) && pass "one DRAW statement for the layer" || fail "$(rows | grep -c ' DRAW "') DRAW statements"
screenshot "code-view-more"

# --- 6. text (last: the text layer keeps the keys) ----------------------------------------------------------------------------
key t; wait_for 0.3 "text tool"
cclick 30 60
type_text "HI"; wait_for 0.5 "typed"
dk_park; cv_read
L=$(rows | awk '{ t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); if (t == "\x27 NEW LAYER") { o = ""; next } o = o t "\n" } END { printf "%s", o }')
if grep -q '^_PRINTMODE _KEEPBACKGROUND$' <<< "$L" && grep -q '^COLOR _RGB32(' <<< "$L" && grep -qE '^_PRINTSTRING \([0-9]+, [0-9]+\), "HI"$' <<< "$L"; then
    pass "a text layer, typed into: its text now: $(grep '^_PRINTSTRING' <<< "$L")"
else
    fail "a text layer: rows after its NEW LAYER [$(tr '\n' '|' <<< "$L")]"
fi
read -r TX TY <<< "$(grep -m1 '^_PRINTSTRING' <<< "$L" | sed 's/^_PRINTSTRING (\([0-9]*\), \([0-9]*\)).*/\1 \2/')"
(( ${TX:-0} >= 26 && ${TX:-0} <= 34 && ${TY:-0} >= 36 && ${TY:-0} <= 64 )) && pass "it is where it was clicked: its line's top ($TX, $TY)" || fail "the text at '$TX, $TY', clicked at 30, 60"

# --- 7. it is QB64 --------------------------------------------------------------------------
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
