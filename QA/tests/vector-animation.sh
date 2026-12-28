#!/bin/bash
# =============================================================================
# vector-animation.sh - QA test: vector layers on a sheet with frames (TOOLS/VECTOR-ANIM)
#   1. an object belongs to the frame its middle is in; what hangs over its cell's edge is cut
#   2. frame operations: duplicate copies the frame's objects, delete takes them, reverse
#      moves them; one Ctrl+Z each; COPY / PASTE FRAMES
#   3. KEY POSITION on frame 1, dragged on frame 4 = a key there; the frames between are
#      drawn from the vectors; the X-sheet has the lanes; Ctrl+Z; saved and read again
#   4. KEYS TO CELS: an object of its own in every frame; COPY TO NEXT FRAME
#   5. the keyed layer in --export-anim .gif (its frames differ) and in a sheet .png
# Fixture: a 160x80 sheet of 40x40 frames (4 + 4 cells), 4 frames.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 VECTOR_AA=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: frames ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="160" height="80">
<rect id="r1" x="10" y="10" width="10" height="10" fill="#ff0000"/>
<rect id="r2" x="65" y="10" width="20" height="10" fill="#00ff00"/>
<rect id="r3" x="122" y="2" width="6" height="6" fill="#0000ff"/>
</svg>
S
# fr N: the frame of object number N (as listed); frs: all frames; keys L: a lane's keys; at N: its box now
frs() { grep '^VANMO ' "$VX_DUMP" | awk '{printf "%s%s", (n++ ? " " : ""), $3}'; }
keys() { grep -m1 "^VANMK [0-9]*:$1 " "$VX_DUMP" | cut -d' ' -f3-; }
now() { grep '^VANMO ' "$VX_DUMP" | sed -n "$1p" | cut -d' ' -f5-; }
go() { local n; vx_cmd "first frame"; for (( n = 1; n < $1; n++ )); do vx_cmd "next frame"; done; vx_settle; }
save() { k ctrl+s; wait_for 1.0 "saved"; }

vx_run mk --new vga --new-set WIDTH=160 --new-set HEIGHT=80 --vector-svg "$VX/a.svg" --export "$VX/a0.draw"
[[ -s "$VX/a0.draw" ]] || { fail "no fixture: $(vx_said mk)"; vx_done; return 0 2>/dev/null || exit 0; }
python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$VX/a0.draw" "$VX/a1.draw" drAn "$(python3 -c "import struct;print(struct.pack('<10h',1,40,40,0,0,4,1,12,0,0).hex())")"
python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$VX/a1.draw" "$VX/a.draw" drVe "" # (its picture is from before it had frames: drawn again as it opens)
vx_relaunch "$VX/a.draw"
key v; wait_for 0.5 "the Move tool"; vx_settle
w "$(frs)" "1 2 4" "each object in the frame its middle is in"
wait_for 1.5 "drawn frame by frame"
save; vx_run p1 "$VX/a.draw" --export "$VX/p1.png"
w "$(vx_px "$VX/p1.png" 79,15 80,15 70,15 125,5)" "00FF00FF 00000000 00FF00FF 0000FFFF" "cut at its cell's edge"

go 2; vx_cmd "duplicate frame"; vx_settle
w "$(frs)" "1 2 3 5" "duplicate frame 2: its object is there twice, frame 4 is 5"
undo; w "$(frs)" "1 2 4" "Ctrl+Z"
k ctrl+y; w "$(frs)" "1 2 3 5" "Ctrl+Y"
undo; go 1; vx_cmd "delete frame"; vx_settle
w "$(frs)" "1 3" "delete frame 1: its object goes, the others move"
undo; w "$(frs)" "1 2 4" "Ctrl+Z"
vx_cmd "reverse frames"; vx_settle
w "$(frs)" "4 3 1" "reverse frames"
undo; go 1
vx_cmd "copy frames"; go 4; vx_cmd "paste frames"; vx_settle
w "$(frs)" "1 2 4 5" "copy frame 1, paste after frame 4"
undo; w "$(frs)" "1 2 4" "Ctrl+Z"

go 1; c 15 15; vx_cmd "key position"; vx_settle
w "$(keys X)/$(keys Y)" "1=0/1=0" "KEY POSITION on frame 1"
go 4; w "$(now 1)" "130 10 140 20" "it is on frame 4 too"
c 150 70 >/dev/null; m 133 12 148 27
w "$(keys X)/$(keys Y)" "1=0 4=15/1=0 4=15" "dragged on frame 4: keys there"
go 3; w "$(now 1)" "100 20 110 30" "frame 3 lies between"
save; vx_run p2 "$VX/a.draw" --export "$VX/p2.png"
w "$(vx_px "$VX/p2.png" 12,12 57,17 94,14 105,25 150,30 71,12)" "FF0000FF FF0000FF 00000000 FF0000FF FF0000FF 00FF00FF" "the picture: frames 1 - 4"
undo; w "$(keys X)" "1=0" "Ctrl+Z: the key goes"
k ctrl+y; w "$(keys X)" "1=0 4=15" "Ctrl+Y"
vx_relaunch "$VX/a.draw"; k v
w "$(keys X)/$(keys Y)" "1=0 4=15/1=0 4=15" "read again from the .draw"
vx_run g "$VX/a.draw" --export-anim "$VX/g.gif"
w "$(magick identify -format '%n\n' "$VX/g.gif" | head -1)" "4" "a GIF of 4 frames"
w "$(magick "$VX/g.gif" -coalesce -format '%[hex:p{25,25}] ' info: | awk '{print ($1 != $3) ? "moves" : "still"}')" "moves" "its frames differ where the object goes"

go 1; c 15 15; vx_cmd "keys to cels"; vx_settle
w "$(keys X)" "" "KEYS TO CELS: no lanes"
w "$(frs | tr ' ' '\n' | sort | tr '\n' ' ')" "1 2 2 3 4 4 " "one object a frame"
save; vx_run p3 "$VX/a.draw" --export "$VX/p3.png"
cmp -s <(magick "$VX/p2.png" rgba:-) <(magick "$VX/p3.png" rgba:-) && pass "the same picture" || { fail "KEYS TO CELS changed the picture"; screenshot "vector-animation-fail"; }
undo; w "$(keys X)" "1=0 4=15" "Ctrl+Z: the keys are back"

go 2; c 70 18; vx_cmd "copy objects to next"; vx_settle
w "$(frs)" "1 2 3 4" "COPY TO NEXT FRAME"
w "$(grep -m1 '^ANIM ' "$VX_DUMP" | awk '{print $4}')" "3" "that frame is current"
vx_done
info "=== vector layers: frames: done ==="
