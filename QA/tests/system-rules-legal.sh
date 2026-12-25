#!/bin/bash
# =============================================================================
# system-rules-legal.sh - MAKE LEGAL FOR <SYSTEM> (PLANS/SYSTEM-RULES.md build
# step 4, GUI/SYSLEGAL + CORE/SYSRULES-EDIT SYSE_legal_img& / SYSE_clashes&):
#   1. --new zx with the rules OFF, three colours stroked through the same cells:
#      they clash. The [SYSTEM] chip turns the rules on - the picture breaks them,
#      so MAKE LEGAL opens by itself (D6) on EACH LAYER, BEFORE counting the same
#      cells SHOW CLASHES does and AFTER counting none. CANCEL (Esc): the picture
#      is untouched.
#   2. Image > MAKE LEGAL FOR ZX (the command palette): opens on CURRENT LAYER;
#      ORDERED dither and EACH LAYER are picked; OK: no clash is left.
#   3. one undo puts the clashes back.
# Dumps: <dump>.legal SLD open result mode dither before after changed targets,
#        SLC name x y w h; SYSC clashes stale show (CORE/SYSRULES-EDIT).
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== System rules: MAKE LEGAL ==="

SL_F="$DK_DUMP.legal"
se_read() { hover 300 250; wait_for 0.3 "render"; hover 306 252; dk_settle; wait_for 0.4 "clashes"; hover 300 250; dk_settle
    read -r _ C_N C_STALE C_SHOW <<< "$(grep -m1 '^SYSC ' "$DK_DUMP")"
    read -r _ Y_ACT Y_ON Y_CX Y_CW _ <<< "$(grep -m1 '^SYSD ' "$DK_DUMP")"; }
se_s() { echo "clashes $C_N stale $C_STALE show $C_SHOW | SYSD active $Y_ACT on $Y_ON"; }
sld() { L_OPEN=""; read -r _ L_OPEN L_RES L_MODE L_DITH L_BEF L_AFT L_CHG L_TN <<< "$(grep -m1 '^SLD ' "$SL_F" 2>/dev/null)"; }
sl_s() { echo "SLD open $L_OPEN res $L_RES mode $L_MODE dither $L_DITH before $L_BEF after $L_AFT changed $L_CHG targets $L_TN"; }
sl_wait() { local n=0; sld; while [[ "$L_OPEN" != "$1" && $n -lt 20 ]]; do wait_for 0.3 "$2"; sld; n=$((n + 1)); done; }
sl_click() { local l x y w h; l=$(grep -m1 "^SLC $1 " "$SL_F" 2>/dev/null) || { fail "MAKE LEGAL: no control $1"; return 1; }
    read -r _ _ x y w h <<< "$l"; click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.6 "click $1"; sld; }

# the palette strip's chips (image-adj-full.sh: derived from the render code)
PAL_CHIP_W=$(_num_or "$(_cfg PALETTE_CHIP_WIDTH)" 16)
PAL_CHIP_H=$(_num_or "$(_cfg PALETTE_CHIP_HEIGHT)" 8)
PAL_STRIP_Y=$(( VIEWPORT_H - STATUS_H - (PAL_CHIP_H + 1 + 3) ))
chip() { click $(( 16 + $1 * (PAL_CHIP_W + 1) + PAL_CHIP_W / 2 )) $(( PAL_STRIP_Y + 1 + PAL_CHIP_H / 2 )); wait_for 0.3 "FG = entry $1"; }

# -- 1. rules on over clashing strokes: MAKE LEGAL opens; CANCEL ------------------------
draw_quit; draw_settle; rm -f "$DK_DUMP" "$SL_F"
DRAW_EXTRA_ARGS="--new zx --new-set RULES=0"; draw_launch 15; DRAW_EXTRA_ARGS=""
n=0; while [[ ! -f "$DK_DUMP" && $n -lt 25 ]]; do sleep 0.2; n=$((n + 1)); done
wait_for 1.0 "up"; assert_no_crash; se_read
canvas_focus b; wait_for 0.3 "Brush"
key grave; wait_for 0.1 "Pointer hidden"
chip 1; drag $(( CANVAS_CX - 60 )) $(( CANVAS_CY - 2 )) $(( CANVAS_CX + 60 )) $(( CANVAS_CY - 2 )); wait_for 0.4 "stroke 1"
chip 2; drag $(( CANVAS_CX - 60 )) $(( CANVAS_CY ))     $(( CANVAS_CX + 60 )) $(( CANVAS_CY ));     wait_for 0.4 "stroke 2"
chip 4; drag $(( CANVAS_CX - 60 )) $(( CANVAS_CY + 2 )) $(( CANVAS_CX + 60 )) $(( CANVAS_CY + 2 )); wait_for 0.4 "stroke 3"
dk_park; se_read
N0=$C_N
[[ "${N0:-0}" -gt 0 && "$Y_ON" == 0 ]] && pass "rules off: $N0 cells clash" || fail "strokes: $(se_s)"
click $(( Y_CX + Y_CW / 2 )) 6; sl_wait 1 "MAKE LEGAL opening"
[[ "$L_OPEN $L_MODE" == "1 1" ]] && pass "the chip turns the rules on: MAKE LEGAL opens by itself, on EACH LAYER" || fail "rules on: $(sl_s)"
[[ "$L_BEF" == "$N0" && "$L_AFT" == 0 && "${L_CHG:-0}" -gt 0 ]] && pass "BEFORE: $L_BEF cells (as SHOW CLASHES), AFTER: none ($L_CHG pixels change)" || fail "counts: $(sl_s) (SHOW CLASHES: $N0)"
screenshot "make-legal-dialog"
key Escape; sl_wait 0 "closed"
dk_park; se_read
[[ "$L_OPEN $L_RES" == "0 0" && "$C_N" == "$N0" && "$Y_ON" == 1 ]] && pass "CANCEL: the picture is untouched ($C_N clashes), the rules stay on" || fail "cancel: $(sl_s) / $(se_s)"
assert_no_crash

# -- 2. Image > MAKE LEGAL: CURRENT LAYER, ORDERED, EACH LAYER, OK ------------------------
key question; wait_for 0.5 "Command palette"; type_text "Make Legal"; wait_for 0.3 "Filter"; key Return
sl_wait 1 "MAKE LEGAL from the menu"
[[ "$L_OPEN $L_MODE $L_DITH $L_TN" == "1 0 0 1" && "$L_AFT" == 0 ]] && pass "Image > MAKE LEGAL: CURRENT LAYER, no dither, after: no clash" || fail "menu: $(sl_s)"
sl_click DI_ORDERED
[[ "$L_DITH" == 1 && "$L_AFT" == 0 ]] && pass "ORDERED: picked, still no clash after" || fail "dither: $(sl_s)"
sl_click LY_EACH
[[ "$L_MODE" == 1 && "${L_TN:-0}" -ge 1 ]] && pass "EACH LAYER: $L_TN layer(s)" || fail "each: $(sl_s)"
sl_click OK; sl_wait 0 "closed"
dk_park; se_read
[[ "$L_RES" == 1 && "$C_N" == 0 ]] && pass "OK: the picture keeps the ZX's rules - no cell clashes" || fail "ok: $(sl_s) / $(se_s)"
screenshot "make-legal-done"
assert_no_crash

# -- 3. one undo ---------------------------------------------------------------------------
key ctrl+z; wait_for 0.6 "undo"; dk_park; se_read
[[ "$C_N" == "$N0" ]] && pass "one undo: the clashes are back ($C_N)" || fail "undo: $(se_s) (before: $N0)"
assert_no_crash

draw_quit; draw_settle
# (no relaunch: the runner starts every test on a fresh DRAW)
