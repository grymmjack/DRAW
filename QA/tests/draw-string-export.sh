#!/bin/bash
# =============================================================================
# draw-string-export.sh — QA test: EXPORT DRAW STRINGS AS A PROGRAM (--export NAME.draw.bas,
# File > QUICKBASIC action 2955; TOOLS/DRAW-STR-RUN DSTRX_export_bas% / DSTRX_made_with%;
# PLANS/DRAW-STRING.md phase 5).
#   1. two DRAW STRING layers (a filled box in EGA colours, a roof with an X substring) on a
#      new document: exit 0, "MADE WITH DRAW" (the empty Background adds nothing); the program
#      opens a 64 x 48 screen, draws each layer on its own image, bottom to top
#   2. that program compiled by qb64pe (when there is one) and run headless: the same pixels
#      as DRAW's own PNG of the picture (on black) - none differ, and it drew something
#   3. a picture under a DRAW STRING layer: written, the picture named as not drawn, no
#      MADE WITH DRAW
#   4. no DRAW STRING layer: exit 1, the console says so
# Each CLI run is its own DRAW (it exits when done) with its own HOME / XDG folders.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING export as a program ==="

TC="$(mktemp -d /tmp/draw-qa-dsex-XXXXXX)"
mkdir -p "$TC/home"
EGA="$DRAW_ROOT/ASSETS/PALETTES/EGA (16).GPL"
QB="${QB64PE:-$HOME/git/qb64pe/qb64pe}"

run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
said() { grep -v '^$' "$TC/$1.out" | sed 's/\x1b\[[0-9;]*m//g' | tail -1; }
NEW=(--new vga --new-set WIDTH=64 --new-set HEIGHT=48)

# -- 1. two layers, nothing else --
run two "${NEW[@]}" --palette "$EGA" --draw-string "C4 R20 D20 L20 U20 BF5 P2,4" --draw-string 'C14 BM+30,0 E8 F8 X VARPTR$(T$)' \
    --draw-string-set X=5 --draw-string-set Y=5 --draw-string-set V_T='G4 H4' --export "$TC/two.png" --export "$TC/two.draw.bas"
[[ "$(rc two)" == 0 && -s "$TC/two.draw.bas" ]] && pass "--export two.draw.bas: written (exit 0)" || fail "two: exit $(rc two), $(said two)"
grep -q "MADE WITH DRAW" "$TC/two.out" && grep -q "^' MADE WITH DRAW: every layer" "$TC/two.draw.bas" && pass "MADE WITH DRAW: the console and the program say so" || fail "no MADE WITH DRAW: $(said two)"
B="$TC/two.draw.bas"
[[ "$(grep -c '^_PUTIMAGE (0, 0), dstr_layer&, dstr_screen&' "$B")" == 2 && "$(grep -c '^dstr_screen& = _NEWIMAGE(64, 48, 32)' "$B")" == 1 ]] \
    && pass "a 64 x 48 screen, each of the 2 layers on its own image put over it" || fail "program: $(head -20 "$B" | tr '\n' '|')"
L1=$(grep -n 'P4278233600' "$B" | cut -d: -f1); L2=$(grep -n 'E8 F8' "$B" | cut -d: -f1)
[[ -n "$L1" && -n "$L2" && "$L1" -lt "$L2" ]] && pass "bottom to top: the box before the roof" || fail "order: box line '$L1' roof line '$L2'"
grep -q "' on a 32-bit screen" "$B" && fail "the per-layer 'on a 32-bit screen' note is in the program" || pass "no per-layer screen note (the program opens one)"

# -- 2. compiled + run: the same pixels --
if [[ -x "$QB" ]]; then
    { echo '$CONSOLE:ONLY'; sed -e '/^SCREEN dstr_screen&$/d' -e "s#^SLEEP\$#_SAVEIMAGE \"$(native_path "$TC/prog.png")\", dstr_screen\&#" "$B"; } > "$TC/prog.bas"
    if "$QB" -w -x -o "$TC/prog.run" "$TC/prog.bas" >"$TC/qb.log" 2>&1; then
        pass "the program compiles (qb64pe)"
        env -u DISPLAY -u WAYLAND_DISPLAY timeout 20 "$TC/prog.run" >/dev/null 2>&1
        magick "$TC/two.png" -background black -flatten "$TC/two-flat.png"
        magick "$TC/prog.png" -background black -flatten "$TC/prog-flat.png"
        D=$(magick compare -metric AE "$TC/two-flat.png" "$TC/prog-flat.png" null: 2>&1 | cut -d' ' -f1)
        N=$(magick "$TC/prog-flat.png" -fill white +opaque black -format "%[fx:round(mean*w*h)]" info: 2>/dev/null)
        [[ "$D" == 0 && "${N:-0}" -gt 100 ]] && pass "run headless: the same pixels as DRAW's PNG ($N lit, 0 differ)" || fail "pixels: $D differ, $N lit"
    else
        fail "the program does not compile: $(grep -ai 'error\|line' "$TC/qb.log" | head -2 | tr '\n' ' ')"
    fi
else
    info "no qb64pe at $QB - the program is not compiled here (QA/unit/draw-str-qb64.sh does the same for Copy as QB64)"
fi

# -- 3. a picture under it --
run pic "$TC/two.png" --draw-string "C2 R10" --draw-string-set X=2 --draw-string-set Y=40 --export "$TC/pic.draw.bas"
[[ "$(rc pic)" == 0 ]] && grep -q "^' Not drawn here (not DRAW STRING layers): " "$TC/pic.draw.bas" && ! grep -q "MADE WITH DRAW" "$TC/pic.draw.bas" \
    && pass "a picture under it: written, the picture named as not drawn, no MADE WITH DRAW" || fail "pic: exit $(rc pic), $(said pic), $(sed -n 2p "$TC/pic.draw.bas" 2>/dev/null)"

# -- 4. none --
run none "${NEW[@]}" --export "$TC/none.draw.bas"
[[ "$(rc none)" == 1 ]] && grep -qi "no DRAW STRING layer" "$TC/none.out" && pass "no DRAW STRING layer: exit 1 - $(said none)" || fail "none: exit $(rc none), $(said none)"
rm -rf "$TC"
assert_no_crash
