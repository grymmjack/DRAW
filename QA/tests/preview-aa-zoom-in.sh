#!/bin/bash
# =============================================================================
# preview-aa-zoom-in.sh — QA test: the Preview's SMOOTH at an in-between zoom in
#
# R4-109, Rick 2026-12-11 (an ANSI picture, the Preview at 132%): "the smoothed
# out doesn't seem to work anymore on this?" SMOOTH (CFG.PREVIEW_AA) ran only
# zoomed OUT. At 132% the Preview is zoomed in, so it drew hard pixels - and at
# an in-between zoom nearest neighbour makes source pixels 1 or 2 px wide in
# turn, so 1px shading (the ANSI shade blocks) came out as uneven stripes. Now,
# SMOOTH on, an in-between zoom takes each Preview pixel as the share of each
# source pixel it covers: even widths, a blend on the seams. A whole-number zoom
# stays hard pixels; SMOOTH off stays hard everywhere.
#
# Here a 1px black / white checkerboard: at 150% SMOOTH on the Preview shows
# greys; SMOOTH off, or 200%, only black and white.
# Dump: PVW visible x y w h zoom% aa ... (viewport px, as drawn)
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE PREVIEW_VISIBLE=1 PREVIEW_FOLLOW=0 PREVIEW_MODE=0
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== Preview: SMOOTH at an in-between zoom in ==="
command -v magick >/dev/null || { skip "preview-aa-zoom-in: no ImageMagick (magick)"; return 0; }
PA_DIR="/tmp/draw-qa-pvaa-$$"
mkdir -p "$PA_DIR"
trap 'rm -rf -- "${PA_DIR:?}"' EXIT
magick -size 2x2 xc:black -fill white -draw 'point 1,0' -draw 'point 0,1' -write mpr:t +delete -size 320x200 tile:mpr:t "PNG32:$PA_DIR/check.png"

pv_read() { read -r _ PV_VIS PV_X PV_Y PV_W PV_H PV_Z PV_AA _ <<< "$(grep -m1 '^PVW ' "$DK_DUMP")"; }
pv_colours() { # LABEL -> distinct colours along a row across the Preview's middle
    snap_region $(( PV_X + PV_W / 4 )) $(( PV_Y + PV_H / 2 )) $(( PV_W / 2 )) 1 "$1"
    magick "$SNAP_RESULT" -format '%k' info: 2>/dev/null
}
run_case() { # ZOOM AA LABEL -> K (colours)
    draw_quit; draw_settle; rm -f "$DK_DUMP"
    DRAW_EXTRA_ARGS="--option PREVIEW_ZOOM=$1 --option PREVIEW_AA=$2 --option PREVIEW_PAN_X=0 --option PREVIEW_PAN_Y=0 $PA_DIR/check.png"
    draw_launch 15; DRAW_EXTRA_ARGS=""
    wait_for 1.5 "the checkerboard at $1, AA $2"; assert_no_crash
    dk_begin; dk_park; dk_settle; pv_read
    K=$(pv_colours "$3")
    info "$3: Preview ${PV_W}x$PV_H at $PV_X,$PV_Y, zoom $PV_Z%, aa $PV_AA: $K colours"
    screenshot "preview-aa-zoom-in-$3"
}

run_case 1.5 TRUE z150-aa
[[ "$PV_Z" == 150 && "$PV_AA" == 1 ]] || fail "150% AA: the Preview at $PV_Z% aa $PV_AA"
(( K > 2 )) && pass "150% SMOOTH: the seams blended ($K colours)" || fail "150% SMOOTH: hard pixels ($K colours) - not smoothed"
run_case 1.5 FALSE z150-hard
(( K <= 2 )) && pass "150% SMOOTH off: hard pixels ($K colours)" || fail "150% SMOOTH off: $K colours (want 2)"
run_case 2 TRUE z200-aa
[[ "$PV_Z" == 200 ]] || fail "200%: the Preview at $PV_Z%"
(( K <= 2 )) && pass "200% SMOOTH: a whole-number zoom stays hard ($K colours)" || fail "200% SMOOTH: $K colours (want 2)"
assert_no_crash
draw_quit; draw_settle
info "=== Preview SMOOTH zoom in done ==="
