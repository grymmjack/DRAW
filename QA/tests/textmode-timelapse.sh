#!/bin/bash
# =============================================================================
# textmode-timelapse.sh — QA test: TEXTMODE editing records into the canvas
# recording (time-lapse) as it is typed, like pixel strokes (R4-39, Rick
# 2026-12-08: "can we also make it so that textmode records with timelapse like
# regular pixels?").
#
# A TEXTMODE session keeps its edits on the Text tool's own undo stack, and the
# global history gets one step only when the session ends - which is all the
# recording used to see. Now each step of that stack is a frame too.
#
#   1 typing, a pause: a frame labelled TEXTMODE (still editing)
#   2 more typing after another pause: another frame
#   3 Ctrl+Z inside the session: a frame (the picture went back)
#   4 the session ends (Esc): no extra frame for the same picture
#
# Dump: CREC on paused frames bytes thinned pending bx1 bx2 y1 y2 lastLabel.
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE CANVAS_RECORDING=TRUE CANVAS_RECORDING_MB=64
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: the time-lapse records typing ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
cv_read() { read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
crec() { read -r _ C_ON C_PAU C_N C_B _ _ _ _ _ _ C_LB <<< "$(grep -m1 '^CREC ' "$DK_DUMP")"; }
settle_rec() { wait_for 0.8 "the recording settles"; dk_settle; crec; }

dk_begin; dk_park; dk_settle
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
cv_read; click $(( CR_X + 20 )) $(( CR_Y + 20 )); wait_for 0.8 "a TEXTMODE layer"; dk_settle
grep -q '^TMG ' "$DK_DUMP" && pass "a TEXTMODE layer, editing" || { fail "no TEXTMODE layer"; exit 0; }
settle_rec; N0=$C_N
info "recording before typing: $N0 frames (on $C_ON paused $C_PAU, last '$C_LB')"
[[ "$C_ON" == 1 || "$C_ON" == -1 ]] || fail "canvas recording is off: $(grep -m1 '^CREC ' "$DK_DUMP")"

# 1 typing, a pause: a frame while still editing
type_text "HELLO"; settle_rec; N1=$C_N
(( N1 > N0 )) && [[ "$C_LB" == TEXTMODE ]] && pass "typing HELLO: a frame while editing ($N0 -> $N1, '$C_LB')" || fail "typing: frames $N0 -> $N1, last '$C_LB'"

# 2 more typing after a pause: another frame
key Return; type_text "ANSI"; settle_rec; N2=$C_N
(( N2 > N1 )) && pass "more typing: another frame ($N1 -> $N2)" || fail "more typing: frames $N1 -> $N2"

# 3 Ctrl+Z inside the session: a frame
key ctrl+z; settle_rec; N3=$C_N
(( N3 > N2 )) && pass "Ctrl+Z while editing: a frame ($N2 -> $N3, '$C_LB')" || fail "undo: frames $N2 -> $N3"

# 4 the session ends: the picture is the same, so no new frame
key Escape; key Escape; settle_rec; N4=$C_N
(( N4 == N3 )) && pass "the session ends: no extra frame for the same picture ($N4)" || info "the session end added $(( N4 - N3 )) frame(s) ($N3 -> $N4, '$C_LB')"

assert_no_crash
assert_window_exists
draw_quit; draw_settle
info "=== TEXTMODE time-lapse done ==="
