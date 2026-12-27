#!/bin/bash
# =============================================================================
# code-view-shapes.sh — QA test: CODE MODE (PLANS/CODE-MODE.md): the smart shapes as statements in
# the QB64 SOURCE CODE panel - what a shape drew (TOOLS/SS-COMMON: CODEV_ss_*) kept on its undo
# step, written as a comment naming it, LINE / CIRCLE outlines and a PAINT for each closed area
# of its fill (GUI/CODE-VIEW: CODEV_shape$), not its pixels.
#   1. a polygon outline: ' POLYGON then LINE rows, no PAINT, no "PIXELS IN" comment
#   2. FILLED: a rounded rectangle, a pie (CIRCLE), a tab, a pill: each its comment, outlines and
#      at least one PAINT
#   3. SAVE .BAS: the program compiles, runs (headless) and draws DRAW's picture - near enough:
#      outlines are merged into runs within half a pixel, so a few edge pixels may differ
# Dump: CODEV / CODEVB / CODEVR (see code-view.sh); SELBAR / SELBARC (GUI/SEL-BAR.BI).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CODE_VIEW_PANEL=TRUE ANTIALIAS=FALSE DRAW_STRING_PANEL=FALSE CANVAS_RECORDING=FALSE CODE_VIEW_EXACT=FALSE SELECTION_BAR=TRUE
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
ROW_H=14 # THEME.TEXT_BAR_ROW_HEIGHT (the stock theme)
ID_K0=66 # the KIND chips, 0-9 (GUI/SEL-BAR.BI)
ID_FILLED=77 # SBC_SS_FILLED
TOOL_SS=100
sb_read() { read -r _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ S_TOOL _ <<< "$(grep -m1 '^SELBAR ' "$D")"; }
sbc() { K_ID=""; read -r _ K_ID K_X K_Y K_W _ <<< "$(grep -m1 "^SELBARC $1 " "$D")"; [[ -n "$K_ID" ]]; }
chip() { sbc "$1" && { click $(( K_X + K_W / 2 )) $(( K_Y + ROW_H / 2 )); wait_for 0.4 "chip $1"; dk_park; dk_settle; }; }
lit() { rows | awk '$4 % 4 >= 2 { t = $0; sub(/^CODEVR [0-9]+ [0-9]+ [0-9]+ /, "", t); print t }'; }
# shape KIND NAME x0 y0 x1 y1 : draw it, the lit rows into L
shape() {
    chip $(( ID_K0 + $1 )); sb_read
    (( S_TOOL == TOOL_SS + $1 )) || { fail "KIND $2: tool $S_TOOL (wanted $(( TOOL_SS + $1 )))"; L=""; return 1; }
    cdrag "$3" "$4" "$5" "$6"; cv_read; L=$(lit)
    info "$2: $(wc -l <<< "$L") rows: $(head -4 <<< "$L" | tr '\n' '|')..."
}

info "=== CODE MODE: smart shapes as statements ==="
dk_begin
[[ -x "$QB64PE_BIN" ]] || { fail "no qb64pe at $QB64PE_BIN"; exit 0; }
canvas
key s; wait_for 0.5 "smart shapes"; dk_park; dk_settle; sb_read
(( S_TOOL >= TOOL_SS && S_TOOL <= TOOL_SS + 9 )) || { fail "smart shapes: tool $S_TOOL"; assert_no_crash; exit 0; }

# --- 1. a polygon outline -------------------------------------------------------------------
if shape 0 "POLYGON" 20 20 70 60; then
    if [[ "$(head -1 <<< "$L")" == "' POLYGON"* ]] && grep -qE '^LINE (-)?\(' <<< "$L" && ! grep -q '^PAINT' <<< "$L" && ! grep -q 'PIXELS IN' <<< "$L"; then
        pass "a polygon outline: ' POLYGON + $(grep -c '^LINE' <<< "$L") LINE rows, no PAINT"
    else
        fail "a polygon outline: [$(tr '\n' '|' <<< "$L")]"
    fi
fi

# --- 2. filled shapes -----------------------------------------------------------------------
chip "$ID_FILLED"
check_filled() { # NAME COMMENT-ERE OUTLINE-ERE
    if [[ "$(head -1 <<< "$L")" =~ $2 ]] && grep -qE "$3" <<< "$L" && grep -qE '^PAINT \([0-9]+, [0-9]+\), _RGB32\(.*\), _RGB32\(' <<< "$L" && ! grep -q 'PIXELS IN' <<< "$L"; then
        pass "$1, filled: $(head -1 <<< "$L"), $(grep -cE '^(LINE|CIRCLE)' <<< "$L") outline rows, $(grep -c '^PAINT' <<< "$L") PAINT"
    else
        fail "$1, filled: [$(tr '\n' '|' <<< "$L" | head -c 600)]"
    fi
}
shape 2 "ROUNDED RECT" 90 20 150 60 && check_filled "a rounded rectangle" "^' ROUNDED RECT" '^LINE'
shape 1 "PIE" 170 20 220 70 && check_filled "a pie" "^' PIE/DONUT" '^CIRCLE \('
shape 3 "TAB" 20 90 80 130 && check_filled "a tab" "^' TAB" '^LINE'
shape 4 "PILL" 100 90 180 120 && check_filled "a pill" "^' PILL" '^LINE'
assert_no_crash

# --- 3. the program draws the picture -------------------------------------------------------
cv_btn 5; save_path "$TC/shapes.bas"
pcmd "save as"; save_path "$TC/shapes.png"
if [[ -s "$TC/shapes.bas" && -s "$TC/shapes.png" ]] && run_bas "$TC/shapes.bas" "$TC/prog-shapes.png"; then
    N=$(ae "$TC/shapes.png" "$TC/prog-shapes.png")
    P=$(magick "$TC/shapes.png" -alpha extract -threshold 0 -format '%[fx:int(mean*w*h+.5)]' info:)
    info "DRAW drew $P pixels; the program $N pixels differently"
    if (( P > 500 && N * 100 <= P * 2 )); then
        pass "shapes.bas, compiled and run, draws DRAW's picture ($N of $P pixels differ: outline runs within half a pixel)"
    else
        KEEP=1; fail "shapes.bas draws $N of $P pixels differently (kept: $TC)"
    fi
else
    KEEP=1; fail "shapes.bas did not run ($TC): $(tail -2 "$TC/run.out" 2>/dev/null)"
fi
screenshot "code-view-shapes"
[[ -n "${KEEP:-}" ]] || rm -rf "$TC"
assert_no_crash
info "=== smart shapes as statements: done ==="
