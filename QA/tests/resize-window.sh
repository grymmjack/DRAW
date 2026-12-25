#!/bin/bash
# =============================================================================
# resize-window.sh - QA test: RESIZE IMAGE WITH CONTENT (GUI/CANVAS-WINDOW, CVW_): pixels or
#   percent, KEEP SHAPE (on at first), X2 and /2, a size that is not 1 to 4096 says so and OK
#   waits; the picture at that size shows beside the window; CANCEL; OK and undo.
# QA-LAUNCH: self
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/canvas-window-lib.sh"
info "=== RESIZE IMAGE WITH CONTENT ==="
RD="$(mktemp -d /tmp/draw-qa-rsz-XXXXXX)"
magick -size 160x100 gradient:'#f0c060'-'#205070' -fill '#f0f0f0' -draw 'rectangle 20,20 60,60' PNG32:"$RD/p.png"
DRAW_EXTRA_ARGS="$RD/p.png"; draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash
csize() { hover 300 250 >&2; wait_for 0.2 "render" >&2; hover 303 251 >&2; wait_for 0.3 "render" >&2; grep -m1 '^CANVAS ' "$DRAW_ROOT/QA/.dock-dump.txt" | tr -d '\r' | cut -d' ' -f2,3; }
fx_is "$(csize)" "160 100" "the picture"
cw_open "Resize Image with Content" SIZE; sleep 0.3
fx_is "$(cw_v UNIT) $(cw_v W) $(cw_v H) $(cw_v KEEP)" "PIXELS 160 100 -1" "opens with the size now, KEEP SHAPE on"
sr() { snap_region 40 120 300 200 "$1"; }
sr resize-now; A="$SNAP_RESULT"
cw_type W 80; fx_is "$(cw_v H) $(cw_v PX)" "50 80X50" "KEEP SHAPE: the height follows"
sr resize-half; assert_regions_differ "$A" "$SNAP_RESULT" "the picture shows at its new size"; screenshot "resize-window"
cw_click UNIT_PERCENT; fx_is "$(cw_v W) $(cw_v H) $(cw_v PX)" "50 50 80X50" "PERCENT shows the same size"
cw_type H 25; fx_is "$(cw_v W) $(cw_v PX)" "25 40X25" "... and takes one"
cw_click UNIT_PIXELS; cw_click X2; cw_click X2; fx_is "$(cw_v PX)" "160X100" "X2 twice"
cw_click D2; fx_is "$(cw_v PX)" "80X50" "/2"
cw_click KEEP; cw_type W 200; fx_is "$(cw_v PX)" "200X50" "KEEP SHAPE off: only the width"
cw_type W 9999; fx_is "$(cw_v ERR)" "WIDTH AND HEIGHT: 1 TO 4096 PIXELS" "too wide says so"
key Return; sleep 0.4; cw_read; fx_is "$CW_ON" 1 "... and OK waits"
screenshot "resize-window-error"
cw_click RESET; fx_is "$(cw_v W) $(cw_v H) $(cw_v KEEP) [$(cw_v ERR)]" "160 100 -1 []" "RESET"
cw_type W 320; cw_close CANCEL; fx_is "$(csize)" "160 100" "CANCEL: nothing changed"
cw_open "Resize Image with Content" SIZE; cw_type W 160*2; fx_is "$(cw_v PX)" "320X200" "a sum in the box"
cw_close OK; fx_is "$(csize)" "320 200" "OK: the new size"
key ctrl+z; wait_for 0.8 "undo"; fx_is "$(csize)" "160 100" "Ctrl+Z"
assert_no_crash
draw_quit; draw_settle; [[ "$RD" == /tmp/draw-qa-rsz-* ]] && rm -rf "$RD"
