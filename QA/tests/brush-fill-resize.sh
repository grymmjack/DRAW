#!/bin/bash
# =============================================================================
# brush-fill-resize.sh - QA test: the custom brush and the Fill tool's STYLE BRUSH
#   Ctrl+A, Ctrl+B on a 16 x 16 tile, RESIZE CANVAS to 48 x 48: the brush stays in hand; one click of
#   the bucket with ADJUST (F8) off lays it in tiles over the empty part, right beside the original
#   (so the whole picture is the tile, 3 x 3); undo takes it back in one step.
#   (Shipped: the resize dropped the brush, and STYLE BRUSH without ADJUST filled a flat color.)
# QA-LAUNCH: self
# QA-OPTIONS: ANTIALIAS=FALSE WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/box-lib.sh"
info "=== A brush in tiles, after a resize ==="
D="$(mktemp -d /tmp/draw-qa-bfr-XXXXXX)"
magick -size 16x16 xc:'#0055aa' -fill '#ffaa00' -draw 'rectangle 0,0 7,3' -fill '#aa0000' -draw 'rectangle 5,9 12,14' "PNG32:$D/tile.png"
magick -size 48x48 "tile:$D/tile.png" "PNG32:$D/want.png"
DRAW_EXTRA_ARGS="$D/tile.png"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "the tile is open"; dk_begin
at() { dk_settle; read -r _ OX OY <<< "$(grep -m1 '^CVORG ' "$DK_DUMP")"; read -r _ Z _ <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"; click $(( OX + $1 * Z / 100 + Z / 200 )) $(( OY + $2 * Z / 100 + Z / 200 )); }

key ctrl+a; wait_for 0.4 "all"; key ctrl+b; wait_for 0.8 "the brush"
vx_cmd "Resize Canvas"; bx_wait "RESIZE CANVAS"; key ctrl+a; type_text "48x48"; key Return; bx_gone; wait_for 0.8 "resized"
dk_park; dk_settle; [[ "$(grep -m1 '^CANVAS ' "$DK_DUMP")" == "CANVAS 48 48"* ]] && pass "48 x 48" || fail "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
key f; wait_for 0.4 "the bucket"; at 40 40; wait_for 1.0 "a fill"; dk_park; screenshot "brush-fill-resize"
key ctrl+s; wait_real 2.0 "saved"
magick "$D/tile.png" -alpha on "PNG32:$D/got.png"
N="$(magick compare -metric AE "$D/want.png" "$D/got.png" null: 2>&1)"; [[ "${N%% *}" == 0 ]] && pass "the picture is the tile, 3 x 3" || fail "$N pixels are not the tile's"
key ctrl+z; wait_for 0.8 "undo"; key ctrl+s; wait_real 2.0 "saved again"
A="$(magick "$D/tile.png" -format '%w %[pixel:p{40,40}] %[pixel:p{3,2}]' info:)"
[[ "$A" == "48 "*",0) "* && "$A" == *"255,170,0"* ]] && pass "one undo: the fill is gone, the tile is there" || fail "after undo: $A"
assert_no_crash
rm -rf -- "${D:?}"
