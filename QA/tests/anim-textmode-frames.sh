#!/bin/bash
# =============================================================================
# anim-textmode-frames.sh - QA test: a TEXTMODE page has frames like a picture (TOOLS/ANIM-TM; Rick
#   2026-12-27: "i press numpad + to add a frame, then click to start drawing ... it doesn't show the
#   drawing", "FRAME 2 IS NOT ON THE SHEET", "when i set the canvas back to 80x25 ... still got a 81x25")
#   an .ans of 41 columns -> ADD FRAME copies its cells -> typing in frame 2 in the lightbox stays in
#   frame 2 (no new layer, no other canvas, wraps in the frame) -> CANVAS 40X25 = the frames' size,
#   nothing lost -> undo -> Ctrl+S asks which page -> EXPORT ANSIMATION opens with both frames
# QA-TIMEOUT: 220
# QA-OPTIONS: LIGHTBOX_PANES=3 XSHEET=0 WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE ANTIALIAS=TRUE ONION_SKIN=1 LIGHTBOX=0
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/art-window-lib.sh"; source "$DRAW_ROOT/QA/box-lib.sh"
info "=== TEXTMODE pages with frames ==="
FD="/tmp/draw-qa-tmframes-$$"; mkdir -p "$FD"
# 41 columns, 4 rows (as many as it has lines)
python3 - "$FD/art.ans" <<'PY'
import sys, struct
b = b"\x1b[0;36m" + (b"A" * 5 + b" " * 35 + b"Z") + b"\r\n\r\n\r\nLOWER\r\n"
s = b"SAUCE00" + b" " * 35 + b" " * 20 + b" " * 20 + b"20261227" + struct.pack("<IBBHHHHBB", len(b), 1, 1, 41, 25, 0, 0, 0, 0) + b"\0" * 22
open(sys.argv[1], "wb").write(b + b"\x1a" + s)
PY
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "tmframes-fail"; }; }
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { key Escape; wait_for 0.4 "editing done"; park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; settle "$1"; }
ln() { grep -m1 "^$1 " "$DK_DUMP" || true; }
frames() { ln ANIM | awk '{ print $3, $5 "x" $6 }'; }         # count, a frame's size
canvas() { ln CANVAS | awk '{ print $2 "x" $3 }'; }
layers() { grep -c '^LAYER ' "$DK_DUMP" || true; }
row() { sed -n "s/^TMR $1 |//p" "$DK_DUMP" | head -1; }        # a row of the grid being edited
draw_quit; draw_settle; rm -f "$DK_DUMP"
DRAW_EXTRA_ARGS="$FD/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""; settle "opened"
is "$(canvas)" "328x*" "41 columns"; H=$(canvas); H=${H#*x}; N=$(layers)
pal_cmd "add frame (copy"
is "$(frames) $(canvas)" "2 328x$H 656x$H" "2 frames beside each other"
pal_cmd "toggle lightbox (anim"
key t; settle "the Text tool"
lb() { local p; read -r -a p <<< "$(ln ANIMLBP)"; local k=$(( 4 + 5 * $1 )); echo "${p[k]} ${p[k+1]} ${p[k+2]} ${p[k+3]}"; } # pane 1 = this frame's
read -r X Y W PH <<< "$(lb 1)"; info "the pane: $X $Y $W $PH"
click $(( X + W / 3 )) $(( Y + PH / 2 )); settle "a click in frame 2"
is "$(layers) $(canvas)" "$N 656x$H" "no new layer, the canvas as it was"
is "$(ln TMG | awk '{ print $3 }')" 82 "the grid covers both frames"
is "$(row 0)" "AAAAA...................................ZAAAAA...................................Z" "frame 2 holds a copy"
key Home; wait_for 0.2 "row start"; R=$(ln TMG | awk '{ print $11 }'); is "$(ln TMG | awk '{ print $10 }')" 41 "Home: the frame's first column"
key End; wait_for 0.2 "row end"; for i in 1 2 3; do key Right; done; settle "past the end"
C=$(ln TMG | awk '{ print $10 }'); (( C >= 41 && C <= 82 )) && pass "the cursor stays in frame 2 (column $C)" || fail "the cursor left frame 2: $C"
key Home; wait_for 0.2 "row start"; snap_region $X $Y $W $PH "tmf-before"; A=$SNAP_RESULT
type_text "MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM"; settle "47 Ms typed"
snap_region $X $Y $W $PH "tmf-typed"; assert_regions_differ "$A" "$SNAP_RESULT" "the typing shows in the lightbox"
E="$(printf '.%.0s' {1..41})"; is "$(row "$R")" "$E$(printf 'M%.0s' {1..41})" "a full row of frame 2, frame 1 untouched"
is "$(row $((R + 1)))" "$E""MMMMMM*" "the rest wraps in frame 2"
screenshot "anim-textmode-frames-typed"
key Escape; settle "editing done"
info "--- CANVAS = the frame's size ---"
pal_cmd "canvas 40x25"; settle "40 x 25"
is "$(frames) $(canvas)" "2 320x400 640x400" "every frame 40 x 25"; is "$(row 0)" "AAAAA...................................AAAAA...................................*" "nothing wiped"
key Escape; settle "editing done"; key ctrl+z; settle "undo"
is "$(frames) $(canvas)" "2 328x$H 656x$H" "one undo: 41 columns again"
key ctrl+y; settle "redo"; is "$(frames) $(canvas)" "2 320x400 640x400" "redo"
screenshot "anim-textmode-frames-canvas"
info "--- a second TEXTMODE layer is on top in both frames ---"
pal_cmd "new textmode layer"; N2=$(layers); is "$N2" $((N + 1)) "one layer more"
is "$(ln TMG | awk '{ print $3 }')" 80 "its grid covers the sheet"; key Escape; settle "editing done"
info "--- the ANSIMATION window ---"
pal_cmd "export ansimation"; aw_wait EXPORT_ANSIMATION || aw_read
info "$(head -12 <<< "$AW")"; screenshot "anim-textmode-frames-ansimation"
is "$(aw_err)" "" "nothing wrong with it"; [[ "$AW" == *"2 FRAMES"* ]] && pass "2 frames" || fail "not 2 frames"
[[ "$AW" == *"40 X 25"* ]] && pass "40 x 25" || fail "not 40 x 25"
key Escape; settle "closed"
assert_no_crash; draw_quit; draw_settle; rm -rf -- "${FD:?}"
