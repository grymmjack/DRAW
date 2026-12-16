#!/bin/bash
# =============================================================================
# mouse-click-one-drain.sh — QA test: a click inside ONE frame is not lost
#
# R4-96 (Rick 2026-12-11: "yes latch buttons 1-3 on every OS"). DRAW drains the
# mouse queue once a frame and then reads the buttons. A click whose press AND
# release both land in one drain read as "up" after it, so it was lost - on
# Linux / Windows that happens on any slow frame (a heavy redraw, a file
# loading); macOS latched buttons 1-3 during the drain for its trackpad taps
# (a sub-frame pulse), the rest of the OSes did not. Now every OS latches them
# (INPUT/MOUSE.BM, the DIALOG / file dialog / colour picker / message box drains).
#
# Here a click is sent as ONE batch (press, a 1px move, release - microseconds
# apart, always one drain): on a toolbox button it picks the tool, on the canvas
# the Dot tool paints. Without the latch neither happens.
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== A click inside one frame ==="
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
fast_click() { # X Y (viewport px): press + 1px move + release in one batch
    local ax ay
    read -r ax ay <<< "$(adapter_to_screen "$1" "$2")"
    raw_move "$ax" "$ay"; sleep 0.15
    raw_seq down 1 moverel 1 0 up 1
}
tool_now() { read -r _ _ _ _ T_NOW _ <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"; echo "${T_NOW:-?}"; }
tool_btn() { # NAME -> BX BY, the centre of its toolbox button (BTN panel idx kind code name x y w h)
    local l x y w h
    l=$(grep -m1 -E "^BTN [A-Za-z]+ [0-9]+ 1 [0-9]+ $1 " "$DK_DUMP") || return 1
    read -r _ _ _ _ _ _ x y w h <<< "$l"
    (( w > 0 )) || return 1
    BX=$(( x + w / 2 )); BY=$(( y + h / 2 ))
}

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
settle "ready"

# --- a toolbox button ---
T0=$(tool_now)
tool_btn marquee || { fail "no BTN line for the marquee"; return 0; }
fast_click "$BX" "$BY"; settle "one-batch click on the marquee button"
T1=$(tool_now)
[[ "$T1" != "$T0" ]] && pass "one-batch click on a toolbox button picks the tool ($T0 -> $T1)" || fail "one-batch click on the marquee button lost (tool still $T1)"

# --- the canvas: the Dot tool paints on a one-batch click ---
tool_btn dot || { fail "no BTN line for the Dot tool [$(grep -E '^BTN toolbox' "$DK_DUMP" | cut -d' ' -f6 | tr '\n' ' ')]"; return 0; }
click "$BX" "$BY"; settle "the Dot tool (an ordinary click)"
[[ "$(tool_now)" == 3 ]] || { fail "the Dot tool did not take an ordinary click (tool $(tool_now))"; return 0; }
dk_scr
CX=$(( (CAN_LX + CAN_RX) / 2 )); CY=$(( (DOCK_TOP + DOCK_BOT) / 2 ))
snap_region $(( CX - 12 )) $(( CY - 12 )) 24 24 "before"; SN0=$SNAP_RESULT
fast_click "$CX" "$CY"; settle "one-batch click on the canvas"
dk_park
snap_region $(( CX - 12 )) $(( CY - 12 )) 24 24 "after"; SN1=$SNAP_RESULT
assert_regions_differ "$SN0" "$SN1" "one-batch click on the canvas paints a dot"
screenshot "mouse-click-one-drain"
assert_no_crash
draw_quit; draw_settle
info "=== A click inside one frame done ==="
