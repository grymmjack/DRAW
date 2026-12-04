#!/bin/bash
# =============================================================================
# grid-reinit-on-new-source-guards.sh — QA regression guard (SOURCE-level)
#
# Guards gotcha #15: all THREE document-creation paths must recreate the grid
# image for the new canvas size. They had DRIFTED — only Open (DRW_load_binary)
# re-init'd the grid, so New / New-from-* kept a stale grid image (e.g. the small
# one left by a prior Crop), which the zoom _PUTIMAGE then stretched into thick
# solid bands along the top row + left column.
#
# WHY source-level: reproducing the exact crop -> New-from-template -> zoom flow
# offscreen is unreliable (crop action, grid visibility, zoom keys, template
# picker). This test asserts the fix's marker — every New path reaching
# GRID_reinit_preserve — is still present, so a refactor can't silently delete it.
# =============================================================================

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
source "$(dirname "${BASH_SOURCE[0]}")/lib/source-guard.sh"

echo "=== Grid re-init on document creation source guards ==="

# The shared helper exists and preserves the current grid across the re-init.
assert_grep "HELPER" "GUI/GRID.BM" 'SUB GRID_reinit_preserve'          "grid re-init helper exists"
assert_grep "HELPER" "GUI/GRID.BM" 'GRID_init'                         "helper recreates the grid image (GRID_init)"
assert_grep "HELPER" "GUI/GRID.BM" 'GRID\.gridWidth%  *= *sGW%'        "helper restores the current grid size"

# Both New paths go through DRW_create_canvas_at_size (File > New since the NEW IMAGE
# dialog, 2026-12-04: DRW_new_document builds on it), and it calls the helper.
_cc=$(awk '/^SUB DRW_create_canvas_at_size/,/^END SUB/' "$ROOT/TOOLS/DRW.BM" | grep -v "^ *'" | grep -c 'GRID_reinit_preserve')
if [ "${_cc:-0}" -ge 1 ]; then pass "NEW: DRW_create_canvas_at_size calls GRID_reinit_preserve"; else fail "NEW: DRW_create_canvas_at_size no longer calls GRID_reinit_preserve"; fi
_nd=$(awk '/^SUB DRW_new_document/,/^END SUB/' "$ROOT/TOOLS/DRW.BM" | grep -v "^ *'" | grep -c 'DRW_create_canvas_at_size')
if [ "${_nd:-0}" -ge 1 ]; then pass "NEW: File > New (DRW_new_document) goes through DRW_create_canvas_at_size"; else fail "NEW: DRW_new_document no longer goes through DRW_create_canvas_at_size"; fi
_nc=$(awk '/^SUB DRW_new_canvas/,/^END SUB/' "$ROOT/TOOLS/DRW.BM" | grep -v "^ *'" | grep -c 'DRW_new_document')
if [ "${_nc:-0}" -ge 1 ]; then pass "NEW: DRW_new_canvas makes the document with DRW_new_document"; else fail "NEW: DRW_new_canvas no longer calls DRW_new_document"; fi

# Open still re-inits the grid (regression guard on the path that was already correct).
assert_grep "OPEN"   "TOOLS/DRW.BM" 'GRID_init'                        "Open (DRW_load_binary) re-inits the grid"

guard_footer "a document-creation path stopped recreating the grid image (gotcha #15)"
if [ "${BASH_SOURCE[0]}" = "$0" ]; then [ "$fails" -eq 0 ] && exit 0 || exit 1; fi
