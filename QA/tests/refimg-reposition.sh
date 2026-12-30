#!/bin/bash
# =============================================================================
# refimg-reposition.sh - QA test: a drag in REPOSITION REFERENCE moves the photo and paints nothing.
# Enter ends it, and the brush paints again.
# QA-OPTIONS: TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
info "=== Reposition the reference image ==="
RP="$DRAW_ROOT/QA/.refimg"; mkdir -p "$RP"; cp "$DRAW_ROOT/ASSETS/ICONS/DRAW-icon.png" "$RP/ref.png" 2>/dev/null \
    || magick -size 64x64 gradient:red-blue "$RP/ref.png"
CX=$(( VIEWPORT_W / 2 )); CY=$(( VIEWPORT_H / 2 ))
shot() { park_mouse; wait_for 0.4 "$1"; snap_region $(( CX - 70 )) $(( CY - 70 )) 140 140 "$1"; }

canvas_focus b
shot "blank"; BLANK="$SNAP_RESULT"
key ctrl+r; wait_for 1.2 "the file window"
key ctrl+l; wait_for 0.5 "the path field"; type_text "$RP"; wait_for 0.4 "typed"; key Return; wait_for 1.0 "in the folder"
key Home; wait_for 0.3 "the first file"; key Return; wait_for 1.5 "loaded"
shot "photo"; PHOTO="$SNAP_RESULT"
assert_regions_differ "$BLANK" "$PHOTO" "the photo is behind the canvas"

key question; wait_for 0.8 "palette"; type_text "reposition reference"; wait_for 0.5 "filter"; key Return; wait_for 0.8 "REPOSITION"
drag "$CX" "$CY" $(( CX + 40 )) $(( CY + 30 )); wait_for 0.4 "dragged"
shot "moved"; n=$(qa_px_diff "$PHOTO" "$SNAP_RESULT"); (( n > 2000 )) && pass "the drag moved the photo ($n px)" || fail "the drag did not move the photo ($n px: a line?)"
key Return; wait_for 0.5 "Enter ends it"
key ctrl+r; wait_for 0.5 "photo hidden"
shot "hidden"; assert_regions_same "$BLANK" "$SNAP_RESULT" "the drag painted nothing on the canvas" 8

drag "$CX" "$CY" $(( CX + 40 )) $(( CY + 30 )); wait_for 0.4 "a stroke"
shot "stroke"; assert_regions_differ "$BLANK" "$SNAP_RESULT" "after Enter the brush paints again"
assert_no_crash
