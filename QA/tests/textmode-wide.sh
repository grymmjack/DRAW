#!/bin/bash
# =============================================================================
# textmode-wide.sh - QA test: UNICODE symbols two cells wide (TM_wide%, TOOLS/TEXTMODE): a symbol
#   opens up over the blank cell right of it and is squashed into its own without one; files (a space
#   after it, none after an emoji); the panel's page; typing, Backspace, the last column, a block
#   flipped, the brush, a fill, painting on half of one; undo
# Dump: TMUR row |codepoints in hex, "." blank; TMG ... curCol curRow. TXPC = the panel's controls.
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=KEYS ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== UNICODE symbols two cells wide ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "wide-fail"; }; }
info "--- files ---"
python3 - "$VX" <<'PY'
import sys
w = '\x1b[38;2;250;250;250m'
L = ['\u2702 A\u2702B', '\U0001F7E0X']  # scissors with room, without; an emoji: two columns by itself
open(sys.argv[1] + '/in.utf8ans', 'w', encoding='utf-8', newline='\n').write('\n'.join(w + l + '\x1b[0m' for l in L) + '\n' * 14)
open(sys.argv[1] + '/want.txt', 'w', encoding='utf-8', newline='\n').write('\n'.join(L) + '\n')
PY
vx_run a "$VX/in.utf8ans" --export "$VX/a.txt" --export "$VX/a.utf8ans" --export "$VX/a.png"; is "$(vx_rc a)" 0 "it opens and goes out"
is "$(head -2 "$VX/a.txt" | cmp - "$VX/want.txt" && echo same)" same "a space after the scissors, none after the emoji"
vx_run b "$VX/a.utf8ans" --export "$VX/b.png"; is "$(compare -metric AE "$VX/a.png" "$VX/b.png" null: 2>&1 | cut -d' ' -f1)" 0 "opened again: the same"
ink() { magick "$VX/a.png" -crop "$1" +repage -colorspace Gray -format '%[fx:int(mean*w*h+.5)]' info:; }
O=$(ink 8x16+8+0); (( O > 10 )) && pass "the scissors reach into the blank cell ($O px)" || fail "their second cell has $O px"
Q="$(magick "$VX/a.png" -crop 8x16+24+0 +repage -trim -format '%h' info:)"; (( Q <= 8 )) && pass "with no room they are squashed: $Q px high" || fail "$Q px high"
E="$(ink 8x16+0+16) $(ink 8x16+8+16)"; read -r E1 E2 <<< "$E"; (( E1 > 10 && E2 > 10 )) && pass "the emoji fills two cells ($E)" || fail "the emoji: $E"

info "--- typing ---"
rowu() { sed -n "s/^TMUR $1 |//p" "$DK_DUMP" | head -1; }
tmu() { grep -m1 '^TMU ' "$DK_DUMP" | cut -d' ' -f$1; }
cur() { grep -m1 '^TMG ' "$DK_DUMP" | cut -d' ' -f10,11; }
txc() { read -r _ _ C_X C_Y C_W C_H C_VIS C_ON C_DIS _ <<< "$(awk -v c="$1" '$1=="TXPC" && $11==c {print; exit}' "$DK_DUMP")"; [[ -n "$C_H" ]]; }
pc() { # CODE [dx dy]: click the panel's control
    dk_park; dk_settle; txc "$1" || { fail "no control $1"; return 1; }
    [[ "$C_VIS" == -1 ]] || { fail "$1 is not in view"; screenshot "wide-view"; return 1; }
    click $(( C_X + ${2:-$(( C_W / 2 ))} )) $(( C_Y + ${3:-$(( C_H / 2 ))} )); wait_for 0.6 "$1"; dk_park; dk_settle
}
k() { local i; for i in "$@"; do key "$i"; wait_for 0.3 "$i"; done; dk_park; dk_settle; }
DRAW_EXTRA_ARGS="--textmode ansi"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; dk_begin; key t; wait_for 0.5 "Text"; dk_park; dk_settle
read -r _ _ _ _ CW CH X0 Y0 _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"; px() { vx_xy $(( X0 + $1 )) $(( Y0 + $2 )); }
click $(px 2 $(( CH * 5 + 2 ))); wait_for 0.6 "editing"; pc KIND3
P0="$(tmu 3)"; pc PAGENEXT; txc SHEET; W1=$C_W; pc PAGENEXT; pc PAGENEXT; pc PAGEPREV; is "$(tmu 3)" $(( P0 + 2 )) "DINGBATS"; txc SHEET; (( C_VIS == -1 )) && pass "its page, all in the panel ($C_W px, box drawing $W1)" || fail "the page is not in view"; screenshot "wide-page"
sheet() { pc SHEET 25 8; } # (its second box: 16 px a character, a line between)
read -r _ _ _ _ CW CH X0 Y0 _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"
click $(px 2 $(( CH * 3 + 2 ))); wait_for 0.6 "row 3"; k Home; is "$(cur)" "0 3" "the cursor"
sheet; is "$(rowu 3)" "2701 . .*" "a click types a pair of scissors"; is "$(cur)" "2 3" "two cells on"; screenshot "wide-typed"
sheet; is "$(rowu 3)" "2701 . 2701 . .*" "another"
k BackSpace; is "$(rowu 3)" "2701 . . . .*" "Backspace takes both its cells"; is "$(cur)" "2 3" "and goes back two"
k Left b; is "$(rowu 3)" ". 62 . .*" "a letter on the right half: both halves go"
k ctrl+z; is "$(rowu 3)" "2701 . . .*" "Ctrl+Z: whole again"
N="$(grep -m1 '^TMG ' "$DK_DUMP" | cut -d' ' -f3)"; k End End; is "$(cur)" "$(( N - 1 )) 3" "the last column"; R="$(rowu 3)"; sheet
is "$(rowu 3)" "${R//./.}" "no room there: nothing is typed"; is "$(cur)" "$(( N - 1 )) 3" "the cursor stays"
info "--- a block ---"
k Home Right Right a Home; is "$(rowu 3)" "2701 . 61 .*" "scissors, a letter"
k shift+Right shift+Right x Return; is "$(rowu 3)" "61 2701 . .*" "flipped: the letter first, the scissors whole"; screenshot "wide-flipped"
info "--- brush and fill ---"
k Escape Escape
key l; wait_for 0.5 "Line"; drag $(px 3 $(( CH * 6 + 8 ))) $(px $(( CW * 6 - 3 )) $(( CH * 6 + 8 ))); wait_for 0.6 "a line"; dk_park; dk_settle
is "$(rowu 6)" "2701 . 2701 . 2701 . . .*" "the brush: three side by side"; screenshot "wide-line"
pc RES1 && { key r; wait_for 0.4 "Rect"; drag $(px $(( CW * 3 + 1 )) $(( CH * 6 + 1 ))) $(px $(( CW * 3 + 5 )) $(( CH * 6 + 2 ))); wait_for 0.6 "over a right half"; dk_park; dk_settle; }
is "$(rowu 6)" "2701 . . 25* 2701 . . .*" "painting on a right half: both halves go"; screenshot "wide-painted"
k ctrl+z; is "$(rowu 6)" "2701 . 2701 . 2701 . . .*" "Ctrl+Z"
assert_no_crash
vx_done
