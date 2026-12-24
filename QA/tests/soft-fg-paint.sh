#!/bin/bash
# =============================================================================
# soft-fg-paint.sh — painting a SEE-THROUGH colour onto empty pixels keeps the
# colour: a 50 % red lands as red at 50 % (BGRA 00 00 FF 80), not darker.
#
# QB64's blend onto a pixel that is not opaque multiplies the colour by its alpha
# (50 % red FF0000 -> 800000). Two ways to paint see-through:
#   * PAINT OPACITY below 100 % (keys 1-9) with an opaque FG
#   * a see-through FG - the picker takes one from a soft pixel
# Each case below: the layer cleared, one tool used, Ctrl+S, the file copied aside;
# afterwards each copy is opened and saved again on the command line (dropping the
# undo history) and its red runs are read (QA/fixtures/png-chunk.py runs).
#
#   picture: 64x64, left half opaque red, right half 50 % red
#   A  opacity 50 %, opaque FG: filled rectangle   B  ... brush stroke
#   C  see-through FG (picked), opacity 100 %: filled rectangle
#   D  ... brush stroke                            E  ... fill (the empty layer)
#   F  ... Edit > Stroke Selection round a marquee rectangle
#   G  ... line   H  ... ellipse   I  ... filled ellipse   J  ... Fill with FG (Backspace) in a marquee
# QA-OPTIONS: ANTIALIAS=FALSE
# =============================================================================
info "=== See-through paint on empty pixels keeps its colour ==="

SF_DIR="$(mktemp -d /tmp/draw-qa-softfg-XXXXXX)"
SF_PY="$DRAW_ROOT/QA/fixtures/png-chunk.py"
magick -size 64x64 xc:none -fill "rgba(255,0,0,1)" -draw "rectangle 0,0 31,63" \
    -fill "rgba(255,0,0,0.502)" -draw "rectangle 32,0 63,63" "PNG32:$SF_DIR/orig.png"

# open a fresh copy of the picture (Ctrl+S writes into the file it opened)
open_copy() {
    cp "$SF_DIR/orig.png" "$SF_DIR/$1"; SF_CUR="$SF_DIR/$1"
    draw_quit; draw_settle
    DRAW_EXTRA_ARGS="$SF_CUR"; draw_launch 15
    wait_for 1.5 "picture loaded"; assert_no_crash
}

L=$(( CANVAS_CX - 12 )); R=$(( CANVAS_CX + 12 ))
# (leave the picker with B: it takes R as its own key - hold R to sample the reference image)
pick()  { wake_draw; key i; wait_for 0.4 "Picker"; click "$1" "$CANVAS_CY"; wait_for 0.4 "picked"; key b; wait_for 0.4 "Brush"; }
clear_layer() { wake_draw; key ctrl+a; wait_for 0.4 "Select All"; key Delete; wait_for 0.4 "cleared"; key ctrl+d; wait_for 0.3 "deselected"; }
# keep NAME: Ctrl+S, then wait for the file to change (each keep follows a change) -
# under load a Ctrl+S can go unseen and the copy was the picture as opened (case C,
# 2026-12-16: the original's opaque half); once more if it did not change in 2 s
keep()  {
    local before i try
    before=$(cksum < "$SF_CUR")
    for try in 1 2; do
        wake_draw; key ctrl+s; wait_for 0.3 "saved"
        for (( i = 0; i < 20; i++ )); do [[ "$(cksum < "$SF_CUR")" != "$before" ]] && break 2; sleep 0.1; done
        info "keep $1: $(basename "$SF_CUR") unchanged after Ctrl+S (try $try)"
    done
    cp "$SF_CUR" "$SF_DIR/$1.png"
}
rectf() { wake_draw; key shift+r; wait_for 0.4 "Rectangle filled"; drag $(( CANVAS_CX - 30 )) $(( CANVAS_CY - 30 )) $(( CANVAS_CX + 30 )) $(( CANVAS_CY + 30 )); wait_for 0.6 "rectangle"; }
brushl() { wake_draw; key b; wait_for 0.4 "Brush"; drag $(( CANVAS_CX - 30 )) "$CANVAS_CY" $(( CANVAS_CX + 30 )) "$CANVAS_CY"; wait_for 0.6 "stroke"; }

# A, B: opaque red FG at 50 % paint opacity
open_copy p1.png
pick "$L"
clear_layer
wake_draw; key 5; wait_for 0.3 "opacity 50 %"
rectf; keep A
clear_layer
brushl; keep B
wake_draw; key 0; wait_for 0.3 "opacity 100 %"

# C, D, E: the see-through FG, from a fresh copy
open_copy p2.png
pick "$R"
screenshot "soft-fg-paint-picked"
clear_layer
rectf; keep C
clear_layer
brushl; keep D
clear_layer
wake_draw; key f; wait_for 0.4 "Fill"; click "$CANVAS_CX" "$CANVAS_CY"; wait_for 0.8 "filled"; keep E
clear_layer
wake_draw; key m; wait_for 0.4 "Marquee"
drag $(( CANVAS_CX - 30 )) $(( CANVAS_CY - 30 )) $(( CANVAS_CX + 30 )) $(( CANVAS_CY + 30 )); wait_for 0.5 "a rectangle selected"
wake_draw; key question; wait_for 1.0 "command palette"; type_text "Stroke Selection"; wait_for 0.6 "filtered"; key Return
wait_for 1.0 "STROKE SELECTION dialog"; key Return; wait_for 1.0 "stroked (the defaults: outside, 1 px)"
key ctrl+d; wait_for 0.3 "deselected"; keep F
clear_layer
wake_draw; key l; wait_for 0.4 "Line"; drag $(( CANVAS_CX - 30 )) "$CANVAS_CY" $(( CANVAS_CX + 30 )) "$CANVAS_CY"; wait_for 0.6 "line"; keep G
clear_layer
wake_draw; key c; wait_for 0.4 "Ellipse"; drag $(( CANVAS_CX - 30 )) $(( CANVAS_CY - 20 )) $(( CANVAS_CX + 30 )) $(( CANVAS_CY + 20 )); wait_for 0.6 "ellipse"; keep H
clear_layer
wake_draw; key shift+c; wait_for 0.4 "Ellipse filled"; drag $(( CANVAS_CX - 30 )) $(( CANVAS_CY - 20 )) $(( CANVAS_CX + 30 )) $(( CANVAS_CY + 20 )); wait_for 0.6 "filled ellipse"; keep I
clear_layer
wake_draw; key m; wait_for 0.4 "Marquee"
drag $(( CANVAS_CX - 30 )) $(( CANVAS_CY - 30 )) $(( CANVAS_CX + 30 )) $(( CANVAS_CY + 30 )); wait_for 0.5 "a rectangle selected"
wake_draw; key BackSpace; wait_for 0.8 "Fill with FG"; key ctrl+d; wait_for 0.3 "deselected"; keep J
assert_no_crash
draw_quit
draw_settle

mkdir -p "$SF_DIR/home"
for c in A B C D E F G H I J; do
    ( cd "$DRAW_ROOT" && HOME="$SF_DIR/home" XDG_CONFIG_HOME="$SF_DIR/home/.config" APPDATA="$SF_DIR/home/.config" XDG_DATA_HOME="$SF_DIR/home/.local/share" DRAW_DATA_DIR="$SF_DIR/home/.local/share/DRAW" \
        XDG_CACHE_HOME="$SF_DIR/home/.cache" LOCALAPPDATA="$SF_DIR/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$SF_DIR/$c.png" --export "$SF_DIR/$c.draw" </dev/null >/dev/null 2>&1 )
    SF_RUNS=$(python3 "$SF_PY" runs "$SF_DIR/$c.draw" 3 2>&1 | tr " " "\n" | grep "^0000" | tr "\n" " ")
    info "case $c: red runs ${SF_RUNS:-none}"
    case " $SF_RUNS " in
        *" 0000ff7f "*|*" 0000ff80 "*|*" 0000ff81 "*) pass "case $c: the paint is red at about 50 % (00 00 FF 80)" ;;
        *) fail "case $c: no 50 % red (00 00 FF 80) - red runs: ${SF_RUNS:-none}" ;;
    esac
    [[ " $SF_RUNS " == *" 0000ffff "* ]] && fail "case $c: an OPAQUE red run on the cleared layer (the clear or the undo missed?)"
done

DRAW_EXTRA_ARGS=""
# (no relaunch: the runner starts every test on a fresh DRAW)
rm -rf -- "${SF_DIR:?}"
info "=== see-through paint: done ==="
