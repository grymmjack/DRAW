#!/bin/bash
# =============================================================================
# textmode-big-letters.sh - QA test: big letters of quarter blocks on a PETSCII layer (TOOLS/TM-BIG)
#   1. BIG LETTERS in the TEXTMODE panel: A is 4 x 4 cells, each the quarter pattern of its 2 x 2 px
#   2. Backspace takes a whole letter away, what was under it comes back; Left / Right step letters; Enter goes 4 down
#   3. COLORS FG + BG: the top half in FG, the bottom half in BG
#   4. LETTERS: another font; it is remembered
#   5. BIG off types plain again; an ANSI layer has no such row
# Dump: TMCR row |cells (code FG BG, 4 hex a cell), TMG ... curCol curRow
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_9PX=FALSE TEXTMODE_PETSCII_FG=1 TEXTMODE_PETSCII_BG=6 TEXTMODE_PETSCII_BG_MODE=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-art-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== Big letters on PETSCII ==="
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: '$2', not '$3'"; screenshot "big-fail"; fi; }
codes() { local r i o=""; r="$(row "$3")"; for (( i = $1; i < $2; i++ )); do o+="${r:$(( i * 4 )):2} "; done; echo "${o% }"; } # C1 C2 ROW
inks() { local r i o=""; r="$(row "$3")"; for (( i = $1; i < $2; i++ )); do o+="${r:$(( i * 4 + 2 )):1}"; done; echo "$o"; }
at() { tg_read; echo "$G_CC $G_CR"; }
DRAW_EXTRA_ARGS="--textmode petscii"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; dk_begin; tm_read
is "a PETSCII page" "$TM_KIND" 2; empty="$(codes 0 4 0)"
info "--- 1. a letter"
txp_click BIG; [[ "$(txp_at BIGFONT && echo y)" == y ]] && pass "its font and colors are in the panel" || fail "no LETTERS row"
snap_region 0 0 "$VP_W" "$VP_H" "big-panel"
key t; wait_for 0.6 "Text"; dk_park; dk_settle; tm_read; cell_click 0 0; dk_park; dk_settle; at0="$(at)"; ttype "a"; snap_region 0 0 "$VP_W" "$VP_H" "big-a"; read -r c0 r0 <<< "$at0"
is "the cursor is past it" "$(at)" "$(( c0 + 4 )) $r0"
b="${empty%% *}"
is "its first row of cells" "$(codes $c0 $(( c0 + 4 )) $r0)" "$b FE FC $b"; is "the second" "$(codes $c0 $(( c0 + 4 )) $(( r0 + 1 )))" "E1 FC FE 61"
is "the third" "$(codes $c0 $(( c0 + 4 )) $(( r0 + 2 )))" "E1 61 E1 61"; is "the fourth" "$(codes $c0 $(( c0 + 4 )) $(( r0 + 3 )))" "7C 7E 7C 7E"
info "--- 2. keys"
ttype "b"; is "B beside it" "$(at)" "$(( c0 + 8 )) $r0"; tkey Left; is "Left: to B's start" "$(at)" "$(( c0 + 4 )) $r0"; tkey Right; is "Right: to its end" "$(at)" "$(( c0 + 8 )) $r0"
tkey BackSpace; is "Backspace: B is gone" "$(at) $(codes $(( c0 + 4 )) $(( c0 + 8 )) $(( r0 + 1 )))" "$(( c0 + 4 )) $r0 $b $b $b $b"
is "A is still there" "$(codes $c0 $(( c0 + 4 )) $(( r0 + 1 )))" "E1 FC FE 61"
tkey Return; is "Enter: four rows down" "$(at)" "0 $(( r0 + 4 ))"
info "--- 3. two colors"
is "one color" "$(inks 1 3 $r0)$(inks 0 4 $(( r0 + 2 )))" "$(printf '%0.s'"$(inks 1 2 $r0)" 1 2 3 4 5 6)"
txp_click BIGTWO; ttype "a"; tm_read; f="$(printf %X "$K_FG")"; g="$(printf %X "$K_BG")"
is "the top half in FG, the bottom in BG" "$(inks 1 3 $(( r0 + 4 ))) $(inks 0 4 $(( r0 + 6 )))" "$f$f $g$g$g$g"
snap_region 0 0 "$VP_W" "$VP_H" "big-two"; txp_click BIGONE
info "--- 4. another font"
name() { grep '^TXPC ' "$DK_DUMP" | grep -w BIGFONT; }
txp_pick BIGFONT 1; ttype "a"; other="$(codes 4 8 $(( r0 + 4 )))$(codes 4 8 $(( r0 + 5 )))$(codes 4 8 $(( r0 + 6 )))"
[[ "$other" != "$(codes 0 4 $(( r0 + 4 )))$(codes 0 4 $(( r0 + 5 )))$(codes 0 4 $(( r0 + 6 )))" ]] && pass "its A is another one" || fail "the same A: $other"
snap_region 0 0 "$VP_W" "$VP_H" "big-font"
info "--- 5. plain again"
txp_click BIG; before="$(at)"; ttype "c"; read -r c r <<< "$before"; is "a plain letter, one cell" "$(codes $c $(( c + 1 )) $r) $(at)" "03 $(( c + 1 )) $r"
txp_pick KIND 1; tm_read; txp_tab DRAW; txc BIG && fail "ANSI has BIG LETTERS" || pass "an ANSI layer has no BIG LETTERS"
assert_no_crash
