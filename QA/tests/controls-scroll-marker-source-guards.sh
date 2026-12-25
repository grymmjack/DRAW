#!/bin/bash
# =============================================================================
# controls-scroll-marker-source-guards.sh — QA regression guard (SOURCE-level)
#
# Guards three things of the Customize Controls window (GUI/CONTROLS.BM / .BI, CTLW_), a UX form
# since 2026-12-25:
#
#   (1) SCROLLING - the list is a scrolling box of the form (the library's bar: drag, paging), and it
#       stays where it was scrolled to when a row changes.
#   (2) CHANGED ROWS - a binding that is not DRAW's own has its name in yellow, its own key in the
#       hint, and the foot counts them.
#   (3) THE BUTTONS UNDER THE LIST - a SET button scrolled out of sight must not take their click: the
#       list and the foot are boxes of their own, and a click reaches one element.
#
# controls-edit.sh drives all of it (keys, clashes, presets, CANCEL / OK), controls-scroll-header.sh the
# wheel; this one starts nothing and fails the moment one of the parts is gone.
#
# Run directly:  bash QA/tests/controls-scroll-marker-source-guards.sh
# =============================================================================

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"

# Shared source-guard scaffolding (pass/fail/assert_grep/assert_absent/guard_footer).
source "$(dirname "${BASH_SOURCE[0]}")/lib/source-guard.sh"

echo "=== Customize Controls scroll + marker source guards ==="

assert_grep "SCROLL" "GUI/CONTROLS.BM" '#ROWS \{ flex: 1 1 0; min-width: 0; overflow: auto'  "the list is a scrolling box"
assert_grep "SCROLL" "GUI/CONTROLS.BM" 'at = UX_scroll&\("ROWS", -1\)'                      "a new list keeps where it was ..."
assert_grep "SCROLL" "GUI/CONTROLS.BM" 'IF at > 0 THEN at = UX_scroll&\("ROWS", at\)'       "... scrolled to"
assert_grep "MARKER" "GUI/CONTROLS.BM" 'FUNCTION CTLW_changed%'                             "a row knows whether it is DRAW's own"
assert_grep "MARKER" "GUI/CONTROLS.BM" '\.nm\.chg \{ color: #ffff80'                       "changed rows are yellow"
assert_grep "MARKER" "GUI/CONTROLS.BM" 'DOUBLE-CLICK: BACK TO'                              "and say what DRAW's own key is"
assert_grep "MARKER" "GUI/CONTROLS.BM" '" CHANGED"'                                         "the foot counts them"
assert_grep "CLAMP"  "GUI/CONTROLS.BM" "<div id='ROWS'></div></div>"                        "the list ends before the foot"
assert_grep "CLAMP"  "GUI/CONTROLS.BM" "<div class='foot'><select name='PRESET'"            "the foot is a box of its own"

guard_footer "a Customize Controls polish fix was removed"
if [ "${BASH_SOURCE[0]}" = "$0" ]; then [ "$fails" -eq 0 ] && exit 0 || exit 1; fi
