#!/bin/bash
# =============================================================================
# flip-canvas-alpha.sh — Flip Canvas Horizontal / Vertical keep semi-transparent
# pixels exact (GUI/COMMAND.BM CMD_ml_flip_h / _v, actions 1803 / 1804).
#
# Found 2026-12-09 in the audit after the .draw alpha fix: the all-layer flip mirrored
# each layer into a fresh image with a BLENDED _PUTIMAGE, and QB64's blend onto a
# pixel that is not opaque darkens the colour by its alpha - every Flip Canvas
# darkened a soft picture again (50 % red FF0000 -> 800000). The single-layer flips
# already copied raw; CMD_ml_flip_h / _v (also the multi-selected layers of Image >
# Flip) now do too.
#
#   * a 64x64 transparent picture, a 16x16 block of red at 50 % (BGRA 00 00 FF 80)
#     in the middle (24..39: a flip lands it on itself)
#   * Flip Canvas Horizontal, then Flip Canvas Vertical, Ctrl+S
#   * the file opened and saved again on the command line (that drops the undo
#     history, which still holds the original block): the layer must hold 16-pixel
#     runs of exactly 00 00 FF 80
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Flip Canvas H / V: soft pixels stay exact ==="

FC_DIR="$(mktemp -d /tmp/draw-qa-flipalpha-XXXXXX)"
FC_PY="$DRAW_ROOT/QA/fixtures/png-chunk.py"
magick -size 64x64 xc:none -fill "rgba(255,0,0,0.502)" -draw "rectangle 24,24 39,39" "PNG32:$FC_DIR/src.png"
# the reference bytes written out, not drawn by ImageMagick: IM6 rounds alpha 0.502 to 0x81
python3 -c 'import sys; open(sys.argv[1], "wb").write(bytes([0, 0, 255, 128]) * 16)' "$FC_DIR/row.bgra"

pcmd() { key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "$1"; }

draw_quit
draw_settle
DRAW_EXTRA_ARGS="$FC_DIR/src.png"
draw_launch 15
wait_for 1.5 "picture loaded"
assert_no_crash

wake_draw; pcmd "Flip Canvas Horizontal"
wake_draw; pcmd "Flip Canvas Vertical"
screenshot "flip-canvas-alpha"
wake_draw; key ctrl+s; wait_for 2.0 "saved"
assert_no_crash
draw_quit
draw_settle

mkdir -p "$FC_DIR/home"
( cd "$DRAW_ROOT" && HOME="$FC_DIR/home" XDG_CONFIG_HOME="$FC_DIR/home/.config" APPDATA="$FC_DIR/home/.config" XDG_DATA_HOME="$FC_DIR/home/.local/share" DRAW_DATA_DIR="$FC_DIR/home/.local/share/DRAW" \
    XDG_CACHE_HOME="$FC_DIR/home/.cache" LOCALAPPDATA="$FC_DIR/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$FC_DIR/src.png" --export "$FC_DIR/out.draw" </dev/null >"$FC_DIR/cli.txt" 2>&1 )
FC_TY=$(python3 "$FC_PY" types "$FC_DIR/src.png" 2>&1)
[[ "$FC_TY" == *drAw* ]] && pass "Ctrl+S wrote the project into the PNG" || fail "src.png after Ctrl+S: chunks '$FC_TY'"
[[ "$(python3 "$FC_PY" has-pixels "$FC_DIR/out.draw" "$FC_DIR/row.bgra" 2>&1)" == yes ]] \
    && pass "after Flip Canvas H + V the block is still 50 % red (00 00 FF 80), not darkened" \
    || fail "no exact 50 % red row after the flips - red 16-pixel runs there: $(python3 "$FC_PY" runs "$FC_DIR/out.draw" 2>&1 | tr " " "\n" | grep "^0000" | tr "\n" " ")"

DRAW_EXTRA_ARGS=""
# (no relaunch: the runner starts every test on a fresh DRAW)
rm -rf -- "${FC_DIR:?}"
info "=== flip canvas alpha: done ==="
