#!/bin/bash
# =============================================================================
# textmode-halfblock.sh — QA test: the drawing tools on a TEXTMODE layer draw
# half-blocks (R4-32, Rick 2026-12-07: "when i am on a textmode layer i would
# like all the drawing tools to work in text mode ... use halfblock mode for
# the tools like rect, circle, etc. like in moebius").
#
# A half-block = the top or bottom half of a cell (column x, half-row y). On an
# ANSI layer, white (FG) is palette 15:
#   1 Rect: its edges' halves white, inside clear - one undo step, redo
#   2 Line at 45 degrees: one half a step (no staircase: a 1 px line between
#     half centres = Moebius's line at half-block resolution)
#   3 Fill inside the rect: the inside white
#   4 Eraser across it: those halves clear
#   5 Ellipse: an outline, its middle clear
#   6 Brush: a stroke of halves; live while the button is down (R4-32d), one undo step
#   7 a plain pixel layer: drawing there leaves the TEXTMODE cells alone
#   8 MyPaint: live halves too (R4-32f), one undo step
#
# Dump: TMHG slot cols rows cellW cellH startX startY up dn full; TMHR row
# |cells (2 chars a cell: top, bottom - 0-F, "." clear, "##" a glyph);
# CANVAS w h; CANVR x y w h; HIST current count.
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 MYPAINT_BRUSH=ASSETS/BRUSHES/MYPAINT/classic/marker_fat.myb MYPAINT_SIZE=0 MYPAINT_SIZE_FROM_BRUSH=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: the drawing tools draw half-blocks ==="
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
    read -r _ HG_S HG_COLS HG_ROWS HG_CW HG_CH HG_X0 HG_Y0 HG_UP HG_DN HG_FULL _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"
    read -r _ CAN_W CAN_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
}
hist() { read -r _ H_CUR H_N _ <<< "$(grep -m1 '^HIST ' "$DK_DUMP")"; }
# half-block (X, Y) -> viewport px of its centre: VX VY
hxy() {
    local cx=$(( HG_X0 + $1 * HG_CW + HG_CW / 2 )) cy=$(( HG_Y0 + $2 * HG_CH / 2 + HG_CH / 4 ))
    VX=$(( CV_X + (cx * CV_W + CV_W / 2) / CAN_W )); VY=$(( CV_Y + (cy * CV_H + CV_H / 2) / CAN_H ))
}
hb() { # X Y: that half's colour (0-F, "." clear, "#" a glyph)
    local row=$(( $2 / 2 )) l
    l=$(grep -m1 "^TMHR $row " "$DK_DUMP"); l=${l#*|}
    echo "${l:$(( $1 * 2 + $2 % 2 )):1}"
}
hb_run() { # X1 X2 Y: the halves X1..X2 on half-row Y, as one string
    local x s=""
    for (( x = $1; x <= $2; x++ )); do s+=$(hb "$x" "$3"); done
    echo "$s"
}
hb_count() { grep '^TMHR ' "$DK_DUMP" | sed 's/.*|//' | tr -cd '0-9A-F' | wc -c; }
drag_hb() { # X1 Y1 X2 Y2: drag between the halves' centres
    local ax ay
    hxy "$1" "$2"; ax=$VX; ay=$VY; hxy "$3" "$4"
    drag "$ax" "$ay" "$VX" "$VY"; wait_for 0.6 "drawn"; dk_park; dk_settle
}

# --- an ANSI layer filling the canvas ---
draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
dd_pick 2 1 # KIND: ANSI
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 1 )) $(( CR_Y + 1 )); wait_for 0.8 "an ANSI layer"
type_text "X"; wait_for 0.4 "an X in cell 0, 0 (a glyph: the ## check below)"
key Escape; wait_for 0.5 "done editing"
key r; wait_for 0.6 "Rect tool"; dk_park; dk_settle; geo
info "grid ${HG_COLS}x$HG_ROWS cells of ${HG_CW}x$HG_CH at $HG_X0,$HG_Y0; canvas ${CAN_W}x$CAN_H on screen at $CV_X,$CV_Y ${CV_W}x$CV_H"
[[ -n "$HG_S" && "$HG_COLS" -ge 22 && "$HG_ROWS" -ge 6 ]] && pass "a TEXTMODE layer, current with the Rect tool (TMHG)" || { fail "no TEXTMODE layer to draw on: [$(grep -m1 '^TMHG ' "$DK_DUMP")]"; assert_no_crash; exit 0; }
B0=$(hb_count)
(( B0 == 0 )) && [[ "$(grep -m1 '^TMHR 0 ' "$DK_DUMP" | sed 's/.*|//' | cut -c1-2)" == "##" ]] && pass "it starts blank but for the X (a glyph: ##)" || fail "not blank: $B0 halves [$(grep -m1 '^TMHR 0 ' "$DK_DUMP" | cut -c1-40)]"

# 1 Rect
hist; H0=$H_CUR
drag_hb 2 2 10 6; hist
TOP=$(hb_run 2 10 2); BOT=$(hb_run 2 10 6); LEFT="$(hb 2 3)$(hb 2 4)$(hb 2 5)"; MID="$(hb_run 3 9 4)"
info "rect: top [$TOP] bottom [$BOT] left [$LEFT] middle [$MID]"
[[ "$TOP" == FFFFFFFFF && "$BOT" == FFFFFFFFF && "$LEFT" == FFF ]] && pass "Rect: its edges are white half-blocks" || fail "rect edges: top [$TOP] bottom [$BOT] left [$LEFT]"
[[ "$MID" == "......." ]] && pass "... its inside stays clear" || fail "rect inside [$MID]"
[[ "$(hb 2 1)$(hb 1 2)$(hb 11 2)$(hb 2 7)" == "...." ]] && pass "... nothing outside it" || fail "outside: $(hb 2 1)$(hb 1 2)$(hb 11 2)$(hb 2 7)"
(( H_CUR == H0 + 1 )) && pass "one undo step ($H0 -> $H_CUR)" || fail "history $H0 -> $H_CUR"
screenshot "halfblock-rect"
key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle
[[ "$(hb_run 2 10 2)" == "........." ]] && pass "Ctrl+Z: the rect is gone" || fail "undo: top [$(hb_run 2 10 2)]"
key ctrl+y; wait_for 0.6 "redo"; dk_park; dk_settle
[[ "$(hb_run 2 10 2)" == FFFFFFFFF ]] && pass "Ctrl+Y: back" || fail "redo: top [$(hb_run 2 10 2)]"

# 2 Line at 45 degrees
key l; wait_for 0.5 "Line tool"
drag_hb 13 1 19 7
DIAG=""; for k in 0 1 2 3 4 5 6; do DIAG+=$(hb $(( 13 + k )) $(( 1 + k ))); done
SIDE=""; for k in 0 1 2 3 4 5; do SIDE+=$(hb $(( 14 + k )) $(( 1 + k ))); done
info "line: diagonal [$DIAG] beside it [$SIDE]"
[[ "$DIAG" == FFFFFFF ]] && pass "Line: one half a step down the diagonal" || fail "line diagonal [$DIAG]"
[[ "$SIDE" == "......" ]] && pass "... no staircase beside it (a 1 px line = one half wide)" || fail "line staircase [$SIDE]"
screenshot "halfblock-line"
# ... from points off the halves' middles: the pointer snaps to them (Moebius steps a half at a time)
hxy 30 1; AX=$(( VX + 3 )); AY=$(( VY - 3 )); hxy 36 7; drag "$AX" "$AY" $(( VX - 3 )) $(( VY + 2 )); wait_for 0.6 "drawn"; dk_park; dk_settle
DIAG=""; for k in 0 1 2 3 4 5 6; do DIAG+=$(hb $(( 30 + k )) $(( 1 + k ))); done
SIDE=""; for k in 0 1 2 3 4 5; do SIDE+=$(hb $(( 31 + k )) $(( 1 + k ))); done
[[ "$DIAG$SIDE" == "FFFFFFF......" ]] && pass "Line from off-centre points: snapped to the halves' middles, the same clean diagonal" || fail "snapped line: diagonal [$DIAG] beside [$SIDE]"

# 3 Fill inside the rect
key f; wait_for 0.5 "Fill tool"
hxy 5 4; click "$VX" "$VY"; wait_for 0.8 "filled"; dk_park; dk_settle
MID=$(hb_run 3 9 4)
[[ "$MID" == FFFFFFF ]] && pass "Fill: the rect's inside white" || fail "fill: middle [$MID]"
[[ "$(hb 1 4)$(hb 12 4)" == ".." ]] && pass "... not past its edges" || fail "fill leaked: $(hb 1 4)$(hb 12 4)"
screenshot "halfblock-fill"

# 4 Eraser across it
key e; wait_for 0.5 "Eraser"
drag_hb 4 4 8 4
MID=$(hb_run 4 8 4)
[[ "$MID" == "....." ]] && pass "Eraser: those halves clear" || fail "eraser: [$MID]"
[[ "$(hb 4 2)" == F ]] && pass "... the rect's top edge kept" || fail "eraser took the top edge: $(hb 4 2)"
screenshot "halfblock-erase"

# 5 Ellipse
key c; wait_for 0.5 "Ellipse tool"
N0=$(hb_count)
drag_hb 2 9 12 $(( HG_ROWS * 2 - 1 > 15 ? 15 : HG_ROWS * 2 - 1 ))
N1=$(hb_count)
(( N1 - N0 >= 12 )) && pass "Ellipse: an outline of halves ($(( N1 - N0 )) more)" || fail "ellipse: $N0 -> $N1 halves"
EY=$(( (9 + (HG_ROWS * 2 - 1 > 15 ? 15 : HG_ROWS * 2 - 1)) / 2 ))
[[ "$(hb 7 $EY)" == "." ]] && pass "... its middle clear" || fail "ellipse middle: $(hb 7 $EY)"
screenshot "halfblock-ellipse"

# 6 Brush
key b; wait_for 0.5 "Brush tool"
N0=$(hb_count)
drag_hb 15 10 20 10
RUN=$(hb_run 15 20 10)
[[ "$RUN" == FFFFFF ]] && pass "Brush: a stroke of halves [$RUN]" || fail "brush: [$RUN] ($N0 -> $(hb_count))"
screenshot "halfblock-brush"

# 6b the live look (R4-32d): while the button is down the stroke already shows as halves;
# on release it is one undo step (back to the cells as the stroke began)
hxy 15 14; mouse_down "$VX" "$VY"; sleep 0.2
for x in 16 17 18 19 20 21 22; do hxy "$x" 14; hover "$VX" "$VY"; sleep 0.12; done  # (past 20: a smoothed stroke trails the pointer)
sleep 0.4; dk_settle
LIVE=$(hb_run 15 20 14)
mouse_up; wait_for 0.6 "let go"; dk_park; dk_settle
[[ "$LIVE" == FFFFFF ]] && pass "Brush, button still down: the stroke shows as halves already [$LIVE]" || fail "live: [$LIVE] while held"
[[ "$(hb_run 15 20 14)" == FFFFFF ]] && pass "... and lands the same on release" || fail "live release: [$(hb_run 15 20 14)]"
key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle
[[ "$(hb_run 15 20 14)|$(hb_run 15 20 10)" == "......|FFFFFF" ]] && pass "Ctrl+Z: the live stroke goes in one step, the stroke before stays" || fail "live undo: 14 [$(hb_run 15 20 14)] 10 [$(hb_run 15 20 10)]"
key ctrl+y; wait_for 0.6 "redo"; dk_park; dk_settle
[[ "$(hb_run 15 20 14)" == FFFFFF ]] && pass "Ctrl+Y: back" || fail "live redo: [$(hb_run 15 20 14)]"

# 6c a shape's preview shows as the halves it will land as: the held preview = the result
key r; wait_for 0.5 "Rect tool"
hxy 24 3; mouse_down "$VX" "$VY"; sleep 0.2
for p in "28 6" "31 9" "34 12"; do hxy $p; hover "$VX" "$VY"; sleep 0.15; done
sleep 0.5
hxy 23 2; RX=$VX; RY=$VY; hxy 31 9; RW=$(( VX - RX )); RH=$(( VY - RY ))
snap_region "$RX" "$RY" "$RW" "$RH" "rect-held"; HELD=$SNAP_RESULT
mouse_up; wait_for 0.6 "let go"; dk_settle
snap_region "$RX" "$RY" "$RW" "$RH" "rect-landed"; LANDED=$SNAP_RESULT
assert_regions_same "$HELD" "$LANDED" "Rect: the preview while dragging is the half-blocks it lands as" 20
[[ "$(hb 24 3)" == F && "$(hb 27 3)" == F && "$(hb 24 6)" == F ]] && pass "... the rect's halves set (24,3 / 27,3 / 24,6)" || fail "rect halves: $(hb 24 3) $(hb 27 3) $(hb 24 6)"
dk_park; dk_settle

# 7 a plain pixel layer: the cells stay as they are
BEFORE=$(grep '^TMHR ' "$DK_DUMP" | md5sum)
key ctrl+shift+n; wait_for 0.8 "a new layer"; dk_park; dk_settle
grep -q '^TMHG ' "$DK_DUMP" && fail "TMHG on a pixel layer" || pass "a pixel layer is current (no TMHG)"
key r; wait_for 0.5 "Rect tool"
snap_region "$CV_X" "$CV_Y" "$CV_W" "$CV_H" "px-before"; PX0=$SNAP_RESULT
hxy 3 3; AX=$VX; AY=$VY; hxy 9 9; drag "$AX" "$AY" "$VX" "$VY"; wait_for 0.6 "drawn"; dk_park; dk_settle
snap_region "$CV_X" "$CV_Y" "$CV_W" "$CV_H" "px-after"
assert_regions_differ "$PX0" "$SNAP_RESULT" "the pixel layer got its rect"
dk_p layers
click $(( P_X + 60 )) $(( P_Y + 16 + 20 + 10 )); wait_for 0.6 "the TEXTMODE layer again"; dk_park; dk_settle
AFTER=$(grep '^TMHR ' "$DK_DUMP" | md5sum)
if grep -q '^TMHG ' "$DK_DUMP"; then
    [[ "$AFTER" == "$BEFORE" ]] && pass "... the TEXTMODE cells untouched by it" || fail "the cells changed under a pixel-layer rect"
else
    fail "could not select the TEXTMODE layer again (layers panel at $P_X,$P_Y)"
fi

# 8 MyPaint, live too (last: its palette docks in and stays, moving the canvas) (R4-32f): halves while the button is down, one undo step
dk_park; key question; wait_for 1.0 "command palette"; type_text "MyPaint Brush Tool"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "MyPaint"; dk_park; dk_settle
geo # the MyPaint palette docks in and the canvas moves
# the palette takes room and the canvas's left edge goes off-screen: start where it shows
M0=0; while (( M0 < 60 )); do hxy "$M0" 17; (( VX >= 170 )) && break; M0=$(( M0 + 1 )); done
M1=$(( M0 + 1 )); M5=$(( M0 + 5 )); M8=$(( M0 + 8 ))
[[ "$(hb_run "$M0" "$M8" 17)" == "........." ]] || fail "MyPaint: half-row 17 at $M0..$M8 not empty to start [$(hb_run "$M0" "$M8" 17)]"
hxy "$M0" 17; mouse_down "$VX" "$VY"; sleep 0.2
for (( x = M1; x <= M8; x++ )); do hxy "$x" 17; hover "$VX" "$VY"; sleep 0.12; done
sleep 0.4; dk_settle; screenshot "halfblock-mypaint-held"
for (( i = 0; i < 6; i++ )); do MLIVE=$(hb_run "$M1" "$M5" 17); [[ "$MLIVE" =~ ^[0-9A-F]{5}$ ]] && break; sleep 0.2; dk_settle; done # (still held: MyPaint's last dabs can land a frame late in a busy batch)
mouse_up; wait_for 0.6 "let go"; dk_park; dk_settle
[[ "$MLIVE" =~ ^[0-9A-F]{5}$ ]] && pass "MyPaint, button still down: the stroke shows as halves already [$MLIVE] ($M1..$M5)" || fail "MyPaint live: [$MLIVE] while held ($M1..$M5)"
MDONE=$(hb_run "$M1" "$M5" 17)
key ctrl+z; wait_for 0.6 "undo"; dk_park; dk_settle
[[ "$MDONE" =~ ^[0-9A-F]{5}$ && "$(hb_run "$M0" "$M8" 17)" == "........." ]] && pass "... it lands [$MDONE] and one Ctrl+Z takes it all" || fail "MyPaint: landed [$MDONE], after undo [$(hb_run "$M0" "$M8" 17)]"
key ctrl+y; wait_for 0.6 "redo"; dk_park; dk_settle
assert_no_crash
assert_window_exists
draw_quit; draw_settle
info "=== TEXTMODE half-blocks done ==="
