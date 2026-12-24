#!/bin/bash
# =============================================================================
# custom-brush-alpha.sh — a custom brush keeps its semi-transparent pixels: taken
# from a soft picture (Ctrl+B) and stamped onto a transparent layer, the stamp is
# the same colour, not darker (TOOLS/CUSTOM-BRUSH.BM).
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
#   * Ctrl+A, Ctrl+B: the brush; Ctrl+D, Delete: the layer cleared; a stamp on it
#   * Ctrl+S, then the file opened and saved again on the command line (that drops
#     the undo history, which still holds the original block): the layer must hold
#     16-pixel runs of exactly 00 00 FF 80
# QA-OPTIONS: ANTIALIAS=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Custom brush: a soft brush stamps its own colour ==="

CR_DIR="$(mktemp -d /tmp/draw-qa-cbralpha-XXXXXX)"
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

wake_draw; key ctrl+a; wait_for 0.5 "Select All"
wake_draw; key ctrl+b; wait_for 1.0 "custom brush captured"
wake_draw; key ctrl+d; wait_for 0.4 "deselected"
wake_draw; key Delete; wait_for 0.6 "layer cleared"
wake_draw
# ONE click = one stamp (a drag lays several on the spot: 50 % over 50 % ... -> opaque)
click "$CANVAS_CX" "$CANVAS_CY"
wait_for 1.0 "stamped"
screenshot "custom-brush-alpha"
wake_draw; key ctrl+s; wait_for 2.0 "saved"
assert_no_crash
draw_quit
draw_settle

mkdir -p "$CR_DIR/home"
( cd "$DRAW_ROOT" && HOME="$CR_DIR/home" XDG_CONFIG_HOME="$CR_DIR/home/.config" APPDATA="$CR_DIR/home/.config" XDG_DATA_HOME="$CR_DIR/home/.local/share" DRAW_DATA_DIR="$CR_DIR/home/.local/share/DRAW" \
    XDG_CACHE_HOME="$CR_DIR/home/.cache" LOCALAPPDATA="$CR_DIR/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$CR_DIR/src.png" --export "$CR_DIR/out.draw" </dev/null >"$CR_DIR/cli.txt" 2>&1 )
CR_TY=$(python3 "$CR_PY" types "$CR_DIR/src.png" 2>&1)
[[ "$CR_TY" == *drAw* ]] && pass "Ctrl+S wrote the project into the PNG" || fail "src.png after Ctrl+S: chunks '$CR_TY'"
[[ "$(python3 "$CR_PY" has-pixels "$CR_DIR/out.draw" "$CR_DIR/row.bgra" 2>&1)" == yes ]] \
    && pass "the stamp on the transparent layer is the brush's own 50 % red (00 00 FF 80), not darkened" \
    || fail "no exact 50 % red row on the layer after capture + stamp - red 16-pixel runs there: $(python3 "$CR_PY" runs "$CR_DIR/out.draw" 2>&1 | tr " " "\n" | grep "^0000" | tr "\n" " ")"

DRAW_EXTRA_ARGS=""
# (no relaunch: the runner starts every test on a fresh DRAW)
rm -rf -- "${CR_DIR:?}"
info "=== custom brush alpha: done ==="
