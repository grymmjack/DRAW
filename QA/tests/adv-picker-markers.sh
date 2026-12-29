#!/bin/bash
# =============================================================================
# adv-picker-markers.sh - QA test: the round markers of the Advanced Color Picker
# are round (Rick, 2026-12-29: "the advanced color mixer circle indicators look
# bad"). They were drawn in the panel's small picture, whose soft edges became
# blocks when it was scaled up, and they blended with pixels of another image.
#   - each of the four is the same mirrored left / right and top / bottom
#   - inside each is one flat color (the triangle's black outline showed through)
#   - its ring is white
# Dump: ACPM n x y r (window px: 0 hue, 1 2 its neighbors, 3 the triangle's).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt ADV_COLOR_PICKER_VISIBLE=1 ADV_COLOR_PICKER_SCALE=3 ADV_COLOR_PICKER_VARIATIONS=0 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Advanced Color Picker: round markers ==="
dk_begin
AM_DIR="$DRAW_ROOT/QA/.adv-markers-$$"; mkdir -p "$AM_DIR"
am_zero() { awk -v m="$1" 'BEGIN { exit !(m < 0.5) }'; } # (magick writes 8.1e-06 for none)
am_look() { # LABEL: all four markers
    local n x y r d f m
    dk_park; dk_settle
    screenshot "$1"; f="$SNAP_RESULT"
    [[ -f "$f" ]] || { fail "$1: no screenshot"; return; }
    for n in 0 1 2 3; do
        read -r _ _ x y r <<< "$(grep "^ACPM $n " "$DK_DUMP")"
        [[ -n "$r" ]] || { fail "$1: no marker $n in the dump"; continue; }
        d=$(( 2 * r - 1 ))
        # (inside the outer edge only: there it is mixed with what lies under it)
        magick "$f" -crop "${d}x${d}+$(( x - r + 1 ))+$(( y - r + 1 ))" +repage \
            \( -size "${d}x${d}" xc:black -fill white -draw "circle $(( r - 1 )),$(( r - 1 )) $(( r - 1 )),2" \) \
            -alpha off -compose multiply -composite "$AM_DIR/$1-$n.png"
        m=$(magick "$AM_DIR/$1-$n.png" \( +clone -flop \) -metric AE -compare -format '%[distortion]' info: 2>&1)
        am_zero "$m" && pass "$1, marker $n: left = right" || fail "$1, marker $n: $m px differ left / right"
        m=$(magick "$AM_DIR/$1-$n.png" \( +clone -flip \) -metric AE -compare -format '%[distortion]' info: 2>&1)
        am_zero "$m" && pass "$1, marker $n: top = bottom" || fail "$1, marker $n: $m px differ top / bottom"
        m=$(magick "$f" -crop "5x5+$(( x - 2 ))+$(( y - 2 ))" +repage -format '%k' info:)
        [[ "$m" == "1" ]] && pass "$1, marker $n: one color inside" || fail "$1, marker $n: $m colors inside"
        m=$(magick "$AM_DIR/$1-$n.png" -fill black +opaque white -fill white -opaque white -format '%[fx:mean*w*h]' info:)
        (( ${m%%.*} >= 2 * r )) && pass "$1, marker $n: a white ring (${m%%.*} px)" || fail "$1, marker $n: only ${m%%.*} white px"
    done
}
am_look "white"   # (white: the corner of the triangle)
read -r _ WX WY WW WH _ <<< "$(grep '^ACPW ' "$DK_DUMP")"
click $(( WX + WW / 2 )) $(( WY + WH / 2 ))   # the middle of the triangle
wait_for 0.5 "a color"
am_look "middle"
click $(( WX + WW * 82 / 100 )) $(( WY + WH * 72 / 100 ))   # the ring, down right
wait_for 0.5 "another hue"
am_look "hue"
rm -r "$AM_DIR"
assert_no_crash
