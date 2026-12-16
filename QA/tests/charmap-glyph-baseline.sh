#!/bin/bash
# =============================================================================
# charmap-glyph-baseline.sh — QA test: zoomed character map glyphs share a baseline
#
# R4-108, Rick 2026-12-11 (screenshot, the map zoomed): "seems to not align the
# character bottoms - look at a and c". The map caches each glyph cropped to its
# ink (its top row in the font box + its height), and at a fractional zoom the
# drawn top and the drawn height were rounded apart: round(top * z) +
# round(height * z) is not round((top + height) * z), so 'a' / 'c' / 'e' (ink from
# the x-height) ended a pixel off 'b' / 'd' / 'h' (ink from the ascender). Both
# edges now come from the font box, and a nearest-neighbour glyph at a fractional
# zoom is drawn row by row (each font row on the same screen rows in every glyph).
#
# Here: the map at 250% and 150%, AA off. In the cells a b c d e f h (no
# descender) the ink must end on the same row; a c e must start on the same row
# (the x-height). Cells come from the dump (CMAPL idx x y w h, viewport px).
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CHARMAP_VISIBLE=1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== Character map: zoomed glyphs share a baseline ==="
command -v magick >/dev/null || { skip "charmap-glyph-baseline: no ImageMagick (magick)"; return 0; }

# ink_rows IDX LABEL -> "top bottom" of the ink in cell IDX (rows from the cell top), "" if none
ink_rows() {
    local l x y w h g
    l=$(grep -m1 "^CMAPL $1 " "$DK_DUMP") || return 1
    read -r _ _ x y w h _ <<< "$l"
    snap_region "$x" "$y" "$w" "$h" "$2-$1"
    # the cell's own background is its corner; %@ is the ink's box in the cell: WxH+X+Y
    g=$(magick "$SNAP_RESULT" -fuzz 8% -format '%@' info: 2>/dev/null) || return 1
    [[ "$g" =~ ^([0-9]+)x([0-9]+)\+([0-9]+)\+([0-9]+)$ ]] || return 1
    echo "${BASH_REMATCH[4]} $(( BASH_REMATCH[4] + BASH_REMATCH[2] - 1 ))"
}

check_zoom() { # LABEL
    local i r top bot base="" xh="" bad="" badx="" summary=""
    for i in 97 98 99 100 101 102 104; do
        r=$(ink_rows $i "$1") || { fail "$1: no ink found in cell $i [$(grep -m1 "^CMAPL $i " "$DK_DUMP")]"; return; }
        read -r top bot <<< "$r"
        summary+=" $(printf "\\x$(printf %x $i)"):$top-$bot"
        [[ -z "$base" ]] && base=$bot
        [[ "$bot" == "$base" ]] || bad+=" $(printf "\\x$(printf %x $i)")=$bot"
        if [[ $i == 97 || $i == 99 || $i == 101 ]]; then
            [[ -z "$xh" ]] && xh=$top
            [[ "$top" == "$xh" ]] || badx+=" $(printf "\\x$(printf %x $i)")=$top"
        fi
    done
    info "$1 ink rows (top-bottom):$summary"
    [[ -z "$bad" ]] && pass "$1: a b c d e f h end on one row ($base)" || fail "$1: glyph bottoms differ (a ends on $base;$bad)"
    [[ -z "$badx" ]] && pass "$1: a c e start on one row (x-height $xh)" || fail "$1: x-height differs (a starts on $xh;$badx)"
}

# rows_in_view: scroll the map until cells a..h lie inside the charmap panel. At 250 % a
# smaller screen (the Mac, a scaled Windows) or a narrower column (fewer cells a row, 'h'
# wrapping onto the next one) leaves them under the panel's bottom edge, and the ink of a
# cell cut by it ends where the panel does - a clipped glyph, not a baseline fault.
rows_in_view() {
    local t px py ph lo hi y h i ok
    for (( t = 0; t < 16; t++ )); do
        read -r _ _ _ _ px py _ ph _ <<< "$(grep -m1 '^P charmap ' "$DK_DUMP")"
        [[ -n "$py" && -n "$ph" ]] || return 1
        lo=999999; hi=0
        for i in 97 98 99 100 101 102 104; do
            read -r _ _ _ y _ h _ <<< "$(grep -m1 "^CMAPL $i " "$DK_DUMP")"
            [[ -n "$y" ]] || return 1
            (( y < lo )) && lo=$y; (( y + h > hi )) && hi=$(( y + h ))
        done
        ok=1
        if (( hi > py + ph - 18 )); then ok=0; scroll_down $(( px + 10 )) $(( py + ph / 2 ))
        elif (( lo < py + 4 )); then ok=0; scroll_up $(( px + 10 )) $(( py + ph / 2 ))
        fi
        (( ok )) && { info "cells a..h in view (rows $lo..$hi, panel $py..$(( py + ph )))"; return 0; }
        dk_park; dk_settle
    done
    return 1
}

launch_zoom() { # LEVEL
    draw_quit; draw_settle; rm -f "$DK_DUMP"
    DRAW_EXTRA_ARGS="--option CHARMAP_ZOOM_LEVEL=$1"; draw_launch 15; DRAW_EXTRA_ARGS=""
    wait_for 1.5 "fresh at zoom $1"; assert_no_crash
    dk_begin
    key t; wait_for 0.8 "text tool"; dk_park; dk_settle
    info "zoom $1: cell $(grep -m1 '^CMAPC ' "$DK_DUMP" | cut -d' ' -f3) px"
}

launch_zoom 2.5
CELL250=$(grep -m1 '^CMAPC ' "$DK_DUMP" | cut -d' ' -f3)
grep -q '^CMAPL 97 ' "$DK_DUMP" || { fail "no CMAPL dump lines (the map not shown?)"; return 0; }
read -r _ SM_N _ <<< "$(grep -m1 '^CMAPS ' "$DK_DUMP")"
[[ "${SM_N:-0}" == 0 ]] || info "AA on in this config (smooth glyphs at $SM_N): checking them as drawn"
rows_in_view || fail "250%: could not scroll cells a..h into the charmap panel [$(grep -m1 '^P charmap ' "$DK_DUMP")]"
check_zoom "zoom250"
screenshot "charmap-glyph-baseline-250"

launch_zoom 1.5
CELL150=$(grep -m1 '^CMAPC ' "$DK_DUMP" | cut -d' ' -f3)
rows_in_view || fail "150%: could not scroll cells a..h into the charmap panel [$(grep -m1 '^P charmap ' "$DK_DUMP")]"
(( CELL150 < CELL250 )) && pass "150%: smaller cells ($CELL150 px vs $CELL250)" || fail "zoom 1.5 did not take: cell $CELL150 px (250%: $CELL250)"
check_zoom "zoom150"
screenshot "charmap-glyph-baseline-150"
assert_no_crash
draw_quit; draw_settle
info "=== Character map glyph baseline done ==="
