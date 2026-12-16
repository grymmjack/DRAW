#!/bin/bash
# =============================================================================
# key-tap-one-frame.sh — QA test: a key pressed AND let go inside one frame is
# not lost (R4-110, 2026-12-12; the keyboard side of R4-96). The edge detection
# polls _KEYDOWN once a frame, so a tap shorter than the frame - a slow frame,
# or xdotool's taps - was never seen down. The main loop's _KEYHIT reads now note
# each press with the modifiers held at that point (INPUT/INPUT.BM
# INPUT_keyhit_note / INPUT_detect_taps) and it is dispatched with them.
#
# Keys are sent as ONE xdotool batch (keydown / keyup microseconds apart: always
# inside one frame):
#   1. d                -> the Dot tool (3)
#   2. ctrl+z           -> ONE Undo (two dots: the last goes; its Ctrl counts - not the Z key)
#   3. a held key is still one press (auto-repeat is not a tap)
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== A key tap inside one frame ==="
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
tool_now() { read -r _ _ _ _ T_NOW _ <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"; echo "${T_NOW:-?}"; }
zoom_now() { read -r _ Z_NOW _ <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"; echo "${Z_NOW:-?}"; }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
settle "ready"

# --- 1. a tool key ---
key m; settle "the Marquee (an ordinary key)"
T0=$(tool_now)
raw_seq keydown d keyup d; settle "one-batch d"
T1=$(tool_now)
[[ "$T1" == 3 ]] && pass "one-batch 'd' picks the Dot tool ($T0 -> $T1)" || fail "one-batch 'd' lost (tool $T0 -> $T1, want 3)"
[[ "$T1" == 3 ]] || { key d; settle "the Dot tool (an ordinary key)"; }

# --- 2. ctrl+z: ONE Undo, with the tap's own Ctrl (two dots: exactly the last one goes) ---
dk_scr
CX=$(( (CAN_LX + CAN_RX) / 2 )); CY=$(( (DOCK_TOP + DOCK_BOT) / 2 ))
snap_region $(( CX - 16 )) $(( CY - 12 )) 32 24 "blank"; SN0=$SNAP_RESULT
click $(( CX - 8 )) "$CY"; settle "dot A"
dk_park
snap_region $(( CX - 16 )) $(( CY - 12 )) 32 24 "dot A"; SNA=$SNAP_RESULT
click $(( CX + 8 )) "$CY"; settle "dot B"
dk_park
snap_region $(( CX - 16 )) $(( CY - 12 )) 32 24 "dots A + B"; SNB=$SNAP_RESULT
assert_regions_differ "$SN0" "$SNA" "dot A painted"
assert_regions_differ "$SNA" "$SNB" "dot B painted"
Z0=$(zoom_now)
raw_seq keydown ctrl keydown z keyup z keyup ctrl; settle "one-batch ctrl+z"
dk_park
snap_region $(( CX - 16 )) $(( CY - 12 )) 32 24 "undone once"; SN2=$SNAP_RESULT
assert_regions_same "$SNA" "$SN2" "one-batch ctrl+z undoes dot B only (one Undo, not two)" 0
T2=$(tool_now)
[[ "$T2" == 3 ]] && pass "... and is not the plain Z (tool still Dot)" || fail "one-batch ctrl+z changed the tool to $T2 (the Z key without its Ctrl?)"
[[ "$(zoom_now)" == "$Z0" ]] || fail "one-batch ctrl+z changed the zoom ($Z0 -> $(zoom_now))"

# --- 3. a held key: one press, auto-repeat is not a tap ---
key m; settle "the Marquee"
raw_seq keydown d sleep 900 keyup d; settle "d held 0.9 s"
T3=$(tool_now)
[[ "$T3" == 3 ]] && pass "a held 'd' picks the Dot tool once" || fail "held 'd': tool $T3 (want 3)"
key ctrl+z; settle "undo"
raw_seq keydown d sleep 700 keyup d; settle "d held again on the Dot tool"
[[ "$(tool_now)" == 3 ]] && pass "held again: still the Dot tool" || fail "held again: tool $(tool_now)"

screenshot "key-tap-one-frame"
assert_no_crash
draw_quit; draw_settle
info "=== A key tap inside one frame done ==="
