#!/bin/bash
# =============================================================================
# new-image-resize.sh — QA test: the NEW IMAGE dialog fits the window, and
# follows it when the window is resized / maximized while it is open
# (R4-74 / R4-75, Rick 2026-12-09: after Reset Defaults the dialog was wider
# than the window; maximizing with it open left black bands right and bottom,
# and once that was fixed, it came back enormous on the maximized window).
#
#   - open: the dialog's rect is inside the window (NEWIMGW), at its own scale
#     (SCALE_RATIO_NEW_IMAGE - the QA cfg pins 1, the display scale)
#   - the window made smaller than the dialog: screen 0 follows the window (no
#     black band) and the dialog shrinks to fit inside it
#   - the window grown again ("maximize"): screen 0 follows, and the dialog is
#     back at its own scale - not bigger
#   - the controls still answer after the resizes (a tile click sets the size)
#
# Needs the driver verb driver_window_resize (qa-harness: linux-x11 only today -
# Xvfb, no WM); skipped where the driver has none.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE: fit + window resize ==="

if ! declare -F driver_window_resize >/dev/null; then
    skip "this platform's driver cannot resize the window (driver_window_resize)"
    return 0 2>/dev/null || exit 0
fi

NI_F="$DK_DUMP.newimg"
nw_read() { # NEWIMGW -> window W H, want / scale, fs x100, the dialog's rect (window px)
    read -r _ NW_W NW_H NW_WANT NW_SC NW_FS NW_X NW_Y NW_DW NW_DH _ <<< "$(grep -m1 '^NEWIMGW ' "$NI_F" 2>/dev/null)"
    read -r _ NI_OPEN NI_RES NI_W NI_H _ <<< "$(grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null)"
}
nw_s() { echo "window ${NW_W}x$NW_H want $NW_WANT scale $NW_SC fs $NW_FS dialog @$NW_X,$NW_Y ${NW_DW}x$NW_DH (open $NI_OPEN ${NI_W}x$NI_H)"; }
nw_inside() { (( NW_X >= 0 && NW_Y >= 0 && NW_X + NW_DW <= NW_W && NW_Y + NW_DH <= NW_H )); }
nw_xwin() { # the X window's real size -> XW XH (DRAW keeps a minimum: a smaller request stops there)
    read -r _ _ XW XH _ <<< "$(driver_window_bounds "$DRAW_WID")"
    XW=${XW:-0}; XH=${XH:-0}
}
nw_wait_window() { # wait for screen 0 to follow the X window (deferred snap + a frame)
    local t
    for t in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16; do
        hover 5 5; wait_for 0.25 "frame"; hover 6 6; wait_for 0.25 "frame"; nw_read; nw_xwin
        (( XW > 0 && NW_W >= XW - 2 && NW_W <= XW + 2 && NW_H >= XH - 2 && NW_H <= XH + 2 )) && return 0
    done
    return 1
}

# --- open ---
rm -f "$NI_F"; key ctrl+n; wait_for 1.0 "File > New"
for t in 1 2 3 4 5 6 7 8 9 10 11 12; do nw_read; [[ "$NI_OPEN" == 1 && -n "$NW_W" ]] && break; wait_for 0.5 "dialog dump"; done
O_W=$NW_W; O_H=$NW_H; O_SC=$NW_SC; O_DW=$NW_DW
[[ "$NI_OPEN" == 1 && -n "$NW_W" ]] && nw_inside && (( NW_SC == NW_WANT && NW_FS == NW_SC * 100 )) \
    && pass "opens inside the window at its own scale: $(nw_s)" || fail "open: $(nw_s)"
screenshot "new-image-resize-open"

# --- the window smaller than the dialog ---
# (DRAW holds a minimum window - 1448 x 1032 in the QA cfg - so ask for less and
# take what the window really became; the QA dialog at its own scale is wider)
S_W=$(( O_DW * 3 / 4 )); S_H=$(( O_H * 3 / 4 ))
(( S_W < 400 )) && S_W=400
driver_window_resize "$DRAW_WID" "$S_W" "$S_H"
if nw_wait_window; then
    pass "screen 0 follows the smaller window (no black band): ${NW_W}x$NW_H"
else
    fail "screen 0 did not follow the window (X window ${XW}x$XH): $(nw_s)"
fi
if (( NW_W >= O_DW )); then
    skip "the smallest window (${NW_W}x$NW_H) still holds the dialog at its own scale (${O_DW} wide)"
else
    nw_inside && (( NW_FS < O_SC * 100 )) && pass "the dialog shrinks to fit inside it: $(nw_s)" || fail "small window: $(nw_s)"
fi
screenshot "new-image-resize-small"

# --- grown again (maximize) ---
driver_window_resize "$DRAW_WID" "$O_W" "$O_H"
if nw_wait_window && (( NW_W == O_W && NW_H == O_H )); then
    pass "screen 0 follows the window grown back: ${NW_W}x$NW_H"
else
    fail "screen 0 did not follow the window to ${O_W}x$O_H: $(nw_s)"
fi
nw_inside && (( NW_SC == O_SC && NW_FS == O_SC * 100 && NW_DW == O_DW )) \
    && pass "back at its own scale, not bigger: $(nw_s)" || fail "grown: $(nw_s)"
screenshot "new-image-resize-grown"

# --- the controls still answer ---
read -r _ _ cx cy cw ch <<< "$(grep -m1 '^NEWIMGC TILE3 ' "$NI_F" 2>/dev/null)"
click $(( ${cx:-0} + ${cw:-0} / 2 )) $(( ${cy:-0} + ${ch:-0} / 2 )); wait_for 0.4 "tile 3"; nw_read
[[ "$NI_W $NI_H" == "64 64" ]] && pass "a tile click after the resizes sets the size (64 x 64)" || fail "tile after resize: $(nw_s)"

key Escape; wait_for 0.8 "cancel"; nw_read
[[ "$NI_OPEN" == 0 ]] && pass "Esc closes it" || fail "Esc: $(nw_s)"

info "=== NEW IMAGE fit + resize done ==="
