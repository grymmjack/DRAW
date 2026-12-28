#!/bin/bash
# =============================================================================
# textmode-palette.sh - QA test: a TEXTMODE layer's own colors changed after it is drawn
#   (TOOLS/TM-PAL; Rick 2026-12-27): a double-click on a color, live on the canvas, CANCEL, undo,
#   STANDARD COLORS; REMAP TO PALETTE lists all 16 and changes them, the cells stay
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_TAB=DRAW
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
source "$DRAW_ROOT/QA/fx-window-lib.sh"
source "$DRAW_ROOT/QA/menu-lib.sh"
info "=== the layer's own colors ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "pal-fail"; }; }
# 10 solid blocks each: light red (12), yellow (14), white (15)
printf '\x1b[1;31m\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\x1b[1;33m\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\x1b[1;37m\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\x1b[0m\r\n\r\n\r\nX\r\n' > "$VX/three.ans"
printf 'GIMP Palette\nName: four\n#\n0 0 0 black\n0 200 0 green\n200 0 0 red\n255 255 0 yellow\n' > "$VX/four.gpl"
pal() { dk_settle; grep -m1 '^TMPAL ' "$DK_DUMP" | cut -d' ' -f$(( $1 + 3 )); }
paln() { dk_settle; grep -m1 '^TMPAL ' "$DK_DUMP" | cut -d' ' -f2; }
px() { local x y; read -r x y <<< "$(vx_xy "$1" 8)"; snap_region $(( x - 3 )) $(( y - 3 )) 6 6 "$2" >/dev/null; magick "$SNAP_RESULT" -format '%[hex:u.p{2,2}]' info: | cut -c1-6; }
CF="$DK_DUMP.clw"
clw() { tr -d '\r' < "$CF" 2>/dev/null | sed -n "s/^$1 \{0,1\}//p" | head -1; }
clw_on() { local i; for i in $(seq 1 40); do [[ "$(clw CLW)" == $1* ]] && return 0; sleep 0.1; done; return 1; }
clw_click() { local x y w h; read -r _ _ x y w h <<< "$(tr -d '\r' < "$CF" | grep -m1 "^CLWB $1 ")"; click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.4 "$1"; }
sw() { rm -f "$CF"; txp_at "PAL$1" && double_click "$PX" "$PY"; clw_on 1 && pass "a double-click on color $1: the color window" || { fail "no color window"; screenshot "pal-nowin"; }; }

DRAW_EXTRA_ARGS="--palette $VX/four.gpl $VX/three.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; dk_begin
edit() { click $(vx_xy 320 56); wait_for 0.5 "editing"; dk_park; dk_settle; }
key Escape; wait_for 0.3 "not editing"; key ctrl+0; wait_for 0.6 "fit"; edit; screenshot "pal-open"
N0=$(paln); info "at first: $(grep -m1 "^TMPAL" "$DK_DUMP") / $(grep -m1 "^TMK" "$DK_DUMP") / $(grep -m1 "^FG" "$DK_DUMP")"
is "$(pal 12) $(px 40 a0)" "FF5555 FF5555" "color 12 and its cells"
info "--- another color ---"
sw 12; clw_click HEX; key ctrl+a; type_text "3366CC"; wait_for 0.6 "typed"; screenshot "pal-live"
is "$(px 40 a1)" 3366CC "live: the canvas shows it while the window is open"
key Escape; [[ "$(clw CLW)" == 1* ]] && key Escape; clw_on 0; dk_park; wait_for 0.4 "cancelled"
is "$(pal 12) $(px 40 a2)" "FF5555 FF5555" "CANCEL: the old one back"
sw 12; clw_click HEX; key ctrl+a; type_text "3366CC"; clw_click OK; clw_on 0; dk_park; wait_for 0.4 "used"
is "$(pal 12) $(px 40 a3)" "3366CC 3366CC" "OK: every cell of color 12"
is "$(px 120 a4) $(paln)" "FFFF55 $N0" "the others stay, no color more"
info "$(grep -m1 "^TMPAL" "$DK_DUMP") / $(grep -m1 "^TMK" "$DK_DUMP")"; screenshot "pal-changed"
key ctrl+z; wait_for 0.5 "undo"; is "$(pal 12) $(px 40 a5) $(paln)" "FF5555 FF5555 16" "one undo"
key ctrl+y; wait_for 0.5 "redo"; is "$(pal 12) $(px 40 a6)" "3366CC 3366CC" "redo"
txp_click STDPAL; is "$(pal 12) $(px 40 a7)" "FF5555 FF5555" "STANDARD COLORS"
txc STDPAL && fail "STANDARD COLORS is still there" || pass "... and its button is gone"
info "--- REMAP TO PALETTE ---"
key Escape; wait_for 0.3 "not editing"
fx_open "Remap to Palette" REMAP-TO-PALETTE; screenshot "pal-remap"
is "$(fx_f RMP 1)" 16 "all 16 colors are listed"
for c in FF5555 FFFF55 FFFFFF 0000AA AAAAAA; do grep -q "^RMPC [0-9]* $c " <<< "$FX" && pass "$c is one" || fail "$c is not listed"; done
G12="$(awk '$3=="FF5555" {print $5}' <<< "$FX")"; G15="$(awk '$3=="FFFFFF" {print $5}' <<< "$FX")"
fx_click OK; dk_park; wait_for 0.6 "remapped"; is "$(px 40 b0)" "$G12" "OK: the cells"; edit
is "$(pal 12) $(px 40 b1)" "$G12 $G12" "OK: color 12 and its cells"
is "$(pal 15) $(px 200 b2)" "$G15 $G15" "color 15 and its cells"
is "$(paln)" 16 "still 16 colors"; screenshot "pal-remapped"
key Escape; wait_for 0.3 "not editing"; key ctrl+z; wait_for 0.6 "undo"; edit; is "$(pal 12) $(px 40 b3) $(pal 15)" "FF5555 FF5555 FFFFFF" "one undo: colors and cells"
info "--- while it is being edited ---"
click $(vx_xy 320 56); wait_for 0.3 "editing"
mn_open palette && mn_click 0 1516; for i in $(seq 1 60); do fx_read; [[ "$FX_ON" == 1 ]] && break; sleep 0.1; done; fx_idle
fx_click OK; dk_park; wait_for 0.6 "remapped"
is "$(pal 12) $(px 40 c1) $(paln)" "$G12 $G12 16" "the same"
key ctrl+z; wait_for 0.5 "undo"; is "$(pal 12) $(px 40 c0)" "FF5555 FF5555" "Ctrl+Z while editing"
key ctrl+y; wait_for 0.5 "redo"
click $(vx_xy 4 40); wait_for 0.5 "at row 2"; type_text "Q"; wait_for 0.4 "typed"; dk_park; is "$(pal 12) $(px 40 c2)" "$G12 $G12" "typing after it keeps the new colors"
assert_no_crash
vx_done
