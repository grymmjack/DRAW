#!/bin/bash
# =============================================================================
# textmode-stays.sh — a TEXTMODE layer stays a TEXTMODE layer, empty or not,
# and a 1 px brush stroke on it is Moebius's half-block line.
#
#   R4-100 (Rick 2026-12-09: "when i enable textmode the layer stays even if
#   it's empty"): an empty ANSI layer is kept when editing ends (Esc, another
#   tool) - TOOLS/TEXT.BM TEXT_commit / _cancel / _apply spare TM_ok% slots.
#   R4-101 ("textmode layers STAY textmode - they are turning randomly into IMG
#   type layers"): Esc with the Text tool ends the edit, never rasterizes
#   (TEXT_apply); a panel toggle (Ctrl+M, the Character Map) no longer bakes a
#   text layer (the effect pre-step took every action 2001-2281 - now
#   CMD_is_effect%); Ctrl+T / an effect are refused on a TEXTMODE layer
#   (TM_keeps_cells%); Delete with no selection empties the cells; Duplicate
#   Layer copies the grid (TM_copy_slot, never called before).
#   R4-102 ("drawing with a 1px brush should use half blocks ... when i go to
#   the right or left it is drawing a thin line"): the frame's in-between
#   pointer samples snap to the halves' middles too (MOUSE_hb_pt%), and the
#   live conversion no longer reads the grid's own redrawn glyphs as paint
#   (TM_hb_convert% diffs against the snapshot + the cells now) - a click was a
#   full block, a stroke two halves tall. A wobbly sideways stroke is one
#   half-row of half-blocks, nothing above or below it.
#
# Dump: TMHG slot cols rows cellW cellH startX startY up dn full (present while
# the current layer is a TEXTMODE layer); TMHR row |cells (two chars a cell).
# QA-TIMEOUT: 160
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 ANTIALIAS=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: the layer stays TEXTMODE; a 1 px brush draws half-blocks ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
dd_pick() { # CONTROL ROW: open that control's list, click the row
    local l x y w h
    tm_ctl "$1" || { fail "no control $1"; return 1; }
    click "$CX" "$CY"; wait_for 0.6 "list $1"; dk_park; dk_settle
    l=$(grep -m1 '^TMBDD ' "$DK_DUMP") || { fail "list $1 did not open"; return 1; }
    read -r _ x y w h <<< "$l"
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.8 "row $2"; dk_park; dk_settle
}
geo() {
    HG_S=""
    read -r _ HG_S HG_COLS HG_ROWS HG_CW HG_CH HG_X0 HG_Y0 _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"
    read -r _ CAN_W CAN_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
}
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; geo; }
is_tm() { [[ -n "$HG_S" && "$HG_S" -gt 0 ]]; }
hxy() { # half-block (X, Y) -> viewport px of its centre: VX VY
    local cx=$(( HG_X0 + $1 * HG_CW + HG_CW / 2 )) cy=$(( HG_Y0 + $2 * HG_CH / 2 + HG_CH / 4 ))
    VX=$(( CV_X + (cx * CV_W + CV_W / 2) / CAN_W )); VY=$(( CV_Y + (cy * CV_H + CV_H / 2) / CAN_H ))
}
hb() { local row=$(( $2 / 2 )) l; l=$(grep -m1 "^TMHR $row " "$DK_DUMP"); l=${l#*|}; echo "${l:$(( $1 * 2 + $2 % 2 )):1}"; }
hb_run() { local x s=""; for (( x = $1; x <= $2; x++ )); do s+=$(hb "$x" "$3"); done; echo "$s"; }

# --- an EMPTY ANSI layer ---
draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
dd_pick 2 1 # KIND: ANSI
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 1 )) $(( CR_Y + 1 )); settle "an ANSI layer"
is_tm && pass "a TEXTMODE layer (slot $HG_S, ${HG_COLS}x$HG_ROWS)" || { fail "no TEXTMODE layer: [$(grep -m1 '^TMHG ' "$DK_DUMP")]"; assert_no_crash; exit 0; }

# R4-100: nothing typed, Esc - the layer stays (it was deleted as an empty text layer)
key Escape; settle "Esc, nothing typed"
is_tm && pass "R4-100: Esc on an EMPTY TEXTMODE layer - the layer stays, still TEXTMODE" || fail "the empty layer went: [$(grep -m1 '^TMHG ' "$DK_DUMP")]"
key b; settle "Brush tool"
is_tm && pass "... and another tool: still there" || fail "after the Brush tool: [$(grep -m1 '^TMHG ' "$DK_DUMP")]"
screenshot "textmode-stays-empty"

# R4-102: a 1 px brush stroke sideways, wobbling inside one half-row
key bracketleft; key bracketleft; key bracketleft; key bracketleft; wait_for 0.2 "Brush size 1"
HY=5 # half-row 5: the bottom halves of cell row 2
hxy 3 $HY; X0=$VX; Y0=$VY; hxy 4 $HY; STEP=$(( VX - X0 ))
J=$(( (CV_H * HG_CH / 4) / CAN_H / 2 )); (( J < 1 )) && J=1 # a third of the way to the half's edge
info "half-row $HY at y=$Y0, ${STEP} px a cell, wobble +-$J px"
mouse_down "$X0" "$Y0"; sleep 0.15
for (( k = 1; k <= 18; k++ )); do
    hover $(( X0 + k * STEP / 2 )) $(( Y0 + (k % 2 == 0 ? J : -J) ))
done
hover $(( X0 + 9 * STEP )) "$Y0"; sleep 0.15; mouse_up; settle "stroked"
RUN=$(hb_run 3 12 $HY); ABOVE=$(hb_run 2 13 $(( HY - 1 ))); BELOW=$(hb_run 2 13 $(( HY + 1 )))
info "stroke [$RUN] above [$ABOVE] below [$BELOW]"
[[ "$RUN" == FFFFFFFFFF ]] && pass "R4-102: a 1 px stroke to the right: one half-row of half-blocks" || fail "stroke row [$RUN]"
[[ "$ABOVE$BELOW" == "........................" ]] && pass "... nothing above or below it (half height all the way)" || fail "stroke spilled: above [$ABOVE] below [$BELOW]"
# ... and back to the left, one half-row up, wobbling the other way
hxy 12 $(( HY - 2 )); X0=$VX; Y0=$VY
mouse_down "$X0" "$Y0"; sleep 0.15
for (( k = 1; k <= 18; k++ )); do
    hover $(( X0 - k * STEP / 2 )) $(( Y0 + (k % 2 == 0 ? -J : J) ))
done
hover $(( X0 - 9 * STEP )) "$Y0"; sleep 0.15; mouse_up; settle "stroked left"
RUN=$(hb_run 3 12 $(( HY - 2 ))); ABOVE=$(hb_run 2 13 $(( HY - 3 )))
[[ "$RUN" == FFFFFFFFFF && "$ABOVE" == "............" && "$(hb_run 3 12 $(( HY - 1 )))" == ".........." ]] && pass "... to the left too" || fail "left stroke [$RUN] above [$ABOVE] between [$(hb_run 3 12 $(( HY - 1 )))]"
screenshot "textmode-stays-brush"

# R4-101: the things that turned it into an image layer
key ctrl+m; settle "Ctrl+M: the Character Map"
is_tm && pass "R4-101: Ctrl+M (the Character Map) - still TEXTMODE" || fail "Ctrl+M baked it: [$(grep -m1 '^TMHG ' "$DK_DUMP")]"
key ctrl+m; settle "Ctrl+M again"
key ctrl+t; settle "Ctrl+T"
is_tm && [[ "$(hb_run 3 12 $HY)" == FFFFFFFFFF ]] && pass "Ctrl+T: refused on a TEXTMODE layer, its cells kept" || fail "Ctrl+T: [$(grep -m1 '^TMHG ' "$DK_DUMP")] row [$(hb_run 3 12 $HY)]"
key Escape; settle "Esc"
key b; settle "Brush tool"
# Ctrl+Shift+D: the copy is a TEXTMODE layer with the same cells (TEXT_LAYER_copy_data -> TM_copy_slot)
D0=$(grep -m1 '^TMHG ' "$DK_DUMP" | cut -d' ' -f2)
key ctrl+shift+d; settle "Duplicate Layer"
is_tm && [[ "$HG_S" != "$D0" && "$(hb_run 3 12 $HY)" == FFFFFFFFFF ]] && pass "Duplicate Layer: a TEXTMODE copy (slot $D0 -> $HG_S), its cells too" || fail "duplicate: [$(grep -m1 '^TMHG ' "$DK_DUMP")] row [$(hb_run 3 12 $HY)]"
key Delete; settle "Delete, no selection"
is_tm && [[ "$(hb_run 3 12 $HY)$(hb_run 3 12 $(( HY - 2 )))" == "...................." ]] && pass "Delete with no selection: the cells emptied, the layer still TEXTMODE (not deleted)" || fail "Delete: [$(grep -m1 '^TMHG ' "$DK_DUMP")] rows [$(hb_run 3 12 $HY)] [$(hb_run 3 12 $(( HY - 2 )))]"
key t; settle "the Text tool"
hxy 20 1; click "$VX" "$VY"; wait_for 0.5 "edit the layer"
type_text "HI"; wait_for 0.4 "typed"
key Escape; settle "Esc with text"
is_tm && pass "Esc with the Text tool on a TEXTMODE layer with text: still TEXTMODE (not rasterized)" || fail "Esc rasterized it: [$(grep -m1 '^TMHG ' "$DK_DUMP")]"
[[ "$(grep -m1 '^TMHR 0 ' "$DK_DUMP" | sed 's/.*|//' | cut -c41-44)" == "####" ]] && pass "... HI in its cells" || fail "HI: [$(grep -m1 '^TMHR 0 ' "$DK_DUMP" | sed 's/.*|//' | cut -c37-48)]"
screenshot "textmode-stays-text"
assert_no_crash
info "=== TEXTMODE stays: done ==="
