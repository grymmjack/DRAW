#!/bin/bash
# =============================================================================
# textmode-charmap-zoom.sh — QA test: on an ANSI TEXTMODE layer the character
# map draws the character hovered (else picked) big above its page bar (Rick
# 2026-12-13: "can i also get a bigger zoomed in version of the character under
# here? for all textmodes"). The PETSCII view's is in charmap-petscii.sh.
#   1 no TEXTMODE layer: no zoom
#   2 an ANSI layer: the map gives room for it; nothing picked yet
#   3 a click on "A" (65): typed, and drawn big (2x or more), below the grid
#   4 a hover over "B" (66) shows B; parked again, A
# Dump: CMZ code x y scale; CMAPV x y w h (cell 65 as drawn, viewport px);
# CMAP scrollY maxY rows cellH rowStep gridY panelY2 pageH hover; TMC ...
# QA-TIMEOUT: 90
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=TRUE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: the character map's zoomed character (ANSI) ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
zoom() { read -r _ Z_CODE Z_X Z_Y Z_K _ <<< "$(grep -m1 '^CMZ ' "$DK_DUMP")"; [[ -n "$(grep -m1 '^CMZ ' "$DK_DUMP")" ]] || { Z_CODE=""; Z_K=0; }; }
settle() { wait_for "${1:-0.5}" "${2:-settle}"; dk_park; dk_settle; zoom; }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; settle

# 1 no TEXTMODE layer
[[ "$Z_K" == 0 ]] && pass "no TEXTMODE layer: no zoom" || fail "zoom without a TEXTMODE layer: CMZ [$(grep -m1 '^CMZ ' "$DK_DUMP")]"

# 2 an ANSI layer
tm_ctl 1 && { click "$CX" "$CY"; settle 0.6 "TEXTMODE on"; }
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle 1.0 "an ANSI layer"
[[ -n "$(grep -m1 '^TMG ' "$DK_DUMP")" ]] && pass "an ANSI TEXTMODE layer" || { fail "no TEXTMODE layer"; exit 0; }

# 3 click A in the map
read -r _ V_X V_Y V_W V_H _ <<< "$(grep -m1 '^CMAPV ' "$DK_DUMP")"
[[ -n "$V_X" ]] || { fail "no CMAPV (the map's cell 65)"; exit 0; }
click $(( V_X + V_W / 2 )) $(( V_Y + V_H / 2 )); settle 0.6 "click A"
read -r _ _ _ C_CODE _ <<< "$(grep -m1 '^TMC ' "$DK_DUMP")"
read -r _ _ _ _ _ _ M_GY M_PY2 M_PH _ <<< "$(grep -m1 '^CMAP ' "$DK_DUMP")"
[[ "$C_CODE" == 65 ]] && pass "the click typed A" || fail "the click typed $C_CODE (want 65)"
[[ "$Z_CODE" == 65 && "$Z_K" -ge 2 ]] && pass "A drawn big (x$Z_K)" || fail "zoom after the click: CMZ [$(grep -m1 '^CMZ ' "$DK_DUMP")]"
[[ -n "$M_PY2" && "$Z_Y" -lt $(( M_PY2 - M_PH )) && "$Z_Y" -gt "$M_GY" ]] && pass "the zoom sits above the page bar, below the grid's top" || fail "zoom y $Z_Y (grid y $M_GY, panel bottom $M_PY2, page bar $M_PH)"
screenshot "textmode-charmap-zoom-a"

# 4 hover B, then away
hover $(( V_X + V_W + V_W / 2 + 1 )) $(( V_Y + V_H / 2 )); wait_for 0.5 "hover B"; dk_settle; zoom
[[ "$Z_CODE" == 66 ]] && pass "hovering B shows B" || fail "hover: CMZ [$(grep -m1 '^CMZ ' "$DK_DUMP")] (want 66)"
settle 0.4 "parked"
[[ "$Z_CODE" == 65 ]] && pass "parked: the picked A again" || fail "parked: CMZ [$(grep -m1 '^CMZ ' "$DK_DUMP")] (want 65)"

assert_no_crash
draw_quit
