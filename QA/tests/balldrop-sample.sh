#!/bin/bash
# =============================================================================
# balldrop-sample.sh - QA test: SAMPLES/CODE-LAYERS/BALLDROP (the New Year's ball
# drop) outside DRAW: compiles with no unused variable, DEV/code-layers/balldrop-check.py
# (form = program defaults, every setting draws, same CLOCK = same picture, errors
# name their line, SVG logos, the soundtrack's booms on time), the control tables of
# BALLDROP.md are up to date, and it compiles as a window of its own (STANDALONE 1).
# Inside DRAW: code-layer-samples.sh and code-layer-factory-presets.sh. Plays no sound.
# =============================================================================
# QA-LAUNCH: self   (it needs no DRAW)
info "=== Code layers: BALLDROP ==="
BD_DIR="$(mktemp -d /tmp/draw-qa-balldrop-XXXXXX)"
BD_SRC="$DRAW_ROOT/SAMPLES/CODE-LAYERS"
QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$BD_DIR"; return 0 2>/dev/null || exit 0
fi
cp "$BD_SRC/BALLDROP.draw.bas" "$BD_SRC/DRAW-LAYER.BM" "$BD_DIR/"
sed 's/^\$LET STANDALONE = 0/$LET STANDALONE = 1/' "$BD_SRC/BALLDROP.draw.bas" > "$BD_DIR/live.bas"
( cd "$BD_DIR" && "$QB" -w -x BALLDROP.draw.bas -o "$BD_DIR/bd" > qb0.txt 2>&1 )
( cd "$BD_DIR" && "$QB" -w -x live.bas -o "$BD_DIR/live" > qb1.txt 2>&1 )
[[ -x "$BD_DIR/bd" ]] && pass "it compiles" || fail "it does not compile: $(tail -3 "$BD_DIR/qb0.txt" | tr '\n' ' ')"
[[ -x "$BD_DIR/live" ]] && pass "it compiles as a window of its own" || fail "STANDALONE = 1 does not compile: $(tail -3 "$BD_DIR/qb1.txt" | tr '\n' ' ')"
grep -q "Unused variable" "$BD_DIR"/qb?.txt && fail "unused variables: $(grep -A1 "Unused variable" "$BD_DIR"/qb?.txt | tr '\n' ' ')" || pass "no unused variables"
while read -r r t; do
    if [[ "$r" == PASS ]]; then pass "$t"; else fail "$r $t"; fi
done < <(python3 "$DRAW_ROOT/DEV/code-layers/balldrop-check.py" "$BD_DIR/bd" "$BD_DIR" 2>&1)
python3 "$DRAW_ROOT/DEV/code-layers/balldrop-doc.py" --check >/dev/null 2>&1 && pass "BALLDROP.md's control tables fit the form" || fail "BALLDROP.md: run DEV/code-layers/balldrop-doc.py"
rm -rf "$BD_DIR"
