#!/bin/bash
# =============================================================================
# textmode-petscii-bg.sh — QA test: PETSCII background modes (R4-24, Rick
# 2026-12-07): BG: [FREE / ONE / ECM] and [SCREEN...] on the Text bar.
#
#   1 a PETSCII layer (FREE): A on blue, B on yellow - each cell its own BG
#   2 BG: ONE: the screen colour (the most used BG, blue) behind every cell -
#     B's BG shows blue; the cells keep yellow (TMBG mode 1, bg0 6)
#   3 [SCREEN...] > BG 0 > RED: the whole screen red; Ctrl+Z: blue again
#   4 ONE: Ctrl+Right (next BG) sets the screen colour too (POKE 53281)
#   5 ECM: B's yellow is a screen colour (BG 1) - it shows yellow again
#   6 FREE: back as it was, nothing lost
#
# Dump: TMBC id x y w; TMBDD x y w h (the open list, 12 px rows); TMBG mode
# bg0 bg1 bg2 bg3; TMK fg bg; CANVR x y w h; the .modal file.
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=1 TEXTMODE_PETSCII_BG=6 TEXTMODE_PETSCII_BG_MODE=0
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: PETSCII BG modes ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
bg_read() { read -r _ BG_MODE BG0 BG1 BG2 BG3 _ <<< "$(grep -m1 '^TMBG ' "$DK_DUMP")"; }
dd_pick() { # CONTROL ROW: open that control's list, click the row
    local l x y w h
    tm_ctl "$1" || { fail "no control $1"; return 1; }
    click "$CX" "$CY"; wait_for 0.6 "list $1"; dk_park; dk_settle
    l=$(grep -m1 '^TMBDD ' "$DK_DUMP") || { fail "list $1 did not open"; return 1; }
    read -r _ x y w h <<< "$l"
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.8 "row $2"; dk_park; dk_settle; bg_read
}
modal_row() { local l x y w h; RX=""; l=$(grep -m1 "^ROW $1 " "$DK_DUMP.modal" 2>/dev/null | tr -d '\r'); [[ -n "$l" ]] || return 1; read -r _ _ x y w h <<< "$l"; RX=$(( x + w / 2 )); RY=$(( y + h / 2 )); }
cell_bg() { # COL: the RRGGBB at the top left pixel of cell (COL, 0) - background in A and B
    local z x y
    read -r _ CV_X CV_Y CV_W _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
    x=$(( CV_X + ($1 * 8) * CV_W / 320 + CV_W / 640 )); y=$(( CV_Y + CV_W / 640 ))
    snap_region "$x" "$y" 1 1 "cell$1"
    magick "$SNAP_RESULT" -format '%[hex:p{0,0}]' info: 2>/dev/null | cut -c1-6 | tr 'a-f' 'A-F'
}
BLUE=2E2C9B; YELLOW=EDF171; RED=813338; ORANGE=8E5029

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
dd_pick 2 2 # KIND: PETSCII
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a PETSCII layer"
type_text "A"; key ctrl+Right; wait_for 0.3 "BG next"; type_text "B"; wait_for 0.5 "typed"; dk_park; dk_settle; bg_read
read -r _ K_FG K_BG _ <<< "$(grep -m1 '^TMK ' "$DK_DUMP")"
[[ "$BG_MODE $K_BG" == "0 7" ]] && pass "a PETSCII layer, FREE; A on blue, B on yellow (BG 7)" || fail "start: TMBG [$(grep -m1 '^TMBG ' "$DK_DUMP")] TMK [$K_FG $K_BG]"
P0=$(cell_bg 0); P1=$(cell_bg 1)
[[ "$P0 $P1" == "$BLUE $YELLOW" ]] && pass "FREE: each cell its own BG ($P0 / $P1)" || fail "FREE pixels: $P0 $P1 (want $BLUE $YELLOW)"
tm_ctl 12 && pass "BG: on the Text bar (PETSCII)" || fail "no BG: control (TMBC 12): $(grep '^TMBC ' "$DK_DUMP" | tr '\n' ' ')"
tm_ctl 13 && fail "[SCREEN...] shows on FREE" || pass "no [SCREEN...] on FREE"
screenshot "petscii-bg-free"

# 2 ONE
dd_pick 12 1
P1=$(cell_bg 1)
[[ "$BG_MODE $BG0" == "1 6" && "$P1" == "$BLUE" ]] && pass "ONE: the screen colour (blue, the most used) behind B too ($P1)" || fail "ONE: TMBG $BG_MODE $BG0 pixel $P1"
tm_ctl 13 && pass "[SCREEN...] on ONE" || fail "no [SCREEN...] (TMBC 13) on ONE"
screenshot "petscii-bg-one"

# 3 [SCREEN...] > BG 0 > RED, then undo
rm -f "$DK_DUMP.modal"
tm_ctl 13 && { click "$CX" "$CY"; wait_for 0.8 "SCREEN menu"; }
if modal_row 100; then
    pass "SCREEN... lists BG 0"
    rm -f "$DK_DUMP.modal"; click "$RX" "$RY"; wait_for 0.8 "the colours"
    modal_row 2 && { click "$RX" "$RY"; wait_for 0.8 "red"; } || fail "no RED row: $(tr '\n' ' ' < "$DK_DUMP.modal" 2>/dev/null | cut -c1-200)"
else
    fail "SCREEN menu: $(tr '\n' ' ' < "$DK_DUMP.modal" 2>/dev/null | cut -c1-200)"
fi
dk_park; dk_settle; bg_read
P0=$(cell_bg 0); P1=$(cell_bg 1)
[[ "$BG0 $P0 $P1" == "2 $RED $RED" ]] && pass "BG 0 = RED: the whole screen red" || fail "red screen: bg0 $BG0 pixels $P0 $P1"
screenshot "petscii-bg-red"
key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle; bg_read
[[ "$BG_MODE $BG0" == "1 6" ]] && pass "Ctrl+Z: blue again" || fail "undo: TMBG $BG_MODE $BG0"

# 4 ONE: the BG keys set the screen colour
key ctrl+Right; wait_for 0.5 "BG next"; dk_park; dk_settle; bg_read
P0=$(cell_bg 0)
[[ "$BG0 $P0" == "8 $ORANGE" ]] && pass "ONE: Ctrl+Right sets the screen colour (orange)" || fail "BG key on ONE: bg0 $BG0 pixel $P0"
key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle; bg_read

# 5 ECM: yellow is screen colour 1 (from FREE -> ONE's pick)
dd_pick 12 2
P0=$(cell_bg 0); P1=$(cell_bg 1)
[[ "$BG_MODE" == 2 && "$P0 $P1" == "$BLUE $YELLOW" ]] && pass "ECM: B's yellow is a screen colour (BG 1: $BG1) - shows ($P0 / $P1)" || fail "ECM: TMBG [$BG_MODE $BG0 $BG1 $BG2 $BG3] pixels $P0 $P1"
screenshot "petscii-bg-ecm"

# 6 FREE
dd_pick 12 0
P0=$(cell_bg 0); P1=$(cell_bg 1)
[[ "$BG_MODE $P0 $P1" == "0 $BLUE $YELLOW" ]] && pass "FREE again: as it was" || fail "FREE: mode $BG_MODE pixels $P0 $P1"
assert_no_crash
assert_window_exists
draw_quit; draw_settle
info "=== PETSCII BG modes done ==="
