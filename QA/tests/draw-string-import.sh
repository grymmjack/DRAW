#!/bin/bash
# =============================================================================
# draw-string-import.sh — QA test: IMPORT DRAW STRINGS FROM A PROGRAM (File > QUICKBASIC,
# action 2956, --draw-string-import / --draw-string-import-one; TOOLS/DRAW-STR's scanner
# DSTR_scan_bas% + TOOLS/DRAW-STR-RUN DSTRX_import%; PLANS/DRAW-STRING.md phase 5).
#   1. a program (a 32-bit screen, PRESET, two DRAWs - one built from a string variable and a
#      VARPTR$ of a number): --draw-string-import makes 2 layers, --draw-string-import-one 1;
#      both pictures are the program's own picture (compiled by qb64pe and run headless, when
#      there is one): the second layer starts where the first left the pen and its colour
#   2. a DRAW with a variable it cannot know: that one left out, the console says why
#   3. no DRAW in it: exit 1, the console says so
#   4. the GUI: the command palette's IMPORT DRAW STRINGS, the file typed into the dialog,
#      the pick menu (EACH ITS OWN LAYER, then only the second DRAW); one undo step each
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# QA-TIMEOUT: 300
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING import from a program ==="

TC="$(mktemp -d /tmp/draw-qa-dsim-XXXXXX)"
mkdir -p "$TC/home"
QB="${QB64PE:-$HOME/git/qb64pe/qb64pe}"
D="$DRAW_ROOT/QA/.dock-dump.txt"

run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
said() { grep -v '^$' "$TC/$1.out" | sed 's/\x1b\[[0-9;]*m//g' | grep -i "$2" | tail -1; }
NEW=(--new vga --new-set WIDTH=64 --new-set HEIGHT=48)
flat() { magick "$1" -background black -flatten "$2"; }
differ() { magick compare -metric AE "$1" "$2" null: 2>&1 | cut -d' ' -f1; }
lit() { magick "$1" -fill white +opaque black -format "%[fx:round(mean*w*h)]" info: 2>/dev/null; }

cat > "$TC/prog.bas" <<'B'
' two DRAWs on a 32-bit screen
SCREEN _NEWIMAGE(64, 48, 32)
PRESET (5, 5)
DRAW "C4294901760 R20 D20 L20 U20"
s$ = "E8 F8"
n% = 6
DRAW "BM+30,0 C4294967040 " + s$ + " D=" + VARPTR$(n%)
B
printf 'DRAW "R5" + mystery$\nDRAW "U5"\n' > "$TC/bad.bas"
printf 'PRINT "no drawing here"\n' > "$TC/none.bas"

# -- 1. each / one --
run each "${NEW[@]}" --draw-string-import "$TC/prog.bas" --export "$TC/each.png" --export "$TC/each.draw.bas"
[[ "$(rc each)" == 0 && "$(grep -c '^_PUTIMAGE (0, 0), dstr_layer&' "$TC/each.draw.bas" 2>/dev/null)" == 2 ]] \
    && pass "--draw-string-import: 2 DRAW STRING layers - $(said each imported)" || fail "each: exit $(rc each), $(said each .)"
run one "${NEW[@]}" --draw-string-import-one "$TC/prog.bas" --export "$TC/one.png" --export "$TC/one.draw.bas"
[[ "$(rc one)" == 0 && "$(grep -c '^_PUTIMAGE (0, 0), dstr_layer&' "$TC/one.draw.bas" 2>/dev/null)" == 1 ]] \
    && pass "--draw-string-import-one: 1 layer - $(said one imported)" || fail "one: exit $(rc one), $(said one .)"
grep -q 'VARPTR\$' "$TC/each.draw.bas" && grep -q 'E8 F8' "$TC/each.draw.bas" \
    && pass "the VARPTR\$ and the string variable's value came along" || fail "each program: $(grep -n DRAW "$TC/each.draw.bas" | tr '\n' '|')"
flat "$TC/each.png" "$TC/each-f.png"; flat "$TC/one.png" "$TC/one-f.png"
[[ "$(differ "$TC/each-f.png" "$TC/one-f.png")" == 0 && "$(lit "$TC/each-f.png")" -gt 60 ]] \
    && pass "each and one draw the same picture ($(lit "$TC/each-f.png") lit)" || fail "each vs one: $(differ "$TC/each-f.png" "$TC/one-f.png") differ"
if [[ -x "$QB" ]]; then
    { echo '$CONSOLE:ONLY'; sed 's/^SCREEN _NEWIMAGE(64, 48, 32)$/DIM qa_s\&: qa_s\& = _NEWIMAGE(64, 48, 32): _DEST qa_s\&/' "$TC/prog.bas"; echo "_SAVEIMAGE \"$(native_path "$TC/prog.png")\", qa_s&"; } > "$TC/progq.bas"
    if "$QB" -w -x -o "$TC/prog.run" "$TC/progq.bas" >"$TC/qb.log" 2>&1; then
        env -u DISPLAY -u WAYLAND_DISPLAY timeout 20 "$TC/prog.run" >/dev/null 2>&1
        flat "$TC/prog.png" "$TC/prog-f.png"
        N=$(differ "$TC/each-f.png" "$TC/prog-f.png")
        [[ "$N" == 0 ]] && pass "the program itself (qb64pe, run headless) draws the same pixels" || fail "against the program: $N px differ"
    else
        fail "the test program does not compile: $(grep -ai 'error\|line' "$TC/qb.log" | head -2 | tr '\n' ' ')"
    fi
else
    info "no qb64pe at $QB - not compared with the program's own picture"
fi

# -- 2. one left out --
run bad "${NEW[@]}" --draw-string-import "$TC/bad.bas" --export "$TC/bad.draw.bas"
[[ "$(rc bad)" == 0 ]] && said bad imported | grep -q "1 left out.*mystery" \
    && pass "an unknown variable: that DRAW left out - $(said bad imported)" || fail "bad: exit $(rc bad), $(said bad .)"

# -- 3. none --
run none "${NEW[@]}" --draw-string-import "$TC/none.bas" --export "$TC/none.png"
[[ "$(rc none)" == 1 ]] && said none failed | grep -qi "no DRAW statement" && pass "no DRAW: exit 1 - $(said none failed)" || fail "none: exit $(rc none), $(said none .)"

# -- 4. the GUI --
dl_n() { grep '^CLAY ' "$D" | grep -c '(DRAW@'; }
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() {
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
        st; grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
modal_row() { local l x y w h; RX=""; l=$(grep -m1 "^ROW $1 " "$D.modal" 2>/dev/null | tr -d '\r'); [[ -n "$l" ]] || return 1; read -r _ _ x y w h <<< "$l"; RX=$(( x + w / 2 )); RY=$(( y + h / 2 )); }
modal_kind() { tr -d '\r' < "$D.modal" 2>/dev/null | awk '/^MODAL /{print $2; exit}'; }
imp() { # ROW-VALUE: import prog.bas through the dialog and pick that row
    rm -f "$D.modal"
    ds_cmd "import draw strings"; wait_for 1.0 "the open dialog"
    type_text "prog.bas"; wait_for 0.4 "typed"; key Return Return; wait_for 1.0 "the pick menu"
    [[ "$(modal_kind)" == dsimport ]] || { fail "no pick menu (modal [$(modal_kind)])"; return 1; }
    modal_row "$1" || { fail "no row $1: $(tr -d '\r' < "$D.modal" | tr '\n' '|')"; return 1; }
    hover "$RX" "$RY"; wait_for 0.3 "hover"; click "$RX" "$RY"; wait_for 1.0 "imported"; st
}
draw_quit
draw_settle
DRAW_EXTRA_ARGS="--option LAST_DIR_OPEN=$TC"
draw_launch 15
wait_for 1.5 "launched"
assert_no_crash
st
N0=$(dl_n)
if imp 2; then
    [[ "$(dl_n)" == $(( N0 + 2 )) ]] && pass "EACH ITS OWN LAYER: 2 DRAW STRING layers" || fail "each: $(dl_n) DRAW layers (had $N0)"
    key ctrl+z; wait_for 0.8 "undo"; st
    [[ "$(dl_n)" == "$N0" ]] && pass "one Ctrl+Z takes both away" || fail "after Ctrl+Z: $(dl_n) DRAW layers"
    key ctrl+y; wait_for 0.8 "redo"; st
    [[ "$(dl_n)" == $(( N0 + 2 )) ]] && pass "one Ctrl+Y brings both back" || fail "after Ctrl+Y: $(dl_n) DRAW layers"
    key ctrl+z; wait_for 0.8 "undo again"; st
fi
if imp 102; then
    L=$(grep '^CLAY ' "$D" | grep '(DRAW@' | head -1)
    [[ "$(dl_n)" == $(( N0 + 1 )) && "$L" == *"DRAW@5,5"* ]] && pass "only the second DRAW: 1 layer, starting where the first left the pen (5,5)" \
        || fail "second only: $(dl_n) layers, [$L]"
fi
assert_no_crash
rm -rf "$TC"
draw_quit
DRAW_EXTRA_ARGS=""
info "=== DRAW STRING import PASSED ==="
