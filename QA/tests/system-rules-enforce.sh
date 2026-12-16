#!/bin/bash
# =============================================================================
# system-rules-enforce.sh - SYSTEM RULES at work (PLANS/SYSTEM-RULES.md build
# step 3, CORE/SYSRULES-EDIT):
#   1. --new zx with the rules OFF: three colours stroked through the same 8x8
#      cells break the ZX's two-colours-a-cell rule - SHOW CLASHES counts them
#      (it checks whether the rules are on or off).
#   2. the [SYSTEM] chip turns the rules on: what is there is not touched - MAKE
#      LEGAL opens (system-rules-legal.sh) and CANCEL leaves it, so the clashes stay.
#   3. --new zx with the rules ON: the same three strokes - each stroke's cells
#      are fixed up as it lands, so nothing clashes.
#   4. View > SYSTEM CLASHES off: the count drops to 0 and the config says so.
#   5. a config background the ZX lacks (DEFAULT_LAYER_BG_COLOR, Rick's dark blue):
#      the new page starts on the palette's nearest colour, so a blank page has no
#      clash (it had every cell); strokes on it count that paper as a colour; on a
#      new layer above it the clear pixels show the paper and still count.
#   6. a palette chip dragged onto the apron: the border (BORDER_PEN) of a system
#      picture; the apron colour (CANVAS_APRON_COLOR) of any other picture.
# Dumps: SYSC clashes stale show (CORE/SYSRULES-EDIT); SYSD ... (CORE/SYSRULES-DOC).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== System rules: the fix-up as you draw, SHOW CLASHES ==="

se_read() { hover 300 250; wait_for 0.3 "render"; hover 306 252; dk_settle; wait_for 0.4 "clashes"; hover 300 250; dk_settle
    read -r _ C_N C_STALE C_SHOW <<< "$(grep -m1 '^SYSC ' "$DK_DUMP")"
    read -r _ Y_ACT Y_ON Y_CX Y_CW _ <<< "$(grep -m1 '^SYSD ' "$DK_DUMP")"; }
se_s() { echo "clashes $C_N stale $C_STALE show $C_SHOW | SYSD active $Y_ACT on $Y_ON"; }
se_launch() { draw_quit; draw_settle; rm -f "$DK_DUMP"; DRAW_EXTRA_ARGS="$*"; draw_launch 15; DRAW_EXTRA_ARGS=""
    local n=0; while [[ ! -f "$DK_DUMP" && $n -lt 25 ]]; do sleep 0.2; n=$((n + 1)); done
    wait_for 1.0 "up"; assert_no_crash; se_read; }

# the palette strip's chips (image-adj-full.sh: derived from the render code)
PAL_CHIP_W=$(_num_or "$(_cfg PALETTE_CHIP_WIDTH)" 16)
PAL_CHIP_H=$(_num_or "$(_cfg PALETTE_CHIP_HEIGHT)" 8)
PAL_STRIP_Y=$(( VIEWPORT_H - STATUS_H - (PAL_CHIP_H + 1 + 3) ))
chip() { click $(( 16 + $1 * (PAL_CHIP_W + 1) + PAL_CHIP_W / 2 )) $(( PAL_STRIP_Y + 1 + PAL_CHIP_H / 2 )); wait_for 0.3 "FG = entry $1"; }

# three colours through the same row of cells
three_strokes() {
    canvas_focus b; wait_for 0.3 "Brush"
    key grave; wait_for 0.1 "Pointer hidden"
    chip 1; drag $(( CANVAS_CX - 60 )) $(( CANVAS_CY - 2 )) $(( CANVAS_CX + 60 )) $(( CANVAS_CY - 2 )); wait_for 0.4 "stroke 1"
    chip 2; drag $(( CANVAS_CX - 60 )) $(( CANVAS_CY ))     $(( CANVAS_CX + 60 )) $(( CANVAS_CY ));     wait_for 0.4 "stroke 2"
    chip 4; drag $(( CANVAS_CX - 60 )) $(( CANVAS_CY + 2 )) $(( CANVAS_CX + 60 )) $(( CANVAS_CY + 2 )); wait_for 0.4 "stroke 3"
    dk_park; se_read
}

# -- 1. rules off: the strokes clash ---------------------------------------------------
se_launch --new zx --new-set RULES=0
[[ "$Y_ACT $Y_ON" == "1 0" ]] && pass "--new zx RULES=0: ZX SPECTRUM, rules off" || fail "launch: $(se_s)"
three_strokes
[[ "${C_N:-0}" -gt 0 && "$C_SHOW" == 1 ]] && pass "rules off: three colours in a cell - $C_N clashing cells shown" || fail "rules off: $(se_s)"
screenshot "system-rules-clashes"

# -- 2. rules on: what is there stays ---------------------------------------------------
N_OFF=$C_N
click $(( Y_CX + Y_CW / 2 )) 6; wait_for 1.2 "the chip: rules on, MAKE LEGAL opens"
key Escape; wait_for 0.6 "MAKE LEGAL cancelled"; dk_park; se_read
[[ "$Y_ON" == 1 && "$C_N" == "$N_OFF" ]] && pass "the chip turns the rules on; the picture is not touched ($C_N clashes)" || fail "chip on: $(se_s) (before: $N_OFF)"

# -- 3. rules on from the start: each stroke keeps the rules ----------------------------------
se_launch --new zx
[[ "$Y_ACT $Y_ON" == "1 1" ]] && pass "--new zx: rules on" || fail "launch: $(se_s)"
three_strokes
[[ "$C_N" == 0 ]] && pass "rules on: the same strokes leave no clashing cell" || fail "rules on: $(se_s)"
screenshot "system-rules-enforced"

# -- 4. View > SYSTEM CLASHES off ------------------------------------------------------------
se_launch --new zx --new-set RULES=0
three_strokes
key question; wait_for 0.5 "Command palette"; type_text "System Clashes"; wait_for 0.3 "Filter"; key Return; wait_for 0.6 "toggled"
dk_park; se_read
[[ "$C_SHOW $C_N" == "0 0" ]] && pass "SYSTEM CLASHES off: nothing outlined" || fail "clashes off: $(se_s)"
key question; wait_for 0.5 "Command palette"; type_text "System Clashes"; wait_for 0.3 "Filter"; key Return; wait_for 0.6 "toggled back"
dk_park; se_read
[[ "$C_SHOW" == 1 && "${C_N:-0}" -gt 0 ]] && pass "SYSTEM CLASHES on again: $C_N cells" || fail "clashes on again: $(se_s)"
assert_no_crash

# -- 5. an opaque background the system lacks ------------------------------------------------
se_launch --new zx --option DEFAULT_LAYER_BG_COLOR=2D2A96FF
[[ "$C_N" == 0 ]] && pass "a blank ZX page on a config BG the ZX lacks: no clash (the fill is snapped)" || fail "blank page: $(se_s)"
three_strokes
[[ "$C_N" == 0 ]] && pass "strokes on the paper keep the rules (paper + ink in a cell)" || fail "on the paper: $(se_s)"
key question; wait_for 0.5 "Command palette"; type_text "New Layer"; wait_for 0.3 "Filter"; key Return; wait_for 0.6 "new layer"
dk_park
canvas_focus b; wait_for 0.3 "Brush"
chip 6; drag $(( CANVAS_CX - 60 )) $(( CANVAS_CY + 20 )) $(( CANVAS_CX + 60 )) $(( CANVAS_CY + 20 )); wait_for 0.4 "stroke on the new layer"
chip 3; drag $(( CANVAS_CX - 60 )) $(( CANVAS_CY + 22 )) $(( CANVAS_CX + 60 )) $(( CANVAS_CY + 22 )); wait_for 0.4 "second colour on the new layer"
dk_park; se_read
[[ "$C_N" == 0 ]] && pass "on a layer above: two inks over the paper behind - kept to the rules" || fail "layer above: $(se_s)"
screenshot "system-rules-layer-above"
assert_no_crash

# -- 6. a palette chip dropped on the apron -------------------------------------------------------
# zoomed out, the apron is all round the canvas: 16 px left of its left edge
apron_x() { local z; read -r _ z _ <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"; AX=$(( CANVAS_CX - 256 * ${z:-100} / 200 - 16 )); }
drop_chip() { local cx=$(( 16 + $1 * (PAL_CHIP_W + 1) + PAL_CHIP_W / 2 )) cy=$(( PAL_STRIP_Y + 1 + PAL_CHIP_H / 2 ))
    drag $cx $cy $AX $CANVAS_CY; wait_for 0.6 "chip $1 on the apron"; dk_park; se_read
    read -r _ _ _ _ _ _ Y_BORDER Y_APRON _ <<< "$(grep -m1 '^SYSD ' "$DK_DUMP")"; }
se_launch --new zx
key ctrl+minus; wait_for 0.4 "zoom out"; key ctrl+minus; wait_for 0.4 "zoom out"; dk_park; se_read; apron_x
drop_chip 2
[[ "$Y_BORDER" == 2 ]] && pass "a chip dropped on the apron: the ZX border = entry 2 (apron #$Y_APRON)" || fail "border after the drop: pen '$Y_BORDER' apron '$Y_APRON' (dropped at x $AX)"
screenshot "system-rules-border-drop"
se_launch --new vga
key ctrl+minus; wait_for 0.4 "zoom out"; key ctrl+minus; wait_for 0.4 "zoom out"; dk_park; se_read
read -r _ _ _ _ _ _ _ A0 _ <<< "$(grep -m1 '^SYSD ' "$DK_DUMP")"
read -r _ z _ <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"; read -r _ cw _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
AX=$(( CANVAS_CX - ${cw:-320} * ${z:-100} / 200 - 16 ))
drop_chip 4
[[ -n "$Y_APRON" && "$Y_APRON" != "$A0" ]] && pass "on a picture without a system: the apron colour changes ($A0 -> $Y_APRON)" || fail "apron after the drop: '$A0' -> '$Y_APRON' (dropped at x $AX)"
assert_no_crash

draw_quit; draw_settle
# (no relaunch: the runner starts every test on a fresh DRAW)
