#!/bin/bash
# =============================================================================
# charmap-zoom-readable.sh - QA test: zoomed out, the character map still shows characters
#   (Rick 2026-12-27: "character map is not displaying any characters": CHARMAP_ZOOM_LEVEL=.5 drew
#   the 8 px font as 2-3 dots a letter)
#   an 8 px font at 50%: the cells stay at 6 x 8 or more; the wheel does not go lower; an 8x16
#   ANSI layer goes to 75%, and its characters are averaged (more than two colours), not dropped
# Dump: CMAP scrollY maxY rows cellH rowStep gridY panelY2 pageH hover; P charmap shown dock x y w h
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CHARMAP_VISIBLE=1 TEXTMODE_SHOW_CHARMAP=TRUE CHARMAP_ZOOM_LEVEL=0.5
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== the character map stays readable ==="
cm() { read -r _ _ _ ROWS CH _ GY _ <<< "$(grep -m1 '^CMAP ' "$DK_DUMP")"; dk_p charmap; }
settle() { wait_for 0.8 "$1"; dk_park; dk_settle; cm; }
colours() { snap_region $(( P_X + 2 )) "$GY" $(( P_W - 12 )) $(( CH * 6 )) "$1"; magick "$SNAP_RESULT" -format '%k' info: 2>/dev/null || convert "$SNAP_RESULT" -format '%k' info:; }
dk_begin; key t; settle "text tool"
(( CH >= 8 )) && pass "an 8 px font at 50%: cells $CH px high" || { fail "cells only $CH px high"; screenshot "cmr-fail"; }
screenshot "cmr-text"; C0=$CH
ctrl_scroll_down $(( P_X + P_W / 2 )) $(( GY + 20 )) 2; settle "wheel down"
[[ "$CH" == "$C0" ]] && pass "the wheel stops there" || fail "cells $CH, were $C0"
read -r _ _ x y w <<< "$(grep -m1 '^TMBC 1 ' "$DK_DUMP")"; click $(( x + w / 2 )) $(( y + 6 )); settle "TEXTMODE on"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle "an ANSI layer"
(( CH >= 11 && CH <= 13 )) && pass "8x16 at 50%: drawn at 75%, $CH px high" || fail "8x16: $CH px high (want 12)"
K=$(colours "cmr-ansi"); (( K > 5 )) && pass "averaged ($K shades)" || fail "$K colours: strokes dropped"
screenshot "cmr-ansi"
assert_no_crash
