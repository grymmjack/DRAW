#!/bin/bash
# =============================================================================
# system-rules-palette.sh - PALETTE systems (PLANS/SYSTEM-RULES.md build step
# 5: COLORS / LEVELS - CPC, Atari ST, Amiga, Game Boy; CORE/SYSRULES-EDIT
# SYSE_pal_fix% / SYSE_pal_keep$ / SYSE_pal_choose%, GUI/SYSLEGAL PALETTE):
#   1. --new amstrad-cpc (COLORS=16 of its 27): 18 strokes in 18 colours with the rules
#      on - the picture never shows more than 16 (no clash); rules off, two more
#      colours clash; rules on: MAKE LEGAL opens, keeps 16 of the strip, AFTER 0.
#   2. --new "amiga lores pal" (COLORS=32 LEVELS=16, no palette of its own): the
#      strip in use comes in at the Amiga's levels, at most 32.
#   3. --new "atari st low" rules off, a gradient pasted: rules on - MAKE LEGAL;
#      PALETTE NEW: 16 colours at the ST's levels, AFTER 0; OK writes the strip;
#      one undo puts the strip and the picture back.
# Dumps: SYSP kind colors levels palN offLevels firstHex, SYSC clashes stale show
# (CORE/SYSRULES-EDIT); SYSD active on ...; <dump>.legal SLD ... / SLP palNew newPal
# colours / SLC name x y w h (GUI/SYSLEGAL).
# QA-TIMEOUT: 300
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== System rules: PALETTE systems ==="

SL_F="$DK_DUMP.legal"
se_read() { hover 300 250; wait_for 0.3 "render"; hover 306 252; dk_settle; wait_for 0.4 "clashes"; hover 300 250; dk_settle
    read -r _ C_N C_STALE C_SHOW <<< "$(grep -m1 '^SYSC ' "$DK_DUMP")"
    read -r _ P_KIND P_COLORS P_LEVELS P_N P_OFF P_FIRST <<< "$(grep -m1 '^SYSP ' "$DK_DUMP")"
    read -r _ Y_ACT Y_ON Y_CX Y_CW _ <<< "$(grep -m1 '^SYSD ' "$DK_DUMP")"; }
se_s() { echo "clashes $C_N | SYSP kind $P_KIND colors $P_COLORS levels $P_LEVELS pal $P_N off $P_OFF first $P_FIRST | SYSD active $Y_ACT on $Y_ON"; }
sld() { L_OPEN=""; read -r _ L_OPEN L_RES L_MODE L_DITH L_BEF L_AFT L_CHG L_TN <<< "$(grep -m1 '^SLD ' "$SL_F" 2>/dev/null)"
    read -r _ L_PNEW L_PN L_PC <<< "$(grep -m1 '^SLP ' "$SL_F" 2>/dev/null)"; }
sl_s() { echo "SLD open $L_OPEN res $L_RES before $L_BEF after $L_AFT changed $L_CHG | SLP new $L_PNEW newPal $L_PN colours $L_PC"; }
sl_wait() { local n=0; sld; while [[ "$L_OPEN" != "$1" && $n -lt 20 ]]; do wait_for 0.3 "$2"; sld; n=$((n + 1)); done; }
sl_click() { local l x y w h; l=$(grep -m1 "^SLC $1 " "$SL_F" 2>/dev/null) || { fail "MAKE LEGAL: no control $1"; return 1; }
    read -r _ _ x y w h <<< "$l"; click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.8 "click $1"; sld; }
launch() { draw_quit; draw_settle; rm -f "$DK_DUMP" "$SL_F"
    DRAW_EXTRA_ARGS="$1"; draw_launch 15; DRAW_EXTRA_ARGS=""
    local n=0; while [[ ! -f "$DK_DUMP" && $n -lt 25 ]]; do sleep 0.2; n=$((n + 1)); done
    wait_for 1.0 "up"; assert_no_crash; se_read; }

PAL_CHIP_W=$(_num_or "$(_cfg PALETTE_CHIP_WIDTH)" 16)
PAL_CHIP_H=$(_num_or "$(_cfg PALETTE_CHIP_HEIGHT)" 8)
PAL_STRIP_Y=$(( VIEWPORT_H - STATUS_H - (PAL_CHIP_H + 1 + 3) ))
chip() { click $(( 16 + $1 * (PAL_CHIP_W + 1) + PAL_CHIP_W / 2 )) $(( PAL_STRIP_Y + 1 + PAL_CHIP_H / 2 )); wait_for 0.3 "FG = entry $1"; }
row() { chip "$1"; drag $(( CANVAS_CX - 50 )) $(( CANVAS_CY - 60 + $2 * 6 )) $(( CANVAS_CX + 50 )) $(( CANVAS_CY - 60 + $2 * 6 )); wait_for 0.3 "stroke $2"; }

# -- 1. CPC: at most 16 of its 26 ------------------------------------------------------
launch "--new amstrad-cpc"
[[ "$Y_ACT $Y_ON $P_KIND $P_COLORS $P_LEVELS $P_N" == "1 1 2 16 0 27" ]] && pass "CPC: a PALETTE system, 16 colors of its 27, rules on" || fail "CPC: $(se_s)"
canvas_focus b; wait_for 0.3 "Brush"
key grave; wait_for 0.1 "Pointer hidden"
for i in $(seq 1 18); do row "$i" "$i"; done
dk_park; se_read
[[ "$C_N" == 0 ]] && pass "rules on, 18 colours stroked: the picture keeps to 16 (no clash)" || fail "18 strokes, rules on: $(se_s)"
screenshot "system-palette-cpc"
click $(( Y_CX + Y_CW / 2 )) 6; wait_for 0.6 "rules off"; se_read
[[ "$Y_ON" == 0 ]] || fail "rules off: $(se_s)"
row 19 19; row 20 20
dk_park; se_read
N0=$C_N
[[ "${N0:-0}" -gt 0 ]] && pass "rules off: two more colours clash ($N0 blocks)" || fail "rules off strokes: $(se_s)"
click $(( Y_CX + Y_CW / 2 )) 6; sl_wait 1 "MAKE LEGAL opening"
[[ "$L_OPEN" == 1 && "$L_BEF" == "$N0" && "$L_AFT" == 0 && "$L_PNEW" == 0 && "$L_PN" == 0 && "$L_PC" == 16 ]] && pass "rules on: MAKE LEGAL keeps 16 of the strip (no new palette), AFTER 0" || fail "CPC MAKE LEGAL: $(sl_s)"
sl_click PL_NEW; wait_for 0.3 "greyed"; sl_read
[[ "$L_OPEN" == 1 && "$L_PNEW" == 0 ]] && pass "PALETTE NEW is greyed for a fixed palette" || fail "CPC takes PALETTE NEW: $(sl_s)"
key Return; sl_wait 0 "closed"; dk_park; se_read
[[ "$C_N" == 0 && "$P_N" == 27 ]] && pass "OK: no clash; the strip keeps its 27" || fail "CPC OK: $(se_s)"
assert_no_crash

# -- 2. Amiga: the strip in use at its levels, at most 32 --------------------------------
launch "--new amiga-lores-pal"
[[ "$P_KIND $P_COLORS $P_LEVELS $P_OFF" == "2 32 16 0" && "${P_N:-99}" -le 32 && "${P_N:-0}" -ge 2 ]] && pass "Amiga: the strip at the Amiga's 16 levels, $P_N colours (at most 32)" || fail "Amiga strip: $(se_s)"
[[ "$C_N" == 0 ]] && pass "Amiga: a new picture breaks no rule" || fail "Amiga new: $(se_s)"

# -- 3. Atari ST LOW: PALETTE NEW from a pasted gradient -----------------------------------
if [[ -n "${QA_IN_XVFB:-}" ]] && command -v xclip >/dev/null; then # offscreen only: never the user's own clipboard
    SP_DIR="/tmp/draw-qa-syspal-$$"; mkdir -p "$SP_DIR"
    magick -size 320x200 gradient:'#ff3080'-'#20c0ff' "PNG32:$SP_DIR/grad.png"
    launch "--new atari-st-low --new-set RULES=0"
    [[ "$P_KIND $P_COLORS $P_LEVELS $P_N $P_OFF $Y_ON" == "2 16 8 16 0 0" ]] && pass "ST LOW: 16 of 512 (8 levels), its 16 on the levels, rules off" || fail "ST: $(se_s)"
    FIRST0=$P_FIRST
    timeout 3 xclip -selection clipboard -t image/png -i "$SP_DIR/grad.png" 2>/dev/null
    canvas_focus b; wait_for 0.3 "Brush"
    key ctrl+v; wait_for 0.8 "pasted"; key b; wait_for 0.6 "committed"
    dk_park; se_read
    N1=$C_N
    [[ "${N1:-0}" -gt 0 ]] && pass "a pasted gradient clashes ($N1 blocks)" || fail "gradient: $(se_s)"
    click $(( Y_CX + Y_CW / 2 )) 6; sl_wait 1 "MAKE LEGAL opening"
    [[ "$L_OPEN $L_PNEW" == "1 0" ]] && pass "MAKE LEGAL opens on PALETTE KEEP (the strip fits the ST)" || fail "ST MAKE LEGAL: $(sl_s)"
    sl_click PL_NEW
    [[ "$L_PNEW" == 1 && "${L_PN:-0}" -ge 2 && "${L_PN:-99}" -le 16 && "$L_AFT" == 0 ]] && pass "PALETTE NEW: $L_PN colours from the picture, AFTER 0" || fail "PALETTE NEW: $(sl_s)"
    screenshot "system-palette-st-new"
    key Return; sl_wait 0 "closed"; dk_park; se_read
    [[ "$C_N" == 0 && "$P_N" == "$L_PN" && "$P_OFF" == 0 && "$P_FIRST" != "$FIRST0" ]] && pass "OK: the strip is the new $P_N colours, on the ST's levels; no clash" || fail "ST OK: $(se_s) (want $L_PN colours, first not $FIRST0)"
    key ctrl+z; wait_for 0.8 "undo"; dk_park; se_read
    [[ "$P_N" == 16 && "$P_FIRST" == "$FIRST0" && "$C_N" == "$N1" ]] && pass "one undo: the ST strip and the gradient back" || fail "undo: $(se_s) (want 16, first $FIRST0, clashes $N1)"
    rm -rf "${SP_DIR:?}"
else
    info "(no Xvfb / xclip: the ST paste part skipped)"
fi
assert_no_crash
draw_quit
