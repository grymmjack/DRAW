#!/bin/bash
# =============================================================================
# textmode-gradient-bins.sh — QA test: TEXTMODE ramps and gradients in bins
# (TOOLS/TM-GRAD-BINS, the TEXTMODE panel's GRADIENT section, PLANS/TEXTMODE-GRADIENTS.md).
#   1 the starters: 5 ANSI ramps, 6 gradients; every ramp but LETTERS inks more glyph by glyph
#   2 a ramp bin clicked (HALF BLOCKS): ACROSS shades with 20 DC DB
#   3 + RAMP: a marked row (B0 B1 B2) becomes RAMP 1, is used and is in the file
#   4 + GRADIENT keeps shape, colours and ramp: after another gradient and another FG, its
#     bin brings RADIAL in red > blue back (COLORS SAVED)
#   5 the bin's menu: DELETE, UNDO DELETE
#   6 PETSCII: its own ramps (the eighth bars rise); the gradients are the same list
# Dump: TGRB kind ramps gradients; TGRBR / TGRBG i rising |name=data.
# The bins go to a scratch data folder (DRAW_DATA_DIR).
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=GRADIENT,COLORS,CANVAS ANTIALIAS=FALSE TEXTMODE_GRADIENT=SHAPE=LINEAR,REPEAT=CLAMP,REVERSE=FALSE,CURVE=NONE,RULE=NONE,EDGE=0,COLORS=FGBG,MEASURE=FALSE,MODE=FILL
# QA-DISPLAY-SCALE: 2
# =============================================================================
# QA-LAUNCH: self   (its own data folder)
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== TEXTMODE GRADIENT BINS ==="

GB_DIR="/tmp/draw-qa-tgrb-$$"
mkdir -p "$GB_DIR/data/DRAW"
GB_OLD_XDG="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$GB_DIR/data"
export DRAW_DATA_DIR="$GB_DIR/data/DRAW"
command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
draw_quit; draw_settle
draw_launch 15; wait_for 1.2 "DRAW up with a scratch data folder"

tgrb() { read -r _ B_KIND B_RAMPS B_GRADS <<< "$(grep -m1 '^TGRB ' "$DK_DUMP")"; }
bin() { grep -m1 "^$1 $2 " "$DK_DUMP" | sed 's/^[^|]*|//'; } # TGRBR|TGRBG I -> name=data
rising() { awk -v t="$1" '$1==t {printf "%s", $3}' "$DK_DUMP"; }

if tm_layer; then
    # --- 1 ---
    tgrb; [[ "$B_KIND $B_RAMPS $B_GRADS" == "1 5 6" ]] && pass "5 ANSI ramps, 6 gradients to start with" || fail "TGRB: $B_KIND $B_RAMPS $B_GRADS"
    [[ "$(bin TGRBR 1)" == "SHADES=20B0B1B2DB" ]] && pass "SHADES first" || fail "ramp 1: $(bin TGRBR 1)"
    R=$(rising TGRBR); [[ "${R:0:4}" == 1111 ]] && pass "each ramp inks more, glyph by glyph" || fail "rising: $R"
    # --- 2 ---
    txp_click GR2; txp_click GAPPLY
    [[ "$(cellv 0 0) $(cellv 40 0) $(cellv 79 0)" == "2014 DC14 DB14" ]] && pass "HALF BLOCKS: 20 DC DB" || fail "row 0: $(cellv 0 0) $(cellv 40 0) $(cellv 79 0)"
    screenshot "textmode-gradient-bins"
    # --- 3 ---
    mark 5 10 3 1
    txp_click GR1; txp_click GAPPLY
    [[ "$(codes 10 5 3)" == "B0 B1 B2" ]] || fail "the row to pick up: $(codes 10 5 3)"
    txp_click GRADD
    tgrb; tgrx
    [[ "$B_RAMPS" == 6 && "$(bin TGRBR 6)" == "RAMP 1=B0B1B2" && "$G_RAMP" == "|B0B1B2" ]] && pass "+ RAMP: the marked row is RAMP 1, and used" || fail "+ RAMP: $B_RAMPS '$(bin TGRBR 6)' $G_RAMP"
    grep -q '^RAMP 1|B0B1B2' "$GB_DIR/data/DRAW/TEXTMODE-GRADIENTS/ANSI.ramps" && pass "in ANSI.ramps" || fail "ANSI.ramps: $(cat "$GB_DIR/data/DRAW/TEXTMODE-GRADIENTS/ANSI.ramps" | tr '\n' ' ')"
    key Escape; settle 0.4 "unmarked"
    # --- 4 ---
    txp_click GSHAPE1; txp_click GGADD
    tgrb; G=$(bin TGRBG 7)
    [[ "$B_GRADS" == 7 && "$G" == "GRADIENT 1=SHAPE=RADIAL,"*"COLORS=SAVED"*"STOPS=0:AA0000;1000:0000AA"*"RAMP=B0B1B2" ]] && pass "+ GRADIENT: shape, colors and ramp kept" || fail "GRADIENT 1: $B_GRADS '$G'"
    txp_click PAL2; txp_click GR1; txp_click GG1
    tgrx; [[ "$G_SHAPE $G_COLORS $G_RAMP" == "0 0 |20B0B1B2DB" ]] && pass "ACROSS: linear, FG > BG" || fail "ACROSS: $G_SHAPE $G_COLORS $G_RAMP"
    txp_click GG7
    tgrx; [[ "$G_SHAPE $G_COLORS $G_RAMP" == "1 2 |B0B1B2" ]] && pass "GRADIENT 1: radial, its own colors and ramp" || fail "GRADIENT 1 used: $G_SHAPE $G_COLORS $G_RAMP"
    txp_click GAPPLY
    [[ "$(cellv 39 12) $(cellv 0 0)" == "B014 B214" ]] && pass "laid in red > blue with a green FG" || fail "laid: $(cellv 39 12) $(cellv 0 0)"
    # --- 5 ---
    txp_click GG7 right; menu_pick 5
    tgrb; [[ "$B_GRADS" == 6 ]] && pass "DELETE" || fail "after DELETE: $B_GRADS"
    txp_click GG1 right; menu_pick 6
    tgrb; [[ "$B_GRADS" == 7 && "$(bin TGRBG 7)" == "$G" ]] && pass "UNDO DELETE puts it back" || fail "after UNDO: $B_GRADS '$(bin TGRBG 7)'"
    # --- 6 ---
    txp_click KIND2
    tgrb; R=$(rising TGRBR)
    [[ "$B_KIND $B_RAMPS $B_GRADS" == "2 3 7" ]] && pass "PETSCII: its 3 ramps, the same 7 gradients" || fail "PETSCII TGRB: $B_KIND $B_RAMPS $B_GRADS"
    [[ "$R" == 111 ]] && pass "PETSCII's ramps rise (the eighth bars too)" || fail "PETSCII rising: $R $(bin TGRBR 2)"
fi
assert_no_crash
draw_quit
if [[ "$GB_OLD_XDG" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$GB_OLD_XDG"; fi
unset DRAW_DATA_DIR
rm -rf "$GB_DIR"
