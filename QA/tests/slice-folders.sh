#!/bin/bash
# =============================================================================
# slice-folders.sh - QA test: slices into folders, and DIVIDE (TOOLS/SLICE)
#   1. divide: columns, rows by size (16px), a grid; the pieces cover the slice, one undo each
#   2. A FOLDER FOR EACH LAYER GROUP: {group} is the group the slice shows, in its file's path
#   3. the export folder is kept in the .draw as seen from there: the file moves, it moves along
#   4. --export-slices makes the folders; ".." never leads out; the same name in two folders is fine
# QA-TIMEOUT: 200
# QA-LAUNCH: self   (its own file)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE LAYER_PROPS_PANEL=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== slice folders, divide ==="
cat > "$VX/mk.py" <<'PY'
import sys, zlib, struct
b = open(sys.argv[1], "rb").read(); i = b.rindex(b"IEND") - 4; c = sys.argv[3].encode().decode("unicode_escape").encode()
open(sys.argv[2], "wb").write(b[:i] + struct.pack(">I", len(c)) + b"drSl" + c + struct.pack(">I", zlib.crc32(b"drSl" + c)) + b[i:])
PY
s() { grep "^SLICEB $1 " "$VX_DUMP" | cut -d' ' -f3-; }        # x y w h sel name
g() { grep "^SLICEF $1 " "$VX_DUMP" | cut -d' ' -f5- | tr '\\' '/'; }        # its file
n() { grep -m1 '^SLICE ' "$VX_DUMP" | cut -d' ' -f3-; }         # count picked
ask() { vx_cmd "$1"; wait_real 0.8 "its box"; key ctrl+a; type_text "$2"; key Return; wait_for 0.6 "$1 $2"; vx_settle; }
printf '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200"><rect width="320" height="200" fill="#ff0000"/></svg>' > "$VX/a.svg"
vx_run mk --new vga --vector-svg "$VX/a.svg" --export "$VX/a.draw"
python3 "$VX/mk.py" "$VX/a.draw" "$VX/b.draw" 'SL0110 20 100 50 bar\n200 20 40 40 box\n'
vx_relaunch "$VX/b.draw"

# 1
k alt+k; c 30 30; ask "Divide Slice into Columns" "3"
w "$(n)" "4 3" "3 columns: the pieces are picked"; w "$(s 1)/$(s 2)/$(s 3)" "10 20 33 50 1 bar 1/43 20 33 50 1 bar 2/76 20 34 50 1 bar 3" "they cover it"; w "$(s 4)" "200 20 40 40 0 box" "the other one stays"
undo; w "$(n) $(s 1)" "2 1 10 20 100 50 1 bar" "one undo"
ask "Divide Slice into Rows" "16px"; w "$(n) $(s 4)" "5 4 10 68 100 2 1 bar 4" "rows of 16 pixels: the last is what is left"; undo
c 220 40; ask "Divide Slice into a Grid" "4 x 2"; w "$(n) $(s 9)" "9 8 230 40 10 20 1 box 8" "4 x 2"; undo
ask "Divide Slice into a Grid" "16px x 20px"; w "$(n) $(s 4)" "7 6 232 20 8 20 1 box 3" "16 x 20 pixels each"; undo
ask "Divide Slice into Columns" "0"; w "$(n)" "2 1" "0: nothing"

# 2
w "$(g 2)" "box.png" "no folder yet"; key ctrl+shift+g; wait_for 0.8 "grouped"; vx_settle
G=$(grep '^LAYERN ' "$VX_DUMP" | cut -d' ' -f4- | grep -i group | head -1); [[ -n "$G" ]] && pass "a group: $G" || fail "no group"
vx_cmd "Slices: A Folder for Each Layer Group"; vx_settle; w "$(g 2)" "$G/box.png" "the group it shows"; w "$(g 1)" "bar.png" "the other is not picked"; screenshot "slice-folders"
undo; w "$(g 2)" "box.png" "one undo"
assert_no_crash

# 3
mkdir -p "$VX/one/art" "$VX/two/art"
python3 "$VX/mk.py" "$VX/a.draw" "$VX/one/art/d.draw" 'SL03./../out\n0 0 10 8 0 1 ICONS/SMALL\ta\n0 0 10 8 0 1 \ta\n0 0 4 4 0 1 ../../up\tb\n'
vx_relaunch "$VX/one/art/d.draw"; w "$(sed -n 's/^SLICED //p' "$VX_DUMP" | tr '\\' '/')" "$(dk_native "$VX/one/out")" "the export folder, from the .draw's"
w "$(g 1) $(g 2) $(g 3)" "ICONS/SMALL/a.png a.png up/b.png" "folders and files"
vx_run mv "$VX/one/art/d.draw" --export "$VX/two/e.draw"; w "$(grep -ac '^SL03\|SL03./one/out$' "$VX/two/e.draw")" "0" "saved elsewhere: not as it was"
w "$(grep -ao 'SL03.*' "$VX/two/e.draw" | head -1)" "SL03./../one/out" "but as seen from there"

# 4
vx_run ex "$VX/one/art/d.draw" --export-slices "$VX/o"; w "$(vx_rc ex) $(cd "$VX/o" && find . -type f | LC_ALL=C sort | tr '\n' '|')" "0 ./ICONS/SMALL/a.png|./a.png|./up/b.png|" "--export-slices makes them, and stays inside"
vx_done
