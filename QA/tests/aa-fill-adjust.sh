#!/bin/bash
# =============================================================================
# aa-fill-adjust.sh - QA test: FILL ADJUSTMENT (F8) follows the anti-aliasing switch
#   (Rick 2026-12-29: "if antialias is on, the brush adjust and rotating and so on do not AA"; GUI/FILL-ADJ,
#   native/tile_soft.h). A rectangle filled with an 8 x 8 brush:
#   1. as it is: two colors, on and off; twice as large: still two (exact)
#   2. turned / 140%: AA off two colors, on many; PALETTE ONLY none that is not in the palette
#   3. a filled ellipse's edge
#   4. a vector object's turned pattern (native/vector_geom.h)
# Dump: FILLADJ active mode amount% offX offY tileW tileH rot ...
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SNAP_ALL=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== anti-aliasing: fill adjustment ==="
magick -size 320x200 xc:none -fill '#FF0000' -draw 'rectangle 8,8 11,15' -fill '#0000FF' -draw 'rectangle 12,8 15,15' -type TrueColorAlpha "PNG32:$VX/p.png"
PRE="-1,100,0,0,30,100,100,0,0|-1,100,0,0,0,200,200,0,0|-1,100,0,0,0,140,140,0,0" # D+1: turned 30, D+2: 200%, D+3: 140% (at 150% the 4 px stripes are 6 px: rightly crisp)
fa() { vx_settle; read -r _ F_ACT _ _ _ _ F_TW F_TH F_ROT _ <<< "$(grep -m1 '^FILLADJ ' "$DK_DUMP")"; }
in_() { read -r AX AY <<< "$(vx_xy $1 $2)"; }
cols() { # NAME X Y X2 Y2: how many colors that piece of the canvas has (clear of the box's handles) -> N
    dk_park; vx_settle; local a b; in_ $2 $3; a=$AX b=$AY; in_ $4 $5
    snap_region $a $b $((AX - a)) $((AY - b)) "$1"; N=$(magick "$SNAP_RESULT" -format '%k' info:); }
preset() { raw_key down d; sleep 0.15; key $1; sleep 0.2; raw_key up d; wait_for 0.6 "D+$1"; fa; }
brush() { k b; k m; in_ 8 8; X0=$AX; Y0=$AY; in_ 15 15; drag $X0 $Y0 $AX $AY; wait_for 0.5 "marquee"; k ctrl+b; k F8; wait_for 0.3 "fill adjust"; }
shape() { k $1; in_ 60 50; X0=$AX; Y0=$AY; in_ 200 150; drag $X0 $Y0 $AX $AY; wait_for 0.8 "the fill"; fa; w "$F_ACT" 1 "$2 of brush tiles, being adjusted"; }
one() { # NAME LAUNCH-ARGS...
    local t=$1; shift; info "--- $t ---"
    vx_relaunch "$VX/p.png" --option "FILL_PRESETS=$PRE" "$@"; brush; shape shift+r "$t: a rectangle"
    cols "$t-plain" 165 120 189 145; C_PLAIN=$N; preset 2; w "$F_TW $F_TH" "16 16" "$t: 200%"; cols "$t-200" 165 120 189 145; C_200=$N
    preset 1; w "$F_ROT" 30 "$t: turned 30"; cols "$t-turned" 165 120 189 145; C_30=$N; SNAP_30="$SNAP_RESULT"; screenshot "aa-fill-$t"
    preset 3; cols "$t-140" 165 120 181 145; C_150=$N
    key Return; wait_for 0.5 "kept"; assert_no_crash; }
one off --option ANTIALIAS=FALSE; w "$C_PLAIN $C_200 $C_30 $C_150" "2 2 2 2" "off: two colors, however it is scaled and turned"; OFF30="$SNAP_30"
one on --option ANTIALIAS=TRUE; w "$C_PLAIN $C_200" "2 2" "on: as it is and at 200% still two (exact)"
(( C_30 > 12 && C_150 > 2 )) && pass "on: turned $C_30 colors, 140% $C_150" || fail "on: turned $C_30 colors, 140% $C_150"
one palette --option ANTIALIAS=TRUE --option AA_PALETTE_ONLY=TRUE; (( C_30 >= 2 && C_30 <= 6 )) && pass "PALETTE ONLY: turned $C_30 colors, all the palette's" || fail "PALETTE ONLY: $C_30 colors"
info "--- an ellipse's edge ---"
key ctrl+z; wait_for 0.5 "undo"
ell() { shape shift+c "$1: an ellipse"; key Return; wait_for 0.6 "kept"; key ctrl+0; wait_for 0.4 "fit"; cols "$1-ell" 60 50 95 80; }
vx_relaunch "$VX/p.png" --option ANTIALIAS=FALSE; brush; ell hard; E0=$N; screenshot "aa-fill-ellipse-hard"
vx_relaunch "$VX/p.png" --option ANTIALIAS=TRUE; brush; ell soft; E1=$N; screenshot "aa-fill-ellipse-soft"
(( E1 > E0 + 6 )) && pass "the ellipse's edge: $E0 colors hard, $E1 soft" || fail "the ellipse's edge: $E0 colors hard, $E1 soft"
assert_no_crash
info "--- a vector object's pattern, turned ---"
B64=$(magick "$VX/p.png" -crop 8x8+8+8 +repage "PNG32:-" | base64 | tr -d '\n')
vsvg() { echo "<svg xmlns='http://www.w3.org/2000/svg' xmlns:xlink='http://www.w3.org/1999/xlink' width='320' height='200'><defs><pattern id='t' patternUnits='userSpaceOnUse' width='8' height='8'$1><image width='8' height='8' xlink:href='data:image/png;base64,$B64'/></pattern></defs><rect x='40' y='40' width='200' height='120' fill='url(#t)'/></svg>"; }
vsvg "" > "$VX/v0.svg"; vsvg " patternTransform='rotate(30)'" > "$VX/v30.svg"
vc() { local a; for a in TRUE FALSE; do vx_run "v$1$a" --new vga --option VECTOR_ANTIALIAS=$a --vector-svg "$VX/v$1.svg" --export "$VX/v$1$a.png"; echo -n "$(magick "$VX/v$1$a.png" -crop 160x80+60+60 -format '%k' info:) "; done; }
w "$(vc 0)" "2 2 " "as it is: two colors, on and off"
read -r VON VOFF <<< "$(vc 30)"; (( VON > 12 && VOFF == 2 )) && pass "turned: $VON colors with anti-aliasing, $VOFF without" || fail "turned: $VON colors with anti-aliasing, $VOFF without"
vx_done
