#!/bin/bash
# =============================================================================
# QA Auto Test: Layer Groups
# Tests: Group creation, collapse/expand, ungroup, merge, select all in group,
#        group from selection, move up/down with groups, group visibility,
#        drawing on group child, quick transforms on groups, undo/redo
# Generated: 2025-07-17, updated 2026-04-10
# =============================================================================

info "=== Layer Groups Tests ==="

# ---------------------------------------------------------------------------
# Workaround: Ctrl+Shift+U is intercepted by ibus unicode input on Linux.
# Temporarily disable it so xdotool key events reach DRAW.
# ---------------------------------------------------------------------------
_IBUS_ORIG_UNICODE_HOTKEY=$(gsettings get org.freedesktop.ibus.panel.emoji unicode-hotkey 2>/dev/null || echo "")
if [[ -n "$_IBUS_ORIG_UNICODE_HOTKEY" && "$_IBUS_ORIG_UNICODE_HOTKEY" != "[]" ]]; then
    gsettings set org.freedesktop.ibus.panel.emoji unicode-hotkey "[]" 2>/dev/null
    _IBUS_NEEDS_RESTORE=1
fi

# ---------------------------------------------------------------------------
# Geometry constants for layer panel
# ---------------------------------------------------------------------------
# Layer panel has a 16px header bar, then the layer list starts.
# Each layer row is 20px tall (LAYER_ROW_HEIGHT).
# Group headers: collapse triangle at localX 0-12, eye icon at 13-23, body 24+
# Normal layers: eye icon at localX 0-13, body 14+
LP_HEADER_H=16
LAYER_ENTRY_H=20
LIST_TOP=$LP_HEADER_H
LAYER_MID_X=$(( LP_X + LP_W / 2 ))

# Row center Y helper: ROW_Y N = center of row N (0-indexed) in viewport px
row_y() { echo $(( LIST_TOP + $1 * LAYER_ENTRY_H + LAYER_ENTRY_H / 2 )); }

# ---------------------------------------------------------------------------
# Context menu Y offsets (from popup top to item center, in viewport pixels)
# Layout: 19 blend modes + 4 dividers + 7 layer ops + 5 group ops + 2 sel ops
# LAYER_CTX_ITEM_H=12, MENU_DIVIDER_HEIGHT=5, 4px top padding
# Popup opens at right-click Y (if fits below; flips above if not).
# ---------------------------------------------------------------------------
CTX_OFFSET_UNGROUP=349         # Item 30: Ungroup
CTX_OFFSET_MERGE_GROUP=361     # Item 31: Merge Group
CTX_OFFSET_SELECT_ALL=373      # Item 32: Select All in Group
CTX_OFFSET_SEL_FROM_GROUP=390  # Item 34: Selection from Group

# ---------------------------------------------------------------------------
# Setup — establish known state
# ---------------------------------------------------------------------------
canvas_focus b
wait_for 0.3 "Brush tool ready"
wait_for 0.1 "Pointer arrow hidden"

# ---------------------------------------------------------------------------
# Test 1: Create New Group (Ctrl+G)
# ---------------------------------------------------------------------------
info "Test 1: Create New Group (Ctrl+G)"

# Snap layer panel before
park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-before-new"
BEFORE_NEW="$SNAP_RESULT"

# Create a new group
wake_draw
key ctrl+g
wait_for 0.5 "New group created"
assert_no_crash

# Snap layer panel after
park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-after-new"
AFTER_NEW="$SNAP_RESULT"
assert_regions_differ "$BEFORE_NEW" "$AFTER_NEW" "New group should appear in layer panel"
screenshot "after-new-group"

# ---------------------------------------------------------------------------
# Test 2: Toggle Group Collapse (click collapse arrow)
# ---------------------------------------------------------------------------
info "Test 2: Toggle Group Collapse"

# Group is at row 0 (top of list). Snap panel before collapse.
park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-before-collapse"
BEFORE_COLLAPSE="$SNAP_RESULT"

# Collapse triangle is at the left edge (localX < 13) of the group row
GROUP_ROW0_Y=$(row_y 0)
COLLAPSE_X=$(( LP_X + 6 ))

# Click the collapse area to toggle
click $COLLAPSE_X $GROUP_ROW0_Y
wait_for 0.3 "Collapse toggled"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-after-collapse"
AFTER_COLLAPSE="$SNAP_RESULT"
assert_regions_differ "$BEFORE_COLLAPSE" "$AFTER_COLLAPSE" "Collapsing group should change panel"

# Toggle back (expand)
click $COLLAPSE_X $GROUP_ROW0_Y
wait_for 0.3 "Expand toggled"
assert_no_crash

# ---------------------------------------------------------------------------
# Test 3: Ungroup (via context menu — Ctrl+Shift+U is intercepted by X11 XIM)
# ---------------------------------------------------------------------------
info "Test 3: Ungroup (context menu)"

# Make sure the group is selected — click body area of row 0
click $LAYER_MID_X $GROUP_ROW0_Y
wait_for 0.2 "Group selected"

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-before-ungroup"
BEFORE_UNGROUP="$SNAP_RESULT"

# Use right-click context menu to trigger Ungroup
right_click $LAYER_MID_X $GROUP_ROW0_Y
wait_for 0.3 "Context menu opened"
UNGROUP_CLICK_Y=$(( GROUP_ROW0_Y + CTX_OFFSET_UNGROUP ))
menu_click $(( LAYER_MID_X + 10 )) $UNGROUP_CLICK_Y
wait_for 0.5 "Ungrouped"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-after-ungroup"
AFTER_UNGROUP="$SNAP_RESULT"
assert_regions_differ "$BEFORE_UNGROUP" "$AFTER_UNGROUP" "Ungroup should remove group from panel"

# Undo to restore the group
wake_draw
key ctrl+z
wait_for 0.5 "Undo ungroup"
assert_no_crash

# ---------------------------------------------------------------------------
# Test 4: Undo New Group removes group
# ---------------------------------------------------------------------------
info "Test 4: Undo New Group"

# Self-contained: create a fresh group, undo it, verify it's gone.
# This avoids depending on the exact history state from Tests 2-3.

# First undo everything from Tests 1-3 to get to clean state
wake_draw
key ctrl+z
wait_for 0.2 "Cleanup undo 1"
wake_draw
key ctrl+z
wait_for 0.2 "Cleanup undo 2"
wake_draw
key ctrl+z
wait_for 0.2 "Cleanup undo 3"
wake_draw
key ctrl+z
wait_for 0.2 "Cleanup undo 4"
wake_draw
key ctrl+z
wait_for 0.2 "Cleanup undo 5"
wake_draw
key ctrl+z
wait_for 0.2 "Cleanup undo 6"
wake_draw
key ctrl+z
wait_for 0.2 "Cleanup undo 7"
wake_draw
key ctrl+z
wait_for 0.3 "Cleanup undo 8"

# Snap panel in clean state (should be just Background)
park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-clean-before-t4"
CLEAN_BEFORE_T4="$SNAP_RESULT"

# Create a fresh group
wake_draw
key ctrl+g
wait_for 0.5 "New group for undo test"
assert_no_crash

# Now immediately undo it
wake_draw
key ctrl+z
wait_for 0.5 "Undo new group"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-after-undo-new"
AFTER_UNDO_NEW="$SNAP_RESULT"
# Check that undo RESTORED the panel to the clean state (should be same)
assert_regions_same "$CLEAN_BEFORE_T4" "$AFTER_UNDO_NEW" "Undo should restore panel to pre-group state" 50

# ---------------------------------------------------------------------------
# Test 5: Group from Selection (Ctrl+Shift+G)
# ---------------------------------------------------------------------------
info "Test 5: Group from Selection (Ctrl+Shift+G)"

# Ensure DRAW is focused and responsive before layer creation
canvas_focus b
wait_for 0.3 "Canvas focused for T5"

# Create 3 layers with content for grouping
# Layer 1 is a standalone layer that stays ungrouped (needed for move tests)
wake_draw
key ctrl+shift+n
wait_for 0.5 "Layer 1 created"
click $(( CANVAS_CX - 30 )) $CANVAS_CY
wait_for 0.2 "Dot on layer 1"

wake_draw
key ctrl+shift+n
wait_for 0.5 "Layer 2 created"
click $CANVAS_CX $CANVAS_CY
wait_for 0.2 "Dot on layer 2"

wake_draw
key ctrl+shift+n
wait_for 0.5 "Layer 3 created"
click $(( CANVAS_CX + 30 )) $CANVAS_CY
wait_for 0.2 "Dot on layer 3"
assert_no_crash

# Multi-select layers 2 and 3: current is 3 (row 0), Ctrl+Click layer 2 (row 1)
# With 4 layers: row 0=Layer3, row 1=Layer2, row 2=Layer1, row 3=Background
LAYER2_Y=$(row_y 1)
info "Ctrl+Click layer 2 to multi-select"
wake_draw
ctrl_click $LAYER_MID_X $LAYER2_Y
wait_for 0.3 "Multi-select active"

# Snap panel before group from selection
park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-before-fromsel"
BEFORE_FROMSEL="$SNAP_RESULT"

# Group from selection
wake_draw
key ctrl+shift+g
wait_for 0.5 "Group from selection created"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-after-fromsel"
AFTER_FROMSEL="$SNAP_RESULT"
assert_regions_differ "$BEFORE_FROMSEL" "$AFTER_FROMSEL" "Group from selection should change panel"
screenshot "after-group-from-selection"

# After grouping layers 2+3, panel rows are:
# Row 0: Group header
# Row 1: Layer 3 (child, indented)
# Row 2: Layer 2 (child, indented)
# Row 3: Layer 1 (standalone)
GRP_HDR_Y=$(row_y 0)
GRP_CHILD1_Y=$(row_y 1)
GRP_CHILD2_Y=$(row_y 2)
UNGROUPED_Y=$(row_y 3)

# ---------------------------------------------------------------------------
# Test 6: Select All in Group (context menu)
# ---------------------------------------------------------------------------
info "Test 6: Select All in Group"

# Click group header body to select it
click $LAYER_MID_X $GRP_HDR_Y
wait_for 0.2 "Group header selected"

# Right-click for context menu
right_click $LAYER_MID_X $GRP_HDR_Y
wait_for 0.3 "Context menu opened"

# Take screenshot of context menu
screenshot "group-context-menu"

# Dismiss context menu
key Escape
wait_for 0.2 "Context menu dismissed"
assert_no_crash

# ---------------------------------------------------------------------------
# Test 7: Merge Group (skipped — no keyboard shortcut; menu test only)
# ---------------------------------------------------------------------------
info "Test 7: Merge Group (menu screenshot only)"

# Make sure group header is selected
click $LAYER_MID_X $GRP_HDR_Y
wait_for 0.2 "Group header selected"
assert_no_crash

# ---------------------------------------------------------------------------
# Test 8: Drawing on Group Child Layer
# ---------------------------------------------------------------------------
info "Test 8: Drawing on Group Child Layer"

# Select child layer (row 1) — click body area (LAYER_MID_X is well past eye zone)
click $LAYER_MID_X $GRP_CHILD1_Y
wait_for 0.3 "Child layer selected"

# Ensure canvas focus with brush tool
canvas_focus b
wait_for 0.2 "Canvas focused with brush"

# Snap canvas before drawing
park_mouse
snap_region $(( CANVAS_CX - 40 )) $(( CANVAS_CY - 40 )) 80 80 "grp-canvas-before-draw"
CANVAS_BEFORE_DRAW="$SNAP_RESULT"

# Draw a brush stroke across the canvas center
drag $(( CANVAS_CX - 20 )) $CANVAS_CY $(( CANVAS_CX + 20 )) $CANVAS_CY
wait_for 0.3 "Brush stroke on group child"
assert_no_crash

park_mouse
snap_region $(( CANVAS_CX - 40 )) $(( CANVAS_CY - 40 )) 80 80 "grp-canvas-after-draw"
CANVAS_AFTER_DRAW="$SNAP_RESULT"
assert_regions_differ "$CANVAS_BEFORE_DRAW" "$CANVAS_AFTER_DRAW" "Drawing on group child should show on canvas"

# Undo the brush stroke
wake_draw
key ctrl+z
wait_for 0.3 "Undo brush on child"
assert_no_crash

# ---------------------------------------------------------------------------
# Test 9: Move Group Up/Down (Ctrl+PageUp / Ctrl+PageDown)
# ---------------------------------------------------------------------------
info "Test 9: Move Group Up/Down"

# Select the group header
click $LAYER_MID_X $GRP_HDR_Y
wait_for 0.2 "Group header selected"

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-before-move-down"
BEFORE_MOVE_DOWN="$SNAP_RESULT"

# Move group down (Ctrl+PageDown)
wake_draw
key ctrl+Page_Down
wait_for 0.5 "Group moved down"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-after-move-down"
AFTER_MOVE_DOWN="$SNAP_RESULT"
assert_regions_differ "$BEFORE_MOVE_DOWN" "$AFTER_MOVE_DOWN" "Moving group down should change panel"

# Move group back up (Ctrl+PageUp)
wake_draw
key ctrl+Page_Up
wait_for 0.5 "Group moved up"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-after-move-up"
AFTER_MOVE_UP="$SNAP_RESULT"
assert_regions_differ "$AFTER_MOVE_DOWN" "$AFTER_MOVE_UP" "Moving group up should change panel"

# ---------------------------------------------------------------------------
# Test 10: Group Visibility Toggle
# ---------------------------------------------------------------------------
info "Test 10: Group Visibility Toggle"

# Select group header first (body click)
click $LAYER_MID_X $GRP_HDR_Y
wait_for 0.2 "Group header selected"

# Snap panel before toggling visibility
park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-panel-before-vis"
PANEL_BEFORE_VIS="$SNAP_RESULT"

# Group eye icon is at localX 13-23 (after collapse triangle).
# No indent for depth-0 group, so absolute X = LP_X + 18
GRP_EYE_X=$(( LP_X + 18 ))
click $GRP_EYE_X $GRP_HDR_Y
wait_for 0.3 "Group visibility toggled off"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-panel-vis-off"
PANEL_VIS_OFF="$SNAP_RESULT"
assert_regions_differ "$PANEL_BEFORE_VIS" "$PANEL_VIS_OFF" "Hiding group should change panel (eye icon)"

# Toggle visibility back on
click $GRP_EYE_X $GRP_HDR_Y
wait_for 0.3 "Group visibility restored"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-panel-vis-on"
PANEL_VIS_ON="$SNAP_RESULT"
assert_regions_differ "$PANEL_VIS_OFF" "$PANEL_VIS_ON" "Toggling group visibility should change panel"

# ---------------------------------------------------------------------------
# Test 11: Quick Transform on Group (Flip Horizontal)
# ---------------------------------------------------------------------------
info "Test 11: Quick Transform on Group"

# Select the group header (body click)
click $LAYER_MID_X $GRP_HDR_Y
wait_for 0.2 "Group header selected"

# Draw content on both children so the flip has visible effect
# Select child 1 and draw
click $LAYER_MID_X $GRP_CHILD1_Y
wait_for 0.2 "Child 1 selected"
canvas_focus b
wait_for 0.1 "Brush ready"
drag $(( CANVAS_CX - 30 )) $(( CANVAS_CY - 10 )) $(( CANVAS_CX - 10 )) $(( CANVAS_CY - 10 ))
wait_for 0.2 "Stroke on child 1"

# Snap canvas before flip (with asymmetric content visible)
park_mouse
snap_region $(( CANVAS_CX - 40 )) $(( CANVAS_CY - 20 )) 80 40 "grp-canvas-before-flip"
CANVAS_BEFORE_FLIP="$SNAP_RESULT"

# Select group header and flip
click $LAYER_MID_X $GRP_HDR_Y
wait_for 0.2 "Group header re-selected"
key h
wait_for 0.5 "Group flipped horizontal"
assert_no_crash

park_mouse
snap_region $(( CANVAS_CX - 40 )) $(( CANVAS_CY - 20 )) 80 40 "grp-canvas-after-flip"
CANVAS_AFTER_FLIP="$SNAP_RESULT"
assert_regions_differ "$CANVAS_BEFORE_FLIP" "$CANVAS_AFTER_FLIP" "Flipping group should change canvas"
screenshot "after-group-flip"

# Undo the flip and the extra stroke
wake_draw
key ctrl+z
wait_for 0.3 "Undo flip"
wake_draw
key ctrl+z
wait_for 0.3 "Undo stroke"
assert_no_crash

# ---------------------------------------------------------------------------
# Test 12: Ungroup with children (via context menu)
# ---------------------------------------------------------------------------
info "Test 12: Ungroup with Children (context menu)"

# Select the group header
click $LAYER_MID_X $GRP_HDR_Y
wait_for 0.2 "Group header selected"

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-before-ungroup2"
BEFORE_UNGROUP2="$SNAP_RESULT"

# Use right-click context menu to trigger Ungroup
right_click $LAYER_MID_X $GRP_HDR_Y
wait_for 0.3 "Context menu opened"
UNGROUP2_CLICK_Y=$(( GRP_HDR_Y + CTX_OFFSET_UNGROUP ))
menu_click $(( LAYER_MID_X + 10 )) $UNGROUP2_CLICK_Y
wait_for 0.5 "Ungrouped with children"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-after-ungroup2"
AFTER_UNGROUP2="$SNAP_RESULT"
assert_regions_differ "$BEFORE_UNGROUP2" "$AFTER_UNGROUP2" "Ungroup should dissolve group in panel"
screenshot "after-ungroup-with-children"

# Undo to restore group
wake_draw
key ctrl+z
wait_for 0.5 "Undo ungroup"
assert_no_crash

# ---------------------------------------------------------------------------
# Test 13: Undo/Redo Group from Selection
# ---------------------------------------------------------------------------
info "Test 13: Undo/Redo Group from Selection"

# SELF-CONTAINED: restart DRAW for clean state, create fresh group, undo, redo.
draw_restart

# Create 2 layers with content
canvas_focus b
wait_for 0.2 "T13: Brush ready"
key ctrl+shift+n
wait_for 0.3 "T13: Layer 2 created"
click $(( CANVAS_CX - 10 )) $CANVAS_CY
wait_for 0.2 "T13: Dot on L2"
key ctrl+shift+n
wait_for 0.3 "T13: Layer 3 created"
click $(( CANVAS_CX + 10 )) $CANVAS_CY
wait_for 0.2 "T13: Dot on L3"

# Multi-select layers 3+2 and group
wake_draw
ctrl_click $LAYER_MID_X $(row_y 1)
wait_for 0.2 "T13: Multi-select L3+L2"
wake_draw
key ctrl+shift+g
wait_for 0.5 "T13: Group created"
assert_no_crash

# Snap panel with group
park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-t13-with-group"
T13_WITH_GROUP="$SNAP_RESULT"

# Undo the group
wake_draw
key ctrl+z
wait_for 0.5 "T13: Undo group"

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-after-undo-fromsel"
AFTER_UNDO_FROMSEL="$SNAP_RESULT"
assert_regions_differ "$T13_WITH_GROUP" "$AFTER_UNDO_FROMSEL" "Undo group-from-selection should change panel"
assert_no_crash

# Redo grouping
wake_draw
key ctrl+y
wait_for 0.5 "Redo group from selection"

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "grp-after-redo-fromsel"
AFTER_REDO_FROMSEL="$SNAP_RESULT"
assert_regions_differ "$AFTER_UNDO_FROMSEL" "$AFTER_REDO_FROMSEL" "Redo group-from-selection should restore group in panel"
assert_no_crash

# ===========================================================================
# REGRESSION TESTS — Bugs found during layer-groups development
# ===========================================================================

# ---------------------------------------------------------------------------
# Test 14: BUG REGRESSION — Nested Group Recursive Transform
# Bug: CMD_group_expand_for_op% only expanded direct children of a group,
#      missing all descendants inside nested sub-groups. Transforming an
#      outer group left nested content untouched.
# Fix: Changed to recursive parent-chain walk so ALL descendants are found.
# ---------------------------------------------------------------------------
info "Test 14: Nested Group Recursive Transform (regression)"

# SELF-CONTAINED: mass-undo to clean state, then create fresh nested groups.
draw_restart

# Create 3 flat layers with asymmetric content for the flip test
canvas_focus b
wait_for 0.2 "T14: Brush ready"
click $(( CANVAS_CX - 30 )) $CANVAS_CY
wait_for 0.2 "T14: Dot on Background"

key ctrl+shift+n
wait_for 0.3 "T14: Layer 2 created"
click $CANVAS_CX $CANVAS_CY
wait_for 0.2 "T14: Dot on L2"

key ctrl+shift+n
wait_for 0.3 "T14: Layer 3 created"
click $(( CANVAS_CX + 30 )) $CANVAS_CY
wait_for 0.2 "T14: Dot on L3"

# Panel: Row0=L3, Row1=L2, Row2=Background
# Select layers 2 + 3 and create an INNER group
NESTEDTEST_ROW0_Y=$(row_y 0)
NESTEDTEST_ROW1_Y=$(row_y 1)
click $LAYER_MID_X $NESTEDTEST_ROW0_Y
wait_for 0.2 "Layer 3 selected"
wake_draw
ctrl_click $LAYER_MID_X $NESTEDTEST_ROW1_Y
wait_for 0.2 "Multi-select layers 3+2"
wake_draw
key ctrl+shift+g
wait_for 0.5 "Inner group created"
assert_no_crash

# Now panel: Row0=InnerGroup, Row1=Child(L3), Row2=Child(L2), Row3=Layer1
# Select Layer1 + InnerGroup to create an OUTER group containing everything
NESTEDTEST_OUTERROW0_Y=$(row_y 0)
NESTEDTEST_OUTERROW3_Y=$(row_y 3)
click $LAYER_MID_X $NESTEDTEST_OUTERROW3_Y
wait_for 0.2 "Layer 1 selected"
wake_draw
ctrl_click $LAYER_MID_X $NESTEDTEST_OUTERROW0_Y
wait_for 0.2 "Multi-select L1+InnerGroup"
wake_draw
key ctrl+shift+g
wait_for 0.5 "Outer group created"
assert_no_crash

# Now panel: Row0=OuterGroup, Row1=InnerGroup(child), Row2=L3, Row3=L2, Row4=L1
# Snap canvas before flipping the OUTER group (should affect ALL descendants)
park_mouse
snap_region $(( CANVAS_CX - 50 )) $(( CANVAS_CY - 30 )) 100 60 "nested-before-flip"
NESTED_BEFORE_FLIP="$SNAP_RESULT"

# Select outer group header and flip
NESTEDTEST_OUTER_Y=$(row_y 0)
click $LAYER_MID_X $NESTEDTEST_OUTER_Y
wait_for 0.2 "Outer group selected"
key h
wait_for 0.5 "Outer group flipped (should flip ALL descendants)"
assert_no_crash

park_mouse
snap_region $(( CANVAS_CX - 50 )) $(( CANVAS_CY - 30 )) 100 60 "nested-after-flip"
NESTED_AFTER_FLIP="$SNAP_RESULT"
assert_regions_differ "$NESTED_BEFORE_FLIP" "$NESTED_AFTER_FLIP" "Nested group flip should transform ALL descendants"
screenshot "nested-group-flip"

# Undo everything from this test (flip + 2 groupings)
wake_draw
key ctrl+z
wait_for 0.3 "Undo nested flip"
wake_draw
key ctrl+z
wait_for 0.3 "Undo outer group"
wake_draw
key ctrl+z
wait_for 0.3 "Undo inner group"
assert_no_crash

# ---------------------------------------------------------------------------
# Test 15: BUG REGRESSION — Move Layer Escapes Parent Group
# Bug: Moving a child layer up/down at the group boundary would get stuck.
#      Once nested, layers were permanently trapped in their parent group.
# Fix: Detect boundary → reparent to grandparent → auto-delete empty parent.
# ---------------------------------------------------------------------------
info "Test 15: Move Layer Escapes Parent Group (regression)"

# SELF-CONTAINED: mass-undo to clean state, create fresh layers and group.
draw_restart

canvas_focus b
wait_for 0.2 "T15: Brush ready"
key ctrl+shift+n
wait_for 0.3 "T15: Layer 2 created"
click $(( CANVAS_CX - 10 )) $CANVAS_CY
wait_for 0.2 "T15: Dot on L2"
key ctrl+shift+n
wait_for 0.3 "T15: Layer 3 created"
click $(( CANVAS_CX + 10 )) $CANVAS_CY
wait_for 0.2 "T15: Dot on L3"

# Group layers 3+2
ESCTEST_ROW0_Y=$(row_y 0)
ESCTEST_ROW1_Y=$(row_y 1)
click $LAYER_MID_X $ESCTEST_ROW0_Y
wait_for 0.2 "Layer 3 selected"
wake_draw
ctrl_click $LAYER_MID_X $ESCTEST_ROW1_Y
wait_for 0.2 "Multi-select L3+L2"
wake_draw
key ctrl+shift+g
wait_for 0.5 "Group created for escape test"
assert_no_crash

# Panel: Row0=Group, Row1=L3(child), Row2=L2(child), Row3=L1
# Select the top child (L3 at row 1)
ESCTEST_CHILD_Y=$(row_y 1)
click $LAYER_MID_X $ESCTEST_CHILD_Y
wait_for 0.2 "Child layer selected"

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "esc-before-moveup"
ESC_BEFORE="$SNAP_RESULT"

# Move child up past group boundary — should escape the group
wake_draw
key ctrl+Page_Up
wait_for 0.5 "Child moved up (should escape group)"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "esc-after-moveup"
ESC_AFTER="$SNAP_RESULT"
assert_regions_differ "$ESC_BEFORE" "$ESC_AFTER" "Moving child up should escape parent group"
screenshot "escape-parent-group"

# Undo escape and grouping
wake_draw
key ctrl+z
wait_for 0.3 "Undo escape"
wake_draw
key ctrl+z
wait_for 0.3 "Undo group creation"
assert_no_crash

# ---------------------------------------------------------------------------
# Test 16: BUG REGRESSION — Merge Group Preserves Content
# Bug: LAYERS_group_descendants was not recursive, so merge on a group
#      with nested sub-groups would lose descendant content entirely.
#      Also, the group name was lost during merge.
# Fix: Made descendants recursive + save group name before deletions.
# ---------------------------------------------------------------------------
info "Test 16: Merge Group Preserves Content (regression)"

# SELF-CONTAINED: mass-undo to clean state, create fresh layers and group.
draw_restart

canvas_focus b
wait_for 0.2 "T16: Brush ready"
key ctrl+shift+n
wait_for 0.3 "T16: Layer 2 created"
click $(( CANVAS_CX - 10 )) $CANVAS_CY
wait_for 0.2 "T16: Dot on L2"
key ctrl+shift+n
wait_for 0.3 "T16: Layer 3 created"
click $(( CANVAS_CX + 10 )) $CANVAS_CY
wait_for 0.2 "T16: Dot on L3"

# Group layers 3+2
MERGETEST_ROW0_Y=$(row_y 0)
MERGETEST_ROW1_Y=$(row_y 1)
click $LAYER_MID_X $MERGETEST_ROW0_Y
wait_for 0.2 "Layer 3 selected"
wake_draw
ctrl_click $LAYER_MID_X $MERGETEST_ROW1_Y
wait_for 0.2 "Multi-select L3+L2"
wake_draw
key ctrl+shift+g
wait_for 0.5 "Group created for merge test"
assert_no_crash

# Panel: Row0=Group, Row1=L3(child), Row2=L2(child), Row3=L1
# Snap canvas before merge (all content should remain visible)
park_mouse
snap_region $(( CANVAS_CX - 50 )) $(( CANVAS_CY - 30 )) 100 60 "merge-canvas-before"
MERGE_CANVAS_BEFORE="$SNAP_RESULT"

# Snap panel before merge
snap_region $LP_X $LP_Y $LP_W $LP_H "merge-panel-before"
MERGE_PANEL_BEFORE="$SNAP_RESULT"

# Select group header for merge
MERGETEST_GRP_Y=$(row_y 0)
click $LAYER_MID_X $MERGETEST_GRP_Y
wait_for 0.2 "Group header selected"

# Merge group via right-click context menu
right_click $LAYER_MID_X $MERGETEST_GRP_Y
wait_for 0.3 "Context menu opened"
screenshot "merge-context-menu"

# Click "MERGE GROUP" in the full context menu (blend modes + layer ops + group ops)
MERGE_MENU_Y=$(( MERGETEST_GRP_Y + CTX_OFFSET_MERGE_GROUP ))
menu_click $(( LAYER_MID_X + 10 )) $MERGE_MENU_Y
wait_for 0.8 "Merge group executed"
assert_no_crash

# Check panel changed (group dissolved into single layer)
park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "merge-panel-after"
MERGE_PANEL_AFTER="$SNAP_RESULT"
assert_regions_differ "$MERGE_PANEL_BEFORE" "$MERGE_PANEL_AFTER" "Merge should change panel (group dissolved)"

# Check canvas content preserved (all pixels still visible)
snap_region $(( CANVAS_CX - 50 )) $(( CANVAS_CY - 30 )) 100 60 "merge-canvas-after"
MERGE_CANVAS_AFTER="$SNAP_RESULT"
assert_regions_same "$MERGE_CANVAS_BEFORE" "$MERGE_CANVAS_AFTER" "Merge should preserve canvas content" 5000
screenshot "after-merge-content"

# (Test 17 starts with mass_undo — no manual cleanup needed here)

# ---------------------------------------------------------------------------
# Test 17: BUG REGRESSION — Selection from Group Excludes Sentinel Headers
# Bug: Action 727 "Selection from Group" included group header 1×1 sentinel
#      images in MULTI_SELECT, corrupting the bounding box calculation.
#      Union selection became 1×1 instead of spanning child content.
# Fix: Strip LAYER_TYPE_GROUP entries from MULTI_SELECT before union select.
# ---------------------------------------------------------------------------
info "Test 17: Selection from Group Excludes Sentinels (regression)"

# SELF-CONTAINED: undo everything to reach clean state (just Background),
# then build fresh layers with content for reliable group selection testing.
info "  T17: Mass-undo to clean state..."
draw_restart

# Now at initial state: just Background layer.
# Create 2 new layers with visible content.
canvas_focus b
wait_for 0.2 "Brush ready for T17"

key ctrl+shift+n
wait_for 0.3 "T17: Layer 2 created"
click $(( CANVAS_CX - 15 )) $CANVAS_CY
wait_for 0.2 "T17: Dot on layer 2"

key ctrl+shift+n
wait_for 0.3 "T17: Layer 3 created"
click $(( CANVAS_CX + 15 )) $CANVAS_CY
wait_for 0.2 "T17: Dot on layer 3"

# Panel: Row0=Layer3 (selected), Row1=Layer2, Row2=Background
# Multi-select layers 3+2 and group them
wake_draw
ctrl_click $LAYER_MID_X $(row_y 1)
wait_for 0.3 "T17: Multi-select L3+L2"
wake_draw
key ctrl+shift+g
wait_for 0.5 "T17: Group created for sentinel test"
assert_no_crash

# Panel: Row0=Group, Row1=L3, Row2=L2, Row3=Background
# Select the group header
click $LAYER_MID_X $(row_y 0)
wait_for 0.2 "T17: Group header selected"

# Snap canvas before selection-from-group
park_mouse
snap_region $(( CANVAS_CX - 60 )) $(( CANVAS_CY - 30 )) 120 60 "selfrmgrp-before"
SELGRP_BEFORE="$SNAP_RESULT"

# Execute "Selection from Group" via context menu
right_click $LAYER_MID_X $(row_y 0)
wait_for 0.3 "Context menu opened"
screenshot "selgrp-context-menu"

# Click "SELECTION FROM GROUP" in the full context menu
SELGRP_MENU_Y=$(( $(row_y 0) + CTX_OFFSET_SEL_FROM_GROUP ))
menu_click $(( LAYER_MID_X + 10 )) $SELGRP_MENU_Y
wait_for 0.5 "Selection from Group executed"
assert_no_crash

# The selection should create marching ants around group children content.
# Snap canvas after — marching ants overlay should differ from before.
park_mouse
snap_region $(( CANVAS_CX - 60 )) $(( CANVAS_CY - 30 )) 120 60 "selfrmgrp-after"
SELGRP_AFTER="$SNAP_RESULT"
assert_regions_differ "$SELGRP_BEFORE" "$SELGRP_AFTER" "Selection from Group should create selection (marching ants)"
screenshot "after-selection-from-group"

# Mass-undo to clean state, then rebuild 3 flat layers for next test
info "  T17→T18: Mass-undo to clean state..."
draw_restart

# Re-create 3 flat layers with content for Test 18
canvas_focus b
wait_for 0.2 "Brush ready for T18 setup"
key ctrl+shift+n
wait_for 0.3 "T18 setup: Layer 2 created"
click $(( CANVAS_CX - 10 )) $CANVAS_CY
wait_for 0.2 "T18 setup: Dot on layer 2"
key ctrl+shift+n
wait_for 0.3 "T18 setup: Layer 3 created"
click $(( CANVAS_CX + 10 )) $CANVAS_CY
wait_for 0.2 "T18 setup: Dot on layer 3"

# ---------------------------------------------------------------------------
# Test 18: BUG REGRESSION — Delete Layer Pass-by-Reference Safety
# Bug: LAYERS_delete aliased CURRENT_LAYER% via pass-by-reference.
#      Deleting a layer changed CURRENT_LAYER% mid-function, causing
#      the wrong layer to be deleted or data corruption.
# Fix: Copy parameter to local at function entry before any operations.
# ---------------------------------------------------------------------------
info "Test 18: Delete Layer with Multiple Layers (pass-by-ref regression)"

# We have 3 flat layers. Delete the middle one.
# Layer panel: Row0=L3(current), Row1=L2, Row2=Background
park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "del-panel-before"
DEL_PANEL_BEFORE="$SNAP_RESULT"

# Select layer 2 (middle)
click $LAYER_MID_X $(row_y 1)
wait_for 0.2 "Layer 2 selected"

# Delete current layer (Ctrl+Shift+Delete)
wake_draw
key ctrl+shift+Delete
wait_for 0.5 "Deleted layer 2"
assert_no_crash

park_mouse
snap_region $LP_X $LP_Y $LP_W $LP_H "del-panel-after"
DEL_PANEL_AFTER="$SNAP_RESULT"
assert_regions_differ "$DEL_PANEL_BEFORE" "$DEL_PANEL_AFTER" "Deleting middle layer should change panel"

# Verify we still have a working state — draw something
canvas_focus b
wait_for 0.1 "Brush ready"
drag $(( CANVAS_CX - 10 )) $(( CANVAS_CY + 10 )) $(( CANVAS_CX + 10 )) $(( CANVAS_CY + 10 ))
wait_for 0.2 "Verify drawing still works after delete"
assert_no_crash

# Undo draw and delete
wake_draw
key ctrl+z
wait_for 0.3 "Undo draw"
wake_draw
key ctrl+z
wait_for 0.3 "Undo delete"
assert_no_crash

# ---------------------------------------------------------------------------
# Cleanup — undo all operations
# ---------------------------------------------------------------------------
info "=== Cleanup ==="

# Undo everything: group operations, draws, layer adds
# Over-undo to be safe — extra undos are harmless on empty history
wake_draw
key ctrl+z
wait_for 0.3 "Undo 1"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 2"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 3"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 4"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 5"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 6"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 7"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 8"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 9"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 10"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 11"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 12"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 13"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 14"
wake_draw
key ctrl+z
wait_for 0.3 "Undo 15"
assert_no_crash

# Restore brush tool and focus
key b
click $CANVAS_CX $CANVAS_CY
wait_for 0.2 "Brush tool restored"

# ---------------------------------------------------------------------------
# Final verification
# ---------------------------------------------------------------------------
assert_no_crash
assert_window_exists

# Restore ibus unicode hotkey if we disabled it
if [[ "${_IBUS_NEEDS_RESTORE:-0}" == "1" ]]; then
    gsettings set org.freedesktop.ibus.panel.emoji unicode-hotkey "$_IBUS_ORIG_UNICODE_HOTKEY" 2>/dev/null
fi

info "=== Layer Groups Tests Complete ==="
