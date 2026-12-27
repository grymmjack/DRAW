#!/bin/bash
# =============================================================================
# soft-fg-3d-text.sh — the 3D TEXT smart shape with antialiased letters on a
# transparent layer: the soft edges of the front face keep the face's colour
# (TOOLS/SS-3D-TEXT.BM).
#
# Found 2026-12-09 (after R4-87, the text layer): the front face is a glyph mask
# printed onto transparent black and then mapped onto the layer with QB64's blend,
# and the blend mixes a soft pixel with the RGB under it - black on an empty pixel.
# Every antialiased edge came out dark: a standalone probe (red "O", DejaVu Sans 32)
# had 138 of 140 soft edge pixels darker than red. Fixed by giving the mask's empty
# pixels the face colour at alpha 0, and the empty layer pixels under the face too
# while it is mapped (TL_tint_clear / TL_tint_reset): 0 of 140. Each half alone
# still left 120-132 dark. In DRAW the shape's own antialiasing (SSAA) averages most
# of it away: here, Tiny5 at 13 px, the old build left 1 of 18 soft edge pixels dark.
#
#   picture: 64x64, opaque red; the FG picked from it, the layer cleared
#   T: the Text bar's AA on (Tiny5 at 13 px: soft edges); Tool Options KIND 3D TEXT,
#   a press asks for the text ("HH"), a drag draws it; Ctrl+S; the layer written
#   on the command line (--export-layers: its own pixels)
#   - no soft pixel (alpha 1..254) is darker than the darkest opaque shade of the shape:
#     an edge between two shades mixes them, an edge blended with black is darker
# Dump: SELBAR on ... tool; SELBARC id x y w trackX; TEXTBAR ... aaLineTop aaBtnX.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE SELECTION_BAR=TRUE ANTIALIAS=TRUE FONT_DEFAULT_SIZE=13
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== 3D TEXT: antialiased edges keep the face colour ==="

T3_DIR="$(mktemp -d /tmp/draw-qa-soft3dtext-XXXXXX)"
magick -size 64x64 "xc:rgba(255,0,0,1)" "PNG32:$T3_DIR/src.png"

ROW_H=14     # THEME.TEXT_BAR_ROW_HEIGHT (the stock theme)
ID_K0=66     # the KIND chips, 0-9 (GUI/SEL-BAR.BI)
TOOL_3DT=109 # TOOL_SS_3D_TEXT
sb_read() { read -r _ S_ON _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ S_TOOL _ <<< "$(grep -m1 '^SELBAR ' "$DK_DUMP")"; }
sbc() { C_ID=""; read -r _ C_ID C_X C_Y C_W _ <<< "$(grep -m1 "^SELBARC $1 " "$DK_DUMP")"; [[ -n "$C_ID" ]]; }
settle() { wait_for 0.4 "$1"; dk_park; dk_settle; sb_read; }

draw_quit; draw_settle
DRAW_EXTRA_ARGS="$T3_DIR/src.png"; draw_launch 15
wait_for 1.5 "picture loaded"; assert_no_crash
dk_begin

# the red FG (leave the picker with B: it takes R itself)
wake_draw; key i; wait_for 0.4 "Picker"; click "$CANVAS_CX" "$CANVAS_CY"; wait_for 0.4 "picked"
key b; wait_for 0.4 "Brush"
wake_draw; key ctrl+a; wait_for 0.4 "Select All"; key Delete; wait_for 0.4 "cleared"; key ctrl+d; wait_for 0.3 "deselected"

# the Text bar's AA on (the 3D text takes the Text tool's font settings)
wake_draw; key t; settle "Text tool"
if TB=$(grep -m1 '^TEXTBAR ' "$DK_DUMP"); then
    read -r -a T <<< "$TB"; click $(( T[12] + 3 )) $(( T[11] + 5 )); settle "AA on"
else
    fail "no TEXTBAR dump line"
fi
wake_draw; key b; wait_for 0.4 "Brush"
wake_draw; key s; settle "smart shapes"
if sbc $(( ID_K0 + 9 )); then click $(( C_X + C_W / 2 )) $(( C_Y + ROW_H / 2 )); settle "KIND 3D TEXT"; fi
if (( S_TOOL != TOOL_3DT )); then
    fail "KIND 3D TEXT: tool $S_TOOL (wanted $TOOL_3DT)"; assert_no_crash; rm -rf -- "${T3_DIR:?}"; exit 0
fi
pass "Tool Options KIND: 3D TEXT"

# the first press asks for the text; then a drag draws it
wake_draw; click "$CANVAS_CX" "$CANVAS_CY"; wait_for 1.0 "3D TEXT box"
type_text "HH"; wait_for 0.4 "typed"; key Return Return; wait_for 1.0 "mesh built"
wake_draw; drag $(( CANVAS_CX - 25 )) $(( CANVAS_CY - 25 )) $(( CANVAS_CX + 25 )) $(( CANVAS_CY + 25 )); wait_for 1.0 "3D text drawn"
screenshot "soft-fg-3d-text"
wake_draw; key ctrl+s; wait_for 2.0 "saved"
assert_no_crash
draw_quit; draw_settle

mkdir -p "$T3_DIR/home" "$T3_DIR/layers"
( cd "$DRAW_ROOT" && HOME="$T3_DIR/home" XDG_CONFIG_HOME="$T3_DIR/home/.config" APPDATA="$T3_DIR/home/.config" XDG_DATA_HOME="$T3_DIR/home/.local/share" DRAW_DATA_DIR="$T3_DIR/home/.local/share/DRAW" \
    XDG_CACHE_HOME="$T3_DIR/home/.cache" LOCALAPPDATA="$T3_DIR/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$T3_DIR/src.png" --export-layers "$T3_DIR/layers" </dev/null >/dev/null 2>&1 )
T3_PNG=$(find "$T3_DIR/layers" -name '*.png' | head -1)
if [[ -z "$T3_PNG" ]]; then
    fail "--export-layers wrote no layer PNG"
else
    T3_OUT=$(magick "$T3_PNG" -depth 8 txt:- 2>/dev/null | python3 -c '
import re, sys
opaque, soft = set(), []
for ln in sys.stdin:
    m = re.search(r"#([0-9A-Fa-f]{8})", ln)
    if not m: continue
    v = int(m.group(1), 16); a = v & 255; rgb = v >> 8
    if a == 255: opaque.add(rgb)
    elif a: soft.append(rgb)
# darker than the darkest opaque shade: a mix of two shades lies between them, a blend
# with black below them all
lum = lambda c: ((c >> 16) & 255) + ((c >> 8) & 255) + (c & 255)
floor = min(lum(o) for o in opaque) if opaque else 0
dark = [c for c in soft if lum(c) < floor - 6]
print(len(soft), len(dark), len(opaque))')
    read -r T3_SOFT T3_DARK T3_OPQ <<< "$T3_OUT"
    info "layer: ${T3_SOFT:-?} soft pixels, ${T3_DARK:-?} of them darker than the darkest of the shape's ${T3_OPQ:-?} opaque colours"
    if (( ${T3_SOFT:-0} < 10 )); then
        fail "only ${T3_SOFT:-0} soft pixels - the AA did not reach the 3D text?"
    elif (( T3_DARK == 0 )); then
        pass "the antialiased edges keep the shape's colours ($T3_DARK of $T3_SOFT soft pixels darker)"
    else
        fail "$T3_DARK of $T3_SOFT soft edge pixels darkened (QB64's blend onto empty pixels)"
    fi
fi

DRAW_EXTRA_ARGS=""
# (no relaunch: the runner starts every test on a fresh DRAW)
rm -rf -- "${T3_DIR:?}"
info "=== soft 3D text: done ==="
