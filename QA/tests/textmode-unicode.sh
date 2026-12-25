#!/bin/bash
# =============================================================================
# textmode-unicode.sh - QA test: UNICODE TEXTMODE layers (TOOLS/TEXTMODE-UNI): UTF-8 art opens with
#   its own characters and 24-bit colours and goes out the same; an ANSI export gets the nearest
#   CP437 cells; the panel: which parts of a cell the tools draw, pages of characters; undo
# Dump: TMU parts page colours; TMUR row |codepoints in hex, "." blank. TXPC = the panel's controls.
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=KEYS ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== UNICODE TEXTMODE layers ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "unicode-fail"; }; }
info "--- files ---"
python3 - "$VX" <<'PY'
import sys
e = '\x1b['
L = [e + '38;2;10;200;30m' + '\U0001FB00\U0001FB3B\u2598\u2599\u28FF\U0001CD00\U0001CDE5' + e + '0m',
     e + '38;2;250;128;3m' + e + '48;2;1;2;99m' + 'A\u2580\u03A9\u4E00\u2192' + e + '0m', ''.join(e + '38;2;%d;7;9m\u2588' % (i * 6) for i in range(40)) + e + '0m']
open(sys.argv[1] + '/in.utf8ans', 'w', encoding='utf-8', newline='\n').write('\n'.join(L) + '\n')
PY
vx_run a "$VX/in.utf8ans" --export "$VX/a.utf8ans" --export "$VX/a.txt" --export "$VX/a.png" --export "$VX/a.ans"; is "$(vx_rc a)" 0 "it opens and goes out"
is "$(sed -n 1p "$VX/a.txt")" "$(PYTHONIOENCODING=utf-8 python3 -c 'print("\U0001FB00\U0001FB3B\u2598\u2599\u28FF\U0001CD00\U0001CDE5")')" "its characters"
is "$(sed -n 2p "$VX/a.txt")" "A▀Ω? →" "one no page has: ?, and its second column"
grep -q '38;2;10;200;30m' "$VX/a.utf8ans" && grep -q '48;2;1;2;99m' "$VX/a.utf8ans" && pass "its colours" || fail "other colours"
is "$(grep -o '38;2;[0-9]*;7;9' "$VX/a.utf8ans" | sort -u | wc -l)" 40 "forty shades, no palette"
is "$(vx_px "$VX/a.png" 1,1)" 0AC81EFF "a sextant's part"; is "$(vx_px "$VX/a.png" 1,9)" 000000FF "and none below it"
vx_run b "$VX/a.utf8ans" --export "$VX/b.png"; is "$(compare -metric AE "$VX/a.png" "$VX/b.png" null: 2>&1 | cut -d' ' -f1)" 0 "opened again: the same"
LC_ALL=C grep -q $'\xe2' "$VX/a.ans" && fail "UTF-8 in an .ans" || pass "the .ans is CP437"
vx_run s "$VX/in.utf8ans" --export "$VX/s.draw"; vx_run t "$VX/s.draw" --export "$VX/t.utf8ans"; cmp -s "$VX/a.utf8ans" "$VX/t.utf8ans" && pass "saved in a .draw and back" || fail "the .draw lost something"

python3 - "$VX/many.utf8ans" <<'PY'
import sys
open(sys.argv[1], 'w', encoding='utf-8', newline='\n').write(''.join(''.join('\x1b[38;2;%d;%d;60m\u2588' % (x * 6, y * 12) for x in range(40)) + '\x1b[0m\n' for y in range(20)))
PY
vx_run m "$VX/many.utf8ans" --export "$VX/m.png"; read -r M1 M2 <<< "$(vx_px "$VX/m.png" 315,310 4,310)"
(( 0x${M1:0:2} > 220 && 0x${M1:2:2} > 215 && 0x${M2:0:2} < 14 && 0x${M2:2:2} > 215 )) && pass "800 colours: the last rows keep theirs" || fail "800 colours: $M1 $M2"

info "--- the panel, drawing ---"
rowu() { sed -n "s/^TMUR $1 |//p" "$DK_DUMP" | head -1; }
tmu() { grep -m1 '^TMU ' "$DK_DUMP" | cut -d' ' -f$1; }
txc() { read -r _ _ C_X C_Y C_W C_H C_VIS C_ON C_DIS _ <<< "$(awk -v c="$1" '$1=="TXPC" && $11==c {print; exit}' "$DK_DUMP")"; [[ -n "$C_H" ]]; }
pc() { # CODE [dx dy]: click the panel's control
    dk_park; dk_settle; txc "$1" || { fail "no control $1"; return 1; }
    [[ "$C_VIS" == -1 ]] || { fail "$1 is not in view"; screenshot "unicode-view"; return 1; }
    click $(( C_X + ${2:-$(( C_W / 2 ))} )) $(( C_Y + ${3:-$(( C_H / 2 ))} )); wait_for 0.6 "$1"; dk_park; dk_settle
}
DRAW_EXTRA_ARGS="--textmode ansi"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; dk_begin; key t; wait_for 0.6 "Text tool"; dk_park; dk_settle; screenshot "unicode-start"
read -r _ _ _ _ CW CH X0 Y0 _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"; px() { vx_xy $(( X0 + $1 )) $(( Y0 + $2 )); }
click $(px 2 $(( CH * 5 + 2 ))); wait_for 0.6 "editing"
pc KIND3 && is "$(tmu 2) $(tmu 4)" "4 16" "UNICODE: octants, 16 colours so far"
screenshot "unicode-panel"
pc RES3 && is "$(tmu 2)" 3 "SEXTANTS"
read -r _ _ _ _ CW CH X0 Y0 _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"
key Escape; wait_for 0.4 "done"; park_mouse; key r; wait_for 0.6 "Rect"; dk_park; dk_settle; read -r _ _ _ _ CW CH X0 Y0 _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"
info "cells ${CW}x$CH at $X0,$Y0"
drag $(px 1 1) $(px $(( CW * 3 + 1 )) 1); wait_for 0.6 "a rect a part high"; dk_park; dk_settle
is "$(rowu 0)" "1FB02 1FB02 1FB02 1FB00 .*" "three parts by two: the top row of sextants"; screenshot "unicode-sextants"
key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle; is "$(rowu 0)" "" "Ctrl+Z: gone"
key t; wait_for 0.6 "Text"; click $(px 2 $(( CH * 2 + 2 ))); wait_for 0.6 "editing"; dk_park; dk_settle
P0="$(tmu 3)"; pc PAGENEXT && is "$(tmu 3)" $(( P0 + 1 )) "the next page"; pc PAGEPREV
pc SHEET && { l="$(grep '^TMUR ' "$DK_DUMP" | head -1)"; is "$l" "TMUR * |*25[0-9A-F][0-9A-F]*" "a click on the sheet types it"; }
screenshot "unicode-sheet"
info "--- the sheet: zoom, the list of pages ---"
txc SHEET; W1=$C_W; H1=$C_H; pc SHEETIN; txc SHEET; is "$C_VIS" -1 "+: twice as big, still all in the panel ($C_W x $C_H)"; (( C_H <= H1 )) && pass "no taller than the page was" || fail "$H1 -> $C_H"; screenshot "unicode-sheet-2x"
P0="$(tmu 3)"; key Home; pc SHEET 20 40 && { l="$(grep '^TMUR ' "$DK_DUMP" | head -1)"; is "$l" "TMUR * |2509*" "a click at 2x types a character of the page"; }
scroll_down $(( C_X + 20 )) $(( C_Y + 20 )); dk_park; dk_settle; key Home; pc SHEET 20 40; screenshot "unicode-sheet-scrolled"
is "$(grep '^TMUR ' "$DK_DUMP" | head -1)" "TMUR * |2511*" "the wheel moves them a row"
pc SHEETOUT; txc SHEET; is "$C_W $C_H" "$W1 $H1" "-: as it was"
txc PAGEPREV; right_click $(( C_X + 3 )) $(( C_Y + 3 )); wait_for 0.6 "the list"; screenshot "unicode-pages"
is "$(sed -n 's/^MODAL \([a-z]*\) .*/\1/p' "$DK_DUMP.modal")" tmupages "a right-click on <: the pages"
read -r _ _ RX RY RW RH <<< "$(grep -m1 '^ROW 9 ' "$DK_DUMP.modal")"; click $(( RX + RW / 2 )) $(( RY + RH / 2 )); wait_for 0.6 "page 9"; dk_park; dk_settle; is "$(tmu 3)" 9 "its tenth row"
pc PAGE && key Escape; wait_for 0.4 "ESC"; dk_park; dk_settle; is "$(tmu 3)" 9 "the name opens it too, ESC keeps the page"
pc KIND1 && is "$(tmu 2)" "" "back to ANSI"; key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle; is "$(tmu 2)" 3 "Ctrl+Z: UNICODE"
assert_no_crash
vx_done
