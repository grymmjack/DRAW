#!/bin/bash
# =============================================================================
# windows-fit.sh - QA test: no window of a UX form opens with a scrollbar round all of it
# (RECORD A WALKTHROUGH did, 2026-12-29). GUI/UX-WINDOW's UXW_grow makes a window taller when
# its form is; this opens the windows one after the other from the command palette and reads
#   UXWT more over TITLE     (dock dump: px it grew by, px that still do not fit)
# (The effects, OPEN / SAVE and CODE EFFECT have a part that scrolls on purpose.)
#   1 each command brings its window up   2 nothing is left over   3 none had to grow by more
#     than a row (then its height in the source is wrong: it jumps, and is not in the middle)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# QA-TIMEOUT: 600
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"

lines() { tr -d '\r' < "$DK_DUMP" 2>/dev/null | grep -c '^UXWT '; }
NONE=""
win() { # COMMAND
    local n; n=$(lines)
    aw_cmd "$1"; key Escape; wait_for 0.3 "Esc"; key Escape; wait_for 0.3 "closed"
    (( $(lines) > n )) || NONE="$NONE | $1"
}
info "--- the windows of the menus"
for c in "TEXTMODE: Edit SAUCE" "Configure Workspaces" "Save Current Layout As" "Customize Controls" "Export Kit" \
    "Load Palette from Lospec" "Browse TheDraw" "Pixel Art Analyzer" "Palette Picker: Fore" "CRT Effect Settings" \
    "Export Layers" "Resize Image with" "Resize Canvas" \
    "LAYER: Convert to ANSI" "LAYER: Convert to ASCII" "LAYER: Convert to PETSCII" "LAYER: Convert to Unicode" \
    "New Animation..." \
    "Walkthrough: Record" "F-Key Character" \
    "Export ANSI Art" "Transition to Frames" "Export ANSIMATION"; do win "$c"; done
info "--- those that need something first"
aw_cmd "New Vector Layer"; win "Vector: Text Object"
key ctrl+n; wait_for 0.6 "NEW IMAGE"; key Escape; wait_for 0.4 "closed"

info "--- what they say"
wait_real 1; T="$(tr -d '\r' < "$DK_DUMP" | sed -n 's/^UXWT *//p')"
echo "$T" | sort | uniq -c | sed 's/^/    /'
N=$(sort -u <<< "$T" | wc -l); [[ -z "$NONE" ]] && pass "each opened its window ($N kinds)" || fail "no window: $NONE"
BAD="$(awk '$2 != 0' <<< "$T")"; [[ -z "$BAD" ]] && pass "each fits without a scrollbar" || fail "do not fit: $BAD"
BIG="$(awk '$1 > 20' <<< "$T")"; [[ -z "$BIG" ]] && pass "none is much too low in the source" || fail "had to grow a lot: $BIG"
