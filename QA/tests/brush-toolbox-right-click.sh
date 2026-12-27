#!/bin/bash
# =============================================================================
# brush-toolbox-right-click.sh - QA test: a right-click on the toolbox's Brush shows / hides the
#   BRUSH PALETTE (Rick 2026-12-27), whichever tool is in use; the tool stays
# Dump: BTN toolbox slot kind action name x y w h; P brushes shown ...
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE BRUSH_PANEL=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== right-click on the Brush ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "brc-fail"; }; }
pal() { local v; v="$(grep -m1 '^BSP ' "$DK_DUMP" | cut -d' ' -f2)"; echo "$(( ${v:-0} != 0 ))"; }
rc() { right_click "$BX" "$BY"; wait_for 0.8 "right-click"; dk_park; dk_settle; }
dk_begin; dk_park; dk_settle
awk '$1 == "BTN" && $2 == "toolbox"' "$DK_DUMP" | head -40
read -r BX BY <<< "$(awk '$1 == "BTN" && $2 == "toolbox" && tolower($0) ~ / brush / {print int($(NF-3) + $(NF-1) / 2), int($(NF-2) + $NF / 2); exit}' "$DK_DUMP")"
[[ -n "$BY" ]] && pass "the Brush at $BX $BY" || fail "no Brush in the toolbox"
is "$(pal)" 0 "no palette"
rc; is "$(pal)" 1 "right-click: the palette"; screenshot "brc-on"
rc; is "$(pal)" 0 "again: gone"
key l; wait_for 0.5 "Line"; snap_region $((BX - 8)) $((BY - 8)) 17 17 "brc-line-1"; A="$SNAP_RESULT"
rc; is "$(pal)" 1 "from the Line tool: the palette"
snap_region $((BX - 8)) $((BY - 8)) 17 17 "brc-line-2"; assert_regions_same "$A" "$SNAP_RESULT" "the Brush is not picked"
rc; is "$(pal)" 0 "and gone"
grep -q '^BRUSH_PANEL=FALSE' "$QA_CFG" && pass "saved" || fail "saved '$(grep '^BRUSH_PANEL=' "$QA_CFG")'"
assert_no_crash
