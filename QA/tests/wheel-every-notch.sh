#!/bin/bash
# =============================================================================
# wheel-every-notch.sh — QA test: no wheel notch is lost between a frame's input
# and its render (INPUT/MOUSE.BM MOUSE_late_drain).
#
# The main loop reads the mouse twice a frame: MOUSE_input_handler, then once more just
# before the render, for the freshest pointer position. What that second read found
# besides the position - a wheel notch, a whole click - was dropped until 2026-12-18
# (QA brush-palette on Windows: SOFT 20 after three Shift-notches, now and then).
#
#   - 40 notches over the Brushes panel's SOFT slider, one at a time: SOFT 40
#   - 30 back: SOFT 10
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE BRUSH_PANEL=TRUE BRUSH_PANEL_SCALE=0 BRUSH_PANEL_CELL=28 BRUSH_SOFT=0 ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Every wheel notch counts ==="
wn_soft() { dk_park; dk_settle; WN_SOFT=$(awk '/^BSP /{print $16; exit}' "$DK_DUMP" 2>/dev/null); } # -> WN_SOFT
wn_spin() { # up|down N - one notch at a time, each right behind a move: the notch comes
    # while DRAW works on the move's frame (scroll_up waits 50 ms between the two - an
    # idle DRAW skips the second read, and nothing was lost)
    local i ax ay
    hover "$TX" "$TY"; wait_for 0.3 "over SOFT"
    _qa_to_screen_v "$TX" "$TY"; read -r ax ay <<< "$_QTS"
    for ((i = 0; i < $2; i++)); do
        raw_move $((ax + 1 + i % 3)) "$ay"; driver_input_scroll "$1" 1
        qa_frames 4 0.15 || true
    done
}

dk_begin
read -r _ _ sx sy sw lw vw <<< "$(grep -m1 '^BSPS 11 ' "$DK_DUMP")" # SOFT: id x y w, label w, value w
if [[ -z "$vw" ]]; then fail "no SOFT slider in the dump (BSPS 11)"; return 0; fi
if (( sw < lw + vw + 40 )); then TX=$((sx + sw / 2)); TY=$((sy + 19)); else TX=$((sx + lw + (sw - lw - vw) / 2)); TY=$((sy + 6)); fi
wn_soft; [[ "$WN_SOFT" == 0 ]] || fail "SOFT starts at '$WN_SOFT' (want 0)"
wn_spin up 40; wn_soft
[[ "$WN_SOFT" == 40 ]] && pass "40 notches up: SOFT 40" || fail "40 notches up: SOFT $WN_SOFT (want 40 - the rest were dropped)"
WN_AT=$WN_SOFT
wn_spin down 30; wn_soft
[[ "$WN_SOFT" == $((WN_AT - 30)) ]] && pass "30 notches down: SOFT $WN_SOFT" || fail "30 notches down from $WN_AT: SOFT $WN_SOFT (want $((WN_AT - 30)))"
assert_no_crash
