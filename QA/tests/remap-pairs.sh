#!/bin/bash
# =============================================================================
# remap-pairs.sh — QA test: REMAP TO PALETTE's palette list and color pairs (GUI/FX-REMAP;
# mockup and answers Rick, 2026-12-25).
#   1. the picture's colors are listed, the most used first, each at its nearest
#   2. a palette color dragged onto a row, and a row + a palette color clicked, make a pair;
#      right-click and UNDO take it back; a result dragged onto another row swaps the two
#   3. the row under the mouse lights up its pixels; a click in the picture marks its row
# OK, presets, TO and DITHER: remap-pairs-apply.sh.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and pictures of its own)
# =============================================================================
info "=== Remap to Palette: color pairs ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
RP_DIR="$(mktemp -d /tmp/draw-qa-remap-XXXXXX)"
# khaki 160 px wide, green 100, gray 60
magick -size 160x200 xc:'#D0DD8D' -size 100x200 xc:'#00A360' -size 60x200 xc:'#9C9C9C' +append "PNG32:$RP_DIR/bands.png"
cp "$DRAW_ROOT/ASSETS/PALETTES/APPLE2-LORES (16).GPL" "$RP_DIR/a2.gpl"
DRAW_EXTRA_ARGS="--palette $RP_DIR/a2.gpl $RP_DIR/bands.png"
fx_own_data

row() { awk -v i="$1" '$1 == "RMPC" && $2 == i { print $3, $5, $6; exit }' <<< "$FX"; }   # color goes-to yours
chip() { # RRGGBB -> the palette color's box name
    local i; i=$(grep -v '^ *#' "$2" | tr -d '\r' | awk -v c="$1" '/^ *[0-9]+[ \t]+[0-9]+/ { if (sprintf("%02X%02X%02X", $1, $2, $3) == c) { print n + 0; exit } n++ }')
    echo "CHIP$i"
}
A2="$RP_DIR/a2.gpl"
mid() { fx_box "$1" && MX=$(( BX + BW / 2 )) && MY=$(( BY + BH / 2 )); }
dragto() { mid "$1"; local a=$MX b=$MY; mid "$2"; drag "$a" "$b" "$MX" "$MY"; wait_for 0.3 "$1 onto $2"; fx_idle; }
pt() { magick "$SNAP_RESULT" -format "%[hex:u.p{$1,$2}]" info: | cut -c1-6; }

# --- 1. the list ---
fx_open "Remap to Palette" REMAP-TO-PALETTE
fx_is "$(fx_f RMP 1) $(fx_f RMP 2) $(fx_f RMP 3)" "3 3 0" "three colors, no pairs"
fx_is "$(row 0)" "D0DD8D CFD50B 0" "row 1: khaki, the most used, goes to the yellow"
fx_is "$(row 1)" "00A360 09CB01 0" "row 2: the green"
fx_is "$(row 2)" "9C9C9C 808080 0" "row 3: the gray"
screenshot "remap-pairs"

# --- 2. pairs ---
WHITE=$(chip FFFFFE "$A2"); [[ "$WHITE" == CHIP ]] && WHITE=$(chip FFFFFF "$A2")
BLACK=$(chip 000000 "$A2")
dragto "$WHITE" ROW0
[[ "$(row 0)" == "D0DD8D FFFFF"*" 1" ]] && pass "white dragged onto row 1: $(row 0)" || fail "white dragged onto row 1: $(row 0)"
[[ -n "$(fx_v TO)" ]] && pass "TO names the palette now: $(fx_v TO)" || fail "TO is empty with a pair"
W="$(row 0 | cut -d' ' -f2)"
fx_click ROW2; fx_is "$(fx_f RMP 5)" 2 "a click marks row 3"
fx_click "$BLACK"; fx_is "$(row 2)" "9C9C9C 000000 1" "... then a click on black: it goes there"
dragto ROW0 ROW2; fx_is "$(row 0 | cut -d' ' -f2) $(row 2 | cut -d' ' -f2)" "000000 $W" "row 1's result onto row 3: swapped"
screenshot "remap-pairs-made"
fx_click PUNDO; fx_is "$(row 0 | cut -d' ' -f2) $(row 2 | cut -d' ' -f2)" "$W 000000" "UNDO: as before the swap"
mid ROW2; right_click $MX $MY; wait_for 0.3 "right-click"; fx_idle; fx_is "$(row 2)" "9C9C9C 808080 0" "right-click: back to the nearest"
key ctrl+z; wait_for 0.3 "Ctrl+Z"; fx_idle; fx_is "$(row 2)" "9C9C9C 000000 1" "Ctrl+Z brings it back"
fx_click NEAREST; fx_is "$(fx_f RMP 3)" 0 "ALL TO NEAREST: no pairs"
fx_click PUNDO; fx_is "$(fx_f RMP 3)" 2 "UNDO: both back"

# --- 3. the light, and the picture ---
park_mouse; wait_for 0.3 "nothing under the mouse"; fx_box PREVIEW; snap_region "$BX" "$BY" "$BW" "$BH" "rp-plain"; P0="$SNAP_RESULT"
LY=$(( $(magick "$P0" -format '%h' info:) / 2 + 20 )); LW=$(magick "$P0" -format '%w' info:)
C0=$(pt $(( LW / 6 )) $LY); C1=$(pt $(( LW * 94 / 100 )) $LY)
mid ROW0; hover $MX $MY; wait_for 0.3 "row 1 under the mouse"; fx_read; fx_is "$(fx_f RMP 4)" 0 "row 1 is the one under the mouse"
screenshot "remap-pairs-lit"
fx_box PREVIEW; snap_region "$BX" "$BY" "$BW" "$BH" "rp-lit"
fx_is "$(pt $(( LW / 6 )) $LY)" "$C0" "its pixels stay as they are"
mid ROW2; hover $MX $MY; wait_for 0.3 "row 3 under the mouse"; fx_box PREVIEW; snap_region "$BX" "$BY" "$BW" "$BH" "rp-lit2"
fx_is "$(pt $(( LW / 6 )) $LY)" 343723 "row 3's turn: the khaki is dark"
park_mouse; wait_for 0.3 "away"; fx_box PREVIEW; snap_region "$BX" "$BY" "$BW" "$BH" "rp-away"; assert_regions_same "$P0" "$SNAP_RESULT" "the mouse away: all as before"
fx_box PREVIEW; click $(( BX + BW * 92 / 100 )) $(( BY + BH / 2 )); wait_for 0.3 "the gray in the picture"; fx_idle; fx_is "$(fx_f RMP 5)" 2 "a click on the picture's gray marks row 3"

key Escape; wait_for 0.3 "closed"
assert_no_crash
fx_own_data_end; DRAW_EXTRA_ARGS=""
rm -rf "$RP_DIR"
