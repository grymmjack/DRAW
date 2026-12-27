#!/bin/bash
# =============================================================================
# draw-string-svg.sh — QA test: Layer > NEW DRAW STRING FROM SVG... (action 2958,
# --draw-string-svg FILE; TOOLS/DRAW-STR DSTR_svg$ + TOOLS/DRAW-STR-RUN DSTRX_svg_layer%;
# PLANS/DRAW-STRING.md phase 6): an .svg's shapes as DRAW moves.
#   1. an SVG in EGA colours (a rect, a circle, a cubic path, a group with a transform) on a
#      64 x 48 document: one DRAW STRING layer, palette numbers; its pixels lie on the SVG's
#      outlines as rsvg-convert draws them (1 px stroke) - each within 1 px of them, and
#      they cover them
#   2. a 640 x 480 SVG: made smaller to fit the canvas
#   3. not an SVG: exit 1, the console says so
#   4. the GUI: the command palette's NEW DRAW STRING FROM SVG, the file typed into the
#      dialog: a DRAW STRING layer, its status line; Ctrl+Z takes it away
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt
# QA-TIMEOUT: 300
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING from SVG ==="

TC="$(mktemp -d /tmp/draw-qa-dsvg-XXXXXX)"
mkdir -p "$TC/home"
EGA="$DRAW_ROOT/ASSETS/PALETTES/EGA (16).GPL"
D="$DRAW_ROOT/QA/.dock-dump.txt"

run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
said() { grep -v '^$' "$TC/$1.out" | sed 's/\x1b\[[0-9;]*m//g' | grep -i "$2" | tail -1; }
NEW=(--new vga --new-set WIDTH=64 --new-set HEIGHT=48)
mask() { magick "$1" -alpha extract -threshold 25% "$2"; } # lit = white
count() { magick "$1" -format "%[fx:round(mean*w*h)]" info:; }
# outside A B: lit pixels of mask A more than 1 px from any lit pixel of mask B
outside() { magick "$2" -morphology Dilate Square:1 "$TC/dil.png"; magick "$1" "$TC/dil.png" -compose Minus_Src -composite "$TC/out.png"; count "$TC/out.png"; }

cat > "$TC/pic.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="48">
  <rect x="4" y="4" width="24" height="16" fill="none" stroke="#AA0000"/>
  <circle cx="44" cy="14" r="10" fill="none" stroke="#5555FF"/>
  <path d="M4 44 C 14 24, 30 24, 40 44" fill="none" stroke="#FFFF55"/>
  <g transform="translate(50,30) rotate(45)"><rect x="-5" y="-5" width="10" height="10" fill="none" stroke="#00AA00"/></g>
  <text x="2" y="10">hi</text>
</svg>
S
sed -e 's/width="64" height="48"/width="640" height="480" viewBox="0 0 64 48"/' "$TC/pic.svg" > "$TC/big.svg"
echo "not a picture" > "$TC/notsvg.svg"

# -- 1. --
run pic "${NEW[@]}" --palette "$EGA" --draw-string-svg "$TC/pic.svg" --export "$TC/pic.png"
[[ "$(rc pic)" == 0 ]] && said pic imported | grep -q "4 shapes, 4 colours" && ! said pic imported | grep -q "32-bit" \
    && pass "--draw-string-svg: 4 shapes in 4 EGA colours (palette numbers), <text> left out - $(said pic imported)" || fail "pic: exit $(rc pic), $(said pic .)"
said pic imported | grep -q "left out: <text>" && pass "the console names what was left out" || fail "no left-out note: $(said pic imported)"
if command -v rsvg-convert >/dev/null; then
    rsvg-convert -w 64 -h 48 "$TC/pic.svg" -o "$TC/ref.png"
    mask "$TC/ref.png" "$TC/ref-m.png"; mask "$TC/pic.png" "$TC/pic-m.png"
    A=$(outside "$TC/pic-m.png" "$TC/ref-m.png"); B=$(outside "$TC/ref-m.png" "$TC/pic-m.png"); N=$(count "$TC/pic-m.png"); R=$(count "$TC/ref-m.png")
    [[ "$N" -gt 150 && "$A" -le $(( N / 50 )) ]] && pass "DRAW's $N pixels lie on rsvg's outlines ($A further than 1 px)" || fail "off the outlines: $A of $N pixels"
    [[ "$B" -le $(( R / 25 )) ]] && pass "and cover them ($B of rsvg's $R pixels further than 1 px from DRAW's)" || fail "not covered: $B of $R"
else
    info "no rsvg-convert - not compared with a renderer"
fi

# -- 2. fit --
run big "${NEW[@]}" --draw-string-svg "$TC/big.svg" --export "$TC/big.png"
[[ "$(rc big)" == 0 ]] && said big imported | grep -q "64 x 48" && pass "640 x 480 on a 64 x 48 canvas: made 64 x 48 - $(said big imported)" || fail "big: exit $(rc big), $(said big .)"

# -- 3. not SVG --
run bad "${NEW[@]}" --draw-string-svg "$TC/notsvg.svg" --export "$TC/bad.png"
[[ "$(rc bad)" == 1 ]] && said bad failed | grep -q "no <svg>" && pass "not an SVG: exit 1 - $(said bad failed)" || fail "bad: exit $(rc bad), $(said bad .)"

# -- 4. the GUI --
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
DRAW_EXTRA_ARGS="--option LAST_DIR_OPEN=$TC"
draw_launch 15
wait_for 1.5 "launched"
assert_no_crash
st
N0=$(dl_n)
ds_cmd "new draw string from svg"; wait_for 1.0 "the open dialog"
type_text "pic.svg"; wait_for 0.4 "typed"; key Return Return; wait_for 1.0 "imported"; st
F=$(grep -m1 '^FLASH ' "$D" | cut -d' ' -f2-)
[[ "$(dl_n)" == $(( N0 + 1 )) && "$F" == *"4 SHAPES"* ]] && pass "NEW DRAW STRING FROM SVG: a DRAW STRING layer (status: $F)" || fail "gui: $(dl_n) DRAW layers (had $N0), status [$F]"
key ctrl+z; wait_for 0.8 "undo"; st
[[ "$(dl_n)" == "$N0" ]] && pass "Ctrl+Z takes it away" || fail "after Ctrl+Z: $(dl_n) DRAW layers"
key ctrl+y; wait_for 0.8 "redo"; st
[[ "$(dl_n)" == $(( N0 + 1 )) ]] && pass "Ctrl+Y brings it back" || fail "after Ctrl+Y: $(dl_n) DRAW layers"
assert_no_crash
rm -rf "$TC"
draw_quit
DRAW_EXTRA_ARGS=""
info "=== DRAW STRING from SVG PASSED ==="
