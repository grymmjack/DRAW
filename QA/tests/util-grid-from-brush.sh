#!/bin/bash
# =============================================================================
# util-grid-from-brush.sh — QA test: Ctrl+Shift+/ Match grid to brush size
# Action 907 (Make Grid Match Brush Size + enable snap + center alignment).
# Phase 6e migrated this from inline KEYBOARD_handle_grid_controls.
# The key and the command palette each do it; the size is read from the dock dump
# (GRID w h). The key was bound to ? (63) and never fired until 2026-12-18 - with Ctrl
# held a symbol key keeps its plain code (47).
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
gb_grid() { # the grid's cell, "W H" (a hover makes DRAW render, so the dump is current)
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    grep -m1 '^GRID ' "$DK_DUMP" | cut -d' ' -f2,3
}

info "=== Match Grid to Brush Size Test ==="
canvas_focus b
wait_for 0.3 "Brush tool ready"
key grave
wait_for 0.1 "Pointer arrow hidden"

# -- Make brush size larger so grid change is visible --
key bracketright
key bracketright
key bracketright
key bracketright
key bracketright
wait_for 0.2 "Brush size 6+"

# -- Enable grid for visibility --
key apostrophe
wait_for 0.3 "Grid on"

# -- Verify via the STATUS BAR "G:NxN" readout, not the canvas: the grid overlay
#    is not visibly rendered over the transparent QA canvas at 100%, so a canvas
#    diff can't see a size change. The status bar shows the live grid size. --
SB_Y=$(( VIEWPORT_H - STATUS_H ))
park_mouse
snap_region 100 "$SB_Y" 260 "$STATUS_H" "grid-default-size"
DEFAULT_GRID="$SNAP_RESULT"
assert_no_crash

# -- The key: Ctrl+Shift+/ --
GB_0=$(gb_grid)
key ctrl+shift+slash
wait_for 0.5 "Ctrl+Shift+/"
GB_KEY=$(gb_grid)
[[ -n "$GB_KEY" && "$GB_KEY" != "$GB_0" && "${GB_KEY% *}" == "${GB_KEY#* }" ]] \
    && pass "Ctrl+Shift+/: the grid is the brush's size ($GB_0 -> $GB_KEY)" || fail "Ctrl+Shift+/: grid $GB_0 -> $GB_KEY"

# -- The command palette, at another brush size --
key bracketright; key bracketright
wait_for 0.2 "a larger brush"
info "Make Grid Match Brush Size (action 907, via command palette)"
key shift+slash
wait_for 0.5 "Command palette open"
type_text "Make Grid Match Brush"
wait_for 0.5 "Filtered"
key Return
wait_for 0.6 "Grid resized to brush size"
park_mouse
snap_region 100 "$SB_Y" 260 "$STATUS_H" "grid-matched"
MATCHED="$SNAP_RESULT"
assert_regions_differ "$DEFAULT_GRID" "$MATCHED" \
    "Make Grid Match Brush Size should change the grid size (status bar G:NxN)"

GB_PAL=$(gb_grid)
[[ -n "$GB_PAL" && "${GB_PAL% *}" -gt "${GB_KEY% *}" ]] && pass "the palette's command: the larger brush's size ($GB_PAL)" || fail "palette: grid $GB_KEY -> $GB_PAL"

# -- Cleanup: disable grid --
key apostrophe
wait_for 0.3 "Grid off"

assert_window_exists
info "=== Match Grid to Brush Test PASSED ==="
