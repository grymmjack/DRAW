#!/bin/bash
# =============================================================================
# slice-tool.sh - QA test: the Slice tool (TOOLS/SLICE)
#   1. Alt+K; a drag on empty canvas makes a slice, a click picks, Shift+click adds, a drag
#      moves, a handle resizes, arrows, Ctrl+A, Del, Esc takes a drag back; one undo step each
#   2. rename; from the grid, from the selection
#   3. saved in the .draw; --export-slices: a PNG each, of what is visible, same names numbered
#   4. from the frames of an animation
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== the Slice tool ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<rect x="0" y="0" width="160" height="200" fill="#ff0000"/><rect x="160" y="0" width="160" height="100" fill="#0000ff"/>
</svg>
S
s() { grep "^SLICEB $1 " "$VX_DUMP" | cut -d' ' -f3-; }        # x y w h sel name
n() { grep -m1 '^SLICE ' "$VX_DUMP" | cut -d' ' -f2-; }         # tool count picked
ws() { # within a pixel (the pointer stands on whole screen pixels)
    if awk -v a="$1" -v b="$2" 'BEGIN{split(a, p, " "); split(b, q, " "); for (i = 1; i <= 4; i++) if (p[i] - q[i] > 1 || q[i] - p[i] > 1 || p[i] == "") exit 1; exit p[5] != q[5]}'; then pass "$3: $1"; else w "$1" "$2" "$3"; fi; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle

# 1
k alt+k; w "$(n)" "1 0 0" "Alt+K: the Slice tool"
m 20 20 100 80; ws "$(s 1)" "20 20 80 60 1 slice 1" "a drag makes a slice"
m 200 40 260 90; ws "$(s 2)" "200 40 60 50 1 slice 2" "another"; w "$(n)" "1 2 1" "the new one is picked"
c 50 50; w "$(s 1 | cut -d' ' -f5) $(s 2 | cut -d' ' -f5)" "1 0" "a click picks one"
sc 230 65; w "$(n)" "1 2 2" "Shift+click adds"
m 50 50 60 65; ws "$(s 1)" "30 35 80 60 1" "a drag moves"; ws "$(s 2)" "210 55 60 50 1" "both"
undo; ws "$(s 1)" "20 20 80 60 1" "one undo"; ws "$(s 2)" "200 40 60 50 1" "for both"
k Escape; w "$(n)" "1 2 0" "Esc: none picked"
c 50 50; m 100 80 120 100; ws "$(s 1)" "20 20 100 80 1" "its corner dragged"
m 20 60 10 60; ws "$(s 1)" "10 20 110 80 1" "its left side"
A=$(s 1); k Right; k Down; w "$(s 1 | cut -d' ' -f1-4)" "$(awk '{print $1 + 1, $2 + 1, $3, $4}' <<< "$A")" "arrows"
A=$(s 1); vn_at 60 60; mouse_down $AX $AY; sleep 0.1; vn_at 90 90; hover $AX $AY; sleep 0.2; key Escape; sleep 0.2; mouse_up; wait_for 0.6 "Esc"; vx_settle
w "$(s 1)" "$A" "Esc in a drag: as it was"
k ctrl+a; w "$(n)" "1 2 2" "Ctrl+A"; k Delete; w "$(n)" "1 0 0" "Del"; w "$(vx_objs)" "2" "the objects are still there"
undo; w "$(n | cut -d' ' -f2)" "2" "Ctrl+Z"; k ctrl+y; w "$(n | cut -d' ' -f2)" "0" "Ctrl+Y"; undo

# 2
k Escape; c 230 65; vx_cmd "Rename Slice"; wait_real 0.8 "its box"; key ctrl+a; type_text "blue"; key Return; wait_for 0.6 "renamed"; vx_settle
w "$(s 2 | cut -d' ' -f6-)" "blue" "renamed"
c 50 50; vx_cmd "Rename Slice"; wait_real 0.8 "its box"; key ctrl+a; type_text "BLUE"; key Return; wait_for 0.6 "renamed"; vx_settle
vn_at 230 65; right_click $AX $AY; wait_for 0.6 "menu"; vx_settle; screenshot "slice-menu"; w "$(n)" "1 2 1" "right-click picks it"
key Escape; wait_for 0.4 "closed"
menu_open() { local x; x=$(grep -m1 '^MROOT layer ' "$VX_DUMP" | cut -d' ' -f3); click $(( ${x:-0} + 14 )) 6; wait_for 0.5 "a menu"; vx_settle; }
menu_open; [[ -n "$(grep '^MENU ' "$VX_DUMP")" ]] && pass "a menu is open" || fail "no menu open"
read -r _ MX MY _ <<< "$(grep -m1 '^MENU ' "$VX_DUMP")"; right_click $(( MX + 60 )) $(( MY + 60 )); wait_for 0.6 "right-click on it"; vx_settle; w "$(grep -c '^POPUP popup' "$VX_DUMP") $(grep -c '^MENU ' "$VX_DUMP")" "0 1" "a right-click on the menu: the slice under it stays out of it"
vn_at 230 65; right_click $AX $AY; wait_for 0.6 "right-click beside it"; vx_settle; w "$(grep -c '^POPUP ' "$VX_DUMP") $(grep -c '^MENU ' "$VX_DUMP")" "0 0" "beside it: only the menu closes"

# 3
key ctrl+s; wait_real 1 "save"; key Escape; wait_real 0.5 "closed"
vx_run mk --new vga --new-set WIDTH=64 --new-set HEIGHT=48 --export "$VX/none.png"
cat > "$VX/mk.py" <<'PY'
import sys, zlib, struct
b = open(sys.argv[1], "rb").read(); i = b.rindex(b"IEND") - 4
c = b"SL01" + b"0 0 10 8 Red\n10 0 20 10 a/b\n60 40 30 30 red\n"
open(sys.argv[2], "wb").write(b[:i] + struct.pack(">I", len(c)) + b"drSl" + c + struct.pack(">I", zlib.crc32(b"drSl" + c)) + b[i:])
PY
vx_run sv --new vga --vector-svg "$VX/a.svg" --export "$VX/a.draw"; w "$(vx_rc sv)" "0" "a .draw"
python3 "$VX/mk.py" "$VX/a.draw" "$VX/b.draw"; mkdir "$VX/out"
vx_run ex "$VX/b.draw" --export-slices "$VX/out"; w "$(vx_rc ex)" "0" "--export-slices"
w "$(command ls "$VX/out" | tr '\n' '|')" "$(printf '%s\n' "Red.png" "a_b.png" "red (2).png" | sort | tr '\n' '|')" "a PNG each"
w "$(vx_count "$VX/out/Red.png" FF0000FF)" "80" "10 x 8 red pixels"
vx_run none "$VX/a.draw" --export-slices "$VX/out"; [[ "$(vx_rc none)" != 0 ]] && pass "no slices: an error" || fail "no slices: exit code 0"
vx_run again "$VX/b.draw" --export "$VX/c.draw"; w "$(grep -Pac "^0 0 10 8 0 1 \tRed$" "$VX/c.draw")" "1" "opened and saved again: still there"
vx_relaunch "$VX/b.draw"; w "$(s 1)" "0 0 10 8 0 Red" "opened"
vx_cmd "Slices from Grid"; vx_settle; w "$(n | cut -d' ' -f1)" "1" "from the grid: the tool is on"
[[ $(n | cut -d' ' -f2) -gt 3 ]] && pass "$(n | cut -d' ' -f2) slices" || fail "from the grid: $(n)"
undo; k m; m 40 40 80 70; vx_cmd "Slice from Selection"; vx_settle; w "$(n | cut -d' ' -f1,2)" "1 4" "from the selection"; ws "$(s 4)" "40 40 40 30 1" "its box"

# 4
vx_relaunch --new vga; vx_cmd "New Animation"; wait_real 0.8 "its box"; key ctrl+a; type_text "32x24 6"; key Return; wait_for 1.2 "animation"; vx_settle
vx_cmd "Slices from Frames"; vx_settle; w "$(n | cut -d' ' -f2)" "6" "a slice for each frame"; w "$(s 2)" "32 0 32 24 0 frame 2" "the second"
assert_no_crash
vx_done
