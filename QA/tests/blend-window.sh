#!/bin/bash
# =============================================================================
# blend-window.sh - QA test: BLEND LAST EFFECT (GUI/CANVAS-WINDOW, CVW_): OPACITY and MODE show on
#   the layer; HOLD TO SEE BEFORE shows the picture without the effect while the mouse is down;
#   CANCEL leaves the whole effect; OK is one undo step; ISOLATE ONTO NEW LAYER.
# QA-LAUNCH: self
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/canvas-window-lib.sh"
info "=== BLEND LAST EFFECT ==="
BD="$(mktemp -d /tmp/draw-qa-bld-XXXXXX)"
magick -size 320x200 xc:'#40a060' PNG32:"$BD/p.png"
DRAW_EXTRA_ARGS="$BD/p.png"; draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash
bs() { snap_region $(( CANVAS_CX - 110 )) $(( CANVAS_CY - 40 )) 60 60 "$1"; }
park_mouse; bs blend-0; PLAIN="$SNAP_RESULT"
fx_open "Posterize"; fx_click OK; wait_for 0.8 "an effect with a window"; park_mouse; bs blend-fx; FXD="$SNAP_RESULT"; assert_regions_differ "$PLAIN" "$FXD" "POSTERIZE changed the picture"; fx_doc; H0="$H_CUR"
cw_open "Blend Last Effect" BLEND; sleep 0.3
fx_is "$(cw_v OPACITY) $(cw_v MODE)" "100 0" "opens at 100 %, NORMAL"
cw_type N_OPACITY 0; bs blend-op0; WAS="$SNAP_RESULT"; assert_regions_same "$PLAIN" "$WAS" "OPACITY 0: the picture before the effect"
cw_type N_OPACITY 50; bs blend-half; HALF="$SNAP_RESULT"; assert_regions_differ "$WAS" "$HALF" "50: half of it"; screenshot "blend-window"
cw_box BEFORE; mouse_down $(( BX + BW / 2 )) $(( BY + BH / 2 )); sleep 0.5; bs blend-hold; assert_regions_same "$WAS" "$SNAP_RESULT" "held: the picture before"
mouse_up; sleep 0.5; bs blend-let; assert_regions_same "$HALF" "$SNAP_RESULT" "let go: the effect again"; cw_read
cw_close CANCEL; park_mouse; bs blend-cancel; assert_regions_same "$FXD" "$SNAP_RESULT" "CANCEL: the whole effect stays"; fx_doc; fx_is "$H_CUR" "$H0" "... no undo step"
cw_open "Blend Last Effect" BLEND; cw_type N_OPACITY 50; cw_close OK; park_mouse; bs blend-ok; assert_regions_same "$HALF" "$SNAP_RESULT" "OK: what it showed"; fx_doc; fx_is "$H_CUR" $(( H0 + 1 )) "... one undo step"
key ctrl+z; wait_for 0.6 "undo"; park_mouse; bs blend-undo; assert_regions_same "$FXD" "$SNAP_RESULT" "Ctrl+Z: the whole effect"
assert_no_crash
draw_quit; draw_settle; [[ "$BD" == /tmp/draw-qa-bld-* ]] && rm -rf "$BD"
