#!/bin/bash
# =============================================================================
# custom-brush-fill-alpha.sh — a soft custom brush TILED by a filled shape keeps
# its colour: the brush taken from a soft picture (Ctrl+B), a filled rectangle
# dragged on a transparent layer with FILL ADJUST on (F8) tiles it pixel by pixel
# (CUSTOM_BRUSH_fill_rect / FILL_ADJ_render_mask_brush), and the tiles
# are the brush's own 50 % red, not darker (TOOLS/CUSTOM-BRUSH.BM).
#
# Found 2026-12-09 after custom-brush-alpha.sh (the stamp): the tile fills (rect /
# ellipse / polygon) and the glyph render still PSET the brush pixel with QB64's
# blend, which on an empty pixel stores the colour times its alpha. They now write
# through PAINT_put_px (straight alpha).
#
# (the stamp test's notes, for the capture half:)
#
# Found 2026-12-09 in the audit after the .draw alpha fix: QB64's blend onto a pixel
# that is not opaque darkens the colour by its alpha (50 % red FF0000 -> 990000 at
# 60 %), and the brush went through it twice - the capture PSET each pixel into the
# new transparent brush image, the stamp _PUTIMAGE'd it onto the layer. The capture
# now writes raw (_DONTBLEND), the stamp lays it over with straight alpha
# (CUSTOM_BRUSH_put_over -> MOVE_image_over / gj_sel_over). And one click stamped
# 3 times (once a frame while held: the brush builds up 50 % -> 75 % -> 88 %) - a
# freehand stroke now stamps a spot once (BRUSH_custom_stamp_once).
#
#   * a 64x64 transparent picture with a 16x16 block of red at 50 % (BGRA 00 00 FF 80)
#   * Ctrl+A, Ctrl+B: the brush; Ctrl+D, Delete: the layer cleared; a filled rectangle tiles it
#   * Ctrl+S, then the file opened and saved again on the command line (that drops
#     the undo history, which still holds the original block): the layer must hold
#     runs of exactly 00 00 FF 80
# QA-OPTIONS: ANTIALIAS=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Custom brush: a soft brush tiles its own colour ==="

CR_DIR="$(mktemp -d /tmp/draw-qa-cbfalpha-XXXXXX)"
CR_PY="$DRAW_ROOT/QA/fixtures/png-chunk.py"
magick -size 64x64 xc:none -fill "rgba(255,0,0,0.502)" -draw "rectangle 24,24 39,39" "PNG32:$CR_DIR/src.png"
# one row of the block, as it must come out of a raw copy
# the reference bytes written out, not drawn by ImageMagick: IM6 rounds alpha 0.502 to 0x81
python3 -c 'import sys; open(sys.argv[1], "wb").write(bytes([0, 0, 255, 128]) * 16)' "$CR_DIR/row.bgra"

draw_quit
draw_settle
DRAW_EXTRA_ARGS="$CR_DIR/src.png"
draw_launch 15
wait_for 1.5 "picture loaded"
assert_no_crash
source "$DRAW_ROOT/QA/dock-lib.sh"
dk_begin
# canvas px -> screen (the dump's zoom % and canvas origin): the drag must cover the block
read -r _ Z _ _ _ <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"
read -r _ OX OY <<< "$(grep -m1 '^CVORG ' "$DK_DUMP")"
sx() { echo $(( OX + $1 * Z / 100 + Z / 200 )); }
sy() { echo $(( OY + $1 * Z / 100 + Z / 200 )); }
info "zoom $Z %, canvas origin $OX,$OY"

wake_draw; key ctrl+a; wait_for 0.5 "Select All"
wake_draw; key ctrl+b; wait_for 1.0 "custom brush captured"
wake_draw; key ctrl+d; wait_for 0.4 "deselected"
wake_draw; key Delete; wait_for 0.6 "layer cleared"
wake_draw; key F8; wait_for 0.3 "Fill Adjust on (the per-pixel tile writes; without it the tiles are stamps - custom-brush-alpha)"
wake_draw; key shift+r; wait_for 0.4 "Rectangle filled (tiles the custom brush)"
drag "$(sx 1)" "$(sy 1)" "$(sx 62)" "$(sy 62)"   # (most of the 64 x 64 canvas)
wait_for 1.0 "tiled, adjusting"
# (2026-12-24: while it is adjusted the pointer has no brush on it, which hid the handles; after, it is back)
near() { hover "$(sx $1)" "$(sy $2)"; hover "$(( $(sx $1) + 1 ))" "$(sy $2)"; dk_settle; snap_region "$(( OX + 25 * Z / 100 ))" "$(( OY + 25 * Z / 100 ))" $(( Z / 25 )) $(( Z / 25 )) "$3"; }
near 32 32 fa-over; A=$SNAP_RESULT; near 52 8 fa-away; B=$SNAP_RESULT
assert_regions_same "$A" "$B" "Fill Adjust: no brush at the pointer" 0
key Return; wait_for 0.8 "Fill Adjust committed"
near 32 32 kept-over; A=$SNAP_RESULT; near 52 8 kept-away; B=$SNAP_RESULT
assert_regions_differ "$A" "$B" "kept: the brush is at the pointer again" 3
screenshot "custom-brush-fill-alpha"
wake_draw; key ctrl+s; wait_for 2.0 "saved"
assert_no_crash
draw_quit
draw_settle

mkdir -p "$CR_DIR/home"
( cd "$DRAW_ROOT" && HOME="$CR_DIR/home" XDG_CONFIG_HOME="$CR_DIR/home/.config" APPDATA="$CR_DIR/home/.config" XDG_DATA_HOME="$CR_DIR/home/.local/share" DRAW_DATA_DIR="$CR_DIR/home/.local/share/DRAW" \
    XDG_CACHE_HOME="$CR_DIR/home/.cache" LOCALAPPDATA="$CR_DIR/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$CR_DIR/src.png" --export "$CR_DIR/out.draw" </dev/null >"$CR_DIR/cli.txt" 2>&1 )
CR_TY=$(python3 "$CR_PY" types "$CR_DIR/src.png" 2>&1)
[[ "$CR_TY" == *drAw* ]] && pass "Ctrl+S wrote the project into the PNG" || fail "src.png after Ctrl+S: chunks '$CR_TY'"
CR_RUNS=$(python3 "$CR_PY" runs "$CR_DIR/out.draw" 3 2>&1 | tr " " "\n" | grep "^0000" | tr "\n" " ")
info "red runs on the layer: ${CR_RUNS:-none}"
case " $CR_RUNS " in
    *" 0000ff80 "*) pass "the tiles on the transparent layer are the brush's own 50 % red (00 00 FF 80), not darkened" ;;
    *) fail "no exact 50 % red (00 00 FF 80) on the layer after capture + tiled fill - red runs: ${CR_RUNS:-none}" ;;
esac

DRAW_EXTRA_ARGS=""
# (no relaunch: the runner starts every test on a fresh DRAW)
rm -rf -- "${CR_DIR:?}"
info "=== custom brush fill alpha: done ==="
