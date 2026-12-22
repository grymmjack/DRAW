#!/bin/bash
# =============================================================================
# textmode-pattern.sh — QA test: TEXTMODE patterns (TOOLS/TM-GRAD-PAT, the TEXTMODE panel's
# PATTERN section, the Fill tool's STYLE PATTERN; PLANS/TEXTMODE-GRADIENTS.md).
#   1 a 3 x 1 block (light, medium, dark shade) is the pattern (+ MARKED), saved
#   2 TILE: from the canvas' corner over the whole grid; Ctrl+Z
#   3 X +1, STAGGER BRICK, MIRROR X, ANCHOR REGION (a marked block)
#   4 a block with never-written cells: SEE-THROUGH leaves the art, off empties it
#   5 a block bin's menu > USE AS PATTERN
#   6 the Fill tool, STYLE PATTERN: only the flood is tiled, one undo step
#   7 NONE; the pattern's and the gradient's settings are in the cfg (no --option for them
#     here: DRAW never writes an overridden key)
# Dump: TGRP kind w h anchor x y stagger mirrorx mirrory clear; TMCR.
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE SELECTION_BAR=TRUE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=COLORS,PATTERN,BLOCKS,GRADIENT ANTIALIAS=FALSE FILL_CONTIGUOUS=TRUE FILL_TEXTMODE_STOP=BOTH FILL_TEXTMODE_STYLE=SOLID
# QA-DISPLAY-SCALE: 2
# =============================================================================
# QA-LAUNCH: self   (its own data folder)
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== TEXTMODE PATTERN ==="
tm_scratch_launch
tgrp() { P=$(grep -m1 '^TGRP ' "$DK_DUMP"); P=${P#TGRP }; }
undo() { key ctrl+z; settle 0.5 "undo"; }

if tm_layer; then
    # --- 1 ---
    mark 0 20 3 1; txp_click GAPPLY
    [[ "$(codes 20 0 3)" == "B0 B1 B2" ]] || fail "the row to pick: $(codes 20 0 3)"
    txp_click PPICK; tgrp
    [[ "$P" == "1 3 1 0 0 0 0 0 0 -1" ]] && pass "+ MARKED: a 3 x 1 pattern" || fail "TGRP: $P"
    [[ -s "$TM_DATA/TEXTMODE-GRADIENTS/ANSI.pattern" ]] && pass "kept in ANSI.pattern" || fail "no ANSI.pattern"
    key Escape; settle 0.4 "unmarked"
    # --- 2 ---
    txp_click PTILE
    [[ "$(codes 0 0 7)|$(codes 1 0 4)" == "B0 B1 B2 B0 B1 B2 B0|B0 B1 B2 B0" ]] && pass "TILE: from the canvas' corner" || fail "tiled: $(codes 0 0 7)|$(codes 1 0 4)"
    screenshot "textmode-pattern"
    undo; [[ "$(cellv 0 0)" == "...." ]] && pass "one undo step" || fail "after Ctrl+Z: $(cellv 0 0)"
    # --- 3 ---
    txp_click PXUP; txp_click PSTAG1; txp_click PTILE
    [[ "$(codes 0 0 5)|$(codes 1 0 5)" == "B2 B0 B1 B2 B0|B1 B2 B0 B1 B2" ]] && pass "X +1, BRICK: the next row one cell (3 \\ 2) on" || fail "brick: $(codes 0 0 5)|$(codes 1 0 5)"
    undo; txp_click PXDN; txp_click PSTAG0; txp_click PMIRX
    mark 7 5 8 2; txp_click PANCH1; txp_click PTILE
    [[ "$(codes 5 7 8)" == "B0 B1 B2 B2 B1 B0 B0 B1" && "$(cellv 6 5)$(cellv 15 5)" == "........" ]] && pass "ANCHOR REGION + MIRROR X, only the marked block" || fail "mirrored: $(codes 5 7 8) / $(cellv 6 5) $(cellv 15 5)"
    # --- 4: cols 13 14 written, 15 never ---
    key Escape; settle 0.3 "unmarked"; txp_click PMIRX; txp_click PANCH0
    mark 13 5 3 1; txp_click PPICK; key Escape; settle 0.3 "unmarked"
    txp_click PTILE
    [[ "$(codes 5 0 9)" == "B0 B1 .. B0 B1 .. B0 B1 B1" ]] && pass "SEE-THROUGH: the pattern's empty cells leave the art" || fail "see-through: $(codes 5 0 9)"
    txp_click PCLEAR; txp_click PTILE
    [[ "$(codes 5 0 9)" == "B0 B1 .. B0 B1 .. B0 B1 .." ]] && pass "off: they empty it" || fail "opaque: $(codes 5 0 9)"
    undo; undo; txp_click PCLEAR
    # --- 5 ---
    txp_click BIN1 right; menu_pick 6; tgrp
    B=$(awk '$1=="TMBKB" && $2==1 {print $3, $4}' "$DK_DUMP")
    [[ -n "$B" && "$P" == "1 $B "* ]] && pass "a block bin > USE AS PATTERN ($B)" || fail "from the bin: TGRP $P, bin $B"
    # --- 6: a wall at col 40, then the left side filled ---
    mark 0 20 3 1; txp_click PPICK; key Escape; settle 0.3 "unmarked"
    key Escape; settle 0.5 "edit done"
    key b; settle 0.5 "brush tool"
    cell_px 40 0; X1=$CX; Y1=$CY; cell_px 40 24; drag "$X1" "$Y1" "$CX" "$CY"; settle 0.8 "the wall"
    key f; settle 0.5 "fill tool"
    read -r _ _ X Y W _ <<< "$(grep -m1 "^SELBARC 197 " "$DK_DUMP")"
    [[ -n "$X" ]] && { click $(( X + W / 2 )) $(( Y + 7 )); settle 0.5 "STYLE PATTERN"; } || fail "no STYLE PATTERN"
    cell_px 20 10; click "$CX" "$CY"; settle 0.8 "pattern fill"
    [[ "$(codes 0 0 4)|$(codes 24 36 4)|$(codes 0 41 3)" == "B0 B1 B2 B0|B0 B1 B2 B0|.. .. .." ]] && pass "Fill, STYLE PATTERN: the flood tiled, the far side of the wall not" || fail "filled: $(codes 0 0 4)|$(codes 24 36 4)|$(codes 0 41 3)"
    undo; [[ "$(cellv 0 0)" == "...." && "$(cellv 40 0)" != "...." ]] && pass "one undo step, the wall stays" || fail "after Ctrl+Z: $(cellv 0 0) $(cellv 40 0)"
    # --- 7 ---
    txp_click PNONE; tgrp; [[ "$P" == "1 0 0 "* && ! -e "$TM_DATA/TEXTMODE-GRADIENTS/ANSI.pattern" ]] && pass "NONE" || fail "NONE: $P"
    key t; settle 0.5 "text tool"; txp_click PCLEAR; txp_click PSTAG2; txp_click GRULE1
    for i in 1 2 3 4 5 6 7 8; do grep -q '^TEXTMODE_GRADIENT=.*RULE=STAGGER' "$QA_CFG" && break; sleep 0.25; done
    grep -q '^TEXTMODE_PATTERN=.*STAGGER=HALF-DROP.*CLEAR=FALSE' "$QA_CFG" && grep -q '^TEXTMODE_GRADIENT=.*RULE=STAGGER' "$QA_CFG" && pass "both settings saved" || fail "cfg: $(grep '^TEXTMODE_[GP][RA]' "$QA_CFG" | tr '\n' ' ')"
fi
assert_no_crash
tm_scratch_end
