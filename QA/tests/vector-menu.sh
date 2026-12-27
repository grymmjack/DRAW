#!/bin/bash
# =============================================================================
# vector-menu.sh - QA test: the VECT menu, the right-click menu, the options of vector
# layers (TOOLS/VECTOR-MENU, ASSETS/UI/settings-vector.html)
#   1. VECT opens on a vector layer, not on a pixel layer
#   2. right-click on an object selects it and opens its menu: DELETE, PASTE where it was opened
#   3. SELECTION SCOPE: ALL VECTOR LAYERS - Ctrl+A and a move reach both layers, one undo step
#   4. SET DEFAULT STYLE FROM SELECTION: a new rectangle has the object's style
#   5. ANTI-ALIASING on a vector layer is that layer's own: no soft pixels; kept in the .draw; ALL VECTOR LAYERS LIKE THIS
#   6. Settings > VECTOR: its values, a change, OK saves it
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== vector layers: menus and options ==="
S1='<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">'
echo "$S1<rect x=\"20\" y=\"40\" width=\"40\" height=\"20\" fill=\"#ff0000\"/></svg>" > "$VX/a.svg"
echo "$S1<circle cx=\"150\" cy=\"60\" r=\"20\" fill=\"#00ff00\" stroke=\"#0000ff\" stroke-width=\"3\"/></svg>" > "$VX/b.svg"
is() { [[ "$2" == "$3" ]] && pass "$1: $2" || { fail "$1: '$2', wanted '$3'"; screenshot "vector-menu-fail"; }; }
at() { read -r AX AY <<< "$(vx_xy $1 $2)"; }
box() { vx_obj $1 | awk '{print $5, $6, $7, $8}'; }
vm() { grep -m1 '^VECM ' "$VX_DUMP" | cut -d' ' -f$(( $1 + 1 ))-${2:-$(( $1 + 1 ))}; }
undo() { park_mouse; key ctrl+z; wait_for 0.8 "undo"; vx_settle; }
rmenu() { # X Y: the right-click menu on canvas pixel X Y
    at $1 $2; right_click $AX $AY; wait_for 0.6 "menu"; hover $(( AX - 3 )) $(( AY - 3 )); wait_for 0.3 "dump"; }
row() { # ACTION: click that row
    local y h mx; read -r _ _ _ _ mx _ <<< "$(grep -m1 '^DMENU ' "$VX_DUMP")"
    read -r _ _ _ y h _ <<< "$(grep -m1 "^DMENUR [0-9]* $1 " "$VX_DUMP")"
    [[ -n "$y" ]] || { fail "no row $1 in the menu"; return 1; }
    click $(( mx + 20 )) $(( y + h / 2 )); wait_for 0.7 "row $1"; vx_settle; }
opens() { # the VECT root: does its menu open?
    local x w; read -r _ _ x w <<< "$(grep -m1 '^MROOT vect ' "$VX_DUMP")"; [[ -n "$x" ]] || { echo "no root"; return; }
    { click $(( x + w / 2 )) 6; wait_for 0.6 "VECT"; hover $(( x + w / 2 + 1 )) 6; wait_for 0.3 "dump"; } >&2
    grep -q '^MENUI .*3516' "$VX_DUMP" && echo yes || echo no
    { key Escape; wait_for 0.4 "closed"; } >&2; }
F="$VX/doc.draw"; vx_run mk --new vga --vector-svg "$VX/a.svg" --vector-svg "$VX/b.svg" --export "$F"
vx_relaunch "$F"; key v; wait_for 0.4 "Move"; vx_settle
is "a circle on the current layer" "$(vx_objs)" 1
is "VECT on a vector layer opens" "$(opens)" yes
# -- right-click --
rmenu 150 60; screenshot "vector-menu-right"; is "right-click selects it" "$(vx_obj 1 | awk '{print $4}')" 1
row 303; rmenu 60 120; row 305
is "COPY, then PASTE where the menu was opened" "$(vx_objs) $(box 2)" "2 40 100 80 140"
rmenu 60 120; row 306; is "DELETE" "$(vx_objs)" 1
# -- scope --
vx_cmd "selection scope all vector"; park_mouse; key ctrl+a; wait_for 0.5 "all"; vx_settle
is "scope ALL VECTOR: the other layer has a selection too" "$(grep -m1 '^VECS ' "$VX_DUMP" | awk '{print $5, ($6 > 0)}')" "1 1"
key Right; wait_for 0.5 "nudge"; vx_settle; is "an arrow key moves this one" "$(box 1)" "131 40 171 80"
key ctrl+d; wait_for 0.4 "none"; at 30 50; click $AX $AY; wait_for 0.6 "pick below"; vx_settle
is "a click on the other layer's object goes there; it had moved" "$(box 1)" "21 40 61 60"
undo; is "one Ctrl+Z" "$(box 1)" "20 40 60 60"
vx_cmd "selection scope this layer"
# -- the default style --
rmenu 40 50; row 3510; key r; wait_for 0.4 "Rect"; at 200 100; X1=$AX; Y1=$AY; at 230 120; drag $X1 $Y1 $AX $AY; wait_for 0.7 "rect"; vx_settle
is "a new rectangle has the default style" "$(vx_obj 2 | awk '{print $9, $10}')" "FFFF0000 -"
undo; vx_cmd "reset default style"; is "RESET" "$(vm 6)" ""
# -- anti-aliasing --
P="$VX/a1.png"; vx_soft() { python3 - "$1" "$VX/px.py" <<'PY'
import sys, re
src = open(sys.argv[2]).read().split("h8 =")[0]; exec(src)
print(sum(1 for r in png(sys.argv[1]) for v in r if 0 < v[3] < 255))
PY
}
al() { grep -m1 "^AAL" "$VX_DUMP" | tr " " "\n" | sed -n "s/.*:V//p" | tr -d "\n"; }; is "both layers anti-aliased, as in Settings" "$(al)" "11"
vx_cmd "toggle anti-aliasing"; vx_settle; is "this layer's own: off" "$(vm 1) $(al | tr -d 1)" "0 0"; is "... the other keeps its own" "$(al | tr -d 0)" 1
vx_cmd "all vector layers like this one"; vx_settle; is "ALL VECTOR LAYERS LIKE THIS" "$(al)" 00; undo; is "... one Ctrl+Z" "$(al | tr -d 0)" 1; vx_cmd "all vector layers like this one"; vx_settle
M0=$(md5sum "$F"); wake_draw; key ctrl+s; wait_for 1.5 "saved"; key Return; wait_for 0.5 "any dialog"
[[ "$(md5sum "$F")" != "$M0" ]] && pass "Ctrl+S wrote the .draw" || { fail "not saved"; screenshot "vector-menu-save"; }
vx_run hard "$F" --export "$P"; is "no half-transparent pixels" "$(vx_soft "$P")" 0
vx_relaunch "$F"; key v; wait_for 0.3 "Move"; vx_settle; is "kept in the .draw" "$(vm 1) $(al)" "0 00"
vx_cmd "toggle anti-aliasing"; vx_cmd "all vector layers like this one"; vx_settle; is "on again" "$(al)" 11
# -- Settings > VECTOR --
su_init VECTOR 13; su_open; screenshot "vector-menu-settings"
[[ "$(su_v VECTOR_ANTIALIAS)" == [1-]* ]] && pass "anti-aliasing on by default" || fail "VECTOR_ANTIALIAS $(su_v VECTOR_ANTIALIAS)"
is "Settings > VECTOR" "$SU_TAB $(su_v VECTOR_ANTIALIAS) $(su_v VECTOR_MODE) $(su_v VECTOR_CUT_STROKED) $(su_v VECTOR_SCOPE)" "13 $(su_v VECTOR_ANTIALIAS) 0 1 0"
if su_show VECTOR_MODE; then su_click $(( BX + BW - 6 )) $(( BY + BH / 2 )); is "DRAWING MODE: OBJECT" "$(su_v VECTOR_MODE)" 1; else fail "no VECTOR_MODE box"; fi
key Return; wait_for 1.0 "OK"; is "saved" "$(cfgv VECTOR_MODE)" OBJECT
vx_settle; is "used" "$(vm 3)" 1
# -- a pixel layer --
key ctrl+shift+n; wait_for 0.8 "a pixel layer"; vx_settle
[[ -z "$(vx_vec)" ]] && is "VECT off a vector layer stays shut" "$(opens)" no || fail "still on a vector layer"
assert_no_crash
vx_done
