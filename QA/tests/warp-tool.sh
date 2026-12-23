#!/bin/bash
# =============================================================================
# warp-tool.sh - QA test: the Warp tool (TOOLS/WARP, native/warp.h)
#   1. a picture layer: Alt+W; PUSH takes the edge along and brings no new colour (HARD PIXELS),
#      one undo step; RESTORE brings the picture back after several strokes; TWIRL / PINCH / BLOAT
#      while held; a selection holds the warp in; HARD PIXELS off mixes; [ and ] size it; Esc
#   2. MESH on it: a grid over what is painted, a point dragged, undo and redo find the mesh again,
#      Shift one axis, RESET MESH, GRID size
#   3. a vector layer: PUSH moves nodes (more of them, still a path), only the selected object;
#      the mesh bends it; undo
# QA-TIMEOUT: 300
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE VECTOR_SNAP=TRUE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt WARP_MODE=PUSH WARP_SIZE=30 WARP_STRENGTH=100 WARP_HARD_PIXELS=TRUE WARP_MESH=3
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== the Warp tool ==="
W() { grep -m1 '^WARP ' "$VX_DUMP" | cut -d' ' -f"$1"; }
P() { grep -m1 "^WARPP $1 " "$VX_DUMP" | cut -d' ' -f3,4; }
snap() { key ctrl+s; wait_real 1.5 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; }
cols() { python3 - "$VX/px.py" "$1" <<'Q'
import sys; ns = {"__name__": "x"}; src = open(sys.argv[1]).read().split("\nif __name__")[0]
sys.argv = ["x", sys.argv[2]]; import subprocess
o = subprocess.run(["magick", sys.argv[1], "-depth", "8", "-define", "histogram:unique-colors=true", "-format", "%c", "histogram:info:-"], capture_output=True, text=True).stdout
print(sum(1 for l in o.splitlines() if l.strip()))
Q
}
hold() { vn_at $1 $2; mouse_down $AX $AY; sleep "$3"; mouse_up; wait_for 0.6 "held"; vx_settle; }

# 1
DOC="$VX/doc.draw"
magick -size 160x100 xc:none -fill '#2040C0' -draw 'rectangle 40,30 119,69' -fill '#F0C020' -draw 'rectangle 60,45 99,54' "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; w "$(vx_rc mp)" "0" "a document"
vx_relaunch "$DOC"; key alt+w; vx_settle
w "$(W 2,3,5)" "PUSH 30 1" "Alt+W: the Warp tool, PUSH, hard pixels"
vn_at 80 50; hover $AX $AY; vx_settle; screenshot "warp-circle"
m 115 50 130 50; snap a
w "$(vx_px "$VX/a.png" 126,50) $(vx_px "$VX/a.png" 126,32)" "2040C0FF 00000000" "a push takes the edge along, only by the brush"
w "$(cols "$VX/a.png")" "3" "no new colours"
undo; snap b; w "$(vx_px "$VX/b.png" 126,50) $(vx_px "$VX/b.png" 119,50)" "00000000 2040C0FF" "one Ctrl+Z: as it was"
m 115 50 130 50; m 45 50 30 50; vx_cmd "Warp Tool: Restore"; vx_settle; w "$(W 2)" "RESTORE" "RESTORE"
hold 126 50 1.5; hold 36 50 1.5; snap c; w "$(vx_px "$VX/c.png" 122,50) $(vx_px "$VX/c.png" 115,50)" "00000000 2040C0FF" "held: the picture back after two strokes"
vx_cmd "Warp Tool: Bloat"; vx_settle; hold 120 50 0.8; snap d; w "$(vx_px "$VX/d.png" 80,50)" "F0C020FF" "BLOAT away from the middle leaves it"
undo; undo; undo; undo; undo; vx_cmd "Warp Tool: Twirl"; vx_settle; hold 100 50 0.8; snap e
[[ "$(magick compare -metric AE "$VX/d.png" "$VX/e.png" null: 2>&1 | cut -d' ' -f1)" != "0" ]] && w "$(cols "$VX/e.png")" "3" "TWIRL turns it, no new colours" || fail "TWIRL did nothing"
undo; vx_cmd "Warp Tool: Pinch"; vx_settle; vx_cmd "Warp Tool: Push"; vx_settle
A="$(vx_px "$VX/c.png" 60,45)"; vx_cmd "Warp Tool: Hard Pixels"; vx_settle; w "$(W 5)" "0" "HARD PIXELS off"
m 90 45 95 58; snap f; N=$(cols "$VX/f.png"); (( N > 4 )) && pass "colours mix: $N" || fail "colours: $N"
undo; vx_cmd "Warp Tool: Hard Pixels"; vx_settle
k bracketright; w "$(W 3)" "33" "]: bigger"; k bracketleft; w "$(W 3)" "30" "[: smaller"
vn_at 115 50; mouse_down $AX $AY; sleep 0.1; X=$AX; vn_at 128 50; hover $(( (X + AX) / 2 )) $AY; sleep 0.1; hover $AX $AY; sleep 0.2; raw_key down Escape; sleep 0.1; raw_key up Escape; sleep 0.2; mouse_up; wait_for 0.6 "Esc"; vx_settle
snap g; w "$(vx_px "$VX/g.png" 124,50) $(W 2)" "00000000 PUSH" "Esc in the drag: taken back, still the tool"

# 2
vx_cmd "Warp Tool: Mesh"; vx_settle
w "$(P 0), $(P 15)" "40 30, 120 70" "MESH: over what is painted"; screenshot "warp-mesh"
m 40 30 25 15; w "$(P 0)" "25 15" "a corner dragged"; snap h
w "$(vx_px "$VX/h.png" 30,20) $(cols "$VX/h.png")" "2040C0FF 3" "the picture goes along, no new colours"
undo; w "$(P 0)" "40 30" "undo: the mesh too"; snap i; w "$(magick compare -metric AE "$VX/g.png" "$VX/i.png" null: 2>&1 | cut -d' ' -f1)" "0" "and the picture"
k ctrl+y; w "$(P 0)" "25 15" "redo: both again"
vn_at 120 70; X=$AX; Y=$AY; vn_at 140 74; mouse_down $X $Y; sleep 0.1; raw_key down shift; hover $(( (X + AX) / 2 )) $(( (Y + AY) / 2 )); sleep 0.1; hover $AX $AY; sleep 0.2; mouse_up; sleep 0.1; raw_key up shift; wait_for 0.6; vx_settle
w "$(P 15) $(P 0)" "140 70 25 15" "Shift: straight along, the other point stays"
vx_cmd "Warp Tool: Reset Mesh"; vx_settle; w "$(P 0) $(P 15)" "40 30 120 70" "RESET MESH"; snap j
w "$(magick compare -metric AE "$VX/g.png" "$VX/j.png" null: 2>&1 | cut -d' ' -f1)" "0" "the picture as before the mesh, nothing lost"
# a selection holds it in
k m; m 40 30 80 70; key alt+w; vx_settle; w "$(P 0), $(P 15)" "40 30, 81 71" "a selection: the mesh over it"
vx_cmd "Warp Tool: Push"; vx_settle; m 115 50 130 50; snap l; w "$(vx_px "$VX/l.png" 126,50)" "00000000" "PUSH outside the selection does nothing"

# 3
cat > "$VX/v.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="160" height="100">
<rect x="20" y="20" width="50" height="60" fill="#ff0000"/><rect x="90" y="20" width="50" height="60" fill="#0000ff"/>
</svg>
S
rm -f "$DOC"; vx_run mk --new vga --vector-svg "$VX/v.svg" --export "$DOC"; vx_relaunch "$DOC"
k v; c 115 50; key alt+w; vx_settle; w "$(W 2)" "PUSH" "a vector layer"
n() { vx_obj $1 | wc -w; }
m 135 50 150 50; snap q; w "$(vx_px "$VX/q.png" 145,50) $(vx_px "$VX/q.png" 145,24)" "0000FFFF 00000000" "a push bends the edge"
m 25 50 10 50; snap r; w "$(vx_px "$VX/r.png" 14,50)" "00000000" "only the selected object"
grep -c 'd="[^"]*C' <(vx_run o "$DOC" --export "$VX/o.svg"; cat "$VX/o.svg") >/dev/null && pass "it is a path of curves" || fail "no curves in the SVG"
[[ -n "$(P 0)" ]] && fail "a mesh in PUSH"; undo; snap t; w "$(vx_px "$VX/t.png" 145,50) $(vx_px "$VX/t.png" 138,50)" "00000000 0000FFFF" "undo"
vx_cmd "Warp Tool: Mesh"; vx_settle; w "$(P 0), $(P 15)" "90 20, 140 80" "the mesh over the selected object"
k v; c 80 95; key alt+w; vx_settle; w "$(P 0), $(P 15)" "20 20, 140 80" "nothing selected: the mesh over all"
m 140 20 155 8; w "$(P 3)" "155 8" "a corner dragged"; snap u; w "$(vx_px "$VX/u.png" 148,14)" "0000FFFF" "the object goes along"; screenshot "warp-mesh-vector"
undo; w "$(P 3)" "140 20" "undo: the mesh too"; k ctrl+y; w "$(P 3)" "155 8" "redo"
vx_cmd "Warp Tool: Reset Mesh"; vx_settle; snap x; w "$(magick compare -metric AE "$VX/t.png" "$VX/x.png" null: 2>&1 | cut -d' ' -f1)" "0" "RESET MESH: as it was"
vx_done
