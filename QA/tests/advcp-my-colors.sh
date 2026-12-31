#!/bin/bash
# =============================================================================
# advcp-my-colors.sh - the Advanced Color Picker: names beside their rows, MY COLORS and LAST
# USED (the ones of the color window), and the four circles over ring and triangle.
#   a right-click on a place saves the color there; MY COLORS' name, then a place, too;
#   a click takes a saved color; a color painted with is the first of LAST USED.
# Dump: ACPS MINE|LAST x y w h (16 places), ACPS SAVE (the name), ACPR (a shade row), ACPM (circles).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt ADV_COLOR_PICKER_VISIBLE=1 ADV_COLOR_PICKER_VARIATIONS=TRUE MY_COLORS=FF0000,00FF00 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Advanced Color Picker: MY COLORS ==="
is() { [[ "$1" == "$2" ]] && pass "$3 ($1)" || fail "$3: '$1', not '$2'"; }
strip() { read -r _ _ X Y W H <<< "$(grep -m1 "^ACPS $1 " "$DK_DUMP" | tr -d '\r')"; }
place() { PX=$(( X + W * (2 * $1 - 1) / 32 )); PY=$(( Y + H / 2 )); } # the middle of place 1..16
mine() { local n=$1; dk_park; dk_settle; strip MINE; place "$n"; hex $PX $PY "mine$n"; } # (an --option key is not saved: looked at, not read from the config)
hex() { snap_region "$1" "$2" 1 1 "$3" >/dev/null; magick "$SNAP_RESULT" -format '%[hex:u.p{0,0}]' info: | cut -c1-6; }
dk_begin; dk_settle
is "$(grep -c '^ACPM ' "$DK_DUMP")" 4 "the four circles"
is "$(grep '^ACPR ' "$DK_DUMP" | tr -d '\r' | awk '{ s += ($5 < 20) } END { print (s == NR && NR >= 4) }')" 1 "each row is one line: its name beside it"
strip MINE; place 1; is "$(hex $PX $PY mine1)" FF0000 "place 1 is the saved red"
place 2; click $PX $PY; dk_park; dk_settle
strip MINE; place 5; right_click $PX $PY; wait_for 0.6 "saved"; is "$(mine 5)" 00FF00 "a right-click saved the green in place 5"
place 1; click $PX $PY; wait_for 0.3 "the red"
strip SAVE; click $(( X + W / 3 )) $(( Y + H / 2 )); wait_for 0.4 "SAVE WHERE?"; screenshot "advcp-save-where"
strip MINE; place 9; click $PX $PY; wait_for 0.6 "saved"; is "$(mine 9)" FF0000 "its name, then place 9: the red is there"
is "$(mine 5)" 00FF00 "place 5 kept its own"
# painted with: the first of LAST USED
key b; read -r _ _ CX CY CW CH _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP" | sed 's/^CANVAS/CANVAS x/')"
click $(( VIEWPORT_W / 2 )) $(( VIEWPORT_H / 2 )); wait_for 0.6 "a dab"; dk_park; dk_settle
strip LAST; place 1; is "$(hex $PX $PY last1)" FF0000 "LAST USED begins with the color painted with"
screenshot "advcp-my-colors"
assert_no_crash
info "=== Advanced Color Picker: MY COLORS: done ==="
