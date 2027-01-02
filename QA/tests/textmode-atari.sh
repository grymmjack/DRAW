#!/bin/bash
# =============================================================================
# textmode-atari.sh - QA test: VT-52 (Atari ST) and ATASCII (Atari 400 / 800) text art, two TEXTMODE
# kinds (TOOLS/TEXTMODE-ATARI, native/atari_text.h)
#   1. ATASCII on the command line: an .ata opens, goes out the same byte for byte, also out of a .draw;
#      40 x 24 in two colors; an inverse letter
#   2. VT-52: its colors, its 40 columns; written and read again the same picture; 80 columns = 4 colors
#   3. the panel: --textmode atascii is its page; HUE changes both colors, one undo; a typed line goes out
#      as ATASCII; KIND to VT-52 and back keeps the letters
#   4. VT-52's SCREEN: LOW, MEDIUM, HIGH
#   5. --textmode vt52
#   6. the ST's own letters (ASSETS/FONTS/ATARI): on LOW and HIGH, in an exported .vt52 and .ig, in the FONT list
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TEXTMODE_9PX=FALSE TEXTMODE_SHOW_CHARMAP=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== TEXTMODE: VT-52 and ATASCII ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "textmode-atari-fail"; }; }
same() { is "$(compare -metric AE "$1" "$2" null: 2>&1 | cut -d' ' -f1)" 0 "$3"; }
colors() { identify -format '%k' "$1"; }
tmg() { grep -m1 '^TMG ' "$DK_DUMP" | cut -d' ' -f3-7; } # cols rows cellW cellH kind

info "--- 1. ATASCII files ---"
# a box of its line characters, an inverse word, heart diamond spade ball
printf 'HELLO ATARI\233\021\022\022\022\005\233|\310\311 |\233\032\022\022\022\003\233\000 \140 \173 \024\233' > "$VX/in.ata"
vx_run a "$VX/in.ata" --export "$VX/a.ata" --export "$VX/a.png" --export "$VX/a.draw"
is "$(vx_rc a)" 0 "an .ata opens and exports: $(vx_said a)"
is "$(identify -format '%wx%h' "$VX/a.png") $(colors "$VX/a.png")" "320x192 2" "40 x 24 in two colors"
# (it starts with the code that clears the screen; the last line has no line end)
{ printf '\175'; head -c -1 "$VX/in.ata"; } > "$VX/want.ata"
cmp -s "$VX/want.ata" "$VX/a.ata" && pass "the same bytes, after a clear screen" || fail "the exported .ata differs: $(od -An -tu1 "$VX/a.ata" | tr -s ' \n' ' ' | head -c 300)"
is "$(vx_px "$VX/a.png" 200,100 8,16)" "134EA0FF 79B4FFFF" "blue, and the edge of an inverse letter in the letters' color"
vx_run b "$VX/a.draw" --export "$VX/b.ata" --export "$VX/b.png"
cmp -s "$VX/want.ata" "$VX/b.ata" && pass "the same out of a .draw" || fail "not the same out of a .draw"
same "$VX/a.png" "$VX/b.png" "the same picture out of a .draw"

info "--- 2. VT-52 files ---"
printf '\033E\033b1\033c0RED\r\n\033b2GREEN\033Y%c%c\033c1 ' '*' '4' > "$VX/in.vt52"
vx_run v "$VX/in.vt52" --export "$VX/v.vt52" --export "$VX/v.png"
is "$(vx_rc v) $(identify -format '%wx%h' "$VX/v.png")" "0 320x200" "a .vt52: 40 x 25: $(vx_said v)"
is "$(vx_px "$VX/v.png" 162,82 300,150)" "FF0000FF FFFFFFFF" "the cell it went to is red, the screen white"
vx_run w "$VX/v.vt52" --export "$VX/w.png"; same "$VX/v.png" "$VX/w.png" "written and read again: the same picture"
printf '\033E\033b1\033Y%c%cX' ' ' 'h' > "$VX/m.vt52"
vx_run m "$VX/m.vt52" --export "$VX/m.png"; is "$(identify -format '%wx%h' "$VX/m.png")" 640x200 "text past column 40: the 80 column screen"

info "--- 3. the panel ---"
DRAW_EXTRA_ARGS="--textmode atascii"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; dk_park; dk_settle; screenshot "textmode-atascii"
is "$(tmg)" "40 24 8 8 5" "--textmode atascii: a page of 40 x 24"
is "$(txp_val AHUE) $(txp_val ASCR) $(txp_val ALET)" "9 2 5" "HUE, SCREEN and LETTERS"
pal() { grep -m1 '^TMPAL ' "$DK_DUMP"; }
P=$(pal); txp_num AHUE 3; is "$(txp_val AHUE)" 3 "HUE 3"; [[ "$(pal)" != "$P" ]] && pass "its colors changed" || fail "the same colors: $P"
type_text "AB"; wait_for 0.6 "typed"; dk_settle
is "$(codes 0 0 2)" "41 42" "A and B are ATASCII's 65 and 66"
txp_pick KIND 4; settle 0.8 "KIND VT-52"; is "$(tmg | cut -d' ' -f5)" 4 "KIND VT-52"; is "$(codes 0 0 2)" "41 42" "the letters stay"
screenshot "textmode-vt52"

info "--- 4. SCREEN ---"
txp_click VTSCR1; settle 0.8 "MEDIUM"; is "$(tmg)" "80 25 8 8 4" "MEDIUM: 80 x 25"
txp_click VTSCR2; settle 0.8 "HIGH"; is "$(tmg)" "80 25 8 16 4" "HIGH: letters twice as high"
txp_click VTSCR0; settle 0.8 "LOW"; is "$(tmg)" "40 25 8 8 4" "LOW: 40 x 25"; is "$(codes 0 0 2)" "41 42" "the letters are still there"
assert_no_crash

info "--- 5. --textmode vt52 ---"
draw_quit; draw_settle; DRAW_EXTRA_ARGS="--textmode vt52"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; dk_park; dk_settle
is "$(tmg)" "40 25 8 8 4" "--textmode vt52: the ST's low resolution"
assert_no_crash

info "--- 6. the ST's letters ---"
font() { grep -m1 '^TMBF ' "$DK_DUMP" | cut -d'|' -f2 | tr -d '\r'; }
fsel() { grep -m1 '^TMB ' "$DK_DUMP" | cut -d' ' -f5; }
is "$(font) $(fsel)" "ATARI ST 09PT 8x8 4" "LOW has the ST's 8 x 8 letters"
type_text "Ag@"; wait_for 0.6 "typed"; dk_settle; screenshot "textmode-vt52-st-font"
txp_click VTSCR2; settle 0.8 "HIGH"; is "$(font) $(fsel)" "ATARI ST 10PT 8x16 5" "HIGH the 8 x 16 ones"
txp_pick FONT 1; settle 0.8 "_FONT 8"; is "$(font)" "QB64 8x8" "FONT: another"
txp_pick FONT 4; settle 0.8 "ATARI ST 8X8"; is "$(font) $(fsel)" "ATARI ST 09PT 8x8 4" "FONT: and back"
assert_no_crash
# a picture's letter, one row of dots each (# = not the paper's color), and the font file's
rows() { magick "$1" -crop "$2" +repage -depth 8 RGB:- | od -An -v -w$(( ${2%%x*} * 3 )) -tx1 | awk -v n="${2%%x*}" '{ if (NR == 1) p = $1 $2 $3; s = ""; for (i = 0; i < n; i++) s = s ($(i*3+1) $(i*3+2) $(i*3+3) == p ? "." : "#"); printf "%s ", s }'; }
glyph() { od -An -v -tu1 -w1 -j $(( 32 + $2 * $3 )) -N "$3" "$DRAW_ROOT/ASSETS/FONTS/ATARI/ATARI-ST-$1.psf" | awk -v w="$4" '{ s = ""; for (i = 0; i < w; i++) s = s (int($1 / 2 ^ (7 - i)) % 2 ? "#" : "."); printf "%s ", s }'; }
printf '\033E\r\n A' > "$VX/f.vt52"; vx_run f "$VX/f.vt52" --export "$VX/f.png"
is "$(rows "$VX/f.png" 8x8+8+8)" "$(glyph 09PT 65 8 8)" "an A of a .vt52 file, dot for dot"
printf 'G#I>0:\r\nG#E>0,8,0:\r\nG#W>20,54,A@\r\nG#E>0,10,0:\r\nG#W>20,113,A@\r\n' > "$VX/f.ig"; vx_run g "$VX/f.ig" --export "$VX/g.png"
is "$(rows "$VX/g.png" 6x6+20+50)" "$(glyph 08PT 65 6 6)" "IGS text of 8 points, dot for dot"
is "$(rows "$VX/g.png" 8x16+20+100)" "$(glyph 10PT 65 16 8)" "... and of 10 points"
vx_done
