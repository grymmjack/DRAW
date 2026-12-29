#!/bin/bash
# =============================================================================
# teletext-font.sh - QA test: the fonts Teletext and Teletext Double (DEV/teletext/font.py) on text layers
#   1. Teletext at size 20: what the Text tool types has teletext's very dots, no soft edge
#   2. the same letters on a teletext page have the same dots
#   3. Teletext Double at 40: twice as tall, as wide
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== teletext letters on a text layer ==="
W="Ag9@"
# the letters of a picture as rows of 0 / 1 (what stands out from its top left pixel), and how many colors it has
cat > "$VX/look.py" <<'E2'
import sys
w, h = int(sys.argv[2]), int(sys.argv[3]); d = open(sys.argv[1], 'rb').read()
get = lambda x, y: tuple(d[(y * w + x) * 4:(y * w + x) * 4 + 4])
bg = get(0, 0); bg = (0, 0, 0, 0) if bg[3] == 0 else bg
px = [[p if p[3] else (0, 0, 0, 0) for p in (get(x, y) for x in range(w))] for y in range(h)]
on = [(x, y) for y in range(h) for x in range(w) if px[y][x] != bg]
if not on: print('empty'); sys.exit()
x0, x1 = min(x for x, y in on), max(x for x, y in on); y0, y1 = min(y for x, y in on), max(y for x, y in on)
print(x1 - x0 + 1, y1 - y0 + 1, len({px[y][x] for x, y in on}), '/'.join(''.join('1' if px[y][x] != bg else '0' for x in range(x0, x1 + 1)) for y in range(y0, y1 + 1)))
E2
look() { magick "$1" -depth 8 "rgba:$VX/look.raw"; python3 "$VX/look.py" "$VX/look.raw" $(magick "$1" -format "%w %h" info:); } # (plain python: the DAW has no uv)
draw_quit; draw_settle; rm -f "$VX_DUMP"
# (a .draw keeps the Text bar's font: made with one, it opens with it)
page() { vx_run "$1" --new vga --option FONT_DEFAULT_FONT="$2" --option FONT_DEFAULT_SIZE=$3 --export "$VX/$1.draw"; F="$VX/$1.draw"; }
page a Teletext 20
typed() { # FILE: the words typed on it, saved, as a png of the text alone
    vx_settle; key t; wait_for 0.5 "the Text tool"; c 40 60; wait_for 0.5 "a text"; type_text "$W"; wait_for 0.5 "typed"; screenshot "$2"
    key Escape; key Escape; vx_settle; key ctrl+s; wait_real 1.0 "saved"; draw_quit; draw_settle
    vx_run pic "$1" --export "$1.png"; look "$1.png"
}
DRAW_EXTRA_ARGS="$F"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.0 "launched"; key ctrl+0; wait_for 0.5 "fit"
read -r w h n A <<< "$(typed "$F" teletext-font | tail -1)"
[[ "$h" == 18 && "$n" == 1 ]] && pass "Teletext at 20: $w x $h, one color, no soft edge" || fail "Teletext: $w x $h, $n colors"

info "--- 2. a teletext page"
python3 - "$VX/p.tti" "$W" <<'E2'
import sys
open(sys.argv[1], 'w').write('DS,QA\nPN,10000\nSC,0000\nPS,8000\nOL,5,' + sys.argv[2] + '\n')
E2
vx_run page "$VX/p.tti" --export "$VX/p.png"; read -r pw ph pn P <<< "$(look "$VX/p.png")"
[[ -n "$P" && "$P" == "$A" ]] && pass "the same dots as on a teletext page ($pw x $ph)" || { fail "not the page's dots: $pw x $ph, $w x $h"; info "font $A"; info "page $P"; }

info "--- 3. double height"
page b "Teletext Double" 40; DRAW_EXTRA_ARGS="$F"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.0 "launched"; key ctrl+0; wait_for 0.5 "fit"
read -r dw dh dn D <<< "$(typed "$F" teletext-font-double | tail -1)"
[[ "$dw" == "$w" && "$dh" == $(( h * 2 )) && "$dn" == 1 ]] && pass "Teletext Double at 40: $dw x $dh" || fail "Teletext Double: $dw x $dh, $dn colors"
T="$(tr / '\n' <<< "$A" | sed p | paste -sd/)"; [[ "$D" == "$T" ]] && pass "every row twice" || fail "not the rows twice"
draw_launch 15; assert_no_crash
vx_done
