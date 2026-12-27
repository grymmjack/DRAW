#!/bin/bash
# =============================================================================
# remap-pairs-apply.sh — QA test: REMAP TO PALETTE's color pairs applied (GUI/FX-REMAP;
# mockup and answers Rick, 2026-12-25).
#   1. TO: another palette; OK remaps to it and the palette strip shows it, one undo takes both back
#   2. a preset keeps the pairs, Ctrl+F uses them again; a pair stays solid under a DITHER
#   3. more than 64 colors: the 64 most used are listed
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and pictures of its own)
# =============================================================================
info "=== Remap to Palette: color pairs ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
RP_DIR="$(mktemp -d /tmp/draw-qa-remap-XXXXXX)"
# khaki 160 px wide, green 100, gray 60
magick -size 160x200 xc:'#D0DD8D' -size 100x200 xc:'#00A360' -size 60x200 xc:'#9C9C9C' +append "PNG32:$RP_DIR/bands.png"
magick -size 320x200 plasma:red-blue "PNG32:$RP_DIR/photo.png"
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

WHITE=$(chip FFFFFE "$A2"); [[ "$WHITE" == CHIP ]] && WHITE=$(chip FFFFFF "$A2")
BLACK=$(chip 000000 "$A2")
fx_open "Remap to Palette" REMAP-TO-PALETTE
dragto "$WHITE" ROW0; W="$(row 0 | cut -d' ' -f2)"
fx_click ROW2; fx_click "$BLACK"; fx_is "$(fx_f RMP 3)" 2 "two pairs"

# --- 5a. a preset ---
fx_click SAVE; wait_for 0.5 "its name"; key ctrl+a; type_text "mine"; key Return Return; wait_for 0.5 "saved"; fx_idle
grep -q "^PAIRS=.*D0DD8D>$W" "$FX_DATA/DRAW/EFFECTS/WINDOWS/REMAP-TO-PALETTE/mine.uxp" && pass "the preset has the pairs" || fail "the preset: $(cat "$FX_DATA/DRAW/EFFECTS/WINDOWS/REMAP-TO-PALETTE/mine.uxp" 2>&1 | tail -3)"

# --- 4. OK, undo, again ---
fx_doc >/dev/null; key Return; wait_for 1.0 "remapped"; park_mouse
at_px() { snap_region $(( CANVAS_CX + $1 )) $(( CANVAS_CY )) 6 6 "$2"; magick "$SNAP_RESULT" -format '%[hex:u.p{2,2}]' info: | cut -c1-6; }
fx_is "$(at_px -100 rp-ok0)" "$W" "OK: khaki is white"
fx_is "$(at_px 250 rp-ok1)" "000000" "gray is black"
fx_is "$(at_px 40 rp-ok2)" "09CB01" "green went to the nearest"
key ctrl+z; wait_for 0.5 "undo"; fx_is "$(at_px -100 rp-un)" "D0DD8D" "one undo: khaki"
key ctrl+f; wait_for 0.8 "Ctrl+F"; fx_is "$(at_px -100 rp-again)" "$W" "Ctrl+F: the same pairs"
key ctrl+z; wait_for 0.5 "undo"

# --- 4b. another palette ---
fx_open "Remap to Palette" REMAP-TO-PALETTE
fx_is "$(fx_f RMP 3)" 0 "opened again: no pairs"
N0=$(fx_f RMP 7)
fx_box TO; scroll_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_real 0.3 "next palette"; fx_idle
T1="$(fx_v TO)"; [[ -n "$T1" ]] && pass "TO: the wheel picks $T1 ($(fx_f RMP 7) colors)" || fail "TO did not change"
screenshot "remap-pairs-to"
SHOWN="$(row 0 | cut -d' ' -f2)"
key Return; wait_for 1.0 "remapped"; park_mouse
fx_is "$(at_px -100 rp-to)" "$SHOWN" "OK: khaki is what the row said"
newdoc() { fx_doc; grep -m1 '^NEWDOC ' "$DRAW_ROOT/QA/.dock-dump.txt" | tr -d '\r' | sed 's/.*|//'; }
[[ "$(newdoc)" == *"$(basename "$T1")"* ]] && pass "the palette strip has $T1" || fail "the palette strip has $(newdoc), not $T1"
key ctrl+z; wait_for 0.5 "undo"
fx_is "$(at_px -100 rp-to-un)" "D0DD8D" "one undo: the picture"
[[ "$(newdoc)" == *a2.gpl* ]] && pass "... and the palette" || fail "the palette after undo: $(newdoc)"

# --- 5b. the preset, and a dither ---
fx_open "Remap to Palette" REMAP-TO-PALETTE
for i in 1 2 3 4; do [[ "$(grep -m1 '^FXWP' <<< "$FX")" == "FXWP mine" ]] && break; fx_box PRESET; scroll_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_real 0.3 "next preset"; fx_idle; done
fx_is "$(fx_f RMP 3)" 2 "the preset brings its pairs"
fx_box DITHER; for i in 1 2 3; do scroll_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_real 0.15 "next"; done; fx_idle
key Return; wait_for 1.0 "remapped"; park_mouse
snap_region $(( CANVAS_CX - 120 )) $(( CANVAS_CY - 20 )) 60 40 "rp-solid"; fx_is "$(magick "$SNAP_RESULT" -format '%k' info:)" 1 "a dither: the paired khaki stays solid"
snap_region $(( CANVAS_CX + 20 )) $(( CANVAS_CY - 20 )) 60 40 "rp-dither"; K=$(magick "$SNAP_RESULT" -format '%k' info:); (( K > 1 )) && pass "... the green dithers ($K colors)" || fail "the green does not dither"
assert_no_crash

# --- 6. a photo ---
DRAW_EXTRA_ARGS="$RP_DIR/photo.png"; fx_again
fx_open "Remap to Palette" REMAP-TO-PALETTE
fx_is "$(fx_f RMP 1)" 64 "a photo: 64 rows"; (( $(fx_f RMP 2) > 64 )) && pass "of $(fx_f RMP 2) colors" || fail "only $(fx_f RMP 2) colors"
screenshot "remap-pairs-photo"
key Escape; wait_for 0.3 "closed"
assert_no_crash
fx_own_data_end; DRAW_EXTRA_ARGS=""
rm -rf "$RP_DIR"
