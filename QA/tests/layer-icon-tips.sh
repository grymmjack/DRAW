#!/bin/bash
# =============================================================================
# layer-icon-tips.sh — QA test: the Layers panel's eye and alpha lock tooltips
# say what a click does now (Rick 2026-12-13): HIDE THIS LAYER / SHOW THIS LAYER,
# ENABLE ALPHA LOCK / DISABLE ALPHA LOCK (GUI/TOOLTIP: TOOLTIP_SRC_LAYER_EYE 16,
# TOOLTIP_SRC_LAYER_LOCK 17; the zones = LAYER_PANEL_icon_at%, the click's).
# Dump: TIP active source idx |text.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=FALSE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

SRC_EYE=16; SRC_LOCK=17
EYE_X=$(( LP_X + 6 )); LOCK_X=$(( LP_X + 18 )); ROW0_Y=$(( LP_Y + 16 + 10 )) # row 0, a plain layer: eye 0-13, lock 14-23
tip_at() { # X Y -> TIP_ACT TIP_SRC TIP_TXT after resting there
    local l
    hover "$1" "$2"; wait_for 0.3 "rest"; hover $(( $1 + 1 )) "$2"; wait_for 2.0 "tooltip delay"
    dk_settle
    l=$(grep -m1 '^TIP ' "$DK_DUMP"); read -r _ TIP_ACT TIP_SRC _ <<< "$l"
    TIP_TXT=""; [[ "$l" == *"|"* ]] && TIP_TXT=${l#*|}
}
tip_is() { # SRC TEXT WHAT
    if (( TIP_ACT != 0 && TIP_SRC == $1 )) && [[ "$TIP_TXT" == "$2" ]]; then pass "$3: \"$2\""; else fail "$3: TIP '$TIP_ACT $TIP_SRC' [$TIP_TXT] (want $1 [$2])"; fi
}

info "=== Layers panel: the eye / lock tooltips ==="
dk_begin
dk_park; dk_settle

tip_at "$EYE_X" "$ROW0_Y"; tip_is $SRC_EYE "Hide this layer" "the eye of a shown layer"
screenshot "layer-tip-eye"
click "$EYE_X" "$ROW0_Y"; wait_for 0.5 "hide it"; dk_park
tip_at "$EYE_X" "$ROW0_Y"; tip_is $SRC_EYE "Show this layer" "the eye of a hidden layer"
click "$EYE_X" "$ROW0_Y"; wait_for 0.5 "show it again"; dk_park

tip_at "$LOCK_X" "$ROW0_Y"; tip_is $SRC_LOCK "Enable alpha lock" "the lock, off"
screenshot "layer-tip-lock"
click "$LOCK_X" "$ROW0_Y"; wait_for 0.5 "lock it"; dk_park
tip_at "$LOCK_X" "$ROW0_Y"; tip_is $SRC_LOCK "Disable alpha lock" "the lock, on"
click "$LOCK_X" "$ROW0_Y"; wait_for 0.5 "unlock"; dk_park

assert_no_crash
assert_window_exists
