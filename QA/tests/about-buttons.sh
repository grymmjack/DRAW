#!/bin/bash
# =============================================================================
# about-buttons.sh - QA test: ABOUT's buttons (Rick signed the mockup off
# 2026-12-31): COPY VERSION puts the version and the system on the clipboard,
# CREDITS opens over it, OK and Enter close it. GITHUB is not pressed here (it
# would open a browser).
#
# Dump: MODAL about + BTN n x y w h (1 GITHUB, 2 CREDITS, 3 COPY VERSION, 4 OK).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== ABOUT: buttons ==="
dk_begin
HELP_X=$(( WORK_LEFT + 382 )) # the HELP menu
BTNS= # (kept: the credits' window writes its own dump over it)
btn() { read -r _ _ X Y W H < <(command grep "^BTN $1 " <<< "$BTNS"); click $(( X + W / 2 )) $(( Y + H / 2 )); }
open_about() { click "$HELP_X" 6; wait_for 0.6 "HELP is open"; key A; wait_for 0.3 "ABOUT DRAW lit"; key Return; wait_for 1.2 "ABOUT is open"; }
snap_region 100 100 300 200 before; BEFORE="$SNAP_RESULT"
open_about
BTNS="$(tr -d '\r' < "$DK_DUMP.modal")"
[[ $(command grep -c '^BTN ' <<< "$BTNS") == 4 ]] && pass "four buttons" || fail "four buttons: $(cat "$DK_DUMP.modal")"
screenshot about
dk_clip_put "nothing yet"
btn 3; wait_for 0.6 "COPY VERSION"; screenshot about-copied
CLIP="$(dk_clip_get)"
[[ $CLIP == "DRAW "[0-9]*", "* ]] && pass "COPY VERSION: $CLIP" || fail "COPY VERSION: '$CLIP'"
btn 2; wait_for 1.0 "CREDITS"; screenshot about-credits
key Escape; wait_for 0.6 "the credits closed"
snap_region 100 100 300 200 still; assert_regions_differ "$BEFORE" "$SNAP_RESULT" "ABOUT is still there"
btn 4; wait_for 0.8 "OK"
park_mouse; snap_region 100 100 300 200 after; assert_regions_same "$BEFORE" "$SNAP_RESULT" "OK closes it"
open_about; key Return; wait_for 0.8 "Enter"
park_mouse; snap_region 100 100 300 200 after2; assert_regions_same "$BEFORE" "$SNAP_RESULT" "Enter closes it (OK has the focus)"
assert_no_crash
