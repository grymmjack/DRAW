#!/bin/bash
# =============================================================================
# code-layer-standalone.sh — QA test: a code layer that also runs on its own with its
# form (SAMPLES/CODE-LAYERS/MOIRE.draw.bas, ASSETS/CODE/DRAW-LAYER-FORM.BI/BM, DRAW GUI
# SDK M4-3).
#
#   - in DRAW: it exports to a .draw, opens with its form in LAYER PROPERTIES (its
#     '$UX:INPUT values), renders (its window stays hidden: $SCREENHIDE), no note
#   - built by hand and run with no arguments: a window with the picture and the same
#     form (DRAW_FORM_SHOT saves it after a second: 620 x 420 for '$DRAW:SIZE 320 200)
#   - run with an output file: no window, that PNG at the size given
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code layers: a program with its own form, in DRAW and on its own ==="
SA_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
SA_DIR="$(mktemp -d /tmp/draw-qa-standalone-XXXXXX)"
mkdir -p "$SA_DIR/data/DRAW" "$SA_DIR/doc"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$SA_DIR"; return 0 2>/dev/null || exit 0
fi

if [[ ! -f "$DRAW_ROOT/includes/QB64_GJ_LIB/UX/native/ux_link.bi" ]]; then   # (make builds it; a checkout with a copied DRAW has none)
    skip "the UX library is not built in this checkout (includes/QB64_GJ_LIB/UX/native/build.sh)"
    rm -rf "$SA_DIR"; return 0 2>/dev/null || exit 0
fi

# the sample and its includes; the UX library's path made absolute (the sample's is relative)
UXP="$(native_path "$DRAW_ROOT")/includes/QB64_GJ_LIB/UX"   # (written into the program: [Windows] C:/..., not /c/...)
# (the sample ships with $Let STANDALONE = 0 - no library needed in DRAW; e4a56561):
# on, it opens its own window with its form when run by hand - what this test is for
sed -e "s|'\$INCLUDE:'../../includes/QB64_GJ_LIB/UX/|'\$INCLUDE:'$UXP/|" -e 's/^\$Let STANDALONE = 0/$Let STANDALONE = 1/' \
    "$DRAW_ROOT/SAMPLES/CODE-LAYERS/MOIRE.draw.bas" > "$SA_DIR/doc/MOIRE.draw.bas"
grep -q '^\$Let STANDALONE = 1' "$SA_DIR/doc/MOIRE.draw.bas" || fail "MOIRE.draw.bas: no \$Let STANDALONE switch to turn on"
cp "$DRAW_ROOT"/SAMPLES/CODE-LAYERS/DRAW-LAYER.BM "$DRAW_ROOT"/SAMPLES/CODE-LAYERS/DRAW-LAYER-FORM.BI "$DRAW_ROOT"/SAMPLES/CODE-LAYERS/DRAW-LAYER-FORM.BM "$SA_DIR/doc/"
if cmp -s "$DRAW_ROOT/ASSETS/CODE/DRAW-LAYER-FORM.BM" "$DRAW_ROOT/SAMPLES/CODE-LAYERS/DRAW-LAYER-FORM.BM" \
    && cmp -s "$DRAW_ROOT/ASSETS/CODE/DRAW-LAYER-FORM.BI" "$DRAW_ROOT/SAMPLES/CODE-LAYERS/DRAW-LAYER-FORM.BI"; then
    pass "the sample's DRAW-LAYER-FORM copies = ASSETS/CODE's"
else fail "SAMPLES/CODE-LAYERS/DRAW-LAYER-FORM.BI / .BM differ from ASSETS/CODE's"; fi

sa_line() { grep -m1 "^$1 " "$SA_DUMPF" 2>/dev/null; }
sa_val() { sed -n "s/^LPPV $1=//p" "$SA_DUMPF" | head -1; }
sa_idle() { # SECS
    local t=0
    while (( t < $1 * 2 )); do
        { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2
        read -r _ SA_J SA_R _ <<< "$(sa_line CLAYJ)"
        read -r _ _ _ SA_B _ <<< "$(sa_line CLAY)"
        [[ "$SA_J" == 0 && "${SA_B:-0}" == 0 ]] && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
png_size() { file "$1" 2>/dev/null | grep -oE '[0-9]+ x [0-9]+' | head -1; }

SA_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$SA_DIR/data"
export DRAW_DATA_DIR="$SA_DIR/data/DRAW"

# -- in DRAW
draw_quit; draw_settle
( cd "$DRAW_ROOT" && timeout --foreground -k 5 300 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$SA_DIR/doc/MOIRE.draw.bas" --export "$SA_DIR/doc/MOIRE.draw" </dev/null >"$SA_DIR/cli.txt" 2>&1 )
if [[ -s "$SA_DIR/doc/MOIRE.draw" ]] && grep -qa drCd "$SA_DIR/doc/MOIRE.draw"; then
    pass "MOIRE.draw.bas exports to a .draw (compiled with the UX library, run with its window hidden)"
    draw_quit; draw_settle; rm -f "$SA_DUMPF"
    DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $SA_DIR/doc/MOIRE.draw"
    draw_launch 15; wait_for 1.0 "DRAW up on MOIRE.draw"
    assert_no_crash
    sa_idle 120 || fail "not idle after opening: [$(sa_line CLAYJ)] [$(sa_line CLAY)]"
    V=$(grep '^LPPV ' "$SA_DUMPF" | sed 's/^LPPV //' | tr '\n' ' ')
    [[ "$(sa_line LPP)" == "LPP -1 "*" -1 "* && "$(sa_val SHAPE)" == RINGS && "$(sa_val SPACING)" == 9 && "$(sa_val INK)" == "#F0E6C8" ]] \
        && pass "its form in LAYER PROPERTIES: $V" || fail "the form: [$(sa_line LPP)] $V"
    NOTE="$(sa_line LPPN)$(sa_line LPPM)"
    [[ -z "$NOTE" ]] && pass "no note under the form (it rendered)" || fail "$NOTE"
    screenshot "code-layer-standalone-in-draw"
else
    fail "no MOIRE.draw from the export: $(tail -3 "$SA_DIR/cli.txt" | tr '\n' ' ')"
fi
draw_quit; draw_settle

# -- on its own
# ([Windows] QB64-PE adds .exe: MOIRE.draw.run became MOIRE.draw.run.exe, which looks for MOIRE.draw.run.bas)
SA_EXE=MOIRE.draw.run; command -v cygpath >/dev/null && SA_EXE=MOIRE.draw.exe
if "$QB" -w -x -m "$SA_DIR/doc/MOIRE.draw.bas" -o "$SA_DIR/doc/$SA_EXE" >"$SA_DIR/build.txt" 2>&1 && [[ -x "$SA_DIR/doc/$SA_EXE" ]]; then
    pass "MOIRE.draw.bas builds by hand"
    ( cd "$SA_DIR/doc" && DRAW_FORM_SHOT="$SA_DIR/form.png" timeout -k 3 60 "./$SA_EXE" </dev/null >"$SA_DIR/run1.txt" 2>&1 )
    S=$(png_size "$SA_DIR/form.png")
    [[ "$S" == "620 x 420" ]] && pass "run with no arguments: its window, the picture beside its form ($S)" || fail "the window shot: '$S' [$(tail -2 "$SA_DIR/run1.txt" | tr '\n' ' ')]"
    ( cd "$SA_DIR/doc" && timeout -k 3 60 "./$SA_EXE" "$SA_DIR/out.png" 160 100 </dev/null >"$SA_DIR/run2.txt" 2>&1 )
    S=$(png_size "$SA_DIR/out.png")
    [[ "$S" == "160 x 100" ]] && pass "run with an output file: that PNG, 160 x 100, no window" || fail "out.png: '$S' [$(tail -2 "$SA_DIR/run2.txt" | tr '\n' ' ')]"
else
    fail "MOIRE.draw.bas does not build: $( { grep -iE 'error' "$SA_DIR/build.txt" || tail -4 "$SA_DIR/build.txt"; } | head -4 | tr '\r\n' '  ')"
fi

if [[ "$SA_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$SA_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$SA_DIR"
DRAW_EXTRA_ARGS=""
