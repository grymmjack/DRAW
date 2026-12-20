#!/bin/bash
# =============================================================================
# canvas-recording-preview-aa.sh — QA test: the Canvas Recording viewer shows a big canvas
# smoothly (Rick 2026-12-13: "this should use anti-aliasing not this chunky format in the
# preview"). The frame was drawn at the dialog's own size and the dialog scaled up, nearest:
# 1 px detail came out as hard black / white blocks. Now it is drawn at window resolution,
# each pixel the average of the canvas pixels it covers (CREC_view_paint).
#   A 1200 x 800 picture of 1 px black / white stripes is shrunk into the preview: averaged,
#   most of it is grey; the old drawing had no grey at all.
# Dump: DOCK_DUMP + ".crecv" (CRECV x y scale bw b2w btnY btn2Y frame top pw ph fps typing); dialog px
# are viewport px here (the dialog's scale is the display scale).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE CANVAS_RECORDING=TRUE CANVAS_RECORDING_MB=64
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== Canvas Recording viewer: a big canvas, smoothed ==="

PA_DIR="$(mktemp -d /tmp/draw-qa-crecaa-XXXXXX)"
magick -size 2x1 xc:black -fill white -draw "point 1,0" "PNG32:$PA_DIR/stripe.png"
magick -size 1200x800 "tile:$PA_DIR/stripe.png" "PNG32:$PA_DIR/stripes.png"
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "$1"; }
# share of a capture's pixels that are in-between greys (neither black nor white)
grey_share() { magick "$1" -colorspace gray -fx "(u > 0.15 && u < 0.85) ? 1 : 0" -format "%[fx:mean*100]" info: 2>/dev/null | cut -d. -f1; }

draw_quit; draw_settle; rm -f "$DK_DUMP.crecv"
DRAW_EXTRA_ARGS="$PA_DIR/stripes.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "the picture"
assert_no_crash

pcmd "View: Canvas Recording"; wait_for 1.0 "the viewer"
hover 5 $(( VIEWPORT_H / 2 )); wait_for 0.3 "render"; hover 7 $(( VIEWPORT_H / 2 )); wait_for 0.5 "render"
if [[ ! -s "$DK_DUMP.crecv" ]]; then
    fail "the viewer wrote no geometry ($DK_DUMP.crecv)"
else
    read -r _ V_X V_Y _ _ _ _ _ _ V_TOP V_PW V_PH _ <<< "$(tr -d '\r' < "$DK_DUMP.crecv")"
    # (a build before this fix dumps no box: its fixed one, 424 x 240 under a 17 px title)
    [[ -n "$V_PH" ]] || { V_TOP=23; V_PW=424; V_PH=240; info "no preview box in the dump: the old fixed box"; }
    if [[ -z "$V_X" ]]; then
        fail "the dump has no dialog position: [$(cat "$DK_DUMP.crecv")]"
    else
        screenshot "canvas-recording-preview-aa"
        # the middle of the picture (1200 x 800 fits the box's height: it is centred)
        snap_region $(( V_X + 8 + V_PW / 2 - 40 )) $(( V_Y + V_TOP + V_PH / 2 - 30 )) 80 60 "crec-preview-aa"
        G=$(grey_share "$SNAP_RESULT")
        info "in-between greys: ${G:-?} % of the preview's middle"
        (( ${G:-0} >= 50 )) && pass "1 px stripes shrunk into the preview are averaged: ${G} % grey (nearest gave none)" || fail "the preview is not smoothed: ${G:-?} % grey"
    fi
fi
key Escape; wait_for 0.8 "closed"
assert_no_crash

draw_quit; draw_settle
rm -rf "$PA_DIR" "$DK_DUMP.crecv"
# (no relaunch: the runner starts every test on a fresh DRAW)
