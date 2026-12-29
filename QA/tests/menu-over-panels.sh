#!/bin/bash
# =============================================================================
# menu-over-panels.sh - a menu open over a panel has the pointer: what is under it in the
# panel is not lit and says no hint (CUSTOMIZE TOOLBARS did, 2026-12-26: its bottom line
# told of the box under the menu; the BROWSER lit the file under it).
# QA-DISPLAY-SCALE: 2
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt WORKSPACES_DIR=QA/.tbed-ws TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE BROWSER_VISIBLE=1 BROWSER_DEFAULT_VIEW_MODE=1
# =============================================================================
source "$DRAW_ROOT/QA/tbed-lib.sh"
source "$DRAW_ROOT/QA/menu-lib.sh"
source "$DRAW_ROOT/QA/file-window-lib.sh"
FW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.brf"
info "=== a menu over a panel ==="
tb_reset_ws; dk_begin
over_y() { # Y H - a row of the open menu whose middle is within them -> PX PY
    read -r PX PY <<< "$(awk -v a="$1" -v h="$2" '$1=="MROW" && $2==0 && $8==0 {y=$6+5; if (y>=a+2 && y<=a+h-2) {print $5+int($7/2), y; exit}}' "$DK_DUMP")"
    [[ -n "$PY" ]]
}

info "--- the BROWSER, the EDIT menu over its list ---"
D="/tmp/draw-qa-mop-$$"; mkdir -p "$D"; for n in 1 2 3 4 5 6; do magick -size 8x8 xc:red "PNG32:$D/$n.png"; done
fw_click CTYPE; key ctrl+a; type_text "$(native_path "$D" 2>/dev/null || echo "$D")"; key Return; wait_for 0.6 "its folder"; dk_park; dk_settle; fw_read
mn_open edit; read -r MX MW <<< "$(awk '$1=="MROW" && $2==0 && $8==0 {print $5, $7; exit}' "$DK_DUMP")"
OK=0
while read -r x y w h; do # a file's row with a menu row over it, and its right end free of the menu
    (( x + w > MX + MW + 24 && x < MX + MW - 10 )) && over_y "$y" "$h" && { OK=1; PX=$(( x + 12 )); break; }
done <<< "$(awk '/^FLWI /{print $3,$4,$5,$6}' <<< "$FWT")"
if (( OK )); then
    RX=$(( MX + MW + 6 )); RW=$(( x + w - RX - 2 ))
    hover $(( MX + 10 )) 6; wait_for 0.4 "off the rows"; snap_region "$RX" "$y" "$RW" "$h" "row-rest"; A=$SNAP_RESULT
    hover "$PX" "$PY"; wait_for 0.5 "on the menu's row, a file under it"; dk_settle; snap_region "$RX" "$y" "$RW" "$h" "row-menu"; B=$SNAP_RESULT; screenshot "menu-over-browser"
    assert_regions_same "$A" "$B" "the file under the menu is not lit" 40
    key Escape; wait_for 0.3 "closed"; key Escape; wait_for 0.2 "closed"
    hover "$PX" $(( y + h / 2 + 2 )); hover $(( PX + 4 )) $(( y + h / 2 )); wait_for 0.5 "on the file"; dk_settle; snap_region "$RX" "$y" "$RW" "$h" "row-on"
    assert_regions_differ "$A" "$SNAP_RESULT" "with the menu gone it is lit"
else
    fail "no file's row under the EDIT menu (menu $MX $MW)"; key Escape; key Escape
fi

info "--- CUSTOMIZE TOOLBARS, the EDIT menu over its FIND ---"
tb_open
tb_ctl search; SX=$CX; SY=$CY; tb_ctl title
dk_drag "$CX" "$CY" $(( CX + MX + MW / 2 - SX )) $(( CY + 100 - SY )); wait_for 0.5 "moved"; dk_settle
read -r _ _ TX TY TW TH <<< "$(grep '^TBC title ' "$DK_DUMP")"; read -r _ _ UX UY UW UH <<< "$(grep '^TBC undo ' "$DK_DUMP")"
read -r _ _ FX FY FW FH <<< "$(grep '^TBC search ' "$DK_DUMP")"
hint() { snap_region $(( TX + 6 )) $(( UY - 16 )) 180 12 "$1"; }
mn_open edit
if over_y "$FY" "$FH" && (( PX > FX && PX < FX + FW )); then
    hover $(( MX + 10 )) 6; wait_for 0.4 "off the rows"; hint "hint-rest"; A=$SNAP_RESULT
    hover "$PX" "$PY"; wait_for 0.5 "on the menu's row, FIND under it"; dk_settle; hint "hint-menu"; B=$SNAP_RESULT; screenshot "menu-over-toolbars"
    assert_regions_same "$A" "$B" "no hint of the box under the menu" 40
    key Escape; wait_for 0.3 "closed"; key Escape; wait_for 0.2 "closed"
    hover "$PX" $(( FY + FH / 2 + 2 )); hover $(( PX + 4 )) $(( FY + FH / 2 )); wait_for 0.5 "on FIND"; dk_settle; hint "hint-on"
    assert_regions_differ "$A" "$SNAP_RESULT" "with the menu gone FIND says what it is for"
else
    fail "FIND ($FX $FY $FW $FH) is not under the EDIT menu ($MX $MW)"; screenshot "menu-over-none"; key Escape; key Escape
fi
tb_reset_ws; rm -rf "$D"
assert_no_crash
assert_window_exists
