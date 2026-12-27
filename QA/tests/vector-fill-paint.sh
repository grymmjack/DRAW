#!/bin/bash
# =============================================================================
# vector-fill-paint.sh - QA test: the Fill tool on vector objects with the Drawer's gradient and
#   pattern bins, and its edit handles (TOOLS/VECTOR-FILL)
#   1. STYLE on the options bar / F2: a gradient bin; a click lays it across the object, one undo
#      step; its handles stay: an end dragged, another bin swaps it in place, Esc ends
#   2. a drag lays it along the drag; the right button turns it round
#   3. F3: a pattern bin; a click; its handles move, stretch, size and turn it; another bin swaps
#      it in place; Enter ends, a click on nothing too
#   4. Shift+click: the stroke
#   5. STYLE SOLID: a flat colour again
# QA-TIMEOUT: 240
# QA-LAUNCH: self   (its own file)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_SNAP=TRUE SELECTION_BAR=TRUE DRAWER_MINI_PALETTE=0 DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: the Fill tool with gradient and pattern bins ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect x="40" y="30" width="100" height="60" fill="#00ff00"/>
<rect x="180" y="30" width="100" height="60" fill="#ffff00" stroke="#0000ff" stroke-width="8"/>
</svg>
S
binxy() { # SLOT -> BX BY (it has to be in view)
    local cols row0 cx cy bw bh gx gy i=$(( $1 - 1 )) a; read -r -a a <<< "$(grep -m1 '^DRAWERL ' "$VX_DUMP")"
    cols=${a[1]}; cx=${a[7]}; cy=${a[8]}; bw=${a[9]}; bh=${a[10]}; gx=${a[11]}; gy=${a[12]}; row0=$(grep -m1 '^DRAWERR ' "$VX_DUMP" | awk '{print $2}')
    BX=$(( cx + i % cols * (bw + gx) + bw / 2 )); BY=$(( cy + (i / cols - row0) * (bh + gy) + bh / 2 )); }
bin() { binxy $1; click $BX $BY; wait_for 0.6 "bin $1"; vx_settle; }
f() { grep -m1 '^VFL ' "$VX_DUMP" | cut -d' ' -f2-4; }                   # style object what
kinds() { vx_obj $1 | awk '{print $(NF-2), $(NF-1)}'; }
vg() { grep -m1 '^VGR ' "$VX_DUMP" | cut -d' ' -f4-; }
hc() { grep -m1 "^VGRH $1 " "$VX_DUMP" | awk '{printf "%.4g,%.4g\n", $5, $6}'; }
pat() { grep -m1 "^VECP $1 $2 " "$VX_DUMP" | cut -d' ' -f4-; }          # w h alpha a b c d e f
pc() { grep -m1 "^VFLH $1 " "$VX_DUMP" | awk '{printf "%.4g %.4g\n", $5, $6}'; }
wn() { if awk -v a="$1" -v b="$2" 'BEGIN{n = split(a, p, /[ ,]/); m = split(b, q, /[ ,]/); if (n != m) exit 1; for (i = 1; i <= n; i++) if (p[i] - q[i] > 1.01 || q[i] - p[i] > 1.01) exit 1}'; then pass "$3: $1"; else w "$1" "$2" "$3"; fi; }
ph() { local x y; read -r x y <<< "$(pc $1)"; vn_at $x $y; HX=$AX; HY=$AY; HPX=$x; HPY=$y; } # a pattern handle -> HX HY, HPX HPY on the canvas
pdrag() { ph $1; vn_at $(awk -v a=$HPX -v b=$2 'BEGIN{print a + b}') $(awk -v a=$HPY -v b=$3 'BEGIN{print a + b}'); drag $HX $HY $AX $AY; wait_for 0.6 "handle $1"; vx_settle; }
sty() { local a; read -r -a a <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "${a[1]}" ]] || { fail "no control $1 on the bar"; return; }; click $(( a[2] + a[4] / 2 )) $(( a[3] + 7 )); wait_for 0.6 "STYLE"; vx_settle; }
Y0=$(sed -n 's/^CONST SBC_FL_Y0 *= *\([0-9]*\).*/\1/p' "$DRAW_ROOT/GUI/SEL-BAR.BI")
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
[[ "$(vx_objs)" == 2 ]] || { fail "the SVG's 2 objects: $(vx_vec)"; vx_done; return 0 2>/dev/null || exit 0; }

# 1
k f; w "$(f)" "" "the Fill tool with a colour: as before"
sty $(( Y0 + 1 )); w "$(f)" "1 0 0" "STYLE GRADIENT"; screenshot "vector-fill-paint-bar"
bin 1; c 90 60; w "$(f)" "1 1 0" "a click on the object: its handles are up"
raw_key down space; wait_real 0.4 "Space held"; raw_key up space; wait_real 0.3 "let go"; vx_settle; w "$(f)" "1 1 0" "Space held and let go (the hand): they are still up"
A="$(hc 1) $(hc 2)"; G1=$(vg); [[ "$A" != " " && "$(vx_obj 1)" != *FF00FF00* ]] && pass "the bin's gradient fills it ($A, $G1)" || fail "no gradient: $A $(vx_obj 1)"
screenshot "vector-fill-paint-gradient"
read -r X Y <<< "$(hc 2 | tr ',' ' ')"; m $X $Y 120 80; wn "$(hc 2)" "120,80" "its end dragged"
B="$(hc 1) $(hc 2)"; bin 2; w "$(hc 1) $(hc 2)" "$B" "another bin: the same place"; [[ "$(vg)" != "$G1" ]] && pass "its colours" || fail "the second bin's colours: $(vg)"
undo; w "$(vg | cut -d' ' -f3-)" "$(cut -d' ' -f3- <<< "$G1")" "Ctrl+Z: the first bin's"
undo; w "$(hc 1) $(hc 2)" "$A" "Ctrl+Z: the end where it was"
undo; [[ "$(vx_obj 1)" == *FF00FF00* ]] && pass "Ctrl+Z: the flat fill" || fail "still: $(vx_obj 1)"
c 90 60; k Escape; w "$(f)" "1 0 0" "Esc: the handles go"; w "$(vx_objs)" 2 "nothing else"

# 2
m 60 40 120 80; w "$(f)" "1 1 0" "a drag: laid"; wn "$(hc 1) $(hc 2)" "60,40 120,80" "along the drag"; S=$(vg)
k Escape; vn_at 90 60; right_click $AX $AY; wait_for 0.6 "right"; vx_settle; [[ "$(vg)" != "$S" ]] && pass "the right button: the other way round" || fail "right button: $(vg)"
k Escape

# 3
k F3; vx_settle; w "$(f)" "2 0 0" "F3: patterns"
bin 1; c 90 60; w "$(f)" "2 1 0" "a click: the pattern's handles"; P="$(pat 1 0)"; [[ -n "$P" ]] && pass "the bin tiles it: $P" || fail "no pattern: $(vx_obj 1)"
w "$(cut -d' ' -f4-9 <<< "$P")" "1 0 0 1 0 0" "in its own pixels, from the picture's corner"
screenshot "vector-fill-paint-pattern"
pdrag 1 6 4; wn "$(pat 1 0 | cut -d' ' -f4-9)" "1 0 0 1 6 4" "its corner: moved"
E0=$(pc 1); L=$(pc 2); read -r X0 _ <<< "$E0"; read -r X1 _ <<< "$L"
pdrag 2 $(( X1 - X0 )) 0; wn "$(pat 1 0 | cut -d' ' -f4-7)" "2 0 0 1" "a side's end: twice as wide"; wn "$(pc 1)" "$E0" "the corner stays"
undo; w "$(pat 1 0 | cut -d' ' -f4-7)" "1 0 0 1" "Ctrl+Z"
read -r X0 Y0c <<< "$(pc 1)"; read -r X1 Y1c <<< "$(pc 4)"; pdrag 4 $(( X1 - X0 )) $(( Y1c - Y0c )); wn "$(pat 1 0 | cut -d' ' -f4-7)" "2 0 0 2" "the far corner: twice the size"
P=$(pat 1 0 | cut -d' ' -f4-9); bin 2; w "$(pat 1 0 | cut -d' ' -f4-9)" "$P" "another bin: the same place and size"
ph 5; read -r CX CY <<< "$(pc 1)"; D=$(awk -v x=$HPX -v y=$HPY -v a=$CX -v b=$CY 'BEGIN{print a - (y - b), b + (x - a)}'); vn_at $D; drag $HX $HY $AX $AY; wait_for 0.6 "turn"; vx_settle
awk -v s="$(pat 1 0)" 'BEGIN{split(s, p, " "); exit !(p[5] > 1.8 && p[4] < .3 && p[4] > -.3)}' && pass "the round one: turned a quarter" || fail "turned: $(pat 1 0)"
screenshot "vector-fill-paint-turned"
k Return; w "$(f)" "2 0 0" "Enter: done"; c 90 60; c 20 150; w "$(f)" "2 0 0" "a click on nothing: done"
m 60 40 70 45; wn "$(pat 1 0 | cut -d' ' -f8-9)" "10 5" "laid with a drag: moved by it"

# 4
sc 180 60; w "$(f)" "2 2 1" "Shift+click: the stroke"; [[ -n "$(pat 2 1)" ]] && pass "in tiles" || fail "stroke: $(vx_obj 2)"
[[ "$(vx_obj 2)" == *FFFFFF00* ]] && pass "its fill as it was" || fail "its fill: $(vx_obj 2)"

# 5
sty $Y0; w "$(f)" "" "STYLE SOLID"; c 90 60; w "$(pat 1 0)" "" "a colour again"
assert_no_crash
vx_done
