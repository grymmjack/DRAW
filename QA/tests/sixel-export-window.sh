#!/bin/bash
# =============================================================================
# sixel-export-window.sh - QA test: File > EXPORT SIXEL opens the EXPORT window with SIXEL picked:
#   COLORS, DITHER %, SCALE, SEE-THROUGH, the size of the file, the file (GUI/EXPORT-DIALOG EXPD_sixel&)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 SAVE_DRAW_SIDECAR=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== Sixel in the EXPORT window ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
convert -size 60x40 gradient:red-blue "PNG32:$VX/g.png"
XD="$VX_DUMP.export"; rm -f "$XD"
fld() { grep -m1 "^EXPD 1 " "$XD" | cut -d'|' -f$1; }
size() { grep -m1 '^EXPDS ' "$XD" | grep -oE '[0-9,]+ BYTES' | tr -dc 0-9; }
bx() { local x y w h; read -r _ _ x y w h _ <<< "$(grep -m1 -E "^EXPD[BT] $1 " "$XD")"; [[ -n "$w" && "$w" != 0 ]] || { fail "no $1 on the dialog"; return 1; }; click $((x + w * ${2:-50} / 100)) $((y + h / 2)); wait_real 0.5 "$1"; }
put() { bx "$1" 20; key ctrl+a; type_text "$2"; key Tab; wait_real 0.9 "$1 = $2"; }
vx_relaunch "$VX/g.png"
park_mouse; key question; wait_for 0.8 "palette"; type_text "Export Sixel"; wait_for 0.6 "found"; key Return; wait_real 1.4 "EXPORT"
is "$(fld 3)" SIXEL "it opens with SIXEL"; A=$(size); [[ "$A" -gt 100 ]] && pass "its size: $A" || fail "no size: $(grep '^EXPDS' "$XD")"
put COLORS 4; B=$(size); [[ -n "$B" && "$B" -lt "$A" ]] && pass "4 colors: smaller, $B" || fail "4 colors: '$B' after '$A'"
put SIXDITHER 80; C=$(size); [[ -n "$C" && "$C" -gt "$B" ]] && pass "dithered: $C" || fail "dither: '$C' after '$B'"
screenshot "sixel-window"
put SCALE 3; is "$(grep -m1 '^EXPDS ' "$XD")" "EXPDS 180 X 120, *" "three times as large"; D=$(size)
bx OK; wait_real 1.0 "save dialog"; key ctrl+a; type_text "$VX/o.six"; key Return Return; wait_real 1.5 "written"
is "$(head -c 20 "$VX/o.six" 2>/dev/null | tr '\033' E)" 'EP0;1;0q"1;1;180;120' "the file"; is "$(stat -c %s "$VX/o.six" 2>/dev/null)" "$D" "as large as it said"
assert_no_crash; draw_quit; draw_settle
vx_run b "$VX/o.six" --export "$VX/b.png"; is "$(identify -format '%wx%h' "$VX/b.png") $(vx_colors "$VX/b.png")" "180x120 4" "it opens: 4 colors"
vx_done
