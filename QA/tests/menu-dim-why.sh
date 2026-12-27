#!/bin/bash
# =============================================================================
# menu-dim-why.sh - QA test: a dimmed menu row says why (MENUBAR_why$; Rick 2026-12-27: "it should dim
#   to show it's not available, and explain why with tooltip - no 3D layers in doc")
#   a document without them: VIEW > PANELS > 3D, FILL AND STROKE ... CODE are dimmed, LIVE EFFECTS and
#   SLICES are not; resting on 3D shows the reason, a click does nothing; with a 3D layer it is a row
#   like the others and has no tooltip
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=FALSE TOOLTIP_HOVER_DELAY_MS=300 HELP_CARD_ENABLED=FALSE LAYER_PROPS_PANEL=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/menu-lib.sh"
info "=== A dimmed menu row says why ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "dimwhy-fail"; }; }
use() { awk '$1=="MROW" && $4>=2970 && $4<=2977 {printf "%s ", ($9 ? 1 : 0)}' "$DK_DUMP"; }
tip() { local i t; for i in $(seq 1 12); do wait_real 0.2 "the tooltip" >&2; t="$(grep -m1 '^TIP ' "$DK_DUMP")"; [[ "$t" == "TIP -1 19 "* ]] && { echo "${t#*|}"; return; }; done; }
dk_begin; dk_settle
mn_open view; mn_hover 0 "PANELS"
is "$(use)" "0 0 0 0 0 0 1 1 " "3D to CODE dimmed, LIVE EFFECTS and SLICES not"
mn_hover 1 "3D"; mn_hover 1 "RIP"; mn_hover 1 2970
is "$(tip)" "NO 3D LAYERS IN THIS DOCUMENT / LAYER > NEW LAYER OF KIND > NEW 3D LAYER MAKES ONE" "resting on 3D"
screenshot "menu-dim-why"
mn_click 1 2970; is "$(grep -m1 '^LPP ' "$DK_DUMP" | cut -d' ' -f2)" 0 "a click does nothing"
key Escape Escape; wait_for 0.3 "closed"; dk_park; dk_settle
key question; wait_for 1.0 "palette"; type_text "new 3d layer"; wait_for 0.6 "filtered"; key Return; wait_for 1.5 "a 3D layer"; dk_park; dk_settle
mn_open view; mn_hover 0 "PANELS"
is "$(use)" "1 0 0 0 0 0 1 1 " "with a 3D layer: 3D can be picked"
mn_hover 1 2970; is "$(tip)" "" "and has no tooltip"
key Escape Escape; assert_no_crash
