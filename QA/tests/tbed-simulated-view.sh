#!/bin/bash
# =============================================================================
# tbed-simulated-view.sh - CUSTOMIZE TOOLBARS' SIMULATED VIEW: off (the start) the lists show just the
#   pictures; on, the tool in use has its frame; a button that is not on looks the same in both; it is kept
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt WORKSPACES_DIR=QA/.tbed-ws TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TOOLBARS_SIMULATED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/tbed-lib.sh"
info "=== CUSTOMIZE TOOLBARS: SIMULATED VIEW ==="
tb_reset_ws; dk_begin
key b; wait_for 0.3 "brush"; tb_open; tb_click tab1
pic() { # row label: the picture of a row of the right list
    local x y w h; read -r _ _ x y w h <<< "$(grep '^TBC ls0 ' "$DK_DUMP")"
    dk_park; dk_settle; snap_region $(( x + 1 )) $(( y + h * $1 )) $(( h - 2 )) $h "$2"
}
BR=$(tb_idx toolbox brush); info "BRUSH is entry $BR"
pic $BR brush-plain; P=$SNAP_RESULT; pic 1 pan-plain; Q=$SNAP_RESULT; screenshot "simview-off"
tb_click simview; pic $BR brush-sim; assert_regions_differ "$P" "$SNAP_RESULT" "ticked: the tool in use has its frame"
pic 1 pan-sim; assert_regions_same "$Q" "$SNAP_RESULT" "a tool not in use looks the same"; screenshot "simview-on"
tb_click simview; pic $BR brush-again; assert_regions_same "$P" "$SNAP_RESULT" "off again: just the picture"
tb_ctl simview; hover $CX $CY; wait_real 1.6; screenshot "simview-tip"
tb_reset_ws
assert_no_crash
assert_window_exists
