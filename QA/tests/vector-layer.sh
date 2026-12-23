#!/bin/bash
# =============================================================================
# vector-layer.sh - QA test: VECTOR layers, the layer itself (TOOLS/VECTOR-RUN,
# PLANS/VECTOR-LAYERS.md V2)
#   1. --vector-svg FILE: an SVG as a vector layer; its rectangle's, circle's and
#      half-clear bar's pixels exported
#   2. the .draw keeps it a VECTOR layer: opened again, the same pixels
#   3. two files = two layers; a file that is no SVG and a missing one: exit 1, said why
#   4. NEW VECTOR LAYER (command palette): an empty one; Ctrl+Z / Ctrl+Y
#   5. right-click on the layer panel's + : a menu with the kinds of layer
#   6. the opened .draw in the window: its objects are in the dump; DUPLICATE LAYER copies
#      them, the spray is refused, RASTERIZE VECTOR LAYER makes it a pixel layer,
#      Ctrl+Z makes it a vector layer again
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== vector layers: the layer ==="

cat > "$VX/a.svg" <<'X'
<?xml version="1.0"?>
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="48" viewBox="0 0 64 48">
  <rect x="4" y="4" width="16" height="10" fill="#ff0000"/>
  <g id="pair"><circle cx="40" cy="24" r="10" style="fill:#00ff00;stroke:none"/>
  <path d="M4 40H60V44H4Z" fill="#0000ff" fill-opacity="0.5"/></g>
</svg>
X
echo '<svg width="64" height="48"><rect x="50" y="2" width="10" height="10" fill="#ffff00"/></svg>' > "$VX/b.svg"
echo 'hello' > "$VX/no.svg"
vx_run a "${VX_NEW[@]}" --vector-svg "$VX/a.svg" --export "$VX/a.png" --export "$VX/a.draw" &
vx_run ab "${VX_NEW[@]}" --vector-svg "$VX/a.svg" --vector-svg "$VX/b.svg" --export "$VX/ab.png" &
vx_run no "${VX_NEW[@]}" --vector-svg "$VX/no.svg" --export "$VX/no.png" &
vx_run gone "${VX_NEW[@]}" --vector-svg "$VX/gone.svg" --export "$VX/gone.png" &
wait
vx_run re "$VX/a.draw" --export "$VX/re.png"
P=$(vx_px "$VX/a.png" 4,4 19,13 3,4 20,13 40,24 40,15)
[[ "$(vx_rc a)" == 0 && "$P" == "FF0000FF FF0000FF "*" 00FF00FF 00FF00FF" ]] && [[ "$(vx_box "$VX/a.png" FF0000FF)" == "4 4 19 13" ]] \
    && pass "--vector-svg: the rectangle is exactly x 4-19, y 4-13, the circle is there" || fail "a: exit $(vx_rc a), [$P] box $(vx_box "$VX/a.png" FF0000FF), console: $(vx_said a)"
B=$(vx_px "$VX/a.png" 10,42); info "the half-clear bar: $B"
[[ "$B" != "0000FFFF" && "$B" != "$(vx_px "$VX/a.png" 0,0)" ]] && pass "fill-opacity 0.5: neither solid blue nor the background ($B)" || fail "bar: $B"
grep -q "3 objects" "$VX/a.out" && pass "the console: 3 objects read" || fail "console: $(cat "$VX/a.out" | tail -3)"
cmp -s <(python3 "$VX/px.py" px "$VX/a.png" $(for y in $(seq 0 47); do for x in $(seq 0 63); do echo "$x,$y"; done; done)) \
       <(python3 "$VX/px.py" px "$VX/re.png" $(for y in $(seq 0 47); do for x in $(seq 0 63); do echo "$x,$y"; done; done)) \
    && [[ "$(vx_rc re)" == 0 ]] && pass "the .draw opened again: every pixel the same" || fail "re: exit $(vx_rc re), $(vx_said re)"
[[ "$(vx_rc ab)" == 0 && "$(vx_box "$VX/ab.png" FFFF00FF)" == "50 2 59 11" && "$(vx_box "$VX/ab.png" FF0000FF)" == "4 4 19 13" ]] && pass "two --vector-svg: both layers show" || fail "ab: exit $(vx_rc ab)"
[[ "$(vx_rc no)" == 1 && "$(vx_rc gone)" == 1 ]] && grep -qi "no such file" "$VX/gone.out" && pass "no SVG / no file: exit 1 ($(grep -i no.svg "$VX/no.out" | head -1 | sed 's/\x1b\[[0-9;]*m//g'))" || fail "no: $(vx_rc no) $(vx_said no); gone: $(vx_rc gone) $(vx_said gone)"

# -- the window --
vx_type() { awk -v s="$1" '$1=="LAYER" && $2==s {print $5; exit}' "$VX_DUMP"; }
vx_settle; [[ -z "$(vx_vec)" ]] && pass "a pixel layer: no VEC line" || fail "VEC on a pixel layer: $(vx_vec)"
vx_cmd "new vector layer"; vx_settle
read -r SL N _ <<< "$(vx_vec)"
[[ -n "$SL" && "$N" == 0 && "$(vx_type "$SL")" == 7 ]] && pass "NEW VECTOR LAYER: empty, layer $SL" || fail "no vector layer: [$(vx_vec)] type [$(vx_type "$SL")]"
park_mouse; key ctrl+z; wait_for 1.0 "undo"; vx_settle; [[ -z "$(vx_vec)" ]] && pass "Ctrl+Z: gone" || fail "after Ctrl+Z: $(vx_vec)"
key ctrl+y; wait_for 1.0 "redo"; vx_settle; [[ -n "$(vx_vec)" ]] && pass "Ctrl+Y: back" || fail "after Ctrl+Y: no VEC"
[[ "$(grep "^LAYERN $SL " "$VX_DUMP")" == *" VECTOR" ]] && pass "and its name with it" || fail "name: $(grep "^LAYERN" "$VX_DUMP" | tr '\n' ';')"
screenshot "vector-row"
dk_p layers; BW=$(( (P_W - 18) / 6 ))
PX=$(( P_X + 4 + 4 * (BW + 2) + BW / 2 )); PY=$(( P_Y + P_H - 5 ))
right_click $PX $PY; wait_for 0.6 "the + menu"; screenshot "vector-plus-menu"
L0=$(grep -c '^LAYER ' "$VX_DUMP")
info "popups: $(grep '^POPUP' "$VX_DUMP" | tr '\n' ';')"
read -r _ _ MX MY MW MH <<< "$(grep -m1 '^POPUP ' "$VX_DUMP")" # 8 rows + a divider, the 4th a little over a third down
click $(( MX + 30 )) $(( MY + MH * 42 / 100 )); wait_for 1.0 "4th row"; vx_settle
[[ "$(grep -c '^LAYER ' "$VX_DUMP")" == $(( L0 + 1 )) && "$(vx_vec)" == *" 0 0 0" ]] && pass "right-click on + , 4th row: NEW VECTOR LAYER" || fail "+ menu: layers $L0 -> $(grep -c '^LAYER ' "$VX_DUMP"), VEC $(vx_vec)"

# -- the opened .draw --
vx_relaunch "$VX/a.draw"
for i in 1 2 3 4 5; do [[ -n "$(vx_vec)" ]] && break; key Page_Up; wait_for 0.4 "layer"; vx_settle; done
read -r SL N _ <<< "$(vx_vec)"
[[ "$N" == 4 ]] && [[ "$(vx_obj 1)" == *" rect 0 0 4 4 20 14 FFFF0000 - "* ]] && pass "opened: 4 objects (a group of 2 + a rectangle): $(vx_obj 1)" || fail "opened: VEC $(vx_vec) | $(vx_obj 1)"
[[ "$(vx_obj 3)" == *" ellipse "*" 30 14 50 34 FF00FF00 - "* ]] && pass "the circle in its group: $(vx_obj 3)" || fail "object 3: $(vx_obj 3)"
read -r X Y <<< "$(vx_xy 30 6)"
snap_region $(( X - 20 )) $(( Y - 5 )) 60 10 "before-brush"; S1=$SNAP_RESULT
key k; wait_for 0.4 "spray"; drag $X $Y $(( X + 40 )) $Y; wait_for 0.5 "stroke"; park_mouse; wait_for 0.5 "settle"
snap_region $(( X - 20 )) $(( Y - 5 )) 60 10 "after-brush"; assert_regions_same "$S1" "$SNAP_RESULT" "the spray is refused on a vector layer" 0
L0=$(grep -c '^LAYER ' "$VX_DUMP")
vx_cmd "duplicate layer"; vx_settle
[[ "$(grep -c '^LAYER ' "$VX_DUMP")" == $(( L0 + 1 )) && "$(vx_vec)" == *" 4 0 0" && "$(vx_vec)" != "$SL "* ]] && pass "DUPLICATE LAYER: its own 4 objects ($(vx_vec))" || fail "duplicate: layers $L0 -> $(grep -c '^LAYER ' "$VX_DUMP"), VEC $(vx_vec)"
vx_cmd "rasterize vector layer"; vx_settle
[[ -z "$(vx_vec)" ]] && pass "RASTERIZE VECTOR LAYER: a pixel layer" || fail "still a vector layer: $(vx_vec)"
park_mouse; key ctrl+z; wait_for 1.0 "undo"; vx_settle
[[ "$(vx_vec)" == *" 4 0 0" ]] && pass "Ctrl+Z: a vector layer again, 4 objects" || fail "after undo: $(vx_vec)"
screenshot "vector-opened"
assert_no_crash
vx_done
