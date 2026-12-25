#!/bin/bash
# =============================================================================
# new-image-fit.sh — QA test: the NEW IMAGE dialog fits its rows (R4-31, Rick
# 2026-12-07: "new image dialog needs to be taller and wider it seems?" - the
# PREVIEW zoom row ran into the GRID column, the TOOLS column was cut off and
# the scroll bar sat on it).
#
#   1 a narrow window (DISPLAY_SCALE 2 on the QA screen): no control past its
#     column's right edge - a row too long for the column wraps; the dialog in
#     the window; the scroll bar (if any) right of the last column
#   2 a wide window (DISPLAY_SCALE 1): every column as wide as its widest row
#     (the PREVIEW zoom buttons on one line), the dialog as tall as its tallest
#     column (nothing to scroll), still no control past its column
#
# Dump (.newimg): NEWIMGC <control> x y w h (viewport px; COL1-2 the columns),
# NEWIMGO scroll maxScroll dialogH ...
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== NEW IMAGE: the dialog fits its rows ==="
NI_F="$DK_DUMP.newimg"

ni_open() {
    rm -f "$NI_F"; key ctrl+n; wait_for 1.0 "File > New"
    local t=0; while [[ ! -s "$NI_F" ]] && (( t < 20 )); do sleep 0.2; t=$(( t + 1 )); done
    grep -q '^NEWIMGC COL2 ' "$NI_F" && pass "the dialog is open (its columns dumped)" || { fail "no COL lines in $NI_F"; return 1; }
}
ni_ctl() { grep -m1 "^NEWIMGC $1 " "$NI_F" | awk '{print $3, $4, $5, $6}'; }

# every control inside a column ends inside it; sets OVER (count) and OVER_LIST
ni_check_cols() {
    OVER=0; OVER_LIST=""
    local c cx cy cw ch nm x y w h
    for c in 1 2; do
        read -r cx cy cw ch <<< "$(ni_ctl COL$c)"
        COLX[$c]=$cx; COLW[$c]=$cw
        while read -r _ nm x y w h; do
            [[ "$nm" == COL* || "$nm" == ROW* ]] && continue
            (( x >= cx && x < cx + cw && y >= cy && y < cy + ch )) || continue
            if (( x + w > cx + cw )); then OVER=$(( OVER + 1 )); OVER_LIST+=" $nm($(( x + w - cx - cw ))px)"; fi
        done < <(grep '^NEWIMGC ' "$NI_F")
    done
}
ni_dialog_right() { local x y w h; read -r x y w h <<< "$(ni_ctl CLOSE)"; echo $(( x + w + 1 )); }
zoom_rows() { # the distinct rows the PREVIEW zoom buttons sit on
    grep '^NEWIMGC OPT:PREVIEW_ZOOM:' "$NI_F" | awk '{print $4}' | sort -u | wc -l
}

# 1 narrow
draw_quit; draw_settle
draw_launch 15; wait_for 1.2 "DRAW up"; dk_begin; dk_scr
ni_open || exit 1
ni_check_cols
info "narrow: viewport ${SCR_W}px; columns ${COLW[1]}px at ${COLX[1]} / ${COLX[2]}"
(( OVER == 0 )) && pass "narrow: no control past its column" || fail "narrow: $OVER past their column:$OVER_LIST"
R=$(ni_dialog_right)
(( R <= SCR_W )) && pass "narrow: the dialog fits the window (right edge $R of $SCR_W)" || fail "narrow: dialog right edge $R past $SCR_W"
L3=$(( COLX[2] + COLW[2] ))
(( R - L3 >= 12 )) && pass "narrow: a lane right of the last column for the scroll bar ($(( R - L3 ))px)" || fail "narrow: only $(( R - L3 ))px right of the last column"
ni_reveal OPT:PREVIEW_ZOOM:1X; NZ=$(zoom_rows); info "the PREVIEW zoom buttons on $NZ line(s)"
(( NZ >= 1 )) && pass "the PREVIEW zoom buttons are there" || fail "no PREVIEW zoom buttons"
screenshot "new-image-fit-narrow"
key Escape; wait_for 0.5 "closed"
draw_quit; draw_settle

# 2 wide
# [macOS] a scale-1 window twice the viewport is larger than the Retina screen
# (QB64-PE #789 - the window is points, not pixels): the launch's geometry
# check would end the script. The narrow pass above is the Mac's check.
if [[ ${QA_OS:-Linux} == macOS* ]]; then
    info "wide: skipped on macOS (a scale-1 window ${VIEWPORT_W}x${VIEWPORT_H} @ 2 does not fit the screen - QB64-PE #789)"
    info "=== NEW IMAGE fit done ==="
    exit 0
fi
# the same window at scale 1: a viewport twice as wide and tall (the harness's
# geometry model follows: VIEWPORT_W / _H, DISPLAY_SCALE - put back after)
OLD_VW=$VIEWPORT_W; OLD_VH=$VIEWPORT_H; OLD_DS=$DISPLAY_SCALE
VIEWPORT_W=$(( OLD_VW * OLD_DS )); VIEWPORT_H=$(( OLD_VH * OLD_DS )); DISPLAY_SCALE=1
DRAW_TEST_OPTIONS+=" --option DISPLAY_SCALE=1 --option SCREEN_WIDTH=$VIEWPORT_W --option SCREEN_HEIGHT=$VIEWPORT_H"
draw_launch 15; wait_for 1.2 "DRAW up at scale 1"; dk_begin; dk_scr
ni_open || exit 1
ni_check_cols
read -r _ NO_SC NO_MAX NO_DH _ <<< "$(grep -m1 '^NEWIMGO ' "$NI_F")"
info "wide: viewport ${SCR_W}x$SCR_H; columns ${COLW[1]}px; dialog ${NO_DH}px tall, scroll max $NO_MAX"
(( OVER == 0 )) && pass "wide: no control past its column" || fail "wide: $OVER past their column:$OVER_LIST"
NZ=$(zoom_rows)
(( NZ == 1 )) && pass "wide: the PREVIEW zoom buttons on one line" || fail "wide: the zoom buttons on $NZ lines"
(( NO_MAX == 0 )) && pass "wide: as tall as its tallest column - nothing to scroll (${NO_DH}px)" || fail "wide: still scrolls ($NO_MAX), dialog ${NO_DH}px"
R=$(ni_dialog_right)
(( R <= SCR_W )) && pass "wide: the dialog fits the window (right edge $R)" || fail "wide: dialog right edge $R past $SCR_W"
screenshot "new-image-fit-wide"
key Escape; wait_for 0.5 "closed"
assert_no_crash
assert_window_exists
draw_quit; draw_settle

# 3 as wide, but 689 px tall (Rick's window, 2026-12-25: "there is a scroll vertical bar"):
# the rows move closer together instead of a scroll bar
VIEWPORT_H=689
DRAW_TEST_OPTIONS+=" --option SCREEN_HEIGHT=$VIEWPORT_H"
draw_launch 15; wait_for 1.2 "DRAW up, 689 tall"; dk_begin; dk_scr
ni_open || exit 1
read -r _ NO_SC NO_MAX NO_DH _ <<< "$(grep -m1 '^NEWIMGO ' "$NI_F")"
(( NO_MAX == 0 )) && pass "689 tall: nothing to scroll (dialog ${NO_DH}px of $SCR_H)" || fail "689 tall: still scrolls ($NO_MAX), dialog ${NO_DH}px of $SCR_H"
screenshot "new-image-fit-689"
key Escape; wait_for 0.5 "closed"
draw_quit; draw_settle
VIEWPORT_W=$OLD_VW; VIEWPORT_H=$OLD_VH; DISPLAY_SCALE=$OLD_DS
info "=== NEW IMAGE fit done ==="
