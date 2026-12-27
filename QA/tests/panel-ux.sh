#!/bin/bash
# =============================================================================
# panel-ux.sh - QA test: the UX controls in panels and bars that draw their own lists
#   (GUI/PANEL-UX): the command palette (its rows' texts, the mouse moves the highlight, the wheel's
#   place kept by the arrows, NOTHING FOUND, a click runs the row), the 3D COLOR
#   SPACE panel's tabs, switches and slider, a button lights under the mouse and goes out again
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt COLOR_SPACE_3D_VISIBLE=1 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== UX controls in the panels ==="
dk_begin
is() { [[ "$1" == $2 ]] && pass "$3: ${1:0:90}" || { fail "$3: '$1', wanted '$2'"; screenshot "panel-ux-fail"; }; }
l() { grep -m1 "^$1 " "$DK_DUMP"; }
cp_n() { l CMDPAL | cut -d' ' -f"$1"; } # 2 typed 3 results 4 highlighted 5- its name
row() { local x y w h n s; read -r _ x y w h n s <<< "$(l CMDPALB)"; echo "$(( x + ${2:-200} )) $(( y + $1 * h + h / 2 ))"; }
snapped() { snap_region "$1" "$2" "$3" "$4" "$5" >/dev/null; echo "$SNAP_RESULT"; }
inks() { magick "$1" -unique-colors -format '%w' info:; } # how many colors are in it

info "--- the command palette ---"
park_mouse; key question; wait_for 1.0 "open"; dk_settle
read -r _ X Y W H ROWS _ <<< "$(l CMDPALB)"
[[ -n "$ROWS" ]] && pass "it is open: $ROWS rows of $H px" || fail "no palette"
snap_region $(( X + 2 )) $(( Y + H )) 60 $(( H * 3 )) "pux-kind"; (( $(inks "$SNAP_RESULT") > 1 )) && pass "the rows say what kind they are" || fail "an empty first column"
is "$(cp_n 4)" 0 "the first row is lit"
hover $(row 4); wait_for 0.4 "over row 5"; dk_settle; is "$(cp_n 4)" 4 "the mouse on row 5: it is lit"
key Down; wait_for 0.3 "Down"; dk_settle; is "$(cp_n 4)" 5 "Down goes on from there, the mouse at rest"
for i in $(seq 1 12); do key Down; done; wait_for 0.4 "further"; dk_settle; is "$(cp_n 4)" 17 "past the last row"; (( $(l CMDPALB | cut -d' ' -f7) >= 3 )) && pass "the list went along" || fail "not scrolled: $(l CMDPALB)"
for c in q x z q x; do type_text "$c"; done; wait_for 0.5 "typed"; dk_settle; is "$(cp_n 3)" 0 "nothing has qxzqx"; screenshot "pux-palette-none"
for i in 1 2 3 4 5; do key BackSpace; done; for c in i n v e r t; do type_text "$c"; done; wait_for 0.6 "typed"; dk_settle
is "$(cp_n 5-)" "*nvert*" "INVERT is found"; screenshot "pux-palette-found"
for i in 1 2 3 4 5 6; do key BackSpace; done; for c in d o t " " t o o l; do type_text "$c"; done; wait_for 0.6 "typed"; dk_settle; is "$(cp_n 5-)" "Dot Tool*" "DOT TOOL is first"
click $(row 0); wait_for 0.6 "clicked"; dk_settle; [[ -z "$(l CMDPAL)" ]] && pass "a click on the row closes it" || fail "still open"

park_mouse; key question; wait_for 0.8 "open"; dk_settle; for c in d r a w " " s t r i n g " " l a y e r; do type_text "$c"; done; wait_for 0.6 "typed"; dk_settle
is "$(cp_n 5-)" "Layer: New DRAW String Layer (QB64's DRAW commands)" "a long name, whole"; key Escape; wait_for 0.4 "closed"; dk_settle

info "--- 3D COLOR SPACE ---"
b() { l "C3DUB $1" | cut -d' ' -f3-6; }
c3() { l C3DU | cut -d' ' -f"$1"; } # 2 space 3 view 4 slice on 5 cut
cb() { local x y w h; read -r x y w h <<< "$(b "$1")"; (( ${w:-0} > 0 )) || { fail "no $1: $(l C3DU)"; return; }; click $(( x + w * ${2:-50} / 100 )) $(( y + h / 2 )); wait_for 0.5 "$1"; dk_park; dk_settle; }
[[ -n "$(l C3DU)" ]] && pass "the panel shows" || fail "no C3DU line"
cb SP2; is "$(c3 2)" 2 "its third space"; cb SP0; is "$(c3 2)" 0 "and the first"
V="$(c3 3)"; cb CLOUD; A="$(c3 3)"; cb SOLID; B="$(c3 3)"; [[ "$A" != "$B" ]] && pass "CLOUD $A, SOLID $B" || fail "the view: $V $A $B"
S0="$(c3 4)"; cb SLICE; is "$(c3 4)" "$(( -1 - S0 ))" "SLICE turns"; [[ "$(c3 4)" == -1 ]] || cb SLICE
cb CUT 25; A="$(c3 5)"; cb CUT 75; B="$(c3 5)"; (( A < B )) && pass "the slider: $A% then $B%" || fail "the slider: $A $B"
read -r x y w h <<< "$(b SP1)"
R0="$(snapped $x $y $w $h pux-rest)"; hover $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.4 "over it"; R1="$(snapped $x $y $w $h pux-over)"
dk_park; wait_for 0.4 "off it"; R2="$(snapped $x $y $w $h pux-off)"
assert_regions_differ "$R0" "$R1" "a button lights under the mouse"; assert_regions_same "$R0" "$R2" "and goes out again"
screenshot "pux-panels"
assert_no_crash
