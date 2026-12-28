#!/bin/bash
# =============================================================================
# dock-row-no-room.sh - QA test: a panel dropped into a dock row with no room for it is
# refused (Rick 2026-12-24: "refuse the drop, it should be obvious if there is no room").
# Before, the row took it and left it out: the panel vanished.
#   1. a floating Color Mixer over the toolbox's row: the target is red (DTGT 6),
#      dropped there it stays a floating window and the row is as it was
#   2. with the bars away the same drop docks it; moving it along its own row still works
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt COLOR_MIXER_VISIBLE=1 TOOLTIPS_DISABLED=TRUE COLOR_MIXER_SCALE=2.5 COLOR_MIXER_MORE=FALSE EDIT_BAR_VISIBLE=1 ADV_BAR_VISIBLE=1 BUTTONS_UNIVERSAL=TRUE TOOLBOX_BUTTONS=move,hand,zoom,crop,marquee,marquee-free,marquee-poly,marquee-ellipse,wand,picker,text,eraser,dot,brush,spray,fill,line,polygon,polygon-filled,save,bezier,rect,rect-filled,export-sel,smart-shapes,ellipse,ellipse-filled,open,direct-select,slice,transparency,warp
# (the toolbox without the retouch tools: with them it leaves no room beside / below it in this small window)
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Dock rows: no room, no drop ==="
tgt() { grep -m1 '^DTGT ' "$DK_DUMP" | cut -d' ' -f2; }
over() { # NAME KIND ANCHOR: drag it there, look, let go
    dk_settle; dk_grab_point "$1" || { fail "$1 has no handle"; return 1; }
    dk_point "$2" "$3" || { fail "no drop point $2 $3"; return 1; }
    mouse_down "$GX" "$GY"; qa_frames 2 0.2; hover $(( (GX + TX) / 2 )) $(( (GY + TY) / 2 )); qa_frames 2 0.1; hover "$TX" "$TY"; qa_frames 3 0.3
    sleep 0.3; K=$(tgt); screenshot "dock-row-$4"; mouse_up; qa_frames 3 0.5; dk_park; dk_settle; }
# (COLOR_MIXER_SCALE is in window pixels, in half steps: at DISPLAY_SCALE 1 - a Retina Mac - 2.5 is twice as wide beside the
# toolbox; 1.5 is still a fifth wider, so the layers panel goes too below)
WIDER=0
if (( DISPLAY_SCALE == 1 || ${QA_DRAW_DS:-2} == 1 || ${QA_BACKING:-1} > 1 )); then
    draw_quit; draw_settle; DRAW_TEST_OPTIONS+=" --option COLOR_MIXER_SCALE=1.5"; WIDER=1; draw_launch 15
fi
dk_begin
dk_floating colormixer || dk_move colormixer float
dk_move toolbox band-top # (the bars at the sides leave the row too narrow for both)
T0="$(dk_tree)"; info "tree: $T0"
over colormixer right toolbox full
[[ "$K" == 6 ]] && pass "over the full row: no room" || fail "over the full row: target $K, wanted 6"
[[ "$(dk_tree)" == "$T0" ]] && pass "the row is as it was" || fail "the row changed: $(dk_tree)"
dk_expect_floating colormixer
dk_p colormixer; [[ "$P_SHOWN" != 0 ]] && pass "and still shows" || fail "the Color Mixer vanished"
dk_move editbar float; dk_move advbar float
(( WIDER )) && dk_move layers float
over colormixer right toolbox room
[[ "$K" == 2 ]] && pass "with room: beside the toolbox" || fail "with room: target $K, wanted 2"
dk_expect_tree 'TOP\.[0-9]+: toolbox \| colormixer' "docked beside the toolbox"
if (( WIDER )); then info "1x: no grab point on the mixer at this size, not moved along the row"; else
over colormixer left toolbox along
dk_expect_tree 'TOP\.[0-9]+: colormixer \| toolbox' "moved along its own row"
fi
dk_check "after the moves"
screenshot "dock-row-no-room"
assert_no_crash
info "=== Dock rows: no room: done ==="
