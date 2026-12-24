#!/bin/bash
# =============================================================================
# ux-bitmap-font.sh — QA test: a form's CSS names one of DRAW's bitmap fonts by
# the name the Text tool's font list shows (Rick 2026-12-21; GUI/UX-DRAW
# UX_host_glyph& -> the library's UX_font_add_glyphs%).
#
#   - three text fields with the same text in a code layer's form (LAYER
#     PROPERTIES): TA and TB in "IDC Topaz1.3.8X8 8x8" (ASSETS/FONTS/BITMAP),
#     TC in a family nobody has (QB64's 8x16)
#   - TA and TB look the same; TA and TC differ (the bitmap font was drawn, not
#     the fallback)
#
# The compiler: QB64-PE at ~/git/qb64pe/qb64pe (else on PATH); skipped when there
# is none. Data goes to a scratch folder (DRAW_DATA_DIR).
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL LAYER_PROPS_PANEL=TRUE TOOLTIPS_DISABLED=TRUE
# =============================================================================
info "=== A form in one of DRAW's bitmap fonts (by its font-list name) ==="
BF_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
BF_DIR="$(mktemp -d /tmp/draw-qa-bmfont-XXXXXX)"
mkdir -p "$BF_DIR/data/DRAW" "$BF_DIR/doc"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$BF_DIR"; return 0 2>/dev/null || exit 0
fi

# -- the fixture: a grey fill; the form is fonts.html beside it --
cat > "$BF_DIR/doc/fonts.draw.bas" <<'EOF'
'$DRAW:LAYER
'$DRAW:SIZE 40 30
'$DRAW:REFRESH MANUAL
$CONSOLE:ONLY
DIM OUTPUT$, W&, H&, IMG&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
W& = VAL(COMMAND$(2)): IF W& < 1 THEN W& = 40
H& = VAL(COMMAND$(3)): IF H& < 1 THEN H& = 30
IMG& = _NEWIMAGE(W&, H&, 32)
_DEST IMG&
LINE (0, 0)-(W& - 1, H& - 1), _RGB32(90, 90, 90), BF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
SYSTEM 0
EOF
cat > "$BF_DIR/doc/fonts.html" <<'EOF'
<!DOCTYPE html>
<html><head><title>FONTS</title><style>
.row { display: flex; align-items: center; margin: 2px 0; }
input.t { width: 150px; font-size: 16px; }
.topaz { font-family: "IDC Topaz1.3.8X8 8x8"; }
.none { font-family: "NO SUCH FONT AT ALL"; }
</style></head><body>
<form id="FONTS">
<div class="row"><input class="t topaz" type="text" name="TA" value="HAX 1"></div>
<div class="row"><input class="t topaz" type="text" name="TB" value="HAX 1"></div>
<div class="row"><input class="t none" type="text" name="TC" value="HAX 1"></div>
</form>
</body></html>
EOF

bf_line() { grep -m1 "^$1 " "$BF_DUMPF" 2>/dev/null; }
bf_vals() { grep '^LPPV ' "$BF_DUMPF" | sed 's/^LPPV //' | tr '\n' ' '; }

BF_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$BF_DIR/data"
export DRAW_DATA_DIR="$BF_DIR/data/DRAW"

# -- the .draw: a batch export renders the layer first (and trusts the source) --
draw_quit; draw_settle
( cd "$DRAW_ROOT" && timeout --foreground -k 5 180 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$BF_DIR/doc/fonts.draw.bas" --export "$BF_DIR/doc/pic.draw" </dev/null >"$BF_DIR/cli.txt" 2>&1 )
if [[ -s "$BF_DIR/doc/pic.draw" ]] && grep -qa drCd "$BF_DIR/doc/pic.draw"; then
    pass "pic.draw saved with its code layer"
else
    fail "no pic.draw: $(tail -3 "$BF_DIR/cli.txt" | tr '\n' ' ')"
    rm -rf "$BF_DIR"; return 0 2>/dev/null || exit 0
fi

draw_quit; draw_settle; rm -f "$BF_DUMPF"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $BF_DIR/doc/pic.draw"
draw_launch 15; wait_for 1.0 "DRAW up on pic.draw"
assert_no_crash
for i in 1 2 3 4 5 6 7 8 9 10; do [[ -n "$(bf_line 'LPPB TC')" ]] && break; hover 300 250; wait_for 0.5 "the form"; done
V=$(bf_vals)
[[ "$V" == *"TA=HAX 1"* && "$V" == *"TC=HAX 1"* ]] && pass "fonts.html is the form: $V" || fail "form values: [$V] [$(bf_line LPP)]"
screenshot "ux-bitmap-font"

read -r _ _ AX AY AW AH <<< "$(bf_line 'LPPB TA')"
read -r _ _ BX BY BW BH <<< "$(bf_line 'LPPB TB')"
read -r _ _ CX CY CW CH <<< "$(bf_line 'LPPB TC')"
if [[ -n "$AX" && -n "$BX" && -n "$CX" ]]; then
    W=$(( AW < CW ? AW : CW )); W=$(( W < BW ? W : BW )); H=$(( AH < CH ? AH : CH )); H=$(( H < BH ? H : BH ))
    park_mouse; wait_for 0.3 "still"
    snap_region "$AX" "$AY" "$W" "$H" "bm-a"; RA="$SNAP_RESULT"
    snap_region "$BX" "$BY" "$W" "$H" "bm-b"; RB="$SNAP_RESULT"
    snap_region "$CX" "$CY" "$W" "$H" "bm-c"; RC="$SNAP_RESULT"
    assert_regions_same "$RA" "$RB" "two fields in the same bitmap font look the same"
    assert_regions_differ "$RA" "$RC" "the bitmap font is drawn, not QB64's 8x16 (the unknown family)"
else
    fail "no field boxes: [$(bf_line 'LPPB TA')] [$(bf_line 'LPPB TB')] [$(bf_line 'LPPB TC')]"
fi
assert_no_crash

draw_quit; draw_settle
if [[ "$BF_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$BF_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$BF_DIR"
DRAW_EXTRA_ARGS=""
