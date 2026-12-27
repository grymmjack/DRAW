#!/bin/bash
# =============================================================================
# fx-vignette-mosaic-options.sh - QA test: VIGNETTE's COLOR and MOSAIC's USE CUSTOM SIZE (PLANS/NOTES.md,
#   Rick 2026-12-27)
#   VIGNETTE: black at first; a red one makes the corners of a white layer red, the middle stays;
#   MOSAIC: WIDTH and HEIGHT show in place of TILE SIZE; tiles 160 x 20 of a ramp: no change of color
#   within a tile, one at each of its edges, for a flat picture of columns and rows
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== VIGNETTE's color, MOSAIC's own tile size ==="
. "$DRAW_ROOT/QA/dock-lib.sh"; . "$DRAW_ROOT/QA/fx-window-lib.sh"
P="$DRAW_ROOT/QA/.fx-opt.png"; OUT="$DRAW_ROOT/QA/.fx-opt-out.png"
magick -size 320x200 gradient:white-gray60 -rotate 0 "PNG32:$P"
fx_own_data
draw_quit; draw_settle; rm -f "$FX_DUMPF"; DRAW_EXTRA_ARGS="$P"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "opened"; key ctrl+0; wait_for 0.4 "100%"   # a small picture opens at 200%
is() { [[ "$1" == $2 ]] && pass "$3: $1" || { fail "$3: '$1', wanted '$2'"; screenshot "fxopt-fail"; }; }
# the whole picture at 100%, 2 screen px for one of it
shot() { park_mouse; dk_settle; read -r _ CX CY CW CH _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; snap_region "$CX" "$CY" "$CW" "$CH" "$1"; }
rgb() { magick "$SNAP_RESULT" -format "%[fx:int(255*p{$1,$2}.r)] %[fx:int(255*p{$1,$2}.g)]" info:; }
fx_open "vignette..." VIGNETTE
is "$(fx_v COLOR)" "#000000" "the color it opens with"
fx_box COLOR; click $(( BX + BW - 20 )) $(( BY + BH / 2 )); wait_for 0.3 "hex field"; key ctrl+a; type_text "#ff0000"; key Tab; wait_for 0.3 "typed"; fx_idle; is "$(fx_v COLOR | tr A-F a-f)" "#ff0000" "red typed"
fx_slide STRENGTH 99; screenshot "fxopt-vignette"; fx_click OK; fx_closed; shot "fxopt-v"
read -r R G <<< "$(rgb 6 6)"; (( R > 200 && G < 110 )) && pass "a corner is red ($R $G)" || fail "the corner: $R $G"
read -r R G <<< "$(rgb 320 200)"; (( G > 150 )) && pass "the middle stays ($R $G)" || fail "the middle: $R $G"
key ctrl+z; wait_for 0.6 "undo"
fx_open "mosaic / tessellate..." MOSAIC
fx_box MOTW && fail "WIDTH shows without USE CUSTOM SIZE" || pass "no WIDTH at first"
fx_click MOOWN; fx_box TSZ && fail "TILE SIZE still shows" || pass "TILE SIZE goes"
fx_type MOTW 160; fx_type MOTH 20; is "$(fx_v MOTW) $(fx_v MOTH)" "160 20" "WIDTH and HEIGHT"
screenshot "fxopt-mosaic"; fx_click OK; fx_closed; shot "fxopt-m"
N=$(magick "$SNAP_RESULT" -crop 1x+60+0 +repage -unique-colors -format '%w' info:); is "$N" 10 "tiles 20 px high: colors down the picture"
rm -f "$P"; assert_no_crash; fx_own_data_end
