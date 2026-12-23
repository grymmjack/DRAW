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
is "$(stat -c %s "$VX/out.bin")" 1000 ".bin: 1000 codes"
is "$(cat "$VX/out.txt")" 'https://edit.tf/#0:*' "an edit.tf link"
is "$(tr -d '\r' < "$VX/out.tti" | grep '^PN\|^FL' | tr '\n' ' ')" 'PN,1A5* FL,101,102,103,104* ' "its number and links"
is "$(( $(stat -c %s "$VX/out.t42") % 42 ))" 0 ".t42: whole packets"
for f in tti t42 bin txt; do
    vx_run "r$f" --teletext "$VX/out.$f" --export "$VX/$f.png"; is "$(vx_rc r$f)" 0 ".$f reads"; same "$VX/a.png" "$VX/$f.png" ".$f draws the same page"
done
vx_run dr "$VX/a.draw" --export "$VX/dr.png" --export "$VX/dr.tti"; same "$VX/a.png" "$VX/dr.png" "the .draw"
cmp -s "$VX/out.tti" "$VX/dr.tti" && pass "is a teletext layer still" || fail "its page out of the .draw differs"
info "--- several pages, flashing ---"
vx_run two --teletext "$VX/in.tti" --export "$VX/two.tti"; is "$(vx_said two)" '*2 pages*' "two layers are two pages"
is "$(tr -d '\r' < "$VX/two.tti" | grep -c '^PN')" 2 "two PN lines"
is "$(identify "$VX/a.gif" | wc -l)" 2 "a page that flashes: two frames"
is "$(identify -format '%T ' "$VX/a.gif")" '70 30 ' "0.7 s there, 0.3 s away"
convert "$VX/a.gif" -coalesce "$VX/g%d.png"; [[ "$(compare -metric AE "$VX/g0.png" "$VX/g1.png" null: 2>&1)" != 0* ]] && pass "the word goes away" || fail "both frames are the same"
printf 'nothing here' > "$VX/no.tti"; vx_run no --teletext "$VX/no.tti" --export "$VX/no.png"; [[ "$(vx_rc no)" != 0 ]] && pass "no page: $(grep -m1 'no teletext' "$VX/no.out")" || fail "a file without a page went in"
vx_done
