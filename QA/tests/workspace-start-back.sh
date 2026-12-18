#!/bin/bash
# =============================================================================
# workspace-start-back.sh — QA test: leaving a workspace whose [START] set the tool
# and the FG (Annotate: rect, red) puts back the tool and FG from before it
# (GUI/WORKSPACE-APPLY WS_start_back; Rick 2026-12-18).
#
#   - whatever was picked inside the workspace; a marquee variant comes back too
#   - straight from one workspace to another, then Default: the user's own again
#   - a workspace without [START] leaves the tool picked in it alone
#
# Reads the dock dump's NEWSET line (TOOL=, FG= as they are live).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

sb_now() { # -> SB = "TOOL FG" (a hover makes DRAW render, so the dump is current)
    local l
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    l=$(grep -m1 '^NEWSET ' "$DK_DUMP" | tr '|' '\n')
    SB="$(grep -m1 '^TOOL=' <<< "$l" | cut -d= -f2) $(grep -m1 '^FG=' <<< "$l" | cut -d= -f2)"
}
sb_want() { sb_now; [[ "$SB" == "$1" ]] && pass "$2: $SB" || fail "$2: $SB (wanted $1)"; }
sb_go() { # WORKSPACE (the switcher, filtered by its name)
    key ctrl+shift+w; wait_for 0.5 "switcher open"
    type_text "$1";   wait_for 0.3 "filtered"
    key Return;       wait_for 1.0 "workspace applied"
}

info "=== Leaving a workspace puts the tool and colour back ==="
canvas_focus b
wait_for 0.3 "brush"
key shift+c; wait_for 0.3 "filled ellipse"
key x;       wait_for 0.3 "FG and BG swapped"
sb_now; SB_MINE="$SB"
[[ "$SB" == "ELLIPSE FILLED "* && "$SB" != *FF2040* ]] && pass "to start with: $SB" || fail "start: $SB"

sb_go ann
sb_want "RECT FF2040FF" "Annotate starts with its own"
sb_go def
sb_want "$SB_MINE" "back to Default"

sb_go ann
key l; wait_for 0.3 "line"
sb_now; [[ "$SB" == "LINE FF2040FF" ]] && pass "another tool picked in Annotate: $SB" || fail "in Annotate: $SB"
sb_go sprite
sb_want "BRUSH ${SB_MINE##* }" "Annotate -> Sprite: its brush, my colour"
sb_go def
sb_want "$SB_MINE" "Sprite -> Default"

key w; wait_for 0.3 "wand"
sb_go ann; sb_go def
sb_want "WAND ${SB_MINE##* }" "the magic wand comes back"

sb_go simple
key d; wait_for 0.3 "dot"
sb_go def
sb_want "DOT ${SB_MINE##* }" "a workspace without [START]: the tool picked in it stays"

assert_window_exists
