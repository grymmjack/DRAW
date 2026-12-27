#!/bin/bash
# =============================================================================
# ansi-import.sh - QA test: File > IMPORT ANSI (GUI/ANSI-WINDOWS on GUI/ART-WINDOW; Rick 2026-12-25)
#   1. an XBIN with a font and a palette of its own: the window, what comes in
#   2. WIDTH, ASPECT, SCALE as buttons; the tick turns the box on and the buttons off; a wrong
#      number is said and IMPORT waits; a button takes the tick off
#   3. ITS OWN FONT / ITS OWN COLORS change the picture
#   4. ONLY A REGION: a box dragged on the picture; the wheel zooms
#   5. IMPORT: a document of the right size; RESET; CANCEL changes nothing
# QA-TIMEOUT: 160
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== IMPORT ANSI ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
D="$(mktemp -d /tmp/draw-qa-ansi-XXXXXX)"; mkdir "$D/x"
python3 - "$D/x/art.xb" <<'PY'
import sys
w, h = 40, 10
pal = bytearray(48); pal[3:6] = bytes([63, 32, 0]); pal[21:24] = bytes([20, 63, 20]) # 1 = orange, 7 = light green
font = bytearray(4096)
for y in range(16): font[65 * 16 + y] = 0xF0 if y < 8 else 0x0F                        # its A: two quarters
cells = b''.join(bytes([65 if (x + y) % 2 else 32, 0x17]) for y in range(h) for x in range(w))
open(sys.argv[1], 'wb').write(b'XBIN\x1a' + w.to_bytes(2, 'little') + h.to_bytes(2, 'little') + bytes([16, 3]) + bytes(pal) + bytes(font) + cells)
PY
aw_cmd "import ansi"; aw_open_file "$D/x"
aw_wait IMPORT_ANSI || exit 0
screenshot "ansi-import-window"
is "$(aw_s 1)" "art.xb, XBIN, 40 X 10 CELLS" "what comes in"
is "$(aw_s 2)" "320 X 160 PIXELS, INTO A NEW DOCUMENT" "its size"
is "$(aw_v CW) $(aw_v ASP) $(aw_v SC) $(aw_v INTO) $(aw_v OWNF) $(aw_v OWNP)" "8 100 1 0 -1 -1" "as it opens"
aw_shot "own"; OWN="$SNAP_RESULT"
# --- 2 ---
aw_click CW_9; is "$(aw_s 2)" "360 X 160 PIXELS*" "9PX"
aw_click ASP_120; is "$(aw_s 2)" "360 X 192 PIXELS*" "DOS 1.2"
aw_click CW_8; aw_click SC_3; is "$(aw_s 2)" "960 X 576 PIXELS*" "3X"
aw_click SCX; is "$(aw_v SC)|$(aw_v SCX)|$(aw_v SCN)" "0|-1|3" "ticked: no button is lit, the box has the number"
aw_type SCN "2*3"; is "$(aw_s 2)" "1920 X 1152 PIXELS*" "2*3 typed"
screenshot "ansi-import-typed"
aw_type SCN 9; is "$(aw_err)" "SCALE: 1 TO 8" "9 is wrong"
key Return; wait_for 0.4 "Enter"; aw_read; is "$AW_ON" 1 "Enter waits for a right number"
aw_click SC_2; is "$(aw_v SC)|$(aw_v SCX)|$(aw_err)" "2|0|" "a button: the tick goes off"
# --- 3 ---
aw_click ASP_100; aw_click SC_1; aw_click OWNF; park_mouse; aw_shot "vga"; assert_regions_differ "$OWN" "$SNAP_RESULT" "ITS OWN FONT off: DOS letters"
aw_click OWNF; aw_click OWNP; park_mouse; aw_shot "std"; assert_regions_differ "$OWN" "$SNAP_RESULT" "ITS OWN COLORS off: the standard 16"
aw_click OWNP; park_mouse; aw_shot "own again"; assert_regions_same "$OWN" "$SNAP_RESULT" "both on again"
# --- 4 ---
aw_box SHOWN; scroll_up $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.3 "wheel"; aw_read
(( AW_ZOOM > 100 )) && pass "the wheel zooms: $AW_ZOOM %" || fail "zoom $AW_ZOOM"
aw_click RESET; is "$AW_ZOOM $(aw_v SC)" "100 1" "RESET"
aw_click RGN; aw_box SHOWN; drag $(( BX + BW / 4 )) $(( BY + BH / 2 - 8 )) $(( BX + BW / 2 )) $(( BY + BH / 2 + 8 )); wait_for 0.4 "a box"; aw_read
read -r _ _ RC _ RR _ <<< "$(aw_s 1)"
(( RC > 5 && RC < 20 && RR > 0 && RR < 10 )) && pass "a box on it: $RC x $RR cells" || fail "region: $(aw_s 1)"
screenshot "ansi-import-region"
is "$(aw_s 2)" "$(( RC * 8 )) X $(( RR * 16 )) PIXELS*" "its size"
# --- 5 ---
aw_click OK; for i in $(seq 1 20); do wait_for 0.8 "imported"; dk_settle; read -r _ CW CH _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; [[ "$CW" == 320 ]] || break; done   # (a busy machine takes its time)
is "$CW $CH" "$(( RC * 8 )) $(( RR * 16 ))" "the document"
aw_cmd "import ansi"; aw_open_file "$D/x"; aw_wait IMPORT_ANSI && { aw_click INTO_1; is "$(aw_s 2)" "320 X 160 PIXELS, INTO A NEW LAYER" "NEW LAYER"; aw_click CANCEL; is "$AW_ON" 0 "CANCEL closes it"; }
dk_settle; read -r _ CW2 CH2 _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; is "$CW2 $CH2" "$CW $CH" "nothing changed"
assert_no_crash
rm -rf -- "${D:?}"
