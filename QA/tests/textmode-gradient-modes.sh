#!/bin/bash
# =============================================================================
# textmode-gradient-modes.sh — QA test: the TEXTMODE gradient's MODE RECOLOR / SHADE, RULE USER
# and CURVE USER (TOOLS/TM-GRAD-RUN, PLANS/TEXTMODE-GRADIENTS.md).
#   1 SHADE +3 over a grid of light shade: more and more of it to the right, colours kept;
#     -3 over full blocks thins them out; never-written cells and letters outside the ramp stay
#   2 RECOLOR without a pattern: a kept 3-colour gradient recolours the art - left half red >
#     green, right half green > blue - its characters stay
#   3 RECOLOR with a pattern: the pattern's characters in those colours
#   4 RULE USER: a matrix bin (ROWS) makes every other row step up sooner; + MATRIX from a
#     marked block of shades
#   5 CURVE USER: a drag in the box bends the bands; a right click straightens it
# Dump: TGRX ... mode; TGRXC curve matrix amount; TGRBM; TMCR.
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=COLORS,PATTERN,GRADIENT ANTIALIAS=FALSE TEXTMODE_GRADIENT=SHAPE=LINEAR,MEASURE=FALSE,AMOUNT=3,COLORS=FGBG,STOPS=0:AA0000;500:00AA00;1000:0000AA
# QA-DISPLAY-SCALE: 2
# =============================================================================
# QA-LAUNCH: self   (its own data folder)
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== TEXTMODE GRADIENT MODES ==="
tm_scratch_launch
undo() { key ctrl+z; settle 0.5 "undo"; }
tile_one() { # ROW: that cell's character over the whole grid (a 2 x 1 pattern of it)
    mark "$1" "$2" 2 1; txp_click PPICK; key Escape; settle 0.3 "unmarked"; txp_click PTILE
}

if tm_layer; then
    txp_click GAPPLY # row 24: 20 x10, B0 x20, B1, B2, DB x10
    tile_one 15 24   # light shade everywhere
    [[ "$(cellv 0 0) $(cellv 79 24)" == "B014 B014" ]] || fail "the light shade grid: $(cellv 0 0) $(cellv 79 24)"
    txp_click PNONE
    # --- 1 ---
    txp_click GMODE2
    txp_click GAPPLY
    [[ "$(cellv 0 5) $(cellv 26 5) $(cellv 53 5) $(cellv 79 5)" == "B014 B114 B214 DB14" ]] && pass "SHADE +3: light, medium, dark, full; colors kept" || fail "shade: $(cellv 0 5) $(cellv 26 5) $(cellv 53 5) $(cellv 79 5)"
    screenshot "textmode-gradient-shade"
    for i in 1 2 3 4 5 6; do txp_click GAMTDN; done
    tgrx; X=$(grep -m1 '^TGRXC ' "$DK_DUMP"); [[ "$X" == *" -3" ]] && pass "AMOUNT -3" || fail "$X"
    txp_click GAPPLY
    [[ "$(cellv 0 5) $(cellv 79 5)" == "B014 B014" ]] && pass "SHADE -3 thins the right side out again" || fail "shade -3: $(cellv 0 5) $(cellv 79 5)"
    # --- 2 ---
    txp_click GMODE1; txp_click GCOL2
    txp_click GAPPLY
    [[ "$(cellv 5 3) $(cellv 74 3)" == "B024 B012" ]] && pass "RECOLOR: green on red, then blue on green; the characters stay" || fail "recolor: $(cellv 5 3) $(cellv 74 3)"
    # --- 3 ---
    txp_click GMODE0; txp_click GAPPLY
    S=$(codes 9 6 3)
    mark 6 9 3 1; txp_click PPICK; key Escape; settle 0.3 "unmarked"
    txp_click GMODE1; txp_click GAPPLY
    [[ "$(codes 0 0 6)" == "$S $S" && "$(cellv 5 3)" == "${S:6:2}24" && "$(cellv 74 3)" == ??12 ]] && pass "RECOLOR with a pattern: its characters ($S), the gradient's colors" || fail "pattern recolor: $(codes 0 0 6) [$S] $(cellv 5 3) $(cellv 74 3)"
    screenshot "textmode-gradient-recolor"
    # --- 4 ---
    txp_click GMODE0; txp_click GCOL0; txp_click GRULE4; txp_click GM2; txp_click GAPPLY
    tgrx; [[ "$G_RULE" == 4 ]] && pass "RULE USER" || fail "rule $G_RULE"
    N0=$(row 0 | grep -o '^\(2014\)*' | tr -d '\n' | wc -c); N1=$(row 1 | grep -o '^\(2014\)*' | tr -d '\n' | wc -c)
    [[ "$(row 0)" == "$(row 2)" && $N0 -lt $N1 && $N0 -gt 0 ]] && pass "ROWS: every other row steps up sooner ($(( N0 / 4 )) / $(( N1 / 4 )) cells)" || fail "rows: $N0 $N1"
    mark 8 0 2 1; txp_click GMADD
    M=$(grep -m1 '^TGRBM 6 ' "$DK_DUMP"); [[ "$M" == *"|MATRIX 1=2X1:"* ]] && pass "+ MATRIX: ${M#*|}" || fail "+ MATRIX: $M"
    key Escape; settle 0.3 "unmarked"
    # --- 5 ---
    txp_click GRULE0; txp_click GCURVE5; txp_click GAPPLY; A=$(row 0)
    txp_read; txc GCURVEBOX
    n=0; while [[ "$C_VIS" != -1 && $n -lt 20 ]]; do scroll_down "$(vx $(( T_X + T_W / 2 )))" "$(vy $(( T_VY + T_VH / 2 )))"; sleep 0.2; txp_read; txc GCURVEBOX; n=$(( n + 1 )); done
    BX=$C_X; BY=$C_Y; BW=$C_W; BH=$C_H
    drag "$(vx $(( BX + 12 )))" "$(vy $(( BY + 3 )))" "$(vx $(( BX + BW - 4 )))" "$(vy $(( BY + 3 )))"; settle 0.8 "the curve"
    X=$(grep -m1 '^TGRXC ' "$DK_DUMP"); txp_click GAPPLY; B=$(row 0)
    [[ "$X" != *" 0;13;25"* && "$B" != "$A" && "$(cellv 60 0)" == DB14 && "$(cellv 60 0)" != "${A:240:4}" ]] && pass "CURVE USER: drawn high, the end color comes early" || fail "curve: $X, cell 60 ${A:240:4} -> $(cellv 60 0)"
    screenshot "textmode-gradient-curve"
    txp_click GCURVEBOX right
    X=$(grep -m1 '^TGRXC ' "$DK_DUMP"); [[ "$X" == "TGRXC 0;13;25;38;50;63;75;88;100 "* ]] && pass "a right click straightens it" || fail "after the right click: $X"
fi
assert_no_crash
tm_scratch_end
