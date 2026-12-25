#!/bin/bash
# =============================================================================
# textmode-petscii-8px.sh - QA test: PETSCII cells are 8 px wide with Settings > TEXTMODE's 9PX on
#   (Rick 2026-12-24: its blocks had a line between them); back on ANSI the 9 px are back
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== PETSCII: 8 px cells ==="
cell() { grep -m1 '^TMG ' "$DK_DUMP" | cut -d' ' -f5-7; } # cellW cellH kind
is() { [[ "$1" == "$2" ]] && pass "$3: $1" || { fail "$3: '$1', wanted '$2'"; screenshot "petscii-8px-fail"; }; }
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
dd_pick() { # CONTROL ROW: open that control's list, click the row
    local l x y w h
    tm_ctl "$1" || { fail "no control $1"; return 1; }
    click "$CX" "$CY"; wait_for 0.6 "list $1"; dk_park; dk_settle
    l=$(grep -m1 '^TMBDD ' "$DK_DUMP") || { fail "list $1 did not open"; return 1; }
    read -r _ x y w h <<< "$l"
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.8 "row $2"; dk_park; dk_settle
}
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
read -r _ _ x y w <<< "$(grep -m1 '^TMBC 1 ' "$DK_DUMP")"; click $(( x + w / 2 )) $(( y + 6 )); wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; click $(( CR_X + 4 )) $(( CR_Y + 8 )); wait_for 0.8 "a layer"; dk_park; dk_settle
is "$(cell)" "9 16 1" "ANSI with 9PX"
dd_pick 2 2; is "$(cell)" "8 8 2" "the layer turned to PETSCII"
dd_pick 2 1; is "$(cell)" "9 16 1" "and back to ANSI"
assert_no_crash
