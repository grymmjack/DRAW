#!/bin/bash
# =============================================================================
# code-view-roundtrip.sh — QA test: CODE MODE phase 3 (PLANS/CODE-MODE.md): SAVE .BAS writes the
# history as a QB64-PE program, and that program draws DRAW's picture.
#   1. a line, a box, a fill in it, a dot, a straight brush stroke; SAVE .BAS (the panel's
#      button, the save dialog) writes native.bas: a 32-bit screen the canvas's size, the
#      statements, SLEEP
#   2. Save As native.png (DRAW's own pixels)
#   3. native.bas compiled by qb64pe and run (headless: its screen made an image it saves)
#      draws native.png's pixels exactly - QB64's own LINE / PAINT / PSET for these shapes
#   4. EXACT on: the first row is _DONTBLEND, an ellipse (which CIRCLE would not draw the same)
#      is its pixels; SAVE .BAS exact.bas + Save As exact.png: the program draws the picture
#      exactly
#   5. (EXACT) two layers, a later step on the lower one: SAVE .BAS draws each layer on its own image
#      and stacks them as DRAW does - the program draws the picture exactly
# Dump: CODEV / CODEVB / CODEVR (see code-view.sh).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CODE_VIEW_PANEL=TRUE ANTIALIAS=FALSE DRAW_STRING_PANEL=FALSE CANVAS_RECORDING=FALSE CODE_VIEW_EXACT=FALSE
# QA-DISPLAY-SCALE: 2
# QA-TIMEOUT: 600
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

TC="$(mktemp -d /tmp/draw-qa-cvrt-XXXXXX)"
save_path() { # type path $1 into the save dialog that is open
    wait_real 1.5 "the save dialog"
    for (( i = 0; i < 70; i++ )); do key BackSpace; done
    type_text "$1"; wait_real 0.3 "typed"; key Return Return; wait_real 1.5 "saved"; dk_park; dk_settle
}
# a saved program made headless: its screen an image it saves as $2 - compiled, run
run_bas() {
    local b="$1" out="$2" w
    python3 - "$b" "$TC/run.bas" "$out" <<'PY'
import sys, re
src = open(sys.argv[1], encoding="latin-1").read().split("\n")
o = ["$CONSOLE:ONLY"]
for l in src:
    m = re.match(r"^SCREEN _NEWIMAGE\((\d+), (\d+), 32\)$", l)
    if m: o.append("CV_IMG& = _NEWIMAGE(%s, %s, 32): _DEST CV_IMG&" % m.groups()); continue
    if l == "SLEEP": o.append('_SAVEIMAGE "%s", CV_IMG&' % sys.argv[3]); continue
    o.append(l)
open(sys.argv[2], "w", encoding="latin-1").write("\n".join(o))
PY
    rm -f "$TC/run" "$out"
    (cd "$TC" && timeout 300 "$QB64PE_BIN" -x -w run.bas -o run > run.log 2>&1)
    [[ -x "$TC/run" ]] || { info "compile failed: $(grep -a -m3 -i 'error\|caused' "$TC/run.log" | sed 's/\x1b\[[0-9;]*m//g' | tr '\n' '|')"; return 1; }
    (cd "$TC" && env -u DISPLAY -u WAYLAND_DISPLAY timeout 60 ./run > run.out 2>&1)
    [[ -s "$out" ]]
}
ae() { magick compare -metric AE "$1" "$2" null: 2>&1 | awk '{print $1}'; }

info "=== CODE MODE: SAVE .BAS, and the program draws the picture ==="
dk_begin
[[ -x "$QB64PE_BIN" ]] || { fail "no qb64pe at $QB64PE_BIN"; exit 0; }
canvas

# --- 1. draw, SAVE .BAS ---------------------------------------------------------------------
key l; wait_for 0.3 "line tool"; cdrag 20 20 60 40
key r; wait_for 0.3 "rect tool"; cdrag 80 20 120 60
key f; wait_for 0.3 "fill tool"; cclick 100 40
key d; wait_for 0.3 "dot tool"; cclick 200 80
key b; wait_for 0.3 "brush tool"; cdrag 20 100 100 100
cv_read
info "rows: $(rows | cut -d' ' -f5- | tr '\n' '|')"
(( $(grep -c '^CODEVB ' "$D") == 6 )) && pass "6 buttons (COPY CLEAR SHOW ALL EXACT SAVE .BAS SETTINGS)" || fail "$(grep -c '^CODEVB ' "$D") buttons"
cv_btn 5; save_path "$TC/native.bas"
if [[ -s "$TC/native.bas" ]] && grep -q '^SCREEN _NEWIMAGE([0-9]*, [0-9]*, 32)$' "$TC/native.bas" && grep -q '^SLEEP$' "$TC/native.bas"; then
    pass "SAVE .BAS wrote native.bas ($(wc -l < "$TC/native.bas") lines)"
else
    fail "SAVE .BAS: [$(head -c 300 "$TC/native.bas" 2>/dev/null | tr '\n' '|')]"
fi

# --- 2. DRAW's own pixels -----------------------------------------------------------------
pcmd "save as"; save_path "$TC/native.png"
[[ -s "$TC/native.png" ]] && pass "Save As native.png" || fail "no native.png"

# --- 3. the program draws them ---------------------------------------------------------------
if run_bas "$TC/native.bas" "$TC/prog-native.png"; then
    N=$(ae "$TC/native.png" "$TC/prog-native.png")
    [[ "$N" == 0 ]] && pass "native.bas, compiled and run, draws DRAW's picture exactly" || { KEEP=1; fail "native.bas draws $N pixels differently (kept: $TC)"; }
else
    KEEP=1; fail "native.bas did not run ($TC): $(tail -2 "$TC/run.out" 2>/dev/null)"
fi

# --- 4. EXACT ------------------------------------------------------------------------------
cv_btn 4; cv_read
[[ "$(rows | head -1 | cut -d' ' -f5-)" == "_DONTBLEND"* ]] && pass "EXACT: the first row is _DONTBLEND" || fail "EXACT: first row '$(rows | head -1)'"
key c; wait_for 0.3 "ellipse tool"; cdrag 140 20 180 60; cv_read
L=$(rows | awk '$4 % 4 >= 2 { t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); print t }')
grep -q '^CIRCLE' <<< "$L" && fail "EXACT: the ellipse is a CIRCLE" || pass "EXACT: the ellipse is its pixels ($(wc -l <<< "$L") rows)"
cv_btn 5; save_path "$TC/exact.bas"
pcmd "save as"; save_path "$TC/exact.png"
if [[ -s "$TC/exact.bas" && -s "$TC/exact.png" ]] && run_bas "$TC/exact.bas" "$TC/prog-exact.png"; then
    N=$(ae "$TC/exact.png" "$TC/prog-exact.png")
    [[ "$N" == 0 ]] && pass "exact.bas, compiled and run, draws DRAW's picture exactly (the ellipse too)" || { KEEP=1; fail "exact.bas draws $N pixels differently (kept: $TC)"; }
else
    KEEP=1; fail "EXACT ($TC): exact.bas $( [[ -s "$TC/exact.bas" ]] && echo ok || echo missing), exact.png $( [[ -s "$TC/exact.png" ]] && echo ok || echo missing): $(tail -2 "$TC/run.out" 2>/dev/null)"
fi
# --- 5. layers -------------------------------------------------------------------------------
# a line on the first layer, then a new layer with a line across it, moved under the first:
# drawn later but stacked lower, so the first layer's line stays on top where they cross -
# one screen drawn in order would put the second line (the BG colour) on top. Still EXACT:
# the ellipse above is pixels (CIRCLE would not draw it as DRAW does)
key l; wait_for 0.3 "line tool"; cdrag 10 150 150 150
pcmd "new layer"
# (another colour for it: palette chip 4 as the FG - the palette strip's PSTRIPG geometry)
read -r _ G_CX G_CY G_CW G_CH G_PER _ _ G_VERT _ <<< "$(grep -m1 '^PSTRIPG ' "$D")"
if (( G_VERT )); then click $(( G_CX + G_CW / 2 )) $(( G_CY + 4 * G_CH + G_CH / 2 )); else click $(( G_CX + 4 * G_CW + G_CW / 2 )) $(( G_CY + G_CH / 2 )); fi
wait_for 0.5 "chip 4"; dk_park
key l; wait_for 0.3 "line tool"; cdrag 50 130 50 170
pcmd "move layer down"
cv_btn 5; save_path "$TC/layers.bas"
pcmd "save as"; save_path "$TC/layers.png"
if grep -q '^LAYER2& = _NEWIMAGE(' "$TC/layers.bas" && grep -q '^_PUTIMAGE (0, 0), LAYER2&' "$TC/layers.bas"; then
    pass "SAVE .BAS with two layers: an image each, put on the screen bottom to top"
else
    fail "layers.bas: [$(grep -E 'LAYER|_DEST|_PUTIMAGE' "$TC/layers.bas" 2>/dev/null | tr '\n' '|')]"
fi
# (the test only tells the stacking apart when the two lines differ in colour where they cross)
X2=$(grep -m1 -E '^(LINE|PSET) \(50, 1[3-7][0-9]\)' "$TC/layers.bas")
[[ -n "$X2" && "$X2" != *"_RGB32(255, 255, 255)"* ]] && pass "the second line is another colour: $X2" || fail "the second line: '$X2'"
info "layers.bas: $(grep -E '^(LAYER|_DEST|_PUTIMAGE|. LAYER)' "$TC/layers.bas" 2>/dev/null | tr '\n' '|')"
if [[ -s "$TC/layers.png" ]] && run_bas "$TC/layers.bas" "$TC/prog-layers.png"; then
    N=$(ae "$TC/layers.png" "$TC/prog-layers.png")
    [[ "$N" == 0 ]] && pass "layers.bas draws DRAW's picture exactly (the lower layer's line under the upper's)" || { KEEP=1; fail "layers.bas draws $N pixels differently (kept: $TC)"; }
else
    KEEP=1; fail "layers ($TC): $(tail -2 "$TC/run.out" 2>/dev/null)"
fi
cv_btn 4 # (EXACT off again)

[[ -n "${KEEP:-}" ]] || rm -rf "$TC"
