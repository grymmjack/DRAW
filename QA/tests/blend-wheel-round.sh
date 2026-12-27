#!/bin/bash
# =============================================================================
# blend-wheel-round.sh - with THE WHEEL GOES ROUND AT THE ENDS on (Settings > GENERAL,
#   BLEND_WHEEL_ROUND; off = hard stops: layer-bar.sh, layer-effects-lanes.sh) the wheel over a blend
#   mode goes from NORMAL to LUMINOSITY and back: the Layers panel's bar, a live effect's BLEND
# Dump: LFXE n kind on mix blend name; LPBAR (see layer-bar.sh)
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt BLEND_WHEEL_ROUND=TRUE LAYER_PANEL_BAR=1 LAYER_PROPS_PANEL=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== blend modes: the wheel goes round ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "round-fail"; }; }
bar() { read -r _ B_WHERE B_Y B_H B_BX B_BW B_EX B_LX B_SX B_SW B_MODE B_OP B_VIS B_LOCK B_HOT <<< "$(grep -m1 '^LPBAR ' "$DK_DUMP")"; }
BY() { echo $(( B_Y + B_H / 2 )); }
fxb() { awk '$1 == "LFXE" && $2 == 1 {print $6}' "$VX_DUMP"; }
magick -size 64x48 xc:none -fill '#C86432' -draw 'rectangle 20,10 39,29' "$VX/in.png"
DRAW_EXTRA_ARGS="$VX/in.png --effect INVERT"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; dk_begin; vx_settle
bar; is "$B_MODE" 0 "the layer: NORMAL"
scroll_up $(( B_BX + B_BW / 2 )) "$(BY)"; wait_for 0.5 "up"; vx_settle; bar; is "$B_MODE" 18 "up from NORMAL: LUMINOSITY"
scroll_down $(( B_BX + B_BW / 2 )) "$(BY)"; wait_for 0.5 "down"; vx_settle; bar; is "$B_MODE" 0 "down again: NORMAL"
read -r _ _ X Y W H <<< "$(grep -m1 '^LPPB BLEND_1 ' "$VX_DUMP")"
scroll_up $(( X + W / 2 )) $(( Y + H / 2 )); wait_for 0.6 "up"; vx_settle; is "$(fxb)" 18 "a live effect: LUMINOSITY"
scroll_down $(( X + W / 2 )) $(( Y + H / 2 )); wait_for 0.6 "down"; vx_settle; is "$(fxb)" 0 "and NORMAL"
assert_no_crash; draw_quit; draw_settle; vx_done
