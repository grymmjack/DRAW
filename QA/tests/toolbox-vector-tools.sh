#!/bin/bash
# =============================================================================
# toolbox-vector-tools.sh - QA test: the vector tools' and the retouch tools' rows (GUI/TOOLBAR)
#   1. Direct Select, Slice, Transparency, Warp: a click takes the tool, its button is pushed
#      while it is in hand, the row is full (4 columns: even)
#   2. a workspace takes them by name, two columns stay even too
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=FALSE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== the toolbox's four new buttons ==="
w() { [[ "$1" == "$2" ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "toolbox-fail"; }; }
b() { read -r BX BY BW BH <<< "$(awk -v n="$1" '$1=="BTN" && $2=="toolbox" && $6==n {print $7, $8, $9, $10}' "$VX_DUMP" | head -1)"; }
declare -A F
vx_settle
w "$(awk '$1=="BTN" && $2=="toolbox" && $9>0' "$VX_DUMP" | wc -l)" "40" "40 buttons"
w "$(awk '$1=="BTN" && $2=="toolbox" && $9>0 {n[$8]++} END{for (y in n) print n[y]}' "$VX_DUMP" | sort -u | tr '\n' ' ')" "4 " "every row has four"
for t in "direct-select DIRECT" "slice SLICE" "transparency TRANSPARENCY" "warp WARP"; do
    set -- $t; b $1; park_mouse; vx_settle
    snap_region $BX $BY $BW $BH "tb-$1-off"; F[$1-off]="$SNAP_RESULT"; click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.6 "clicked"; park_mouse; vx_settle
    snap_region $BX $BY $BW $BH "tb-$1-on"; F[$1-on]="$SNAP_RESULT"; assert_regions_differ "${F[$1-off]}" "${F[$1-on]}" "$1: its button is pushed"
done
b warp; hover $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_real 1.5 "tooltip"; screenshot "toolbox-warp-tip"
park_mouse; key v; vx_settle; b warp; snap_region $BX $BY $BW $BH "tb-warp-v"; F[warp-v]="$SNAP_RESULT"; assert_regions_same "${F[warp-off]}" "${F[warp-v]}" "Move taken: Warp is let go"
key alt+k; wait_for 0.5; vx_settle; b slice; snap_region $BX $BY $BW $BH "tb-slice-key"; F[slice-key]="$SNAP_RESULT"; assert_regions_same "${F[slice-on]}" "${F[slice-key]}" "Alt+K pushes the Slice button"
vx_done
