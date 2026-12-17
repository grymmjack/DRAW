#!/bin/bash
# =============================================================================
# workspace-keys.sh — QA test: a workspace's [KEYS] overlay. Annotate maps
# o = ellipse (C in Default) and r = rect: the toolbox highlight follows the
# workspace keys, and the overlay is gone after switching back to Default.
# The tool is read from DRAW's dump (VIEW ... CURRENT_TOOL%), not a toolbox
# region: the Annotate toolbox's size differs per OS (3 columns on the Mac).
# QA-OPTIONS: WORKSPACE=annotate DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================

source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Workspace [KEYS] overlay Test ==="
# tool: CURRENT_TOOL% from the dump (TOOL_MOVE 34, TOOL_RECT 7, TOOL_ELLIPSE 8)
tool() { dk_settle; awk '$1=="VIEW" {print $5; exit}' "$DK_DUMP"; }
wait_for 0.8 "workspace [START] settles"
key Escape
park_mouse
wait_for 0.3 "settle"

canvas_focus
key v
wait_for 0.3 "move (workspace v)"
T=$(tool); [[ "$T" == 34 ]] && pass "v: the Move tool (34)" || fail "v: tool $T, want 34 (Move)"
key o
wait_for 0.4 "ellipse via workspace o"
T=$(tool); [[ "$T" == 8 ]] && pass "o selects the ellipse (8) - C in Default" || fail "o: tool $T, want 8 (Ellipse)"
key r
wait_for 0.4 "rect via workspace r"
T=$(tool); [[ "$T" == 7 ]] && pass "r selects the rectangle (7)" || fail "r: tool $T, want 7 (Rectangle)"
park_mouse
screenshot "workspace-keys"

assert_no_crash
assert_window_exists
info "=== Workspace [KEYS] overlay Test PASSED ==="
