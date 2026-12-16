#!/bin/bash
# =============================================================================
# textmode-petscii-flip.sh — QA test: a PETSCII block flips / turns by its own
# font, not by the CP437 tables (Rick 2026-12-13: a flipped castle came out with
# slashes and odd corners - "it should do it with the most compatible way -
# inverse?"). TM_font_maps: the glyph whose pixels are the mirrored / turned
# ones, the reversed set included.
#
#   1 a PETSCII layer, row 0 = $70 $6E $E2 $66 (F-keys: set 1 F1 F2, set 6 F5 F2)
#   2 X: E6 E2 70 6E - the order reversed, the corners swapped, the checker its
#     reversed twin (the CP437 table made $70 'p' into $71 'q' = a tee)
#   3 Y: 66 62 6D 7D - upper half -> lower half, top corners -> bottom ones
#   4 R: a column E6 61 70 6D - lower half -> left half, corners a quarter on
#
# Dump: TMCR row |cells (four hex digits a cell: code, FG, BG; "...." never
# written); TMFL active ...; CANVAS / CANVR.
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PETSCII_FG=1 TEXTMODE_PETSCII_BG=6 TEXTMODE_PETSCII_BG_MODE=1 TEXTMODE_PETSCII_FKEY_SET=0 TEXTMODE_PETSCII_FKEYS= TEXTMODE_ALT_FKEYS=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: PETSCII flips by its own font ==="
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
codes() { # ROW C1 N -> the codes of N cells of that row, "70 6E ..."
    local l n k o=""
    for n in 1 2 3 4 5; do l=$(grep -m1 "^TMCR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done
    l=$(sed 's/^[^|]*|//' <<< "$l")
    for (( k = $2; k < $2 + $3; k++ )); do o="$o ${l:$(( k * 4 )):2}"; done
    echo "${o# }"
}
col0() { local r o=""; for r in 0 1 2 3; do o="$o $(codes "$r" 0 1)"; done; echo "${o# }"; }
tkey() { key "$@"; wait_for 0.4 "key $*"; dk_park; dk_settle; }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
dd_pick 2 2 # KIND: PETSCII
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 1.0 "a PETSCII layer"; dk_park; dk_settle

# 1 row 0: corner, corner, upper half, checker
tkey F1; tkey F2; tkey alt+F6; tkey F5; tkey F2
[[ "$(codes 0 0 4)" == "70 6E E2 66" ]] && pass "row 0: \$70 \$6E \$E2 \$66" || { fail "row 0 typed [$(codes 0 0 4)] (want 70 6E E2 66)"; exit 0; }

# mark the four cells
cell_px 0 0; click "$CX" "$CY"; wait_for 0.4 "cursor"; dk_park
tkey shift+Right; tkey shift+Right; tkey shift+Right

# 2 X
tkey x
[[ "$(codes 0 0 4)" == "E6 E2 70 6E" ]] && pass "X: E6 E2 70 6E (corners swapped, the checker its reversed twin)" || fail "x: row 0 [$(codes 0 0 4)] (want E6 E2 70 6E) TMFL $(grep -m1 '^TMFL ' "$DK_DUMP")"
screenshot "textmode-petscii-flip-x"

# 3 Y
tkey y
[[ "$(codes 0 0 4)" == "66 62 6D 7D" ]] && pass "Y: 66 62 6D 7D (upper half -> lower, top corners -> bottom)" || fail "y: row 0 [$(codes 0 0 4)] (want 66 62 6D 7D)"

# 4 R
tkey r
[[ "$(col0)" == "E6 61 70 6D" ]] && pass "R: a column E6 61 70 6D (lower half -> left half, corners a quarter on)" || fail "r: column 0 [$(col0)] (want E6 61 70 6D), row 0 [$(codes 0 0 4)]"
screenshot "textmode-petscii-flip-r"

assert_no_crash
draw_quit
