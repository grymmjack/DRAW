#!/bin/bash
# =============================================================================
# textmode-draw-kind.sh — QA test: a saved PETSCII picture opens as PETSCII.
#
# Rick 2026-12-13: a PETSCII .draw came back with the TEXTMODE bar / panel on
# ANSI 80 X 25 (the cfg's next-layer kind) until the layer was edited. Opening
# it now takes the TEXTMODE layer's KIND / CANVAS / FONT (TM_adopt_settings,
# from DRW_load_binary).
#
# Dump (the dock dump): TMB on kind canvas fontSel ice nine dd editSlot;
# TMG slot cols rows cellW cellH kind ice nine curCol curRow |font.
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

tm_read() { read -r _ TM_ON TM_KIND TM_CANVAS TM_FONTSEL _ _ _ TM_SLOT _ <<< "$(grep -m1 '^TMB ' "$DK_DUMP")"; tg_read; cv_read; }
tm_ctl() { # ID -> CX CY: the control's centre (viewport px); empty when not shown
    local l; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; CY=""
    [[ -n "$l" ]] || return 1
    read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 ))
}
tm_click() { tm_ctl "$1" || { fail "control $1 not shown"; return 1; }; click "$CX" "$CY"; wait_for 0.4 "click control $1"; dk_park; dk_settle; tm_read; }
tm_pick() { # CONTROL ROW: open its list, click row ROW
    local x y w h; tm_click "$1" || return 1
    read -r _ x y w h <<< "$(grep -m1 '^TMBDD ' "$DK_DUMP")"
    [[ -n "$h" ]] || { fail "control $1: no list"; return 1; }
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.4 "pick row $2"; dk_park; dk_settle; tm_read
}
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH G_KIND _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
cv_click() { # canvas px X Y -> click there on screen
    cv_read; click $(( CR_X + $1 * CR_W / CV_W )) $(( CR_Y + $2 * CR_H / CV_H )); wait_for 0.4 "click canvas $1,$2"; dk_park; dk_settle; tm_read
}
tkey() { key "$@"; wait_for 0.25 "key $*"; dk_park; dk_settle; tm_read; }
ttype() { type_text "$1"; wait_for 0.5 "type $1"; dk_park; dk_settle; tm_read; }

TM_DIR="/tmp/draw-qa-tmkind-$$"; mkdir -p "$TM_DIR"
magick -size 320x200 xc:none "PNG32:$TM_DIR/pet.png"
draw_quit; draw_settle
DRAW_EXTRA_ARGS="$TM_DIR/pet.png"; draw_launch 15; wait_for 1.5 "pet.png loaded"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
tm_click 1; tm_pick 2 2; cv_click 20 20
[[ "$G_COLS $G_ROWS $G_KIND" == "40 25 2" ]] && pass "a PETSCII layer: 40 x 25, kind 2" || fail "PETSCII layer: $G_COLS x $G_ROWS kind $G_KIND"
ttype "AB"; tkey Escape
tkey ctrl+s; wait_for 1.5 "saved"
draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "pet.png reopened"; assert_no_crash
dk_begin; dk_park; dk_settle; tm_read
[[ "$TM_KIND $TM_CANVAS $TM_FONTSEL" == "2 2 2" ]] && pass "reopened, not editing: the TEXTMODE bar says PETSCII 40 X 25, the PETSCII font" || fail "reopened: bar kind $TM_KIND canvas $TM_CANVAS font $TM_FONTSEL (want 2 2 2) [$(grep -m1 '^TMB ' "$DK_DUMP")]"
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
cv_click 20 20
[[ "$G_KIND $G_COLS $TM_KIND" == "2 40 2" ]] && pass "editing it: still PETSCII" || fail "editing: layer kind $G_KIND cols $G_COLS bar kind $TM_KIND"
tkey Escape
assert_no_crash
rm -rf "${TM_DIR:?}"
draw_quit; draw_settle
DRAW_EXTRA_ARGS=""
