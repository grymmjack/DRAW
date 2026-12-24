#!/bin/bash
# =============================================================================
# soft-fg-text.sh — text typed in a SEE-THROUGH colour onto a transparent layer keeps
# the colour (GUI/TEXT-LAYER.BM TEXT_LAYER_render).
#
# Found 2026-12-09: the text layer printed its glyphs with QB64's blend onto empty
# pixels, and the blend mixes in the RGB under the glyph - black on an empty pixel.
# A 50 % red FG came out 50 % DARK red, and every antialiased TrueType edge came out
# darker than the text (a standalone probe: a red "O" in DejaVu Sans, 122 of its 126
# soft edge pixels darker than red). Before each printed pass the empty pixels in the
# glyph's box now carry the pass's colour at alpha 0 (TL_tint_clear), put back to 0
# after the render (TL_tint_reset).
#
#   picture: 64x64, left half opaque red, right half 50 % red
#   the FG picked from the soft half, the layer cleared, T, click, "HH", Escape,
#   Ctrl+S; the file re-exported on the command line: the text must hold runs of
#   00 00 FF 80 (red at 50 %; FE: QB64's blend rounds), not 00 00 7F 80 (darkened)
#   twice: plain, and ITALIC (Ctrl+I first: Tiny5 has no italic face, so the faux
#   italic path - a temp image sheared into the layer)
# QA-OPTIONS: ANTIALIAS=FALSE
# =============================================================================
info "=== See-through text on an empty layer keeps its colour ==="

ST_DIR="$(mktemp -d /tmp/draw-qa-softtext-XXXXXX)"
ST_PY="$DRAW_ROOT/QA/fixtures/png-chunk.py"
magick -size 64x64 xc:none -fill "rgba(255,0,0,1)" -draw "rectangle 0,0 31,63" \
    -fill "rgba(255,0,0,0.502)" -draw "rectangle 32,0 63,63" "PNG32:$ST_DIR/src.png"

# one case: a fresh copy of the picture, the soft red picked, the layer cleared, typed
# (ITALIC=1: Ctrl+I first - Tiny5 has no italic face, so the FAUX italic path: a
# temp image sheared into the layer), Ctrl+S, re-exported on the command line
st_case() { # st_case NAME ITALIC
    cp "$ST_DIR/src.png" "$ST_DIR/$1.png"
    draw_quit; draw_settle
    DRAW_EXTRA_ARGS="$ST_DIR/$1.png"; draw_launch 15
    wait_for 1.5 "picture loaded"; assert_no_crash
    # the soft red from the right half (leave the picker with B: it takes R itself)
    wake_draw; key i; wait_for 0.4 "Picker"; click $(( CANVAS_CX + 12 )) "$CANVAS_CY"; wait_for 0.4 "picked"
    key b; wait_for 0.4 "Brush"
    wake_draw; key ctrl+a; wait_for 0.4 "Select All"; key Delete; wait_for 0.4 "cleared"; key ctrl+d; wait_for 0.3 "deselected"
    wake_draw; key t; wait_for 0.5 "Text tool"
    click $(( CANVAS_CX - 30 )) $(( CANVAS_CY - 20 )); wait_for 0.6 "text cursor"
    [[ "$2" == 1 ]] && { key ctrl+i; wait_for 0.4 "italic"; }
    type_text "HH"; wait_for 0.6 "typed"
    key Escape; wait_for 0.6 "text committed"
    screenshot "soft-fg-text-$1"
    wake_draw; key ctrl+s; wait_for 2.0 "saved"
    assert_no_crash
    draw_quit; draw_settle
    mkdir -p "$ST_DIR/home"
    ( cd "$DRAW_ROOT" && HOME="$ST_DIR/home" XDG_CONFIG_HOME="$ST_DIR/home/.config" APPDATA="$ST_DIR/home/.config" XDG_DATA_HOME="$ST_DIR/home/.local/share" DRAW_DATA_DIR="$ST_DIR/home/.local/share/DRAW" \
        XDG_CACHE_HOME="$ST_DIR/home/.cache" LOCALAPPDATA="$ST_DIR/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$ST_DIR/$1.png" --export "$ST_DIR/$1.draw" </dev/null >/dev/null 2>&1 )
    ST_RUNS=$(python3 "$ST_PY" runs "$ST_DIR/$1.draw" 3 2>&1 | tr " " "\n" | grep "^0000" | tr "\n" " ")
    info "$1: red runs ${ST_RUNS:-none}"
    case " $ST_RUNS " in
        *" 0000ff80 "*|*" 0000fe80 "*) pass "$1: the text is red at 50 % (00 00 FF 80; QB64's blend may round the red to FE)" ;;
        *) fail "$1: no 50 % red (00 00 FF 80) in the text - red runs: ${ST_RUNS:-none}" ;;
    esac
    [[ " $ST_RUNS " == *" 00007f80 "* ]] && fail "$1: the text holds DARKENED red (00 00 7F 80)"
}
st_case plain 0
st_case italic 1

DRAW_EXTRA_ARGS=""; draw_launch 15
assert_no_crash
rm -rf -- "${ST_DIR:?}"
info "=== see-through text: done ==="
