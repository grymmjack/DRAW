#!/bin/bash
# =============================================================================
# aa-own-layers.sh - QA test: 3D layers, clips and keyframe lanes remember their own anti-aliasing
#   (PLANS/AA-EVERYWHERE.md step 6; the code effects: code-effects-shipped.sh)
#   1. 3D: a new one is as the button; the button on it = one undo step; hard = no half see-through
#      pixel, soft = many; PALETTE ONLY = none, as big as before; kept in the .draw; a scene from
#      before (no aa) stays hard whatever the setting
#   2. lanes: a layer turned by its ROTATE lane is hard as made, the button makes it soft, one step,
#      kept in the .draw; a file from before stays hard
#   3. clips: a new clip is as the button, the button on it = one step
# Dump: AAL slot:V|T|D|C|L 0|1
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE AA_PALETTE_ONLY=FALSE SNAP_ALL=FALSE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== 3D, clips, lanes: each its own anti-aliasing ==="
PC="$DRAW_ROOT/QA/fixtures/png-chunk.py"
aal() { vx_settle; grep -m1 '^AAL' "$DK_DUMP" | cut -d' ' -f2- | tr ' ' '\n' | sed 's/.*://' | tr '\n' ' ' | sed 's/ *$//'; }
undo() { park_mouse; key ctrl+z; wait_for 0.8 "undo"; }
save() { key ctrl+s; wait_real 1.5 "saved"; key Return; wait_for 0.5 "any dialog"; }
half() { magick "$1" -depth 8 -alpha extract txt:- | awk -F'[(,)]' 'NR > 1 && $3 > 0 && $3 < 255 { n++ } END { print n + 0 }'; } # half see-through pixels
size() { magick "$1" -alpha extract -format '%[fx:int(mean*w*h+0.5)]' info:; }
more() { [[ "$1" =~ ^[0-9]+$ ]] && (( $1 > $3 )) && pass "$4: $1" || fail "$4: '$1', wanted more than $3"; }
layer_id() { python3 -c 'import sys, struct, zlib; b = open(sys.argv[1], "rb").read(); i = b.find(b"drAw") + 4; r = zlib.decompress(b[i + 6:]); k = r.find(b"Layer 1 "); print(struct.unpack("<i", r[k + 74:k + 78])[0])' "$1"; } # the number its lanes are kept under
near() { (( $1 - $2 < 20 && $2 - $1 < 20 && $1 > 50 )); }

info "--- 1. 3D ---"
N="--new vga --new-set WIDTH=160 --new-set HEIGHT=120 --model new --3d-set ADD=sphere --3d-set VIEW=fit"
vx_run h $N --option ANTIALIAS=FALSE --export "$VX/h.draw" --export "$VX/h.png"
vx_run h2 "$VX/h.draw" --option ANTIALIAS=TRUE --export "$VX/h.png"; vx_run s $N --option ANTIALIAS=TRUE --export "$VX/s.png"
vx_run p $N --option ANTIALIAS=TRUE --option AA_PALETTE_ONLY=TRUE --export "$VX/p.png"
w "$(half "$VX/h.png")" 0 "made with the button off, opened with it on: hard"
more "$(half "$VX/s.png")" ">" 60 "a new one with it on: half see-through pixels"
w "$(half "$VX/p.png")" 0 "PALETTE ONLY: none"
near "$(size "$VX/h.png")" "$(size "$VX/s.png")" && near "$(size "$VX/h.png")" "$(size "$VX/p.png")" && pass "all as big as each other" || fail "sizes: $(size "$VX/h.png") $(size "$VX/s.png") $(size "$VX/p.png")"
vx_relaunch "$VX/h.draw"; w "$(aal)" "D0" "the hard one, opened"
vx_cmd "toggle anti-aliasing"; w "$(aal)" "D1" "the button: this layer"; screenshot "aa-own-3d"
undo; w "$(aal)" "D0" "one Ctrl+Z"; key ctrl+y; wait_for 0.8 "redo"; save
vx_run h3 "$VX/h.draw" --option ANTIALIAS=FALSE --export "$VX/h3.png"; w "$(magick compare -metric AE "$VX/h3.png" "$VX/s.png" null: 2>&1 | cut -d' ' -f1)" 0 "saved: the same picture as one made soft"

info "--- 2. lanes ---"
magick -size 96x32 xc:none -fill '#C20000' -draw 'rectangle 8,8 23,23' -draw 'rectangle 40,8 55,23' -draw 'rectangle 72,8 87,23' "PNG32:$VX/pl.png"
python3 "$PC" put "$VX/pl.png" "$VX/sh.png" drAn "$(python3 -c "import struct;print(struct.pack('<10h',1,32,32,0,0,3,1,12,0,0).hex())")"
vx_run l0 "$VX/sh.png" --option ANTIALIAS=FALSE --export "$VX/l0.draw"
lane() { python3 "$PC" put "$VX/l0.draw" "$1" drLL "$(python3 - "$2" "$(layer_id "$VX/l0.draw")" <<'PY'
import struct, sys, zlib
key = struct.pack('<hfh', 0, 0.0, 0) + struct.pack('<hfh', 2, 60.0, 0)
b = struct.pack('<ihhh', -1, 1, 5, len(key)) + key + struct.pack('<h', 0) + bytes.fromhex(sys.argv[1])
r = struct.pack('<hhii', 1, 1, int(sys.argv[2]), len(b)) + b
print((struct.pack('<i', len(r)) + zlib.compress(r)).hex())
PY
)"; }
lane "$VX/l.draw" ""; lane "$VX/l1.draw" "0100"
vx_run e0 "$VX/l.draw" --option ANTIALIAS=TRUE --export "$VX/e0.png"; vx_run e1 "$VX/l1.draw" --option ANTIALIAS=FALSE --export "$VX/e1.png"
more "$(magick compare -metric AE "$VX/pl.png" "$VX/e0.png" null: 2>&1 | cut -d' ' -f1 | cut -d. -f1)" ">" 20 "the lane turns the drawing"
w "$(half "$VX/e0.png")" 0 "a file from before: hard with the button on"; more "$(half "$VX/e1.png")" ">" 20 "one that says soft: soft with the button off"
vx_relaunch "$VX/l.draw"; w "$(aal)" "L0" "opened"
vx_cmd "toggle anti-aliasing"; w "$(aal)" "L1" "the button: the lanes too"; screenshot "aa-own-lanes"
undo; w "$(aal)" "L0" "one Ctrl+Z"; key ctrl+y; wait_for 0.8 "redo"; save
vx_run e2 "$VX/l.draw" --export "$VX/e2.png"; w "$(magick compare -metric AE "$VX/e1.png" "$VX/e2.png" null: 2>&1 | cut -d' ' -f1)" 0 "saved: soft"

info "--- 3. clips ---"
draw_quit; draw_settle
source "$DRAW_ROOT/QA/clip-lib.sh"
cl_setup
clips() { aal2 | tr ' ' '\n' | grep C | sort | tr '\n' ' '; }
aal2() { vx_settle; grep -m1 '^AAL' "$DK_DUMP" | cut -d' ' -f2- | sed 's/[0-9]*://g'; }
if (( CL_OK )); then
    w "$(clips)" "C0 " "a clip made with the button off"
    vx_cmd "toggle anti-aliasing"; w "$(clips)" "C1 " "the button on it"
    undo; w "$(clips)" "C0 " "one Ctrl+Z"
    cl_strip 2; cl_read; cl_cmd "clip layer: place"; cl_read; click "$(cl_px 3)" "$(cl_py 3)"; wait_for 0.8 "placed"
    w "$(clips)" "C0 C1 " "the next one, with the button on"
fi
rm -rf "$CL_DIR"
assert_no_crash
vx_done
