#!/bin/bash
# =============================================================================
# vector-smart.sh - QA test: Smart Shapes on a vector layer (TOOLS/VECTOR-SMART, VECTOR-SHAPES)
#   1. each kind of the Smart Shapes tool makes one object that keeps its numbers
#   2. Direct Select: the arrow keys change the numbers, one undo step each; Shift = 5 steps;
#      Ctrl+arrow still moves it; a node on its own still moves
#   3. a solid die = a group of faces, turned with the arrow keys; a face moved by hand
#      stops that until undone; the 3D text the same
#   4. SHAPE in the panel, the sliders in the Tool Options bar; saved in the .draw and read again
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE LAYER_PROPS_PANEL=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: smart shapes ==="
draw_quit; draw_settle; rm -f "$VX_DUMP"
F="$VX/a.draw"; vx_run make --new vga --export "$F"; [[ -f "$F" ]] || fail "no $F: $(vx_said make)"
DRAW_EXTRA_ARGS="$F"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
vx_cmd "New Vector Layer"; vx_settle

chip() { local a; read -r -a a <<< "$(grep -m1 '^PSTRIPG ' "$VX_DUMP")"
    if (( a[8] )); then CHX=$(( a[1] + a[3] / 2 )); CHY=$(( a[2] + $1 * a[4] + a[4] / 2 )); else CHX=$(( a[1] + $1 * a[3] + a[3] / 2 )); CHY=$(( a[2] + a[4] / 2 )); fi; }
bar() { local id x y cw; read -r _ id x y cw _ <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "$id" ]] || { fail "no control $1 in the bar"; return; }
    click $(( x + cw / 2 )) $(( y + 7 )); wait_for 0.5 "bar $1"; vx_settle; }
sm() { grep '^VSM ' "$VX_DUMP" | sed -n "${1:-\$}p" | cut -d' ' -f3-; }   # the last (or Nth) smart object: kind faces numbers
pn() { local x y w h; read -r _ _ x y w h <<< "$(grep -m1 "^LPPB N_$1 " "$VX_DUMP")"; [[ -n "$h" ]] || { fail "no $1 in the panel"; return; }   # a slider of the panel's SHAPE, at so many percent
    click $(( x + 4 + (w - 8) * $2 / 100 )) $(( y + h / 2 )); wait_for 0.6 "$1"; vx_settle; }
trk() { local cx cw; read -r _ _ cx CY cw _ <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "$CY" ]] || { fail "no control $1 in the bar"; return; }; TX=$(grep -m1 "^SELBARC $1 " "$VX_DUMP" | cut -d" " -f6); CY=$(( CY + 7 )); }
sl() { trk $1; click $(( TX + 40 * $2 / 100 )) $CY; wait_for 0.6 "bar $1"; vx_settle; }
bdrag() { trk $1; drag $(( TX + 40 * $2 / 100 )) $CY $(( TX + 40 * $3 / 100 )) $CY; wait_for 0.6 "bar $1 dragged"; vx_settle; }
nsm() { grep -c '^VSM ' "$VX_DUMP"; }
is() { [[ "$1" == $2 ]] && pass "$3: $1" || { fail "$3: '$1', wanted '$2'"; screenshot "vector-smart-fail"; }; }
rdrag() { vn_at $1 $2; mouse_down $AX $AY 3; vn_at $(( ($1 + $3) / 2 )) $(( ($2 + $4) / 2 )); hover $AX $AY; vn_at $3 $4; hover $AX $AY; mouse_up 3; wait_for 0.6 "right-dragged"; vx_settle; }

chip 6; click $CHX $CHY; wait_for 0.4 "FG"; chip 10; right_click $CHX $CHY; wait_for 0.4 "BG"
park_mouse; key s; wait_for 0.4 "smart shapes"; vx_settle
i=0
for kd in polygon pie rect tab pill pacman dice bevel arrow; do
    bar $(( 66 + i ))
    x=$(( 40 + (i % 5) * 60 )); y=$(( 40 + (i / 5) * 60 ))
    case $kd in polygon|pie|pacman) m $x $y $((x + 20)) $((y + 20));; *) m $((x - 20)) $((y - 20)) $((x + 20)) $((y + 20));; esac
    is "$(sm)" "$kd *" "$kd"
    i=$(( i + 1 ))
done
is "$(nsm)" 9 "nine objects with numbers"; screenshot "vector-smart-all"
key ctrl+s; wait_real 1.0 "saved"; vx_run nine "$F" --export "$VX/nine.png"
fc() { local a p t; a="$(vx_px "$VX/nine.png" "$2")"; for p in "${@:3}"; do t="$(vx_px "$VX/nine.png" "$p")"; [[ "$t" == "$a" ]] || { fail "$1: $p is $t, $2 is $a"; return; }; done; [[ "$a" != 000000* && "$a" != *00 ]] && pass "$1 filled all over: $a" || fail "$1 has no fill: $a"; }
fc "the pie, each slice" 112,37 103,28 97,28 88,37 88,43 97,52 103,52 112,43
fc "the pill, each segment" 270,33 285,33 270,47 285,47 295,42

# --- the arrow keys ---
k a
m 12 12 68 68; b="$(sm 1)"; k Up; a="$(sm 1)"
[[ "$b" != "$a" ]] && pass "Up: '$b' -> '$a'" || fail "Up changed nothing: '$b'"
undo; is "$(sm 1)" "$b" "one Ctrl+Z"
m 12 12 68 68; k shift+Up; is "$(sm 1)" "*SIDES=1[01] *" "Shift+Up: five steps"; undo
m 12 12 68 68; k ctrl+Right; is "$(sm 1)" "$b" "Ctrl+Right leaves its numbers"; undo

# --- its numbers in the panel (SHAPE) and in the Tool Options bar ---
m 12 12 68 68; pn SIDES 50; a="$(sm 1)"; is "$a" "*SIDES=1[5-8] *" "the panel's SIDES slider"
sl 79 25; is "$(sm 1)" "*POINTS=[45]? *" "the bar's POINTS slider"; screenshot "vector-smart-star"
is "$(sed -n 's/^LPPV N_POINTS=//p' "$VX_DUMP")" "$(sm 1 | sed 's/.*POINTS=\([0-9]*\).*/\1/')" "the panel says the same"
undo; is "$(sm 1)" "$a" "Ctrl+Z: the bar's slider, one step"; undo; is "$(sm 1)" "$b" "Ctrl+Z: the panel's"
m 72 12 128 68; is "$(sm 2)" "pie *" "the pie"; bdrag 82 20 80; a="$(sm 2)"; is "$a" "*SLICES=2[2-6] *" "SLICES dragged"; undo; [[ "$(sm 2)" != "$a" ]] && pass "one Ctrl+Z for the drag: $(sm 2)" || fail "the drag is still there"
k v; m 192 12 248 68; is "$(sm 4)" "tab *" "the tab"; bar 88; is "$(sm 4)" "*SIDE=2*" "with the Move tool: FLAT, BOTTOM"; undo; k a

# --- a solid die, 3D text ---
k v; k ctrl+a; k Delete; is "$(nsm)" 0 "all gone"
chip 6; click $CHX $CHY; wait_for 0.4 "FG"; chip 10; right_click $CHX $CHY; wait_for 0.4 "BG"; park_mouse; key s; wait_for 0.4 "smart shapes"; vx_settle; bar 72
rdrag 20 20 100 100; is "$(sm)" "solid 3 *" "a solid cube: a group of three faces"
bar 100; rdrag 110 20 190 100; is "$(sm)" "solid *" "a solid D20"; screenshot "vector-smart-dice"
k a; m 15 15 105 105; b="$(sm 1)"; k Right; a="$(sm 1)"; [[ "$a" != "$b" && "$a" == "solid 3"* ]] && pass "Right turns it: '$b' -> '$a'" || fail "Right: '$b' -> '$a'"
k Right; [[ "$(sm 1)" != "$a" ]] && pass "and again: $(sm 1)" || fail "the second Right: $(sm 1)"; screenshot "vector-smart-turned"
undo; is "$(sm 1)" "$a" "Ctrl+Z"
park_mouse; key s; wait_for 0.4 "smart shapes"; vx_settle; bar 75
vn_at 100 150; click $AX $AY; wait_real 1.0 "its box"; type_text "DRAW"; wait_for 0.6 "typed"; key Return Return; wait_for 1.0 "mesh"; vx_settle
m 40 110 280 190; is "$(sm)" "text3d *" "3D text"; screenshot "vector-smart-text"
k a; m 30 105 290 198; b="$(sm)"; k Right; [[ "$(sm)" != "$b" ]] && pass "Right turns the text: $(sm)" || fail "text: '$b'"; screenshot "vector-smart-text-turned"

# --- a face moved by hand (Ctrl+arrow) ---
k v; k ctrl+a; k Delete; park_mouse; key s; wait_for 0.4 "smart shapes"; vx_settle; bar 72; rdrag 20 20 100 100
k a; m 15 15 105 105; k Right; b="$(sm)"; k Escape; c 60 60; k ctrl+Right; m 15 15 105 105; k Right
is "$(sm)" "$b" "a face moved by hand: the numbers let it be"; undo; m 15 15 105 105; k Right; [[ "$(sm)" != "$b" ]] && pass "undone: they work again" || fail "after the undo: $b"
k v; k ctrl+a; k Delete; park_mouse; key s; wait_for 0.4 "smart shapes"; vx_settle; bar 72; rdrag 20 20 100 100; bar 66; m 200 60 240 100

# --- kept in the file ---
b="$(grep '^VSM ' "$VX_DUMP" | cut -d' ' -f3-)"
key ctrl+s; wait_real 1.0 "saved"; key Return; wait_for 0.5 "any dialog"; assert_no_crash
vx_relaunch "$F"
b2="$(grep '^VSM ' "$VX_DUMP" | cut -d' ' -f3-)"; is "$b2" "$b" "the numbers in the file"
vx_done
