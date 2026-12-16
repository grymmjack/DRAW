#!/bin/bash
# =============================================================================
# textmode-petscii-clear.sh — QA test: erasing a block on a PETSCII layer with
# a BG per cell (FREE) leaves spaces in DRAW's FG / BG, not empty cells that
# show what was behind (Rick 2026-12-13: "i'd like it to clear to use my bg and
# fg to reset that cell basically to what i'm using if it's FREE mode").
#   1 a PETSCII layer (FREE), row 0 = two characters in FG 1 / BG 6
#   2 Ctrl+2 / Alt+5: DRAW's FG red (2), BG green (5)
#   3 the two cells marked, E: two spaces in FG 2 / BG 5 ("2025")
# Dump: TMCR row |cells (four hex digits a cell: code, FG, BG; "...." empty).
# QA-TIMEOUT: 90
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PETSCII_FG=1 TEXTMODE_PETSCII_BG=6 TEXTMODE_PETSCII_BG_MODE=0 TEXTMODE_PETSCII_ORDER=C64 TEXTMODE_PETSCII_FKEY_SET=0 TEXTMODE_PETSCII_FKEYS= TEXTMODE_ALT_FKEYS=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: a PETSCII block erased in FREE mode ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
dd_pick() { # CONTROL ROW: open that control's list, click the row
    local l x y w h
    tm_ctl "$1" || { fail "no control $1"; return 1; }
    click "$CX" "$CY"; wait_for 0.6 "list $1"; dk_park; dk_settle
    l=$(grep -m1 '^TMBDD ' "$DK_DUMP") || { fail "list $1 did not open"; return 1; }
    read -r _ x y w h <<< "$l"
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.8 "row $2"; dk_park; dk_settle
}
cell_px() { # COL ROW -> CX CY the middle of that cell on screen (8 x 8 cells)
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    CX=$(( CR_X + ($1 * 8 + 4) * CR_W / CV_W )); CY=$(( CR_Y + ($2 * 8 + 4) * CR_H / CV_H ))
}
cells() { # ROW C1 N -> N cells of that row as the dump has them ("7016 6E16")
    local l n k o=""
    for n in 1 2 3 4 5; do l=$(grep -m1 "^TMCR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done
    l=$(sed 's/^[^|]*|//' <<< "$l")
    for (( k = $2; k < $2 + $3; k++ )); do o="$o ${l:$(( k * 4 )):4}"; done
    echo "${o# }"
}
tkey() { key "$@"; wait_for 0.4 "key $*"; dk_park; dk_settle; }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
dd_pick 2 2 # KIND: PETSCII
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 1.0 "a PETSCII layer"; dk_park; dk_settle

# 1 two characters in FG 1 / BG 6
tkey F1; tkey F2
[[ "$(cells 0 0 2)" == "7016 6E16" ]] && pass "row 0: two characters in FG 1 / BG 6" || { fail "row 0 typed [$(cells 0 0 2)] (want 7016 6E16)"; exit 0; }

# 2 DRAW's FG / BG to red / green
tkey ctrl+2; tkey alt+5

# 3 mark them, E
cell_px 0 0; click "$CX" "$CY"; wait_for 0.4 "cursor"; dk_park
tkey shift+Right
tkey e
[[ "$(cells 0 0 3)" == "2025 2025 ...." ]] && pass "E: two spaces in DRAW's FG 2 / BG 5, the cell after untouched" || fail "e: row 0 [$(cells 0 0 3)] (want 2025 2025 ....)"
screenshot "textmode-petscii-clear"

assert_no_crash
draw_quit
