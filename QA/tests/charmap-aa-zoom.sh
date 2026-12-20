#!/bin/bash
# =============================================================================
# charmap-aa-zoom.sh — QA test: the character map zoomed with the Text bar's
# AA on (R4-27, Rick 2026-12-07). AA off: a zoomed TrueType glyph is the 1x
# glyph blown up (hard pixels, two colours). AA on: the font rendered at the
# zoomed size with AA - soft edges (more colours), a glyph bigger than the 1x
# one. Zoom 2.5, not a whole number: the default font (Tiny5) is a pixel font,
# and at exactly 2x / 3x its AA rendering has no soft pixels to count.
#
# Dump: CMAPS n g65 w65 h65 (smooth glyph font size, 0 none; cell 65's: 0 not
# built, 1 none, 2 built; its size); CMAPU ... glyphW65 glyphH65 (the 1x
# glyph); CMAPV x y w h (cell 65 as drawn); TEXTBAR ... aaLineTop aaBtnX.
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CHARMAP_VISIBLE=1 CHARMAP_ZOOM_LEVEL=2.5
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== Character map: AA zoom ==="
cm_read() {
    read -r _ SM_N SM_G SM_W SM_H _ <<< "$(grep -m1 '^CMAPS ' "$DK_DUMP")"
    read -r _ _ _ _ _ G_W G_H _ <<< "$(grep -m1 '^CMAPU ' "$DK_DUMP")"
    read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CMAPV ' "$DK_DUMP")"
}
cell_colours() { # LABEL: the number of colours in cell 65 ("A") as drawn
    snap_region "$CV_X" "$CV_Y" "$CV_W" "$CV_H" "$1"
    magick "$SNAP_RESULT" -format '%k' info: 2>/dev/null
}
aa_click() {
    local l x y
    l=$(grep -m1 '^TEXTBAR ' "$DK_DUMP") || { fail "no TEXTBAR dump line"; return 1; }
    read -r -a T <<< "$l"
    y=${T[11]}; x=${T[12]}
    click $(( x + 3 )) $(( y + 5 )); wait_for 0.6 "AA"; dk_park; dk_settle; cm_read
}

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.8 "text tool"; dk_park; dk_settle; cm_read
info "the 1x glyph ${G_W}x$G_H, cell 65 at $CV_X,$CV_Y ${CV_W}x$CV_H; CMAPS $SM_N $SM_G"
[[ "$SM_N" == 0 ]] && pass "AA off: no smooth glyphs" || fail "AA off: CMAPS [$SM_N $SM_G $SM_W $SM_H]"
K0=$(cell_colours "aa-off")
(( K0 <= 3 )) && pass "AA off: the glyph blown up, hard pixels ($K0 colours)" || fail "AA off: $K0 colours in the cell (want <= 3)"
screenshot "charmap-aa-off"

aa_click
(( SM_N > 0 )) && [[ "$SM_G" == 2 ]] && pass "AA on: glyphs at font size $SM_N, cell 65 built (${SM_W}x$SM_H)" || fail "AA on: CMAPS [$SM_N $SM_G $SM_W $SM_H]"
(( SM_W > G_W && SM_H > G_H )) && pass "... the glyph rendered at the zoomed size (${SM_W}x$SM_H vs ${G_W}x$G_H at 1x)" || fail "smooth glyph ${SM_W}x$SM_H vs 1x ${G_W}x$G_H"
K1=$(cell_colours "aa-on")
(( K1 > K0 + 2 )) && pass "AA on: soft edges ($K1 colours)" || fail "AA on: $K1 colours (AA off $K0)"
screenshot "charmap-aa-on"

aa_click
K2=$(cell_colours "aa-off-again")
[[ "$SM_N" == 0 ]] && (( K2 <= 3 )) && pass "AA off again: hard pixels ($K2 colours)" || fail "AA off again: CMAPS $SM_N, $K2 colours"
assert_no_crash
assert_window_exists
draw_quit; draw_settle
info "=== Character map AA zoom done ==="
