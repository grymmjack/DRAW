#!/bin/bash
# =============================================================================
# layer-marks.sh - QA test: the marks at the right of a layer's row (GUI/LAYER-MARKS)
#   1. every kind of layer: the names begin in one line, the marks lie side by side between the name and
#      the opacity bar, none over another; no [T] in a name
#   2. a blend mode shows its picture (16 px), a group's Pass Through too
#   3. too little room: the marks that only tell go, a code layer's button and fx stay; with thumbnails too
#   4. a picture of a kind in the theme's IMAGES/LAYERS is used instead of the letters
#   5. same on every frame, reference, fx and a group's Pass Through: the theme's own pictures, 9 px wide
# Dump: LMARK slot what x y w h row (what: 1 kind, 2 blend, 3 fx, 4 no paint, 5 same, 6 reference, 7 record dot),
#       LNAME slot x w
# QA-TIMEOUT: 180
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== the marks of a layer's row ==="
mark() { awk -v r="$1" -v k="$2" '$1 == "LMARK" && $8 == r && $3 == k {print $6; exit}' "$DK_DUMP"; } # ROW WHAT: its width
kinds() { awk -v r="$1" '$1 == "LMARK" && $8 == r {printf "%s ", $3}' "$DK_DUMP"; }                  # ROW: from the right
tidy() { # NAME: nothing over anything, the names in one line (rows not in a group)
    local bad; bad=$(awk -v right="$(( P_X + P_W ))" '
        $1 == "LMARK" {n++; s[n] = $2; x[n] = $4; w[n] = $6}
        $1 == "LNAME" {nx[$2] = $3; ne[$2] = $3 + $4; if ($4 < 20) print "slot " $2 ": the name has " $4}
        END {for (i = 1; i <= n; i++) { if (x[i] < ne[s[i]]) print "slot " s[i] ": a mark on the name"
                 if (x[i] + w[i] > right - 15) print "slot " s[i] ": a mark on the opacity bar"
                 for (j = i + 1; j <= n; j++) if (s[i] == s[j] && x[i] < x[j] + w[j] && x[j] < x[i] + w[i]) print "slot " s[i] ": two marks overlap"}}' "$DK_DUMP")
    [[ -z "$bad" ]] && pass "$1: nothing overlaps ($(grep -c '^LMARK ' "$DK_DUMP") marks)" || { fail "$1: $bad"; screenshot "layer-marks-fail"; }; }
go() { draw_quit; draw_settle; rm -f "$VX_DUMP"; DRAW_EXTRA_ARGS="--new vga $*"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.2 "launched"; vx_settle; dk_p layers; }

go --shader PLASMA --effect INVERT --option LAYER_PANEL_WIDTH=170
for c in "New Vector Layer" "New Teletext Layer (40" "New RIP Layer (the" "New DRAW String Layer (QB64" "New Text Layer"; do vx_cmd "$c"; vx_settle; key Escape; vx_settle; done
key v; vx_settle; screenshot "layer-marks"
tidy "every kind"
L="$(awk '$1 == "LNAME" {print $3}' "$DK_DUMP" | sort -u | wc -l)"; [[ "$L" == 1 ]] && pass "the names begin in one line" || fail "the names begin at $L places"
R=$(awk '$1 == "LMARK" && $3 == 3 {print $8; exit}' "$DK_DUMP"); [[ "$(kinds $R)" == "1 3 " ]] && pass "the shader layer: its button, then fx" || fail "the shader layer's marks: '$(kinds $R)'"

info "--- blend ---"
wheel() { read -r _ _ BY BH BX BW _ <<< "$(grep -m1 '^LPBAR ' "$DK_DUMP")"; scroll_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); vx_settle; }
go --shader PLASMA --effect INVERT --option LAYER_PANEL_BAR=TOP; wheel; screenshot "layer-marks-blend"
R=$(awk '$1 == "LMARK" && $3 == 3 {print $8; exit}' "$DK_DUMP"); [[ "$(kinds $R) $(mark $R 2)" == "2 1 3  16" ]] && pass "blend, kind, fx; the blend picture" || fail "with a blend mode: '$(kinds $R)' $(mark $R 2)"; tidy "blend"
vx_cmd "New Group"; vx_settle; W="$(mark 0 2)"; [[ -n "$W" ]] && pass "a group's Pass Through shows ($W px): $(kinds 0)" || fail "the group's marks: '$(kinds 0)'"; screenshot "layer-marks-group"

info "--- little room ---"
go --shader PLASMA --effect INVERT --option LAYER_PANEL_BAR=TOP --option LAYER_THUMBNAILS=SMALL --option LAYER_PANEL_WIDTH=100; wheel; screenshot "layer-marks-narrow"
R=$(awk '$1 == "LMARK" && $3 == 3 {print $8; exit}' "$DK_DUMP"); [[ "$(kinds ${R:-0})" == "1 3 " ]] && pass "narrow, thumbnails: the button and fx stay, the blend mark goes" || fail "narrow: '$(kinds ${R:-0})'"
assert_no_crash

info "--- a picture ---"
PIC="$DRAW_ROOT/ASSETS/THEMES/DEFAULT/IMAGES/LAYERS/layer-type-vector.png"
if [[ -e "$PIC" ]]; then # Rick's own (2026-12-24), 9 x 9
    go; vx_cmd "New Vector Layer"; vx_settle; W="$(mark 0 1)"; [[ "$W" == 9 ]] && pass "the theme's layer-type-vector.png is used (9 px)" || fail "the vector layer's mark is '$W' wide"
else
    cp "$DRAW_ROOT/ASSETS/THEMES/DEFAULT/IMAGES/LAYERS/layer-icon-lock-on.png" "$PIC"; go; vx_cmd "New Vector Layer"; vx_settle; W="$(mark 0 1)"; rm -f "$PIC"
    [[ "$W" == 7 ]] && pass "layer-type-vector.png is used (7 px)" || fail "the vector layer's mark is '$W' wide"
fi
assert_no_crash
info "--- an animation's marks ---"
D=$(mktemp -d /tmp/draw-qa-marks-XXXX)
magick -size 64x16 xc:none -fill "#c04040" -draw "rectangle 2,6 5,9" -fill "#40c040" -draw "rectangle 20,6 24,9" "PNG32:$D/plain.png"
python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$D/plain.png" "$D/sheet.png" drAn "$(python3 -c "import struct;print(struct.pack('<10h',1,16,16,0,0,4,2,12,0,0).hex())")"
draw_quit; draw_settle; rm -f "$VX_DUMP"; DRAW_EXTRA_ARGS="$D/sheet.png --effect INVERT --option LAYER_PANEL_WIDTH=170"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.2 "launched"; vx_settle; dk_p layers
vx_cmd "Layer Same on Every Frame"; vx_settle; vx_cmd "Reference Layer"; vx_settle
R=$(awk '$1 == "LMARK" && $3 == 5 {print $8; exit}' "$DK_DUMP"); W="$(mark ${R:-0} 3) $(mark ${R:-0} 5) $(mark ${R:-0} 6)"
[[ "$W" == "9 9 9" ]] && pass "fx, same on every frame, reference: their pictures" || fail "fx / same / reference are '$W' wide, wanted 9 9 9"
vx_cmd "New Group"; vx_settle; W="$(mark 0 2)"; [[ "$W" == 9 ]] && pass "Pass Through: its picture" || fail "Pass Through is '$W' wide, wanted 9"
tidy "an animation"; screenshot "layer-marks-anim"; rm -rf "$D"
assert_no_crash
vx_done
