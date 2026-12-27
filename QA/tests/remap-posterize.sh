#!/bin/bash
# =============================================================================
# remap-posterize.sh - QA test: REMAP TO PALETTE's POSTERIZE FIRST (Rick 2026-12-27: "we need a
#   posterization step that is applied before the remap and dithering", with the POSTERIZE effect's controls)
#   1. off at first, its rows hidden; on: LEVELS, LEVEL DITHER, its STRENGTH only with a dither
#   2. GOES TO and OK go by the color after the step; a pair of your own keeps its match; one undo, Ctrl+F
#   3. LEVEL DITHER mixes the steps
#   4. the POSTERIZE effect: LEVELS over 16 count too
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
info "=== Remap to Palette: posterize first ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
RP_DIR="$(mktemp -d /tmp/draw-qa-remapp-XXXXXX)"
magick -size 160x200 xc:'#D0DD8D' -size 100x200 xc:'#00A360' -size 60x200 xc:'#9C9C9C' +append "PNG32:$RP_DIR/bands.png"
magick -size 200x256 gradient:white-black -rotate 90 "PNG32:$RP_DIR/ramp.png"
cp "$DRAW_ROOT/ASSETS/PALETTES/APPLE2-LORES (16).GPL" "$RP_DIR/a2.gpl"
DRAW_EXTRA_ARGS="--palette $RP_DIR/a2.gpl $RP_DIR/bands.png"; fx_own_data
row() { awk -v i="$1" '$1 == "RMPC" && $2 == i { print $5; exit }' <<< "$FX"; } # what color row i goes to
at_px() { snap_region $(( CANVAS_CX + $1 )) $(( CANVAS_CY )) 6 6 "$2"; magick "$SNAP_RESULT" -format '%[hex:u.p{2,2}]' info: | cut -c1-6; }
has() { fx_read; grep -q "^FXWC $1 " <<< "$FX"; }
WHITE=$(grep -v '^ *#' "$RP_DIR/a2.gpl" | tr -d '\r' | awk '/^ *[0-9]+[ \t]+[0-9]+/ { if ($1 + $2 + $3 >= 764) { print "CHIP" n + 0; exit } n++ }')

fx_open "Remap to Palette" REMAP-TO-PALETTE
fx_is "$(fx_v POSTERIZE) $(fx_v LEVELS)" "0 4" "off at first, LEVELS 4"
G0="$(row 0)"; [[ "$G0" != 000000 ]] && pass "khaki goes to $G0" || fail "khaki goes to black already"
fx_click POSTERIZE; fx_is "$(fx_v POSTERIZE)" "-1" "POSTERIZE FIRST"; screenshot "remap-post-on"
fx_type LEVELS 2; fx_is "$(row 0) $(row 1) $(row 2)" "000000 000000 000000" "2 levels: all three go to black"
fx_click ROW1; fx_click "$WHITE"; W="$(row 1)"; [[ "$W" == FFFFF[EF] ]] && pass "green matched to white by hand" || fail "green goes to $W"
fx_doc >/dev/null; key Return; wait_for 1.0 "remapped"; park_mouse
fx_is "$(at_px -100 po-0)" "000000" "OK: khaki is black"; fx_is "$(at_px 40 po-1)" "$W" "the match of your own stays"
key ctrl+z; wait_for 0.5 "undo"; fx_is "$(at_px -100 po-un)" "D0DD8D" "one undo"
key ctrl+f; wait_for 0.8 "Ctrl+F"; fx_is "$(at_px -100 po-again)" "000000" "Ctrl+F does the step too"; key ctrl+z; wait_for 0.5 "undo"

info "--- LEVEL DITHER"
fx_open "Remap to Palette" REMAP-TO-PALETTE; fx_reset
fx_click POSTERIZE; fx_type LEVELS 2
fx_box LEVELDITHER; for i in 1 2 3; do scroll_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_real 0.15 "next"; done; fx_idle
fx_box LEVELSTRENGTH && pass "its STRENGTH shows" || fail "no LEVEL STRENGTH"; screenshot "remap-post-dither"
key Return; wait_for 1.0 "remapped"; park_mouse
snap_region $(( CANVAS_CX - 120 )) $(( CANVAS_CY - 20 )) 60 40 "po-dither"; K=$(magick "$SNAP_RESULT" -format '%k' info:); (( K > 1 )) && pass "khaki is a pattern of $K colors" || fail "khaki is one color"
assert_no_crash

info "--- the POSTERIZE effect, 40 levels"
DRAW_EXTRA_ARGS="$RP_DIR/ramp.png"; fx_again
fx_open "Posterize" POSTERIZE; fx_type LEVELS 40; key Return; wait_for 1.0 "posterized"; park_mouse
snap_region $(( CANVAS_CX - 120 )) $(( CANVAS_CY - 5 )) 240 10 "po-ramp"; K=$(magick "$SNAP_RESULT" -format '%k' info:); (( K > 16 && K <= 40 )) && pass "$K steps (more than the 16 it stopped at)" || fail "$K steps with LEVELS 40"
assert_no_crash; fx_own_data_end; DRAW_EXTRA_ARGS=""; rm -rf "${RP_DIR:?}"
