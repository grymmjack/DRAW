#!/bin/bash
# =============================================================================
# ux-list-slow-frame.sh - QA test: a dropdown of a UX window takes a click that begins and
#   ends within one slow frame: it opens, and a second one closes it again.
#
# (GUI/DIALOG DLGM_note: QB64-PE stamps a click with where the pointer is when it is handled.)
# ai-dialog-dropdowns failed twice on a busy machine (2026-12-25 / -26): the second click
# left the list open. Here DRAW is frozen (SIGSTOP) while the button goes down and up.
# QA-OS: linux
# QA-OPTIONS: AI_ENABLED=-1 DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== a UX dropdown and a click within one slow frame ==="
CDIR=$("$DRAW_BIN" --dir-cfg 2>/dev/null | tail -1)
[[ -f "$CDIR/DRAW.ai.cfg" ]] || { skip "no DRAW.ai.cfg in $CDIR: the AI window would not open"; exit 0; } # (as ai-dialog-dropdowns)
dk_begin; AI="$DK_DUMP.ai"; rm -f "$AI"
canvas_focus v; wait_for 0.3 "ready"
click $(( WORK_LEFT + 12 )) 6; wait_for 0.6 "FILE menu"
click $(( WORK_LEFT + 40 )) 92; wait_for 1.5 "AI window open"
read -r _ _ X Y W H <<< "$(grep -m1 "^AIWB TOOL " "$AI" 2>/dev/null)"
strip() { park_mouse; dk_settle; snap_region "$X" $(( Y + H + 1 )) "$W" 14 "uxl-$1"; }
frozen() { # a click with DRAW stopped: it reads both ends of it at once
    local ax ay; _qa_to_screen_v $(( X + W / 2 )) $(( Y + H / 2 )); read -r ax ay <<< "$_QTS"
    driver_input_move "$ax" "$ay"; wait_real 0.5 "the pointer is there"
    kill -STOP "$DRAW_PID"; driver_input_seq down 1 sleep 40 up 1; [[ -z "${1:-}" ]] || driver_input_move $(( ax - 400 )) $(( ay - 60 )); sleep 0.1; kill -CONT "$DRAW_PID"; wait_for 0.6 "a click in one frame"
}
if [[ -z "$H" ]]; then fail "no TOOL list in the AI window"; else
    strip closed; C=$SNAP_RESULT
    for n in 1 2 3; do
        frozen; strip "open$n"; assert_regions_differ "$C" "$SNAP_RESULT" "click $n: the list opens"
        frozen; strip "shut$n"; assert_regions_same "$C" "$SNAP_RESULT" "click $n again: it closes" 40
    done
    # ... and the pointer has gone on by the time DRAW looks: the click is where it was made
    for n in 1 2 3; do
        frozen away; strip "aopen$n"; assert_regions_differ "$C" "$SNAP_RESULT" "click $n, then away: the list opens"
        frozen away; strip "ashut$n"; assert_regions_same "$C" "$SNAP_RESULT" "click $n again, then away: it closes" 40
    done
fi
key Escape; wait_for 0.5 "closed"
assert_no_crash
