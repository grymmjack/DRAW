#!/bin/bash
# =============================================================================
# file-extract-images.sh - EXTRACT IMAGES (File menu, TOOLS/EXTRACT-IMAGES): the window's
# preview and counts, pieces of a layer / of the picture / layers / layers as seen, the
# smallest size, names (a number, the layer's name, two the same), the files themselves,
# files that are there already, remembered settings, a folder that takes no files.
# Dump: <dump>.artw (art-window-lib)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== EXTRACT IMAGES ==="
D="/tmp/draw-qa-exi-$$"; mkdir -p "$D"
is() { [[ "$1" == $2 ]] && pass "$3 ($1)" || fail "$3: $1, want $2"; }
files() { (cd "$1" 2>/dev/null && ls -1 | sort | paste -sd' '); }
ex_open() { rm -f "$AW_DUMPF"; aw_cmd "extract images"; aw_wait EXTRACT_IMAGES; }
# a 64x32 picture: a red 8x8, a green 4x4, a blue dot, apart from each other
python3 - "$D/in.png" <<'PY'
import struct, sys, zlib
w, h = 64, 32
px = [[(0, 0, 0, 0)] * w for _ in range(h)]
def box(x, y, bw, bh, c):
    for j in range(bh):
        for i in range(bw): px[y + j][x + i] = c
box(2, 2, 8, 8, (255, 0, 0, 255)); box(20, 4, 4, 4, (0, 255, 0, 255)); box(40, 20, 1, 1, (0, 0, 255, 255))
raw = b"".join(b"\0" + b"".join(bytes(p) for p in r) for r in px)
ch = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
open(sys.argv[1], "wb").write(b"\x89PNG\r\n\x1a\n" + ch(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + ch(b"IDAT", zlib.compress(raw)) + ch(b"IEND", b""))
PY
size() { python3 -c 'import struct,sys; b=open(sys.argv[1],"rb").read(24); print("%dx%d"%struct.unpack(">II",b[16:24]))' "$1" 2>/dev/null; }
draw_quit; draw_settle; DRAW_EXTRA_ARGS="$D/in.png"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.0 "the picture"

info "--- the pieces of this layer ---"
ex_open; aw_click MODE_P; screenshot "extract-images"
is "$(aw_v MODE)" P "PIECES HERE"; is "$(aw_s 1)" "3 FILES" "three pieces"
aw_shot all; A="$SNAP_RESULT"
aw_type MINW 4; aw_type MINH 4; is "$(aw_s 1)" "2 FILES, 1 TOO SMALL" "AT LEAST 4 X 4"; is "$(aw_s 2)" "*_8x8@2x2_NRM.png" "the first name"
aw_shot big; assert_regions_differ "$A" "$SNAP_RESULT" "the small one's box is grey"
aw_type MINW 0; is "$(aw_err)" "AT LEAST: 1 TO 9999" "0 is refused"; aw_type MINW 4
aw_type DIR "$D/out"; aw_type BASE "bit-"; aw_type FIRST "7+3"; is "$(aw_s 2)" "bit-10_8x8@2x2_NRM.png" "FIRST takes a sum"
aw_click OK; for i in $(seq 1 40); do [[ "$(aw_v DONE)" == 1 ]] && break; sleep 0.1; aw_read; done; is "$(aw_s 1)" "DONE: 2 FILES WRITTEN" "written"; is "$(aw_v DONE)" 1 "OPEN FOLDER / CLOSE"; screenshot "extract-images-done"
is "$(files "$D/out")" "bit-10_8x8@2x2_NRM.png bit-11_4x4@20x4_NRM.png" "the files"; is "$(size "$D/out/bit-11_4x4@20x4_NRM.png")" 4x4 "the green one's size"
aw_click DIMS; is "$(aw_v DONE)" 0 "a change: EXTRACT again"; is "$(aw_s 2)" "bit-10.png" "no size in the name"; aw_click DIMS; is "$(aw_s 3)" "2 ARE THERE ALREADY AND WRITTEN OVER" "it says they are there"
aw_click CANCEL; aw_read; is "$AW_ON" 0 "closed"

info "--- two layers ---"
key ctrl+shift+n; wait_for 0.8 "a layer"; canvas_focus b; click $CANVAS_CX $CANVAS_CY; wait_for 0.4 "a dot"; dk_settle
ex_open; is "$(aw_v MODE) $(aw_v BASE) $(aw_v MINW) $(aw_v DIR)" "P bit- 4 $(dk_native "$D/out")" "it remembers"
aw_type MINW 1; aw_type MINH 1; is "$(aw_s 1)" "1 FILE" "PIECES HERE: the new layer's"; aw_click MODE_A; is "$(aw_s 1)" "4 FILES" "ALL PIECES"; aw_click NM_L; screenshot "extract-images-all"
aw_click MODE_L; is "$(aw_s 1)" "2 FILES" "LAYERS"; aw_click DIMS; aw_type DIR "$D/layers"; aw_type BASE "l-"; aw_click OK; is "$(ls -1 "$D/layers" | wc -l)" 2 "a file a layer"
is "$(for f in "$D"/layers/*; do size "$f"; done | sort | paste -sd' ')" "*39x19*" "the picture's layer is cut to what is on it"
aw_click MODE_A; aw_type DIR "$D/two"; aw_click OK; is "$(ls -1 "$D/two" | wc -l)" 4 "four pieces, two with the same layer's name: four files"
aw_click MODE_M; is "$(aw_s 1)" "2 FILES" "LAYERS AS SEEN"
touch "$D/nofolder"; aw_type DIR "$D/nofolder/x"; aw_click OK; is "$(aw_s 1)" "STOPPED: 0 FILES WRITTEN" "a folder that can not be made"; is "$(aw_s 3)" "*CAN NOT BE MADE" "it says why"
key Escape; wait_for 0.4 "Esc"; aw_read; is "$AW_ON" 0 "Esc closes it"
assert_no_crash
assert_window_exists
rm -rf -- "${D:?}"
