#!/bin/bash
# =============================================================================
# aa-switch.sh - QA test: the anti-aliasing switch (PLANS/AA-EVERYWHERE.md step 1, TOOLS/AA)
#   (Rick 2026-12-27: "when that AA button is on in toolbox, EVERYTHING, i mean EVERYTHING gets AA
#   if it's off nope")
#   1. the button sets every anti-aliasing setting, on and off; PIXEL PERFECT on = all of them off
#   2. right-click on it: ANTI-ALIASING and PALETTE ONLY, on / off rows, the menu stays open; the
#      button shows a mark while PALETTE ONLY is on; the Edit menu has the row too
#   3. a vector layer keeps its own; the other way round too
#   (What it draws: aa-palette-only.sh. Layers that keep their own: aa-layers.sh.)
# Dump: AASW shown tools palette counts warp-hard clone-smooth wand vector text pixel-perfect
# QA-OPTIONS: WORKSPACE=default-2 TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt ANTIALIAS=FALSE AA_PALETTE_ONLY=FALSE WARP_HARD_PIXELS=TRUE CLONE_SMOOTH=FALSE WAND_ANTIALIAS=FALSE VECTOR_ANTIALIAS=FALSE SNAP_ALL=FALSE DEFAULT_BRUSH_SIZE=4 DEFAULT_BRUSH_SHAPE=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/menu-lib.sh"
vn_helpers
info "=== the anti-aliasing switch ==="
DOC="$VX/doc.draw"
magick -size 160x100 xc:none -fill '#0000A3' -draw 'rectangle 0,0 79,99' -type TrueColorAlpha "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; vx_relaunch "$DOC"
sw() { vx_settle; sed -n 's/^AASW //p' "$DK_DUMP"; }
info "--- 1. every setting at once ---"
w "$(sw)" "0 0 0 0 1 0 0 0 0 0" "as started: all off"
vx_cmd "toggle anti-aliasing"; w "$(sw)" "1 1 0 0 0 1 1 1 1 0" "ON: tools, warp, clone, wand, vectors, text"
key F6; wait_for 0.4 "Pixel Perfect"; w "$(sw)" "0 0 0 0 1 0 0 0 0 1" "PIXEL PERFECT on: all of them off"
vx_cmd "toggle anti-aliasing"; w "$(sw)" "1 1 0 0 0 1 1 1 1 0" "ON again: PIXEL PERFECT off"
vx_cmd "toggle anti-aliasing"; w "$(sw)" "0 0 0 0 1 0 0 0 0 0" "OFF: all off"

info "--- 2. the button's menu ---"
read -r _ _ _ _ _ _ BX BY BW BH <<< "$(grep -m1 "^BTN toolbox [0-9]* 2 958 " "$DK_DUMP")"
if [[ -z "$BX" ]]; then fail "no AA button in the toolbox"; else
    dk_park; dk_settle; snap_region $BX $BY $BW $BH "aa-plain"; PLAIN="$SNAP_RESULT"
    right_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); wait_for 0.5 "its menu"; dk_settle; screenshot "aa-switch-menu"
    dk_menu_has 958 && dk_menu_has 2146 && pass "ANTI-ALIASING and PALETTE ONLY" || fail "rows: $(grep DMENUR "$DK_DUMP" | tr '\n' '|')"
    dk_pick 2146 "PALETTE ONLY"; w "$(sw)" "0 0 1 0 1 0 0 0 0 0" "PALETTE ONLY set, waits for anti-aliasing"
    dk_menu_has 958 && pass "the menu stays open" || fail "the menu closed"
    dk_pick 958 "ANTI-ALIASING"; w "$(sw)" "1 1 1 1 0 1 1 1 1 0" "ANTI-ALIASING on from the menu: both count"
    dk_pick 958 "ANTI-ALIASING off"; dk_menu_shut; dk_park; dk_settle
    snap_region $BX $BY $BW $BH "aa-marked"; assert_regions_differ "$PLAIN" "$SNAP_RESULT" "PALETTE ONLY on: a mark on the button"
    screenshot "aa-switch-mark"
fi
mn_open edit; mn_row 0 2146 && w "$R_MARK $R_ON" "1 -1" "Edit > ANTI-ALIASING: PALETTE ONLY is ticked" || fail "no row in the Edit menu"
mn_click 0 2146; w "$(sw | cut -d' ' -f3)" 0 "... and turns it off"; dk_mb_close

info "--- 3. a layer that has its own ---"
cat > "$VX/v.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="48"><path d="M5 5L50 12L20 40Z" fill="#C20000"/></svg>
SVG
vx_run mv "${VX_NEW[@]}" --option VECTOR_ANTIALIAS=FALSE --vector-svg "$VX/v.svg" --export "$VX/v.draw"
vx_relaunch "$VX/v.draw"; vx_settle; info "vector document: $(sw) / $(grep -m1 '^VECM' "$DK_DUMP")"
A="$(sw | cut -d' ' -f1)"
vx_cmd "toggle anti-aliasing"; B="$(sw | cut -d' ' -f1)"
[[ "$A" != "$B" ]] && pass "on the vector layer the button is that layer's ($A -> $B)" || fail "shown $A, then $B"
w "$(sw | cut -d' ' -f2)" "$B" "... and the tools follow"
key ctrl+shift+n; wait_for 0.8 "a pixel layer"; vx_settle
V0="$(grep -m1 '^AAL' "$DK_DUMP")"; vx_cmd "toggle anti-aliasing"; vx_settle
w "$(grep -m1 '^AAL' "$DK_DUMP")" "$V0" "pressed on a pixel layer: the vector layer keeps its look"
vx_done
