#!/bin/bash
# =============================================================================
# guides.sh - QA test: guides, rulers and snapping to guides / slices (TOOLS/GUIDES)
#   1. RULERS; a guide dragged from each; Esc takes a drag back; dropped on a ruler it is gone; undo
#   2. NEW GUIDE (pixels, per cent), EQUAL PARTS, SLICES FROM GUIDES
#   3. a slice, a selecting box, a vector object land on a guide in reach; with SNAP TO GUIDES off
#      they do not
#   4. SNAP TO SLICES; a guide dragged with the Slice tool; LOCK
#   5. the .draw keeps them
# QA-TIMEOUT: 240
# QA-LAUNCH: self   (its own file)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== guides, rulers ==="
cat > "$VX/mk.py" <<'PY'
import sys, zlib, struct
b = open(sys.argv[1], "rb").read(); i = b.rindex(b"IEND") - 4; c = sys.argv[3].encode().decode("unicode_escape").encode()
open(sys.argv[2], "wb").write(b[:i] + struct.pack(">I", len(c)) + b"drSl" + c + struct.pack(">I", zlib.crc32(b"drSl" + c)) + b[i:])
PY
G() { grep '^GUIDEL ' "$VX_DUMP" | awk '{printf "%s%s%s", (n++ ? " " : ""), $3, $4}'; }   # v16 h40 ...
st() { grep -m1 '^GUIDES ' "$VX_DUMP" | cut -d' ' -f3-; }  # rulers show lock snap snapslices
s() { grep "^SLICEB $1 " "$VX_DUMP" | cut -d' ' -f3-6; }
near() { if awk -v a="$1" -v b="$2" 'BEGIN{d = substr(a, 2) - substr(b, 2); exit !(substr(a, 1, 1) == substr(b, 1, 1) && d <= 1 && d >= -1)}'; then pass "$3: $1"; else w "$1" "$2" "$3"; fi; }
rul() { read -r _ RX RY _ <<< "$(grep -m1 '^RULER ' "$VX_DUMP")"; }
from() { # left|top X Y: a guide from that ruler to the canvas place
    rul; vn_at $2 $3; if [[ $1 == left ]]; then drag $(( RX + 5 )) $(( RY + 60 )) $AX $AY; else drag $(( RX + 60 )) $(( RY + 5 )) $AX $AY; fi; wait_for 0.6 "dragged"; vx_settle; }
ask() { vx_cmd "$1"; wait_real 0.8 "its box"; key ctrl+a; type_text "$2"; key Return; wait_for 0.6 "$1 $2"; vx_settle; }
do_() { vx_cmd "$1"; vx_settle; }
printf '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200"><rect x="200" y="120" width="40" height="30" fill="#ff0000"/></svg>' > "$VX/a.svg"
vx_run mk --new vga --vector-svg "$VX/a.svg" --export "$VX/a.draw"
vx_relaunch "$VX/a.draw"

# 1
w "$(st)" "0 1 0 1 0" "no rulers at first; snapping to guides is on"
do_ "Rulers"; [[ -n "$(grep '^RULER ' "$VX_DUMP")" ]] && pass "rulers" || fail "no rulers"
from left 100 60; near "$(G)" "v100" "a guide from the left ruler"; from top 60 50; near "$(G | cut -d' ' -f2)" "h50" "one from the top ruler"; screenshot "guides"
undo; w "$(G | wc -w)" "1" "one undo each"; k ctrl+y; w "$(G | wc -w)" "2" "redo"
rul; vn_at 200 60; mouse_down $(( RX + 5 )) $(( RY + 60 )); sleep 0.1; hover $AX $AY; sleep 0.2; key Escape; sleep 0.2; mouse_up; wait_for 0.6 "Esc"; vx_settle; w "$(G | wc -w)" "2" "Esc: no guide"
A=$(G | cut -d' ' -f1); k v; rul; vn_at ${A#v} 100; drag $AX $AY $(( RX + 4 )) $AY; wait_for 0.6 "on the ruler"; vx_settle; w "$(G | wc -w)" "1" "the Move tool drags it onto the ruler: gone"
do_ "Delete All Guides"; w "$(G)" "" "all gone"

# 2
ask "New Guide" "x 100, y 25%, 50%"; w "$(G)" "v100 h50 v160" "NEW GUIDE: pixels and per cent"
do_ "Slices from Guides"; w "$(s 1)/$(s 2)/$(s 6)" "0 0 100 50/100 0 60 50/160 50 160 150" "SLICES FROM GUIDES"; undo
do_ "Delete All Guides"; ask "Guides at Equal Parts" "4 x 2"; w "$(G)" "v80 v160 v240 h100" "4 x 2 equal parts"; do_ "Delete All Guides"
ask "New Guide" "x 100, y 50"

# 3
k alt+k; m 98 48 60 20; w "$(s 1 | awk '{print $1 + $3, $2 + $4}')" "100 50" "a slice drawn from near them: on them"
do_ "Delete All Slices"; k m; m 60 20 98 48; do_ "Slice from Selection"; w "$(s 1 | awk '{print $1 + $3, $2 + $4}')" "100 50" "a selecting box ends at them"
do_ "Snap to Guides"; w "$(st)" "1 1 0 0 0" "SNAP TO GUIDES off"; k ctrl+d; k m; m 60 20 97 47; do_ "Slice from Selection"; [[ "$(s 2 | awk '{print $1 + $3, $2 + $4}')" != "100 50" ]] && pass "not pulled" || fail "still pulled"
do_ "Snap to Guides"; do_ "Delete All Slices"; k ctrl+d
k v; c 220 135; m 220 135 122 87; info "object: $(vx_obj 1)"; screenshot "guides-object"
vx_obj 1 | grep -qE '(^| )100(\.0*)?( |$)' && pass "an object's left side lands on the guide" || fail "an object by the guide: $(vx_obj 1)"

# 4
do_ "Delete All Guides"; do_ "Snap to Slices"; k alt+k; m 20 20 60 60; A=$(s 1); X=$(awk '{print $1 + $3}' <<< "$A"); m $(( X + 2 )) 100 150 140; w "$(s 2 | cut -d' ' -f1)" "$X" "SNAP TO SLICES: starts where the first ends"
do_ "Snap to Slices"; ask "New Guide" "x 250"; raw_seq keydown ctrl; sleep 0.2; m 250 60 270 60; raw_seq keyup ctrl; vx_settle; near "$(G)" "v270" "Ctrl + the Slice tool drags a guide"
do_ "Lock Guides"; A=$(G); raw_seq keydown ctrl; sleep 0.2; m ${A#v} 60 290 80; raw_seq keyup ctrl; vx_settle; w "$(G)" "$A" "locked: it stays"; do_ "Lock Guides"
assert_no_crash

# 5
python3 "$VX/mk.py" "$VX/a.draw" "$VX/b.draw" 'SL03\nG v16 h40\n'
vx_run again "$VX/b.draw" --export "$VX/c.draw"; w "$(grep -ac '^G v16 h40$' "$VX/c.draw")" "1" "saved with the .draw"
vx_relaunch "$VX/c.draw"; w "$(G)" "v16 h40" "opened"
vx_done
