#!/bin/bash
# =============================================================================
# textmode-thumbnail.sh - QA test: an opened text-art file's layer has its picture in the Layers panel
#   (LAYER_THUMBNAILS), also once a cell is typed
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_THUMBNAILS=MEDIUM TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== TEXTMODE layer thumbnails ==="
for (( i = 0; i < 30; i++ )); do printf '\x1b[%dm%80s\x1b[0m\r\n' $(( i < 15 ? 41 : 42 )) ''; done > "$VX/a.ans"
for (( i = 0; i < 30; i++ )); do printf '\x1b[48;2;%sm%40s\x1b[0m\n' "$( (( i < 15 )) && echo '180;0;0' || echo '0;180;0' )" ''; done > "$VX/b.utf8ans"
look() { # LABEL: red and green in the first row's thumbnail
    dk_park; dk_settle; dk_p layers; snap_region $(( P_X + 20 )) $(( P_Y + 16 )) 52 52 "thumb"; local r g; info "layers at $P_X,$P_Y $P_W x $P_H, $(magick identify -format %wx%h "$SNAP_RESULT")"
    r=$(magick "$SNAP_RESULT" -fuzz 25% -fill white +opaque '#B40000' -fill black -opaque '#B40000' -format '%[fx:round((1-mean)*w*h)]' info:); g=$(magick "$SNAP_RESULT" -fuzz 25% -fill white +opaque '#00B400' -fill black -opaque '#00B400' -format '%[fx:round((1-mean)*w*h)]' info:)
    (( r > 20 && g > 20 )) && pass "$1: the thumbnail shows it ($r red, $g green)" || { fail "$1: $r red, $g green"; screenshot "textmode-thumbnail-fail"; }; }
for f in a.ans b.utf8ans; do
    DRAW_EXTRA_ARGS="$VX/$f"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; assert_no_crash; dk_begin; look "$f"; screenshot "textmode-thumbnail"
    key t; wait_for 0.5 "text tool"; click $(vx_xy 4 4); wait_for 0.4 "a cell"; type_text "HI"; wait_for 0.5 "typed"; look "$f, typing"; screenshot "textmode-thumbnail-typing"
    key Escape; wait_for 0.4 "done"; draw_quit; draw_settle; rm -f "$VX_DUMP"
done
vx_done
