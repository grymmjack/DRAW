#!/bin/bash
# =============================================================================
# dock-tabs-idle.sh — QA test: native windows docked as tabs of one slot let
# DRAW go idle.
#
# The Pen panel behind the Color Mixer's tab is never drawn, so its last-drawn
# meter values never caught up: PENP_needs_redraw% asked for a GUI redraw every
# frame, and DRAW redrew 30 times a second for good with nothing happening (found
# 2026-12-17: popups-over-docked-windows never settled - every wait ran to its cap).
#
# Reads DRAW's frame-sync record (QA_SYNC: frames, input frames, settled streak):
# with no input for a second the settled streak must grow: with the Pen panel on
# but not laid out (no room under the Mixer), then the two as tabs, each in front.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt COLOR_MIXER_VISIBLE=1 PEN_PANEL_VISIBLE=1 DOCK_CUSTOM=1 DOCK_LEFT_1=AUTO;layers DOCK_LEFT_2=AUTO;colormixer|pen DOCK_RIGHT_1=AUTO;toolbox|organizer|drawer DOCK_RIGHT_3=AUTO;advbar|editbar
# QA-SYNC: on
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Dock: tabbed native windows go idle ==="

if [[ "${QA_SYNC:-1}" == 0 || -z "${QA_SYNC_FILE:-}" || ! -s "$QA_SYNC_FILE" ]]; then
    skip "no frame-sync record (QA_SYNC off): nothing to read DRAW's idle state from"
    return 0 2>/dev/null || exit 0
fi

# idle LABEL [PAUSE]: a second with no input; the settled streak must grow with the frames.
# One stray frame on a busy machine is not "never idle" (what this test is for): it may look
# three times, a panel that keeps DRAW awake fails all of them.
idle() {
    local f1 i1 s1 f2 i2 s2 n
    dk_park; wait_real "${2:-0.6}" "pause - let it settle"
    for n in 1 2 3; do
        read -r f1 i1 s1 _ <<< "$(_qa_sync_read)"
        wait_real 1.0 "pause - no input"
        read -r f2 i2 s2 _ <<< "$(_qa_sync_read)"
        if (( i2 == i1 && s2 > s1 && s2 - s1 + 2 >= f2 - f1 )); then
            pass "$1: idle (settled $s1 -> $s2 over $(( f2 - f1 )) frames, look $n)"; return
        fi
        info "$1: look $n not idle - settled $s1 -> $s2, frames +$(( f2 - f1 )), input frames +$(( i2 - i1 ))"
    done
    fail "$1: not idle in three looks - settled $s1 -> $s2, frames +$(( f2 - f1 )), input frames +$(( i2 - i1 ))"
}

wait_for 1.2 "settle"; key Escape
dk_settle

# 1: stacked in one column with no room left: the Pen panel is shown but not laid out
dk_p pen
(( P_SHOWN != 0 && P_LIVE == 0 )) && pass "the Pen panel is on but not laid out (no room under the Mixer)" || info "pen state: [$(grep '^P pen ' "$DK_DUMP")]"
idle "the Pen panel on, not laid out"

# 2: tabs of one slot - each in front in turn, the other behind it
dk_move_expect pen tab colormixer
dk_p pen; PL=$P_LIVE; dk_p colormixer
info "after the tab move: pen live $PL, colormixer live $P_LIVE"
idle "the Mixer and the Pen panel as tabs (one behind the other)"
# the hidden one to the front
for nm in colormixer pen; do
    dk_p "$nm"
    if (( P_LIVE == 0 && P_TW > 0 )); then
        click $(( P_TX + P_TW / 2 )) $(( P_HY + 5 )); dk_park; dk_settle
        dk_p "$nm"; (( P_LIVE != 0 )) && pass "the $nm tab in front" || fail "$nm tab not live after a click on it [$(grep "^P $nm " "$DK_DUMP")]"
        idle "$nm in front, the other tab behind it" 4
        break
    fi
done
assert_no_crash
