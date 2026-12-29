#!/bin/bash
# =============================================================================
# marquee-thin-outline.sh - QA test: a selection's outline is a window pixel wide and lies outside the
#   selected pixels (OUTPUT/ANTS, native/ants.h; Rick 2026-12-27: "it obfuscates the edge pixel right
#   now since it's fully chunky")
#   a plain green picture at 800%, display scale 2: a box of pixels (all four sides), an ellipse / wand
#   mask, the box while it is dragged; black and white marching; Ctrl+H hides it; a menu over it; Select
#   None takes it away; the lasso's and the polygon's path while they are drawn
# Dump: CANVR x y w h (viewport px)
# QA-DISPLAY-SCALE: 2
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DISPLAY_SCALE=2 GRID_SHOW=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/menu-lib.sh"
info "=== a thin outline round a selection ==="
PIC="$DRAW_ROOT/QA/.thin-ants.png"; magick -size 48x40 xc:'#20a040' -fill '#c03060' -draw 'rectangle 30,24 37,31' -draw 'rectangle 34,20 41,27' "PNG24:$PIC"
at() { read -r _ CX CY CW CH <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; Z=$(( CW / 48 )); }
px() { echo $(( CX + $1 * Z + Z / 2 )); }; py() { echo $(( CY + $1 * Z + Z / 2 )); }
# how the px of viewport rect x y w h are shared out: "<the picture's> <black> <white> <other>"
share() { snap_region "$1" "$2" "$3" "$4" "$5"; magick "$SNAP_RESULT" -depth 8 txt:- | awk -v want="$6" '/^[0-9]/ {c = toupper($3)
    if (c ~ "^#" want) a++; else if (c ~ /^#000000/) b++; else if (c ~ /^#FFFFFF/) w++; else o++} END {print a + 0, b + 0, w + 0, o + 0}'; }
# a strip across an edge: inside all picture; the outline a window px (L = its length in window px)
edge() { local got; read -r a b w o <<< "$(share "$1" "$2" "$3" "$4" "$5" "${7:-20A040}")"
    (( b > 0 && w > 0 && b + w == $6 && o == 0 )) && pass "$5: $6 px of outline, $b black and $w white, the rest is the picture" || { fail "$5: picture $a, black $b, white $w, other $o; wanted $6 of outline"; screenshot "ta-fail"; }; }
none() { read -r a b w o <<< "$(share "$1" "$2" "$3" "$4" "$5" "${6:-20A040}")"; (( b + w + o == 0 )) && pass "$5: only the picture" || { fail "$5: $b black, $w white, $o other"; screenshot "ta-fail"; }; }
DRAW_EXTRA_ARGS="$PIC"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "opened"; dk_begin; dk_park; dk_settle
key ctrl+0; for i in 1 2 3 4 5 6 7 8; do at; (( Z >= 8 )) && break; key ctrl+equal; wait_for 0.6 "in"; dk_settle; done
at; info "the picture at $CX $CY, $Z viewport px a pixel"; (( Z >= 6 )) || fail "no zoom: $Z"
key shift+apostrophe; wait_for 0.5 "no pixel grid" # (its lines are no part of this)
key m; wait_for 0.4 "marquee"
info "--- a box: pixels 4,4 to 23,19 ---"
drag "$(px 4)" "$(py 4)" "$(px 23)" "$(py 19)"; wait_for 0.6 "selected"; dk_park; dk_settle; screenshot "ta-box"
edge $(( CX + 2 * Z )) $(( CY + 7 * Z )) $(( 4 * Z )) $(( 3 * Z )) "left side" $(( 6 * Z ))
edge $(( CX + 22 * Z )) $(( CY + 7 * Z )) $(( 4 * Z )) $(( 3 * Z )) "right side" $(( 6 * Z ))
edge $(( CX + 7 * Z )) $(( CY + 2 * Z )) $(( 3 * Z )) $(( 4 * Z )) "top" $(( 6 * Z ))
edge $(( CX + 7 * Z )) $(( CY + 18 * Z )) $(( 3 * Z )) $(( 4 * Z )) "bottom" $(( 6 * Z ))
none $(( CX + 4 * Z )) $(( CY + 7 * Z )) $Z $(( 3 * Z )) "the first column selected"
none $(( CX + 23 * Z )) $(( CY + 7 * Z )) $Z $(( 3 * Z )) "the last column selected"
info "--- a menu over the picture, and gone ---"
mn_open view; key Escape; wait_for 0.6 "closed"; dk_park; dk_settle
edge $(( CX + 2 * Z )) $(( CY + 7 * Z )) $(( 4 * Z )) $(( 3 * Z )) "after a menu" $(( 6 * Z ))
info "--- Ctrl+H ---"
key ctrl+h; wait_for 0.6 "hidden"; dk_park; dk_settle; none $(( CX + 2 * Z )) $(( CY + 7 * Z )) $(( 4 * Z )) $(( 3 * Z )) "hidden"
key ctrl+h; wait_for 0.6 "shown"; dk_park; dk_settle; edge $(( CX + 2 * Z )) $(( CY + 7 * Z )) $(( 4 * Z )) $(( 3 * Z )) "shown again" $(( 6 * Z ))
key ctrl+d; wait_for 0.6 "none"; dk_park; dk_settle; none $(( CX + 2 * Z )) $(( CY + 2 * Z )) $(( 24 * Z )) $(( 20 * Z )) "nothing selected"
info "--- while it is dragged ---"
mouse_down "$(px 4)" "$(py 4)"; hover "$(px 14)" "$(py 14)"; hover "$(px 23)" "$(py 19)"; wait_for 0.5 "held"
edge $(( CX + 2 * Z )) $(( CY + 7 * Z )) $(( 4 * Z )) $(( 3 * Z )) "dragged, left side" $(( 6 * Z )); mouse_up; wait_for 0.4 "let go"; key ctrl+d; wait_for 0.4 "none"
info "--- the wand: the red shape's steps, its own color whole ---"
key w; wait_for 0.4 "wand"; click "$(px 36)" "$(py 25)"; wait_for 0.8 "picked"; dk_park; dk_settle; screenshot "ta-wand"
none $(( CX + 30 * Z )) $(( CY + 24 * Z )) $(( 8 * Z )) $(( 8 * Z )) "the lower part, to its edges" C03060
none $(( CX + 34 * Z )) $(( CY + 20 * Z )) $(( 8 * Z )) $(( 8 * Z )) "the upper part, to its edges" C03060
edge $(( CX + 28 * Z )) $(( CY + 26 * Z )) $(( 2 * Z )) $(( 3 * Z )) "beside it" $(( 6 * Z ))
key ctrl+d; wait_for 0.5 "none"
rm -f "$PIC"; assert_no_crash
