#!/bin/bash
# =============================================================================
# rip-select.sh - QA test: RIP Select (TOOLS/RIP-SELECT RIPS_, native/rip_edit.h): buttons, regions and
#   drawings of a RIP layer are clicked, moved, resized, edited in the panel, aligned, copied and
#   deleted; every change is one undo, even with ONE UNDO on
# QA-OPTIONS: WORKSPACE=rip DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 RIP_FONT=0 RIP_ONE_UNDO=1
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== RIP Select ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "rip-select-fail"; }; }
src() { grep -m1 '^RIPT ' "$VX_DUMP" | cut -c6-; }
picked() { grep -m1 '^RIPE ' "$VX_DUMP" | cut -d' ' -f3; }
bx() { grep -m1 "^RIPEB $1 " "$VX_DUMP" | cut -d' ' -f4-7; }
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
d() { local a b; read -r a b <<< "$(vx_xy $1 $2)"; drag $a $b $(vx_xy $3 $4); wait_for 0.6 "dragged"; vx_settle; }
cl() { click $(vx_xy $1 $2); wait_for 0.6 "clicked"; vx_settle; }
k() { key $1; wait_for 0.5 "$1"; vx_settle; }
press() { local x y w h; read -r _ _ x y w h <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$h" ]] || { fail "no box for $1"; return; }; click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.5 "$1"; vx_settle; }
put() { press $1; key ctrl+a; type_text "$2"; key Return; wait_for 0.5 "$1 = $2"; vx_settle; }
R="${QA_TMP:-/tmp}/rip-select-$$.rip"
printf '!|1K|*\r\n!|1B00000201DU02000F080F080700010E07000000|1U16164E260000<>FILES<>F^M|1U5K1Q8W2G0000<>MAIL<>E^M\r\n!|1M00B45KDW781000000Q\r\n!|c0E|L16464E46\r\n!|#|#|#\r\n' > "$R"
DRAW_EXTRA_ARGS="--rip $R"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; park_mouse
vx_cmd "RIP Select Tool"; vx_settle
is "$(grep -m1 '^RIPE ' "$VX_DUMP" | cut -d' ' -f2)" 4 "four things: two buttons, a region, a line"
is "$(v HEAD)" "NOTHING SELECTED" "none is selected"; is "$(v PEN)" 0 "the pen's rows are away"; screenshot "rip-select-none"
A="$(src)"; grep '^RIPEB' "$VX_DUMP"

# click, the panel's fields
cl 100 60; is "$(picked)" 1 "a click selects"; is "$(v LABEL)" FILES "its text"; is "$(v SENDS)" "F^M" "what it sends"
is "$(v X) $(v Y)" "40 40" "where it is"; is "$(src)" "$A" "nothing is written"; screenshot "rip-select-one"
put SENDS "D^M"; is "$(src)" '*<>FILES<>D^M*' "SENDS: changed"; put LABEL "DOWN"; is "$(src)" '*<>DOWN<>D^M*' "LABEL: changed"
k Escape; k ctrl+z; is "$(src)" '*<>FILES<>D^M*' "Ctrl+Z: the label"; k ctrl+z; is "$(src)" "$A" "Ctrl+Z: SENDS too (ONE UNDO is on)"

# move, nudge, resize
cl 100 60; d 100 60 120 100; is "$(bx 0)" "60 80 *" "dragged: 20 right, 40 down"
k Right; is "$(bx 0)" "61 80 *" "the arrow key: one more"; k ctrl+z; k ctrl+z; is "$(src)" "$A" "two undos"
cl 100 60; read -r x0 y0 x1 y1 <<< "$(bx 0)"; d $x1 $y1 $((x1 + 30)) $((y1 + 10)); is "$(bx 0)" "$x0 $y0 $((x1 + 30)) $((y1 + 10))" "the corner: bigger"; k ctrl+z
put X 50; is "$(bx 0)" "50 40 *" "X in the panel"; k Escape; k ctrl+z; is "$(src)" "$A" "back"

# the region, the line
cl 450 230; is "$(v HOT)" REGION "a region"; is "$(v SENDS)" Q "its SENDS"
k Escape; is "$(picked)" 0 "Esc: none"

# several: shift, align, distribute, duplicate, delete
cl 100 60; shift_click $(vx_xy 260 70); wait_for 0.6 "shift"; vx_settle; is "$(picked)" 2 "Shift + click: two"; is "$(v HEAD)" "2 SELECTED" "the panel says so"; screenshot "rip-select-two"
press AL3; read -r _ ya _ <<< "$(bx 0)"; read -r _ yb _ <<< "$(bx 1)"; is "$ya" "$yb" "TOP: in one line"; k ctrl+z; is "$(src)" "$A" "one undo"
d 20 20 620 330; is "$(picked)" 4 "a band around them all: four"; press AL0
for i in 1 2 3; do read -r a _ <<< "$(bx 0)"; read -r b _ <<< "$(bx $i)"; is "$b" "$a" "LEFT: thing $i"; done
k ctrl+z; is "$(src)" "$A" "one undo for all four"
k Escape; cl 100 60; press DUPLICATE; is "$(grep -m1 '^RIPE ' "$VX_DUMP" | cut -d' ' -f2)" 5 "DUPLICATE: five things"
k Delete; is "$(grep -m1 '^RIPE ' "$VX_DUMP" | cut -d' ' -f2)" 4 "Del: the copy is gone"
k ctrl+z; k ctrl+z; is "$(src)" "$A" "both undone"

# a double-click: SENDS has the keyboard
k Escape; double_click $(vx_xy 100 60); wait_for 0.8 "double-click"; vx_settle; key ctrl+a; type_text "X^M"; key Return; wait_for 0.6 "typed"; vx_settle
is "$(src)" '*<>FILES<>X^M*' "a double-click: type what it sends"; screenshot "rip-select-double"
assert_no_crash
rm -f "$R"
vx_done
