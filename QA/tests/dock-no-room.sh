#!/bin/bash
# =============================================================================
# dock-no-room.sh - QA test: a panel whose column has no room in the window is gone for the mouse
# too. Its slot kept the place it had, and its title still was a handle there: an outline and a
# red [x] over the menu bar, and a click on it hid the panel for good (issue #172, 2027-01-01).
# Also: the window's minimum is at most two thirds of the screen [Linux: read with xprop].
#   the Layers at the right, with two more panels, all big; Pen Control takes their room
# QA-OPTIONS: WORKSPACE=default STOCK_DEFAULT_LAYOUT=0 DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_CUSTOM=1 DOCK_LEFT_1=AUTO;toolbox|organizer DOCK_RIGHT_1=AUTO;layers DOCK_RIGHT_2=AUTO;pen DOCK_RIGHT_3=AUTO;colormixer DOCK_RIGHT_4=AUTO;animation COLOR_MIXER_VISIBLE=1 ANIM_PANEL_VISIBLE=1 LAYER_PANEL_SCALE=3 PEN_PANEL_SCALE=3 COLOR_MIXER_SCALE=3 ANIM_PANEL_SCALE=3
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== A panel without room ==="
dk_begin
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "$1"; dk_park; dk_settle; }

dk_visible layers && pass "the Layers are there ($S_X,$S_Y $S_W wide)" || fail "no Layers at the start"
LX=$S_X; LY=$S_Y; LW=$S_W; LS=$P_SLOT
screenshot "no-room-before"
pcmd "toggle pen control"
dk_p pen && (( P_SHOWN != 0 )) && pass "Pen Control is on" || fail "Pen Control is not on"
dk_visible layers && fail "the Layers still have room: nothing to test" || pass "no room for the Layers"
dk_slot "$LS"; (( S_VIS == 0 )) && pass "their slot is not there either" || fail "their slot still is at $S_X,$S_Y"
screenshot "no-room-after"
# the pointer and a click where their [x] was
hover $(( LX + LW - 5 )) $(( LY + 5 )); wait_for 0.6 "hover where the [x] was"
screenshot "no-room-hover"
click $(( LX + LW - 5 )) $(( LY + 5 )); wait_for 0.6 "click there"
key Escape; draw_settle
pcmd "toggle pen control"
dk_visible layers && pass "with room again the Layers are back" || fail "the click hid the Layers"
if [[ "${QA_OS:-Linux}" == Linux ]] && command -v xprop >/dev/null; then
    read -r RW RH < <(xdotool getdisplaygeometry)
    read -r MW MH < <(xprop -id "$DRAW_WID" WM_NORMAL_HINTS | sed -n 's/.*minimum size: \([0-9]*\) by \([0-9]*\).*/\1 \2/p')
    [[ -n "$MW" ]] && (( MW <= RW * 2 / 3 + 1 && MH <= RH * 2 / 3 + 1 )) && pass "the smallest window is $MW x $MH on a screen of $RW x $RH" || fail "the smallest window: '$MW' x '$MH' on $RW x $RH"
fi
assert_no_crash
