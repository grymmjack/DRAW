#!/bin/bash
# =============================================================================
# status-parts.sh - QA test: the status bar's parts (Rick signed the mockup off
# 2026-12-31): each has its place, in words; a click opens its list: ZOOM, SIZE,
# GRID, OPACITY, the brush's size. They stay put when the pointer leaves the
# canvas, and none reaches the badges at the right.
#
# Dump: STC kind x1 x2 text (2 zoom, 3 size, 4 grid, 5 opacity, 6 brush); MODAL status + ROW value x y w h.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Status bar: parts ==="
dk_begin
canvas_focus b
has() { [[ "$2" == *"$3"* ]] && pass "$1: $2" || fail "$1: '$2', want '$3'"; }
part() { awk -v k="$1" '$1=="STC" && $2==k { x1=$3; x2=$4; $1=$2=$3=$4=""; sub(/^ +/, ""); print x1, x2, $0 }' "$DK_DUMP"; }
text() { part "$1" | cut -d' ' -f3-; }
Y=$(( VIEWPORT_H - STATUS_H / 2 - 1 ))
pick() { # kind value
    local a b _ row
    read -r a b _ < <(part "$1"); click $(( (a + b) / 2 )) "$Y"; wait_for 0.5 "its list"
    row=$(awk -v v="$2" '$1=="ROW" && $2==v { print $3 + 20, $4 + int($6 / 2) }' "$DK_DUMP.modal" 2>/dev/null)
    [[ -n $row ]] || { fail "the list of part $1 has a row $2"; key Escape; return; }
    screenshot "status-list-$1"; click $row; wait_for 0.5 "picked"; dk_settle
}
dk_settle; screenshot status-parts
has "zoom in words" "$(text 2)" "ZOOM "
has "size in words" "$(text 3)" "SIZE "
has "grid in words" "$(text 4)" "GRID "
has "opacity in words" "$(text 5)" "OPACITY 100%"
# the parts stand still when the pointer goes from the canvas to the bar
hover "$CANVAS_CX" "$CANVAS_CY"; dk_settle; A=$(part 2 | cut -d' ' -f1)
park_mouse; dk_settle; B=$(part 2 | cut -d' ' -f1)
[[ $A == "$B" ]] && pass "ZOOM stays at x $A off the canvas" || fail "ZOOM moved: $A, then $B"
# left to right, none over another
awk '$1=="STC" && $2>0 && $2<6 && $4>=$3 { if ($3 <= e) bad=1; e=$4 } END { exit bad }' "$DK_DUMP" && pass "no part over another" || fail "no part over another"
pick 2 200; has "a click on ZOOM, 200%" "$(text 2)" "ZOOM 200%"
pick 2 9001; pick 5 505; has "a click on OPACITY, 50%" "$(text 5)" "OPACITY 50%"
pick 4 16; has "a click on GRID, 16" "$(text 4)" "GRID 16 X 16"
pick 4 903; has "SNAP TO GRID from the list" "$(text 4)" "SNAP"
pick 6 12; has "the brush's size from the list" "$(awk '$1=="STC" && $2==6' "$DK_DUMP")" "BRUSH"
assert_no_crash
