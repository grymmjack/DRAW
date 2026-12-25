#!/bin/bash
# =============================================================================
# rip-buttons.sh - QA test: the RIP Button and RIP Region tools (TOOLS/RIP-LAYER RIPL_box_*) in the
#   RIP workspace: a box dragged is a |1B style + |1U button, or a |1M region; the same style is not
#   written twice; a click on one says what it sends; the places never get into the picture
# QA-OPTIONS: WORKSPACE=rip DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 RIP_FONT=0
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== RIP buttons and regions ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "rip-buttons-fail"; }; }
src() { grep -m1 '^RIPT ' "$VX_DUMP" | cut -c6-; }
hot() { grep -m1 '^RIPH ' "$VX_DUMP" | cut -d' ' -f2; }
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
d() { local a b; read -r a b <<< "$(vx_xy $1 $2)"; drag $a $b $(vx_xy $3 $4); wait_for 0.6 "dragged"; vx_settle; }
cl() { click $(vx_xy $1 $2); wait_for 0.6 "clicked"; vx_settle; }
press() { local x y w h; read -r _ _ x y w h <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$h" ]] || { fail "no box for $1"; return; }; click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.5 "$1"; vx_settle; }
put() { press $1; key ctrl+a; type_text "$2"; key Return; wait_for 0.5 "$1 = $2"; vx_settle; }
DRAW_EXTRA_ARGS="--rip new"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle
is "$(v HOT)" NONE "no tool of theirs: no fields for them"
park_mouse; vx_cmd "RIP Button Tool"; vx_settle
is "$(v HOT)" BUTTON "the Button tool: its fields in the panel"; screenshot "rip-buttons-tool"
put LABEL "FILES"; put SENDS "F^M"
d 40 40 160 80; is "$(src)" '*|1B00000201DU02*|1U16164E260000<>FILES<>F^M' "a button: its style, then it"
is "$(hot)" 1 "one place to click"; A="$(src)"
d 200 40 320 80; is "$(src)" "$A|1U*<>FILES<>F^M" "the next in the same style: no style command"
is "$(v HEAD)" "SELECTED BUTTON*" "what was just drawn is selected"
key Escape; wait_for 0.4 "none"; vx_settle; is "$(v HEAD)" "NEXT BUTTON" "Esc: the fields are the next button's"
press LOOK; read -r _ _ X Y W H <<< "$(grep -m1 '^LPPB LOOK ' "$VX_DUMP")"; click $((X + W / 2)) $((Y + 23 + 26)); wait_for 0.5 "CHISELED"; vx_settle
is "$(v LOOK)" CHISELED "LOOK"; put LABEL "MAIL"; put SENDS "E^M"; put HOTKEY "M"
d 40 120 160 160; is "$(src)" '*|1B*|1B*|1U????????2500<>MAIL<>E^M' "another look: a style, and its key"; screenshot "rip-buttons-three"
vx_cmd "RIP Region Tool"; vx_settle; key Escape; wait_for 0.4 "none"; vx_settle; is "$(v HOT)" REGION "the Region tool"
put SENDS "Q"; d 400 200 500 260; is "$(src)" '*|1M00B45KDW781000000Q' "a region"
is "$(hot)" 4 "four places"; screenshot "rip-buttons-region"
cl 100 60; is "$(v SENDS)" "F^M" "a click on a button takes what it sends"; is "$(hot)" 4 "and draws nothing"
key ctrl+z; wait_for 0.6 "undo"; vx_settle; is "$(hot)" 3 "Ctrl+Z: the region is gone"
assert_no_crash
vx_done
