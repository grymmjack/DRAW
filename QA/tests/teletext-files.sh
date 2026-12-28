#!/bin/bash
# =============================================================================
# teletext-files.sh - QA test: teletext pages in and out (TOOLS/TELETEXT-LAYER TTXL_export%,
#   TTXL_file_layer%, TTXL_open%): .tti, .t42, .bin, an edit.tf link; several pages are layers and
#   back again; the .draw keeps them; a page that flashes is a GIF of two frames
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== Teletext files ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
same() { local d; d="$(compare -metric AE "$1" "$2" null: 2>&1)"; [[ "${d%% *}" == 0 ]] && pass "$3" || fail "$3: $d pixels differ"; }
# page 1A5: a headline in yellow, red sixels, a flashing word; page 1A6: one word
{ printf 'DE,Test\r\nPN,1A500\r\nSC,0000\r\nPS,8000\r\nOL,2,\033CHEADLINE\r\nOL,4,\033Q\177\177\177\r\nOL,6,\033HFLASHING\r\nFL,101,102,103,104,8FF,100\r\nPN,1A600\r\nSC,0000\r\nPS,8000\r\nOL,2,\033FNEXT\r\n'; } > "$VX/in.tti"
vx_run a "$VX/in.tti" --export "$VX/a.png" --export "$VX/out.tti" --export "$VX/out.t42" --export "$VX/out.bin" --export "$VX/out.txt" --export "$VX/a.draw" --export-anim "$VX/a.gif"
is "$(vx_rc a)" 0 "a .tti opens and goes out: $(vx_said a)"
is "$(identify -format '%wx%h' "$VX/a.png")" 480x500 "its size"
is "$(vx_colors "$VX/a.png")" 4 "black, yellow, red, white"
is "$(vx_px "$VX/a.png" 14,90)" FF0000FF "red sixels"
is "$(qa_fsize "$VX/out.bin")" 1000 ".bin: 1000 codes"
is "$(cat "$VX/out.txt")" 'https://edit.tf/#0:*' "an edit.tf link"
is "$(tr -d '\r' < "$VX/out.tti" | grep '^PN\|^FL' | tr '\n' ' ')" 'PN,1A5* FL,101,102,103,104* ' "its number and links"
is "$(( $(qa_fsize "$VX/out.t42") % 42 ))" 0 ".t42: whole packets"
for f in tti t42 bin txt; do
    vx_run "r$f" --teletext "$VX/out.$f" --export "$VX/$f.png"; is "$(vx_rc r$f)" 0 ".$f reads"; same "$VX/a.png" "$VX/$f.png" ".$f draws the same page"
done
vx_run dr "$VX/a.draw" --export "$VX/dr.png" --export "$VX/dr.tti"; same "$VX/a.png" "$VX/dr.png" "the .draw"
cmp -s "$VX/out.tti" "$VX/dr.tti" && pass "is a teletext layer still" || fail "its page out of the .draw differs"
# opened as a file, not as a layer: the .bin is a page and not ANSI art; Softel's .ep1 = the same codes in a frame
{ printf '\xfe\x01\x09\0\0\0'; cat "$VX/out.bin"; printf '\0\0'; } > "$VX/s.ep1"; head -c 960 "$VX/out.bin" > "$VX/ansi.bin"
{ printf 'by #somebody\n'; cat "$VX/out.txt"; } > "$VX/link.txt"; printf 'see https://edit.tf/#0:abc\n' > "$VX/plain.txt"
for f in out.bin s.ep1 out.txt link.txt; do vx_run "o$f" "$VX/$f" --export "$VX/o-$f.png"; same "$VX/a.png" "$VX/o-$f.png" "$f opens as the page"; done
vx_run ansi "$VX/ansi.bin" --export "$VX/ansi.png"; is "$(identify -format '%w' "$VX/ansi.png")" 1280 "another size of .bin is ANSI art still"
vx_run plain "$VX/plain.txt" --export "$VX/plain.png"; is "$(identify -format '%w' "$VX/plain.png")" 640 "a text with half a link is a text"
info "--- several pages, flashing ---"
vx_run two --teletext "$VX/in.tti" --export "$VX/two.tti"; is "$(vx_said two)" '*2 pages*' "two layers are two pages"
is "$(tr -d '\r' < "$VX/two.tti" | grep -c '^PN')" 2 "two PN lines"
is "$(identify "$VX/a.gif" | wc -l)" 2 "a page that flashes: two frames"
is "$(identify -format '%T ' "$VX/a.gif")" '70 30 ' "0.7 s there, 0.3 s away"
convert "$VX/a.gif" -coalesce "$VX/g%d.png"; [[ "$(compare -metric AE "$VX/g0.png" "$VX/g1.png" null: 2>&1)" != 0* ]] && pass "the word goes away" || fail "both frames are the same"
printf 'nothing here' > "$VX/no.tti"; vx_run no --teletext "$VX/no.tti" --export "$VX/no.png"; [[ "$(vx_rc no)" != 0 ]] && pass "no page: $(grep -m1 'no teletext' "$VX/no.out")" || fail "a file without a page went in"
vx_done
