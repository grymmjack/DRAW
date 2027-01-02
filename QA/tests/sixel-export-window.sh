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
# FIT TO: made for the caller's screen (60x40 on 80X24 of 8X16, a row free: 552 x 368)
park_mouse; key question; wait_for 0.8 "palette"; type_text "Export Sixel"; wait_for 0.6 "found"; key Return; wait_real 1.4 "EXPORT"
said() { grep -m1 '^EXPDS ' "$XD" | cut -c7-; }
bx SIXFIT_80X24; wait_real 0.9 "80X24"; is "$(said)" "552 X 368, 69 X 23 LETTERS, 9.2 TIMES, * BYTES" "80X24"; screenshot "sixel-fit"
bx SIXPROMPT 8; wait_real 0.9 "no prompt row"; is "$(said)" "576 X 384, 72 X 24 LETTERS, 9.6 TIMES, *" "no row for the prompt"
bx SIXPROMPT 8; bx SIXEVEN 8; wait_real 0.9 "even"; is "$(said)" "540 X 360, 68 X 23 LETTERS, 9 TIMES, *" "even pixels"; bx SIXEVEN 8
bx SIXFIT_80X50; wait_real 0.9 "80X50"; is "$(said)" "588 X 392, 74 X 49 LETTERS, 9.8 TIMES, *" "80X50: low letters"
bx SIXFIT_132X24; wait_real 0.9 "132X24"; is "$(said)" "552 X 368, 69 X 23 LETTERS, *" "132X24: letters of 8X16 again"
bx SIXCELL_10X20; wait_real 0.9 "10X20"; is "$(said)" "690 X 460, 69 X 23 LETTERS, 11.5 TIMES, *" "letters of 10X20"
bx SIXFIT_OWN; wait_real 0.9 "own"; put SIXCOLS 40; put SIXROWS 12; is "$(said)" "330 X 220, 33 X 11 LETTERS, 5.5 TIMES, *" "OWN 40 x 12"; screenshot "sixel-own"; E=$(size)
bx OK; wait_real 1.0 "save dialog"; key ctrl+a; type_text "$VX/p.six"; key Return Return; wait_real 1.5 "written"
is "$(head -c 20 "$VX/p.six" 2>/dev/null | tr '\033' E)" 'EP0;1;0q"1;1;330;220' "the fitted file"; is "$(stat -c %s "$VX/p.six" 2>/dev/null)" "$E" "as large as it said"
assert_no_crash; draw_quit; draw_settle
vx_relaunch "$VX/g.png"; park_mouse; key question; wait_for 0.8 "palette"; type_text "Export Sixel"; wait_for 0.6 "found"; key Return; wait_real 1.4 "EXPORT"
is "$(said)" "330 X 220, *" "the next DRAW remembers it"; bx CANCEL; draw_quit; draw_settle
fit() { vx_run b "$VX/g.png" --export "$VX/c.six" "$@"; head -c 24 "$VX/c.six" 2>/dev/null | tr '\033' E; }
is "$(fit --export-set FIT=80X24)" '*"1;1;552;368*' "command line: FIT=80X24"
is "$(fit --export-set FIT=80X50 --export-set PROMPT=0 --export-set EVEN=1)" '*"1;1;600;400*' "FIT=80X50, no free row, even"
convert -size 1600x1000 gradient:red-blue "PNG32:$VX/g.png"; is "$(fit --export-set FIT=80X24 --export-set LETTER=9X16)" '*"1;1;589;368*' "a large one is made smaller"
vx_run b "$VX/o.six" --export "$VX/b.png"; is "$(identify -format '%wx%h' "$VX/b.png") $(vx_colors "$VX/b.png")" "180x120 4" "it opens: 4 colors"
vx_done
