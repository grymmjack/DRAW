#!/bin/bash
# =============================================================================
# file-draw-alpha-roundtrip.sh — a .draw keeps its semi-transparent pixels exactly
# through open + save (TOOLS/DRW.BM DRW_load_binary / DRW_save_binary).
#
# Found 2026-12-09 while speeding up the 4096x4096 save: the loader put each pixel
# with PSET, which BLENDS onto the new transparent layer - a red at 60 % alpha
# (00 00 FF 99 BGRA) came back as 00 00 99 99, darker on every open + save. Pixels
# now go in a row at a time from the file's bytes (and out the same way).
#
#   1. a 64x64 PNG of semi-transparent colours -> --export a.draw: its layer holds
#      the picture's BGRA bytes exactly
#   2. a.draw -> --export b.draw (DRAW opens the project, saves it): the same bytes
# =============================================================================
info "=== .draw: semi-transparent pixels survive open + save ==="

AR_DIR="$(mktemp -d /tmp/draw-qa-alphart-XXXXXX)"
AR_PY="$DRAW_ROOT/QA/fixtures/png-chunk.py"
# red -> blue across, alpha 15 % -> 85 % down: no two rows alike, no opaque pixel
magick -size 64x64 gradient:red-blue -rotate 90 \( -size 64x64 gradient:"gray(15%)"-"gray(85%)" \) \
    -alpha off -compose CopyOpacity -composite "PNG32:$AR_DIR/src.png"
magick "$AR_DIR/src.png" -depth 8 "BGRA:$AR_DIR/src.bgra"

ar_export() { # IN OUT: DRAW opens IN and exports OUT, with its own config / data folders
    mkdir -p "$AR_DIR/home"
    ( cd "$DRAW_ROOT" && HOME="$AR_DIR/home" XDG_CONFIG_HOME="$AR_DIR/home/.config" APPDATA="$AR_DIR/home/.config" XDG_DATA_HOME="$AR_DIR/home/.local/share" DRAW_DATA_DIR="$AR_DIR/home/.local/share/DRAW" \
        XDG_CACHE_HOME="$AR_DIR/home/.cache" LOCALAPPDATA="$AR_DIR/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$1" --export "$2" </dev/null >>"$AR_DIR/cli.txt" 2>&1 )
}

assert_no_crash
draw_quit
draw_settle
ar_export "$AR_DIR/src.png" "$AR_DIR/a.draw"
[[ "$(python3 "$AR_PY" has-pixels "$AR_DIR/a.draw" "$AR_DIR/src.bgra" 2>&1)" == yes ]] \
    && pass "PNG -> .draw: the layer holds the picture's semi-transparent pixels exactly" \
    || fail "a.draw: the picture's BGRA bytes are not in its project data ($(tail -2 "$AR_DIR/cli.txt" | tr '\n' ' '))"
ar_export "$AR_DIR/a.draw" "$AR_DIR/b.draw"
[[ "$(python3 "$AR_PY" has-pixels "$AR_DIR/b.draw" "$AR_DIR/src.bgra" 2>&1)" == yes ]] \
    && pass ".draw opened and saved again: the same bytes (no PSET blend darkening them)" \
    || fail "b.draw: the pixels changed through open + save ($(tail -2 "$AR_DIR/cli.txt" | tr '\n' ' '))"

# (no relaunch: the runner starts every test on a fresh DRAW)
rm -rf -- "${AR_DIR:?}"
info "=== .draw alpha round trip: done ==="
