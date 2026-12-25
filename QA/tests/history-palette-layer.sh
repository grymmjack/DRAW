#!/bin/bash
# =============================================================================
# history-palette-layer.sh — QA test: the History palette says which layer each step was on,
# and THIS LAYER keeps only the current layer's (Rick 2026-12-25: "yes, with a THIS LAYER
# button", "layer's name in each row: yes").
#   1. a dab on the Background, a new layer, two dabs on it: every row names its layer
#   2. THIS LAYER: only the new layer's steps; another layer made current: only its steps
#   3. a click on a filtered row goes to that state (the later steps of the other layer too)
#   4. a deleted layer's steps keep its name; THIS LAYER off: every row again
# Dump: HISTP ...; HISTPO only here; HISTPB b x y w; HISTPR row record name; HISTPL row |layer.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE HISTORY_PANEL=TRUE ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

DP_HISTORY=$(awk '$1=="CONST" && $2=="DP_HISTORY" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
hp_read() { dk_settle; read -r _ H_VIS H_X H_Y H_W H_H H_RH H_RF H_RA H_SC H_CUR H_LY H_LH H_BY H_HOV <<< "$(grep -m1 '^HISTP ' "$DK_DUMP")"; read -r _ H_ONLY H_HERE <<< "$(grep -m1 '^HISTPO ' "$DK_DUMP")"; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$DK_DUMP")"; }
vx() { surf "$DP_HISTORY"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_HISTORY"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
hp_btn() { local bx by bw; read -r _ _ bx by bw <<< "$(grep -m1 "^HISTPB $1 " "$DK_DUMP")"; click "$(vx $(( bx + bw / 2 )))" "$(vy $(( by + H_RH / 2 + 1 )))"; wait_for 0.6 "button $1"; dk_park; hp_read; }
hp_row() { click "$(vx $(( H_X + H_W / 2 )))" "$(vy $(( H_LY + 1 + ($1 - H_SC) * H_RH + H_RH / 2 )))"; wait_for 0.6 "row $1"; dk_park; hp_read; }
layers() { grep '^HISTPL ' "$DK_DUMP" | cut -d'|' -f2; }
dab() { click $(( CANVAS_CX + $1 )) "$CANVAS_CY"; wait_for 0.4 "dab"; }

info "=== History palette: layers ==="
dk_begin
hp_read; R0=$H_RA
key b; wait_for 0.3 "brush"
dab -40
key ctrl+shift+n; wait_for 0.6 "a new layer"
dab 0; dab 40; dk_park; hp_read
info "rows: $(grep '^HISTPR ' "$DK_DUMP" | cut -d' ' -f2,4- | tr '\n' '|') layers: $(layers | tr '\n' '|')"
NEW=$(layers | tail -1); BG=$(layers | sed -n "${R0}p")
[[ "$BG" == Background && -n "$NEW" && "$NEW" != "$BG" ]] && pass "each row names its layer ($BG, $NEW)" || fail "layers in the rows: '$BG', '$NEW'"
ALL=$H_RA
screenshot "history-layers"

# --- 2 ---
hp_btn 4
[[ "$H_ONLY" == 1 ]] && pass "THIS LAYER is on" || fail "THIS LAYER: HISTPO '$H_ONLY'"
[[ "$(layers | sort -u)" == "$NEW" ]] && (( H_RA < ALL && H_RA >= 3 )) && pass "only $NEW's steps ($H_RA rows of $ALL)" || fail "filtered: $H_RA rows of $ALL, layers $(layers | sort -u | tr '\n' '|')"
screenshot "history-this-layer"
dk_p layers; click $(( P_X + 45 )) $(( P_Y + 16 + 30 )); wait_for 0.6 "the Background's row"; dk_park; hp_read
if [[ "$(layers | sort -u)" == Background ]]; then pass "the Background current: its steps ($H_RA rows)"; else fail "on the Background: $(layers | sort -u | tr '\n' '|')"; fi
[[ "$H_HERE" == 0 ]] && pass "no row is the current state: that is on another layer" || fail "HISTPO here '$H_HERE'"

# --- 3 ---
park_mouse; snap_region $(( CANVAS_CX - 45 )) $(( CANVAS_CY - 5 )) 100 10 "his-before"; A=$SNAP_RESULT
hp_row 1
[[ "$H_HERE" == 1 && "$H_CUR" == 1 ]] && pass "a click on its row: that state" || fail "after the click: current $H_CUR here '$H_HERE'"
park_mouse; snap_region $(( CANVAS_CX - 45 )) $(( CANVAS_CY - 5 )) 100 10 "his-back"
assert_regions_differ "$A" "$SNAP_RESULT" "the later dabs of the other layer are undone too"
hp_btn 4
[[ "$H_ONLY" == 0 && "$H_RA" == "$ALL" && "$H_CUR" == "$R0" ]] && pass "THIS LAYER off: all $ALL rows, the first dab current" || fail "off: $H_RA rows of $ALL, current $H_CUR (want $R0)"
hp_row $(( ALL - 1 ))
park_mouse; snap_region $(( CANVAS_CX - 45 )) $(( CANVAS_CY - 5 )) 100 10 "his-fwd"
assert_regions_same "$A" "$SNAP_RESULT" "and forward again"
[[ "$(layers | tail -1)" == "$NEW" ]] && pass "the layer brought back has its name" || fail "after redo: '$(layers | tail -1)'"
assert_no_crash
info "=== History palette: layers done ==="
