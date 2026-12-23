#!/bin/bash
# =============================================================================
# sixel.sh - QA test: sixel pictures (TOOLS/SIXEL, native/sixel.h): --export .six and back, the same
#   picture; registers, scale, a layer of its own, see-through pixels; one another program wrote
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== Sixel ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || fail "$3: '$1', wanted '$2'"; }
convert -size 50x33 xc:none +antialias -fill '#FF0000' -draw 'rectangle 5,5 30,20' -fill '#3366CC' -draw 'rectangle 10,18 44,30' -fill black -draw 'point 0,0' "PNG32:$VX/in.png"
vx_run a "$VX/in.png" --export "$VX/a.six"; is "$(vx_rc a)" 0 "out: $(vx_said a)"
is "$(head -c 400 "$VX/a.six" | tr '\033' E)" 'EP0;1;0q"1;1;50;33#0;2;0;0;0#1;2;20;40;80#2;2;100;0;0*' "its size, its three registers"
is "$(tail -c 2 "$VX/a.six" | tr '\033' E)" 'E\\' "its end"
vx_run b "$VX/a.six" --export "$VX/b.png"; is "$(vx_rc b)" 0 "it opens"
is "$(compare -metric AE "$VX/in.png" "$VX/b.png" null: 2>&1 | cut -d' ' -f1)" 0 "the same picture"
is "$(vx_px "$VX/b.png" 40,2)" 00000000 "what was see-through is"
vx_run c --export-set SCALE=3 --export-set TRANSPARENT=0 "$VX/in.png" --export "$VX/c.six"; is "$(head -c 21 "$VX/c.six" | tr '\033' E)" 'EP0;0;0q"1;1;150;99#0' "three times as big, on black"
convert -size 64x64 gradient:red-blue "$VX/g.png"
vx_run d --export-set COLORS=8 --export-set DITHER=80 "$VX/g.png" --export "$VX/d.six"; vx_run e "$VX/d.six" --export "$VX/e.png"; n="$(vx_colors "$VX/e.png")"; (( n > 3 && n <= 8 )) && pass "8 registers: $n colours" || fail "$n colours, wanted at most 8"
printf 'hi \033[1mthere\033Pq#1;1;120;50;100!10~-!10~\033\\ bye\n' > "$VX/o.sixel"
vx_run f "$VX/o.sixel" --export "$VX/f.png"; is "$(identify -format '%wx%h' "$VX/f.png") $(vx_px "$VX/f.png" 9,11)" "10x12 FF0000FF" "one in the middle of other output, HLS"
printf 'no picture' > "$VX/n.six"; vx_run n "$VX/n.six" --export "$VX/n.png"; [[ "$(vx_rc n)" != 0 || ! -s "$VX/n.png" ]] && pass "a file with none" || fail "a file with no picture opened"
vx_done
