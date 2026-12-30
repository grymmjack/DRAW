#!/bin/bash
# QA/tests/tool-line.sh
# Test: Line Tool
# Tests line drawing via drag, visibility, and undo restoration.

# --- Setup: focus canvas and switch to line tool ---
canvas_focus l
wait_for 0.3 "Line tool ready"

# --- Increase brush size for visibility ---
key bracketright
key bracketright
key bracketright
wait_for 0.2 "Brush size increased"

# --- Hide pointer arrow ---
key grave
wait_for 0.1 "Pointer arrow hidden"

# --- Snap canvas center BEFORE line ---
park_mouse
snap_region $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 60 )) 160 120 "line-before"
BEFORE="$SNAP_RESULT"
assert_no_crash

# --- Draw line via drag ---
drag $(( CANVAS_CX - 25 )) $(( CANVAS_CY - 15 )) $(( CANVAS_CX + 25 )) $(( CANVAS_CY + 15 ))
wait_for 0.5 "Line drawn"
assert_no_crash

# --- Snap canvas center AFTER line ---
park_mouse
snap_region $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 60 )) 160 120 "line-after"
AFTER="$SNAP_RESULT"
assert_regions_differ "$BEFORE" "$AFTER" "Line should be visible on canvas"

# --- Undo line ---
key ctrl+z
wait_for 0.5 "Undo line"
assert_no_crash

# --- Snap canvas center AFTER undo ---
park_mouse
snap_region $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 60 )) 160 120 "line-undo"
UNDO="$SNAP_RESULT"
assert_regions_differ "$AFTER" "$UNDO" "Undo should change canvas from line state"

# --- Shift while dragging: level, or upright (it did nothing until 2026-12-29) ---
key bracketleft; key bracketleft; key bracketleft; wait_for 0.2 "1 px"
X=$(( CANVAS_CX - 40 )); Y=$(( CANVAS_CY - 30 ))
low() { park_mouse; snap_region $(( X - 4 )) $(( Y + 5 )) 70 12 "$1"; }      # below a level line
side() { park_mouse; snap_region $(( X + 5 )) $(( Y - 4 )) 12 60 "$1"; }     # right of an upright one
on() { park_mouse; snap_region $(( X - 4 )) $(( Y - 4 )) 60 60 "$1"; }
low "level-before"; LOW="$SNAP_RESULT"; on "level-empty"; ON="$SNAP_RESULT"
shift_drag $X $Y $(( X + 50 )) $(( Y + 12 )); wait_for 0.4 "a level line"
low "level-after"; assert_regions_same "$LOW" "$SNAP_RESULT" "Shift + drag to the right: level, nothing below it"
on "level-line"; assert_regions_differ "$ON" "$SNAP_RESULT" "... and there is a line"
key ctrl+z; wait_for 0.4 "undone"
side "upright-before"; SIDE="$SNAP_RESULT"; on "upright-empty"; ON="$SNAP_RESULT"
shift_drag $X $Y $(( X + 12 )) $(( Y + 50 )); wait_for 0.4 "an upright line"
side "upright-after"; assert_regions_same "$SIDE" "$SNAP_RESULT" "Shift + drag down: upright, nothing beside it"
on "upright-line"; assert_regions_differ "$ON" "$SNAP_RESULT" "... and there is a line"

assert_window_exists
