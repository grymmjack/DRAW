#!/bin/bash
# =============================================================================
# draw-string-trace.sh — QA test: Layer > CONVERT TO DRAW STRING (action 2957,
# --draw-string-trace; TOOLS/DRAW-STR DSTR_trace$ + TOOLS/DRAW-STR-RUN DSTRX_trace_layer%;
# PLANS/DRAW-STRING.md phase 6): a pixel layer traced as DRAW commands into a DRAW STRING
# layer above it that draws the same pixels.
#   1. a picture in EGA colours (lines, a box, a disc, a lone pixel): palette numbers; the
#      new layer's own pixels (--export-layers) = the picture; the program it exports as
#      (--export NAME.draw.bas, compiled by qb64pe when there is one) draws them too
#   2. the .draw keeps it: opened again, the same layer pixels
#   3. colours that are in no palette: 32-bit C numbers, still the same pixels
#   4. an empty picture: exit 1, the console says so
#   5. the GUI: the command palette's CONVERT TO DRAW STRING - a DRAW STRING layer, its
#      status line; Ctrl+Z takes it away
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# QA-TIMEOUT: 300
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING: convert a pixel layer (trace) ==="

TC="$(mktemp -d /tmp/draw-qa-dstr-XXXXXX)"
mkdir -p "$TC/home"
EGA="$DRAW_ROOT/ASSETS/PALETTES/EGA (16).GPL"
QB="${QB64PE:-$HOME/git/qb64pe/qb64pe}"
D="$DRAW_ROOT/QA/.dock-dump.txt"

run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
said() { grep -v '^$' "$TC/$1.out" | sed 's/\x1b\[[0-9;]*m//g' | grep -i "$2" | tail -1; }
differ() { magick compare -metric AE "$1" "$2" null: 2>&1 | cut -d' ' -f1; }
drawn() { find "$1" -iname '*draw*.png' | head -1; } # the DRAW STRING layer's PNG of --export-layers DIR
same() { # DIR: the DRAW STRING layer's PNG and the picture layer's (both trimmed to their pixels), on black -> px that differ
    local a b; a=$(drawn "$1"); b=$(find "$1" -iname '*.png' ! -iname '*draw*' | head -1)
    [[ -n "$a" && -n "$b" ]] || { echo "no PNGs"; return; }
    [[ "$(magick identify -format %wx%h "$a")" == "$(magick identify -format %wx%h "$b")" ]] || { echo "sizes $(magick identify -format %wx%h "$a") / $(magick identify -format %wx%h "$b")"; return; }
    magick "$a" -background black -flatten "$1/a-f.png"; magick "$b" -background black -flatten "$1/b-f.png"
    differ "$1/a-f.png" "$1/b-f.png"
}

magick -size 64x48 xc:none -fill none -stroke '#AA0000' -draw 'line 2,2 40,9' -stroke '#00AA00' -draw 'line 5,40 5,20' \
    -stroke none -fill '#FFFF55' -draw 'rectangle 30,25 45,35' -fill '#5555FF' -draw 'circle 15,30 15,36' \
    -fill '#FFFFFF' -draw 'point 60,45' +antialias PNG32:"$TC/pic.png"
magick "$TC/pic.png" -channel A -threshold 50% +channel PNG32:"$TC/pic.png" # (no soft edges: every pixel solid or empty)
magick -size 40x30 xc:none -fill '#123456' -draw 'rectangle 3,3 20,12' -fill '#FEDCBA' -draw 'line 1,28 38,2' -channel A -threshold 50% +channel PNG32:"$TC/odd.png"
magick -size 32x32 xc:none PNG32:"$TC/empty.png"

# -- 1. EGA colours --
run ega "$TC/pic.png" --palette "$EGA" --draw-string-trace --export-layers "$TC/ega" --export "$TC/ega.draw.bas" --export "$TC/ega.draw"
L=$(drawn "$TC/ega")
[[ "$(rc ega)" == 0 && -n "$L" ]] && pass "--draw-string-trace: a DRAW STRING layer - $(said ega traced)" || fail "ega: exit $(rc ega), $(said ega .), files: $(ls "$TC/ega" 2>/dev/null | tr '\n' ' ')"
said ega traced | grep -q "32-bit" && fail "EGA colours came out 32-bit: $(said ega traced)" || pass "EGA colours: palette numbers"
N=$(same "$TC/ega"); [[ "$N" == 0 ]] && pass "the new layer's pixels = the picture's" || fail "layer vs picture: $N"
grep -q "^' Not drawn here" "$TC/ega.draw.bas" && pass "the program draws the DRAW STRING layer (the picture named as not drawn)" || fail "program: $(sed -n 1,3p "$TC/ega.draw.bas" | tr '\n' '|')"
if [[ -x "$QB" ]]; then
    { echo '$CONSOLE:ONLY'; sed -e '/^SCREEN dstr_screen&$/d' -e "s#^SLEEP\$#_SAVEIMAGE \"$(native_path "$TC/prog.png")\", dstr_screen\&#" "$TC/ega.draw.bas"; } > "$TC/prog.bas"
    if "$QB" -w -x -o "$TC/prog.run" "$TC/prog.bas" >"$TC/qb.log" 2>&1; then
        env -u DISPLAY -u WAYLAND_DISPLAY timeout 20 "$TC/prog.run" >/dev/null 2>&1
        magick "$TC/pic.png" -background black -flatten "$TC/pic-f.png"; magick "$TC/prog.png" -background black -flatten "$TC/prog-f.png"
        N=$(differ "$TC/pic-f.png" "$TC/prog-f.png")
        [[ "$N" == 0 ]] && pass "the exported program (qb64pe, run headless) draws the picture's pixels" || fail "program vs picture: $N px differ"
    else
        fail "the exported program does not compile: $(grep -ai 'error\|line' "$TC/qb.log" | head -2 | tr '\n' ' ')"
    fi
else
    info "no qb64pe at $QB - the program is not compiled here"
fi

# -- 2. the .draw keeps it --
run reopen "$TC/ega.draw" --export-layers "$TC/reopen"
N=$(same "$TC/reopen"); [[ "$(rc reopen)" == 0 && "$N" == 0 ]] && pass "saved + opened again: the same pixels" || fail "reopen: exit $(rc reopen), $N"

# -- 3. colours in no palette --
run odd "$TC/odd.png" --palette "$EGA" --draw-string-trace --export-layers "$TC/odd"
N=$(same "$TC/odd")
[[ "$(rc odd)" == 0 && "$N" == 0 ]] && said odd traced | grep -q "32-bit" \
    && pass "colours in no palette: 32-bit C numbers, the same pixels - $(said odd traced)" || fail "odd: exit $(rc odd), $(said odd traced), $N"

# -- 4. empty --
run empty "$TC/empty.png" --draw-string-trace --export "$TC/empty-out.png"
[[ "$(rc empty)" == 1 ]] && said empty failed | grep -qi "empty" && pass "an empty picture: exit 1 - $(said empty failed)" || fail "empty: exit $(rc empty), $(said empty .)"

# -- 5. the GUI --
dl_n() { grep '^CLAY ' "$D" | grep -c '(DRAW@'; }
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() {
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
        st; grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
draw_quit
draw_settle
DRAW_EXTRA_ARGS="$TC/pic.png"
draw_launch 15
wait_for 1.5 "launched"
assert_no_crash
st
N0=$(dl_n)
ds_cmd "convert to draw string"; st
F=$(grep -m1 '^FLASH ' "$D" | cut -d' ' -f2-)
[[ "$(dl_n)" == $(( N0 + 1 )) ]] && pass "CONVERT TO DRAW STRING: a DRAW STRING layer (status: $F)" || fail "gui: $(dl_n) DRAW layers (had $N0), status [$F]"
key ctrl+z; wait_for 0.8 "undo"; st
[[ "$(dl_n)" == "$N0" ]] && pass "Ctrl+Z takes it away" || fail "after Ctrl+Z: $(dl_n) DRAW layers"
key ctrl+y; wait_for 0.8 "redo"; st
[[ "$(dl_n)" == $(( N0 + 1 )) ]] && pass "Ctrl+Y brings it back" || fail "after Ctrl+Y: $(dl_n) DRAW layers"
assert_no_crash
rm -rf "$TC"
draw_quit
DRAW_EXTRA_ARGS=""
info "=== DRAW STRING trace PASSED ==="
