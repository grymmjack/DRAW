#!/bin/bash
# =============================================================================
# walkthrough-video-none.sh - QA test: SAVE VIDEO on a computer without ffmpeg (WALK_FFMPEG=NONE)
#   Linux: only PNG FRAMES, and it says why; Windows / macOS: MP4 by the system's own encoder, WEBM + GIF greyed
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=0 WALK_LIVE=0 WALK_ZOOM=OFF|2.5|0.8|1.0|4|NEEDED WALK_FFMPEG=NONE WALK_VIDEO_FORMAT=0 WALK_VIDEO_SIZE=0 WALK_VIDEO_STILL=1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
info "=== No ffmpeg here ==="
WV="$(mktemp -d /tmp/draw-qa-walkn-XXXXXX)"
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
key ctrl+alt+w; aw_wait WALK_RECORD; aw_click OK; wait_for 0.6 "it records"
key b; drag $(( CANVAS_CX - 40 )) $(( CANVAS_CY - 10 )) $(( CANVAS_CX + 40 )) "$CANVAS_CY"; wait_for 0.5 "a stroke"
key ctrl+alt+w; aw_wait WALKTHROUGH; aw_click VIDEO; aw_wait SAVE_VIDEO; snap_region 0 0 "$VP_W" "$VP_H" "no-ffmpeg"
info "$(aw_s 1) / $(aw_s 2)"; was="$(aw_v FORMAT)"
aw_click FORMAT_1; is "WEBM can't be picked" "$(aw_v FORMAT)" "$was"; aw_click FORMAT_2; is "GIF can't be picked" "$(aw_v FORMAT)" "$was"
if [[ "$(uname -s)" == Linux ]]; then
    is "PNG FRAMES is" "$was" 3; aw_click FORMAT_0; is "MP4 can't be picked" "$(aw_v FORMAT)" 3
    [[ "$(aw_s 2)" == *"NEEDS FFMPEG"* ]] && pass "it says why: $(aw_s 2)" || fail "it does not say why: $(aw_s 2)"
else
    is "MP4 is" "$was" 0; aw_click OK; wait_for 0.8 "the save dialog"; aw_save_as "$WV/v.mp4"
    for (( i = 0; i < 200; i++ )); do aw_read; [[ "$(aw_v WORKING)" == 2 ]] && break; sleep 0.1; done
    is "made by the system" "$(aw_v WORKING)" 2; info "$(aw_s 1), $(aw_s 2)"
    [[ "$(head -c 8 "$WV/v.mp4" | tail -c 4)" == ftyp ]] && pass "an .mp4" || fail "no .mp4"
fi
key Escape; aw_wait WALKTHROUGH; aw_click OK; aw_read; is "closed" "$AW_ON" 0
assert_no_crash
