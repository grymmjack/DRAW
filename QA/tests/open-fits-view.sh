#!/bin/bash
# =============================================================================
# open-fits-view.sh - QA test: a picture just opened lies whole between the bars
#
# PNG, .draw, .aseprite and .psd (a new document for others: 100%, off to a side) took the window's whole height for their first zoom,
# so the top and bottom of the picture lay under the bars (2026-12-29). They ask
# ZOOM_fit_canvas now, as NEW does.
#
# Dump: ROWS full y1 y2 topH botH | VIEW zoom% offX offY tool | CVORG x y
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== An opened picture fits between the bars ==="
OF_DIR="$(mktemp -d /tmp/draw-qa-openfit-XXXXXX)"
magick -size 128x96 xc:'#c00000' "PNG32:$OF_DIR/small.png"
magick -size 2600x1900 xc:'#0000c0' "PNG32:$OF_DIR/big.png"
magick -size 128x96 xc:'#00c000' -depth 8 "$OF_DIR/one.psd"
cp "$DRAW_ROOT/DEV/DRAW Cursors.draw" "$OF_DIR/one.draw"
cp "$DRAW_ROOT/DEV/DRAW Cursors.aseprite" "$OF_DIR/one.aseprite"
echo '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="96"><rect width="128" height="96" fill="#c0c000"/></svg>' >"$OF_DIR/one.svg" # (a new document made for the file)
for f in small.png big.png one.draw one.psd one.aseprite one.svg; do
    draw_quit; draw_settle
    DRAW_EXTRA_ARGS="$OF_DIR/$f"
    draw_launch 15; wait_for 1.5 "loaded"
    assert_no_crash
    dk_begin; dk_park; dk_settle; dk_scr
    read -r _ _ RY1 RY2 RTH RBH <<< "$(grep -m1 '^ROWS ' "$DK_DUMP")"
    (( ${RTH:-0} > 0 && RY1 > DOCK_TOP )) && DOCK_TOP=$RY1
    (( ${RBH:-0} > 0 && RY2 < DOCK_BOT )) && DOCK_BOT=$RY2
    read -r _ Z _ <<< "$(grep -m1 '^VIEW ' "$DK_DUMP")"
    read -r _ OX OY <<< "$(grep -m1 '^CVORG ' "$DK_DUMP")"
    case $f in
        *.aseprite) read -r CW CH <<< "$(od -An -j8 -N4 -tu2 "$OF_DIR/$f")" ;; # (its header)
        *.svg) CW=128; CH=96 ;;
        *.draw) read -r CW CH <<< "$(magick identify -format '%w %h' "png:$OF_DIR/$f")" ;;
        *) read -r CW CH <<< "$(magick identify -format '%w %h\n' "$OF_DIR/$f" | head -1)" ;;
    esac
    T=$(( OY - DOCK_TOP )); B=$(( DOCK_BOT + 1 - (OY + CH * Z / 100) )); L=$(( OX - CAN_LX )); R=$(( CAN_RX + 1 - (OX + CW * Z / 100) ))
    info "$f $CW x $CH at $Z%: left $L right $R top $T bottom $B"
    (( L >= -1 && R >= -1 && T >= -1 && B >= -1 )) && pass "$f lies whole in the view" || fail "$f under the bars: left $L right $R top $T bottom $B"
    (( (T - B) * (T - B) <= 9 && (L - R) * (L - R) <= 9 )) && pass "$f is in the middle" || fail "$f is off the middle: left $L right $R top $T bottom $B"
done
DRAW_EXTRA_ARGS=""
rm -rf "$OF_DIR"
