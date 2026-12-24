#!/bin/bash
# =============================================================================
# code-layer-factory-presets.sh — QA test: a sample's factory presets
# (ASSETS/PRESETS/CODE-LAYERS/<FORM ID>/*.uxp) reach LAYER PROPERTIES (Rick
# 2026-12-15: "create a bunch of factory presets for these awesome code-layers").
#
#  1. RINGS opened with an empty data folder: its presets folder gets every factory
#     preset (LPPR_seed), the bar counts them (LPPC), the .factory-copied list names them
#  2. the wheel over the PRESET dropdown applies the first one (A-Z): the form's
#     values are that file's
#  3. a factory preset deleted, DRAW opened again: it stays deleted (copied once per name)
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL LAYER_PROPS_PANEL=TRUE TOOLTIPS_DISABLED=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code layers: factory presets ==="
FP_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
FP_DIR="$(mktemp -d /tmp/draw-qa-facpre-XXXXXX)"
mkdir -p "$FP_DIR/data/DRAW" "$FP_DIR/doc"
FACT="$DRAW_ROOT/ASSETS/PRESETS/CODE-LAYERS/RINGS"
PRESETS="$FP_DIR/data/DRAW/CODE-LAYERS/PRESETS/RINGS"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$FP_DIR"; return 0 2>/dev/null || exit 0
fi
cp "$DRAW_ROOT"/SAMPLES/CODE-LAYERS/RINGS.* "$DRAW_ROOT"/SAMPLES/CODE-LAYERS/DRAW-LAYER.BM "$FP_DIR/doc/"
NF=$(ls "$FACT"/*.uxp | wc -l)

fp_line() { grep -m1 "^$1 " "$FP_DUMPF" 2>/dev/null; }
fp_read() {
    { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2
    # LPPC <preset name> <amount> <count> <dropdown> - a name may hold spaces: the first
    # two number tokens after it are the amount and the count
    read -r CUR AMT NP DROP <<< "$(fp_line LPPC | awk '{ for (i = 3; i < NF; i++) if ($i ~ /^[0-9]+$/ && $(i+1) ~ /^[0-9]+$/) { n = ""; for (j = 2; j < i; j++) n = n (j > 2 ? "_" : "") $j; d = ""; for (j = i + 2; j <= NF; j++) d = d (j > i + 2 ? "_" : "") $j; print n, $i, $(i+1), d; exit } }')"
    CUR=${CUR//_/ }; DROP=${DROP//_/ }
    PKEY=$(fp_line LPPP | cut -d' ' -f2)
}
fp_val() { sed -n "s/^LPPV $1=//p" "$FP_DUMPF" | head -1; }

FP_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$FP_DIR/data"
export DRAW_DATA_DIR="$FP_DIR/data/DRAW"

draw_quit; draw_settle
( cd "$DRAW_ROOT" && timeout --foreground -k 5 180 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$FP_DIR/doc/RINGS.draw.bas" --export "$FP_DIR/doc/pic.draw" </dev/null >"$FP_DIR/cli.txt" 2>&1 )
if [[ ! -s "$FP_DIR/doc/pic.draw" ]]; then
    fail "no pic.draw: $(tail -3 "$FP_DIR/cli.txt" | tr '\n' ' ')"
    rm -rf "$FP_DIR"; return 0 2>/dev/null || exit 0
fi
rm -f "$FP_DUMPF"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $FP_DIR/doc/pic.draw"
draw_launch 15; wait_for 2.0 "DRAW up"
assert_no_crash
fp_read

# -- 1. seeded --
N=$(ls "$PRESETS"/*.uxp 2>/dev/null | wc -l)
[[ "$PKEY" == RINGS ]] && pass "the form's presets folder: RINGS" || fail "LPPP '$PKEY'"
(( NF >= 4 && N == NF )) && pass "every factory preset copied in: $N of $NF" || fail "presets folder holds $N, the factory $NF"
[[ "$NP" == "$NF" ]] && pass "the bar counts them: $NP" || fail "LPPC: cur $CUR presets $NP"
[[ $(grep -c . "$PRESETS/.factory-copied" 2>/dev/null) == "$NF" ]] && pass ".factory-copied names all $NF" || fail ".factory-copied: $(tr '\n' ',' < "$PRESETS/.factory-copied" 2>/dev/null)"

# -- 2. the wheel over PRESET applies the first (A-Z) --
FIRST=$(basename "$(ls "$FACT"/*.uxp | head -1)" .uxp)
read -r _ _ x y w h <<< "$(fp_line "LPPX PRESET")"
if [[ -n "$w" ]]; then
    hover $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.3 "over PRESET"
    scroll_down $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.8 "wheel"
    fp_read
    WANT_RINGS=$(sed -n 's/^RINGS=//p' "$FACT/$FIRST.uxp"); WANT_PAL=$(sed -n 's/^PALETTE=//p' "$FACT/$FIRST.uxp")
    [[ "$CUR" == "$FIRST" ]] && [[ "$(fp_val RINGS)" == "$WANT_RINGS" && "$(fp_val PALETTE)" == "$WANT_PAL" ]] \
        && pass "the wheel over PRESET: $FIRST applied (RINGS=$WANT_RINGS PALETTE=$WANT_PAL)" \
        || fail "after the wheel: cur '$CUR' dropdown '$DROP' RINGS=$(fp_val RINGS) PALETTE=$(fp_val PALETTE) (wanted $FIRST: $WANT_RINGS $WANT_PAL)"
else
    fail "no PRESET control in the bar [$(grep '^LPPX' "$FP_DUMPF" | tr '\n' ' ')]"
fi
screenshot "code-layer-factory-presets"

# -- 3. a deleted one stays deleted --
GONE=$(basename "$(ls "$FACT"/*.uxp | tail -1)")
draw_quit; draw_settle
rm -f "$PRESETS/$GONE"
rm -f "$FP_DUMPF"
draw_launch 15; wait_for 2.0 "DRAW up again"
fp_read
[[ ! -f "$PRESETS/$GONE" && "$NP" == $(( NF - 1 )) ]] && pass "deleted $GONE stays deleted ($NP presets)" || fail "after deleting $GONE: file $( [[ -f "$PRESETS/$GONE" ]] && echo back || echo gone ), $NP presets"
assert_no_crash

draw_quit; draw_settle
if [[ "$FP_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$FP_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
DRAW_EXTRA_ARGS=""
rm -rf "$FP_DIR"
info "=== Code layers: factory presets done ==="
