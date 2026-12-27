#!/bin/bash
# =============================================================================
# aa-layers.sh - QA test: each layer remembers its own anti-aliasing (PLANS/AA-EVERYWHERE.md step 2)
#   1. a vector layer: the button changes the current one only, one undo step, kept in the .draw
#   2. a .draw from before layers had their own (no draw:aa) opens as it was drawn, whatever
#      the setting is now
#   3. text: a new text layer is as the button says, not as the text layer looked at last;
#      the button on it = one undo step
#   4. the last undo leaves the button showing what the layer has
# Dump: AAL slot:V|T 0|1 ..., AASW shown ...
# QA-OPTIONS: WORKSPACE=default-2 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt ANTIALIAS=FALSE AA_PALETTE_ONLY=FALSE VECTOR_ANTIALIAS=FALSE SNAP_ALL=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== each layer its own anti-aliasing ==="
aal() { vx_settle; grep -m1 '^AAL' "$DK_DUMP" | cut -d' ' -f2- | tr ' ' '\n' | sed 's/.*://' | tr '\n' ' ' | sed 's/ *$//'; }
shown() { vx_settle; sed -n 's/^AASW \([01]\).*/\1/p' "$DK_DUMP"; }
undo() { park_mouse; key ctrl+z; wait_for 0.8 "undo"; }
cat > "$VX/a.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200"><path d="M10 10L110 33L40 90Z" fill="#C20000"/></svg>
SVG
sed 's/#C20000/#0000A3/; s/M10 10L110 33L40 90Z/M150 10L250 33L180 90Z/' "$VX/a.svg" > "$VX/b.svg"

info "--- 1. vector layers ---"
D="$VX/v.draw"; vx_run mk --new vga --option VECTOR_ANTIALIAS=FALSE --vector-svg "$VX/a.svg" --vector-svg "$VX/b.svg" --export "$D"
vx_relaunch "$D"; w "$(aal)" "V0 V0" "made with it off: both hard"
vx_cmd "toggle anti-aliasing"; w "$(aal | tr ' ' '\n' | sort | tr '\n' ' ')" "V0 V1 " "ON: the current layer only"
undo; w "$(aal) $(shown)" "V0 V0 0" "one Ctrl+Z"
key ctrl+y; wait_for 0.8 "redo"; M="$(aal)"; w "$(shown)" 1 "redo: soft again"
key ctrl+s; wait_for 1.5 "saved"; key Return; wait_for 0.5 "any dialog"
vx_relaunch "$D"; w "$(aal)" "$M" "saved and opened: each as it was"
vx_run e1 "$D" --export "$VX/one.png"; magick "$VX/one.png" -crop 130x100+0+0 +repage "$VX/l.png"; magick "$VX/one.png" -crop 130x100+140+0 +repage "$VX/r.png"
w "$(for i in l r; do magick "$VX/$i.png" -unique-colors -format '%w ' info:; done | awk '{print ($1 == 2), ($2 > 4)}')" "1 1" "its picture: one with hard edges, one with soft"

info "--- 2. a picture from before ---"
cp "$D" "$VX/old.draw"; python3 - "$VX/old.draw" <<'PY' || info "could not make the old file"
import sys, struct, zlib
b = open(sys.argv[1], 'rb').read(); o = b[:8]; p = 8
while p < len(b):
    n = struct.unpack('>I', b[p:p+4])[0]; t = b[p+4:p+8]; d = b[p+8:p+8+n]; p += 12 + n
    if t == b'drCd': # (lengths are kept: another attribute name of the same length, which no DRAW reads)
        r = zlib.decompress(d[4:]); print('draw:aa', r.count(b' draw:aa='), 'taken out'); d = d[:4] + zlib.compress(r.replace(b' draw:aa=', b' draw:zz='))
    if t == b'drVe': d = b'VE01DREW=1\nAA=1\n'
    o += struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
open(sys.argv[1], 'wb').write(o)
PY
vx_run e2 "$VX/old.draw" --option VECTOR_ANTIALIAS=FALSE --export "$VX/old.png"
w "$(magick compare -metric AE "$VX/one.png" "$VX/old.png" null: 2>&1 | cut -d' ' -f1)" 0 "opened with the setting off: pixel for pixel as it was"
vx_relaunch "$VX/old.draw"; w "$(aal)" "V1 V1" "... and its layers have what they were drawn with"

info "--- 3. text ---"
vx_run t0 --new vga --export "$VX/t.draw"; vx_relaunch "$VX/t.draw"
word() { key t; wait_for 0.5 "Text"; vx_settle; read -r AX AY <<< "$(vx_xy $1 $2)"; click $AX $AY; wait_for 0.6 "text at $1 $2"; type_text "ABC"; wait_for 0.5 "typed"; key Escape; wait_for 0.6 "done"; }
word 30 40; w "$(aal)" "T0" "off: new text is hard"
vx_cmd "toggle anti-aliasing"; w "$(aal) $(shown)" "T1 1" "the button: this text is soft"
undo; w "$(aal) $(shown)" "T0 0" "one Ctrl+Z, and the button shows it"
key ctrl+shift+n; wait_for 0.8 "a pixel layer"; vx_settle; w "$(shown)" 1 "a pixel layer: the tools are still soft"
word 30 120; w "$(aal | tr ' ' '\n' | sort | tr '\n' ' ')" "T0 T1 " "new text is as the button, the first keeps its own"
screenshot "aa-layers-text"
vx_done
