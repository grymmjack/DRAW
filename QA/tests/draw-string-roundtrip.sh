#!/bin/bash
# =============================================================================
# draw-string-roundtrip.sh — QA test (PLANS/DRAW-STRING.md T1): everything a DRAW STRING
# layer can hold survives a .draw save and open, and draws the same after it.
#   1. three frames; a layer from an SVG, one imported from a program, one with REVEAL EVEN
#      and VARPTR$ variables (X VARPTR$(T$), =VARPTR$(N%)): exported straight, and saved
#      as .draw then opened and exported - the same three frames, pixel for pixel
#   2. a .draw linked to a file that is gone when it opens: it opens (exit 0) and draws
#      the string it kept
# QA-LAUNCH: self   (the CLI only: no DRAW window of the runner's)
# QA-TIMEOUT: 300
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING: .draw round trip ==="

TC="$(mktemp -d /tmp/draw-qa-dsrt-XXXXXX)"
mkdir -p "$TC/home"
run() { local t=$1; shift; ( cd "$DRAW_ROOT"; mkdir -p "$TC/home/$t"; HOME="$TC/home/$t" XDG_CONFIG_HOME="$TC/home/$t/.config" APPDATA="$TC/home/$t/.config" XDG_DATA_HOME="$TC/home/$t/.local/share" DRAW_DATA_DIR="$TC/home/$t/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/$t/.cache" LOCALAPPDATA="$TC/home/$t/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/$t.out" 2>&1; echo $? > "$TC/$t.rc" ); }
rc() { cat "$TC/$1.rc" 2>/dev/null; }
lit() { magick "$1" -alpha extract -threshold 50% -format '%[fx:round(mean*w*h)]' info: 2>/dev/null; }
same() { [[ "$(magick compare -metric AE "$1" "$2" null: 2>&1 | awk '{print $1}')" == 0 ]]; }

cat > "$TC/pic.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="48"><rect x="40" y="4" width="16" height="10" stroke="#00AA00" fill="none"/><circle cx="48" cy="34" r="8" stroke="#0000AA" fill="none"/></svg>
S
printf 'SCREEN 13\nPSET (4, 40), 14\nDRAW "C14 E6 F6 L12"\n' > "$TC/prog.bas"
ARGS=(--new vga --new-set WIDTH=64 --new-set HEIGHT=48 --new-set FRAMES=3 --draw-string-svg "$TC/pic.svg" --draw-string-import-one "$TC/prog.bas"
      --draw-string 'C4 R10 D10 X VARPTR$(T$) R=VARPTR$(N%) U10' --draw-string-set X=5 --draw-string-set Y=5
      --draw-string-set V_T=L10 --draw-string-set V_N=7 --draw-string-set REVEAL=EVEN)

run direct "${ARGS[@]}" --export-anim "$TC/direct.png"
run save "${ARGS[@]}" --export "$TC/doc.draw"
run back "$TC/doc.draw" --export-anim "$TC/back.png"
info "exits: direct $(rc direct), save $(rc save), back $(rc back)"
[[ "$(rc direct)" == 0 && "$(rc save)" == 0 && "$(rc back)" == 0 ]] && pass "exported, saved, opened + exported (exit 0 each)" || fail "exits $(rc direct) $(rc save) $(rc back): $(tail -2 "$TC/back.out")"
n=0; ok=0; counts=""
for f in "$TC"/direct_*.png; do
    g="$TC/back_${f##*_}"; n=$((n + 1)); counts="$counts $(lit "$f")"
    same "$f" "$g" && ok=$((ok + 1)) || info "differs: ${f##*/} vs ${g##*/}"
done
info "frames: $n, lit:$counts"
[[ "$n" == 3 && "$ok" == 3 ]] && pass "the 3 frames after the round trip = exported straight (pixel for pixel; lit$counts)" || fail "round trip: $ok of $n frames the same"
read -r a b c <<< "$counts"
# (frame 1 also has the SVG and imported layers - drawn once, on the sheet's first cell)
[[ -n "$c" && "$b" -lt "$c" ]] && pass "REVEAL kept: frame 2 draws less than frame 3 ($b < $c)" || fail "reveal after the round trip: [$counts]"

printf "R20\n" > "$TC/gone.txt"
run lsave --new vga --new-set WIDTH=32 --new-set HEIGHT=32 --draw-string R1 --draw-string-set X=5 --draw-string-set Y=5 --draw-string-set LINK="$TC/gone.txt" --export "$TC/l.draw"
rm -f "$TC/gone.txt"
run lopen "$TC/l.draw" --export "$TC/l.png"
[[ "$(rc lsave)" == 0 && "$(rc lopen)" == 0 && "$(lit "$TC/l.png")" == 21 ]] && pass "linked file gone: the .draw opens and draws the string it kept (R20, 21 px)" \
    || fail "gone: exits $(rc lsave) $(rc lopen), $(lit "$TC/l.png") px, $(tail -2 "$TC/lopen.out")"
rm -rf "$TC"
info "=== DRAW STRING round trip PASSED ==="
