#!/bin/bash
# =============================================================================
# slice-props.sh - QA test: the SLICES panel (GUI/SLICE-PROPS in the LAYER PROPERTIES panel, while
#   the Slice tool is on)
#   1. it comes and goes with the tool; how many, what is selected; a row picks a slice, a slice
#      picked on the canvas is picked in the list
#   2. X / W / FORMAT / SCALE with the wheel, one undo step each; kept on the canvas; the name typed
#   3. two selected: a change goes to both; ALL, DELETE
#   4. the .draw keeps format and scale; --export-slices writes them
# QA-TIMEOUT: 200
# QA-LAUNCH: self   (its own file)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE LAYER_PROPS_PANEL=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== the SLICES panel ==="
cat > "$VX/mk.py" <<'PY'
import sys, zlib, struct
b = open(sys.argv[1], "rb").read(); i = b.rindex(b"IEND") - 4; c = sys.argv[3].encode().decode("unicode_escape").encode()
open(sys.argv[2], "wb").write(b[:i] + struct.pack(">I", len(c)) + b"drSl" + c + struct.pack(">I", zlib.crc32(b"drSl" + c)) + b[i:])
PY
s() { grep "^SLICEB $1 " "$VX_DUMP" | cut -d' ' -f3-; }        # x y w h sel name
g() { grep "^SLICEF $1 " "$VX_DUMP" | cut -d' ' -f3-; }        # format scale file
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | head -1; }
box() { read -r _ _ BX BY BW BH <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$BW" ]] || { fail "no box for $1"; return 1; }; }
press() { box $1 || return; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.6 "$1"; vx_settle; }
turn() { box $1 || return; hover $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "over $1"; $2 $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.5 "$1 $2"; vx_settle; }
row() { box SLICES || return; ROWY=$(( BY + 1 + (2 * $1 - 1) * (BH - 2) / 12 )); } # the list shows 6
vx_run mk --new vga --export "$VX/a.draw"
python3 "$VX/mk.py" "$VX/a.draw" "$VX/b.draw" 'SL0110 20 30 40 Red\n60 20 50 30 b<c\n200 100 20 20 end\n'
vx_relaunch "$VX/b.draw"

# 1
w "$(v COUNT)" "" "another tool: no panel"
k alt+k; w "$(v COUNT)" "3 SLICES, NONE SELECTED" "the Slice tool: how many"; w "$(v PICKED)" "0" "none selected"; screenshot "slice-props-none"
row 2; click $(( BX + 20 )) $ROWY; wait_for 0.6 "row 2"; vx_settle
w "$(v COUNT)" "3 SLICES, 1 SELECTED" "a row clicked"; w "$(s 2)" "60 20 50 30 1 b<c" "the slice is selected"
w "$(v NAME) $(v X) $(v Y) $(v W) $(v H) $(v FORMAT) $(v SCALE)" "b<c 60 20 50 30 PNG 1" "its values"; w "$(v FILE)" "b_c.png  50 X 30" "its file"; screenshot "slice-props-one"; box X; Y1=$BY
c 20 30; w "$(v SLICES) $(v NAME)" "1 Red" "picked on the canvas: picked in the list"

# 2
turn X scroll_up; w "$(s 1)" "11 20 30 40 1 Red" "X"; turn W scroll_down; w "$(s 1)" "11 20 29 40 1 Red" "W"
undo; w "$(s 1) / $(v W)" "11 20 30 40 1 Red / 30" "Ctrl+Z: it stays selected"; undo; w "$(s 1)" "10 20 30 40 1 Red" "Ctrl+Z"
turn FORMAT scroll_down; w "$(g 1)" "JPG 1 Red.jpg" "FORMAT"; turn SCALE scroll_up; w "$(g 1) / $(v FILE)" "JPG 2 Red.jpg / Red.jpg  60 X 80" "SCALE"
press NAME; key ctrl+a; type_text "hero"; key Return; wait_for 0.6 "typed"; vx_settle; w "$(s 1 | cut -d' ' -f6-)" "hero" "the name typed"
w "$(vx_vec)$(grep -m1 '^SLICE ' "$VX_DUMP")" "SLICE 1 3 1" "the keys were the box's"
undo; w "$(s 1 | cut -d' ' -f6-)" "Red" "one undo for the name"
m 20 40 40 50; w "$(v X) $(v Y)" "$(s 1 | cut -d' ' -f1,2)" "dragged on the canvas: the numbers follow"

# 3
sc 80 30; w "$(v COUNT)" "3 SLICES, 2 SELECTED" "two selected"; box X; (( BY < Y1 )) && pass "no NAME for two" || fail "NAME shows for two: X at $BY, was $Y1"
turn SCALE scroll_up; w "$(g 1 | cut -d' ' -f2) $(g 2 | cut -d' ' -f2)" "3 3" "SCALE: both"; screenshot "slice-props-two"
press ALL; w "$(v PICKED)" "3" "ALL"; press DELETE; w "$(v COUNT)" "NO SLICES - DRAG A BOX" "DELETE"; undo; w "$(v PICKED | wc -l) $(v COUNT | cut -d, -f1)" "1 3 SLICES" "Ctrl+Z"
k b; w "$(v COUNT)" "" "the Brush tool: the panel goes"
# its toolbox button, right-clicked: the tool and the panel, then the panel away and back
rc() { read -r BX BY BW BH <<< "$(awk '$1=="BTN" && $2=="toolbox" && $6=="slice" {print $7, $8, $9, $10}' "$VX_DUMP" | head -1)"; [[ -n "$BW" ]] || { fail "no Slice button"; return; }; right_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.6 "right-click"; vx_settle; }
vis() { grep "^SLICE " "$VX_DUMP" | cut -d' ' -f2; dk_p layerprops; echo "$P_SHOWN" | tr -d -; }
rc; w "$(v COUNT | cut -d, -f1) $(vis | tr '\n' ' ')" "3 SLICES 1 1 " "right-click on the Slice button: the tool, and its panel"
rc; w "$(vis | tr '\n' ' ')" "1 0 " "again: the panel goes, the tool stays"; rc; w "$(vis | tr '\n' ' ')" "1 1 " "again: it is back"
assert_no_crash

# 4
python3 "$VX/mk.py" "$VX/a.draw" "$VX/c.draw" 'SL020 0 10 8 1 1 one\n0 0 10 8 0 3 one\n4 4 6 5 5 2 q\n'; mkdir "$VX/out"
vx_run ex "$VX/c.draw" --export-slices "$VX/out" & P1=$!; vx_run again "$VX/c.draw" --export "$VX/d.draw" & P2=$!; wait $P1 $P2
w "$(vx_rc ex) $(command ls "$VX/out" | tr '\n' '|')" "0 one.jpg|one.png|q.qoi|" "a file each, in its format"
w "$(file -b "$VX/out/one.png" | grep -o '[0-9]* x [0-9]*' | head -1)" "30 x 24" "three times its size"
w "$(head -c 4 "$VX/out/q.qoi")" "qoif" "a real QOI"; w "$(head -c 3 "$VX/out/one.jpg" | od -An -tx1 | tr -d ' ')" "ffd8ff" "a real JPEG"
w "$(grep -Pac "^0 0 10 8 1 1 \tone$" "$VX/d.draw")" "1" "saved again: format and scale are in it"
vx_done
