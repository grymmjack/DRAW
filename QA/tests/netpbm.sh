#!/bin/bash
# =============================================================================
# netpbm.sh - QA test: the Netpbm pictures .ppm .pgm .pbm .pnm .pam (TOOLS/NETPBM, native/netpbm.h)
#   1. --export: plain text to the byte, bytes, what see-through pixels become, black and white; ImageMagick
#      reads them as the same picture; DRAW reads ImageMagick's
#   2. File > EXPORT...: the option PLAIN TEXT, the size, VERIFY; a .ppm that is saved again stays plain text;
#      SAVE AS has the types
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt VIEWPORT_ZOOM=1 SAVE_DRAW_SIDECAR=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== Netpbm ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "netpbm-fail"; }; }
same() { compare -metric AE "$1" "$2" null: 2>&1 | cut -d' ' -f1; }
N="$VX/n"; mkdir -p "$N"
convert -size 4x2 xc:none +antialias -fill '#FF0000' -draw 'point 0,0' -fill white -draw 'point 1,0' -fill black -draw 'point 2,0' -fill '#3366CC' -draw 'point 0,1' -fill '#808080' -draw 'point 1,1' "PNG32:$N/s.png"
convert -size 45x31 gradient:navy-orange -depth 8 "PNG24:$N/g.png"; convert "$N/g.png" -colorspace Gray -depth 8 "PNG24:$N/gray.png"
convert "$N/g.png" "$N/im6.ppm"; convert "$N/g.png" -compress none "$N/im3.ppm"; convert "$N/g.png" -depth 16 "$N/im16.ppm"; convert "$N/gray.png" "$N/im5.pgm"; convert "$N/s.png" "$N/im7.pam"
convert "$N/gray.png" -threshold 50% "$N/im4.pbm"; convert "$N/im4.pbm" "PNG24:$N/bw.png"
printf 'P1\n# by hand\n5 3\n01010\n11111\n0 1 1 1 0\n' > "$N/hand.pbm"; printf 'no picture' > "$N/no.ppm"

# --- 1. the command line (a few at a time) -------------------------------------------------
vx_run a --export-set PLAIN=1 --export-set UNDER=MAGENTA "$N/s.png" --export "$N/a.ppm" --export "$N/a.pgm" --export "$N/a.pbm" &
vx_run b "$N/s.png" --export "$N/b.pam" --export "$N/b.ppm" --export "$N/b.pnm" &
vx_run c "$N/g.png" --export "$N/c.ppm" --export "$N/c.pgm" & vx_run d --export-set BW=FS "$N/g.png" --export "$N/d.pbm" & wait
is "$(vx_rc a) $(vx_rc b) $(vx_rc c) $(vx_rc d)" "0 0 0 0" "exports: $(vx_said a)"
is "$(tr '\n' '|' < "$N/a.ppm")" "P3|4 2|255|255   0   0  255 255 255    0   0   0  255   0 255| 51 102 204  128 128 128  255   0 255  255   0 255|" ".ppm as text, MAGENTA where it is see-through"
is "$(tr '\n' '|' < "$N/a.pgm")" "P2|4 2|255| 76 255   0 105| 98 128 105 105|" ".pgm as text"
is "$(tr '\n' '|' < "$N/a.pbm")" "P1|4 2|1011|1011|" ".pbm as text"
is "$(head -c 2 "$N/b.ppm") $(head -c 2 "$N/b.pnm") $(qa_fsize "$N/b.ppm")" "P6 P6 35" "bytes when not asked for text"
is "$(same "$N/s.png" "$N/b.pam")" 0 ".pam keeps what is see-through"
convert "$N/b.ppm" "PNG32:$N/b.png"; convert "$N/d.pbm" "PNG32:$N/d.png"
is "$(vx_px "$N/b.png" 3,0)" "FFFFFFFF" "white under it when nothing is said"
is "$(same "$N/g.png" "$N/c.ppm")" 0 "ImageMagick reads the same picture from ours"
n=$(vx_colors "$N/d.png"); is "$(head -c 2 "$N/d.pbm") $n" "P4 2" "Floyd-Steinberg: black and white"
for f in im6.ppm im3.ppm im16.ppm im5.pgm im4.pbm im7.pam hand.pbm no.ppm; do vx_run "r-$f" "$N/$f" --export "$N/r-$f.png" & done; wait
for q in "im6.ppm g" "im3.ppm g" "im16.ppm g" "im5.pgm gray" "im4.pbm bw" "im7.pam s"; do set -- $q; is "$(same "$N/$2.png" "$N/r-$1.png")" 0 "ImageMagick's $1 opens as the same picture"; done
is "$(identify -format '%wx%h' "$N/r-hand.pbm.png") $(vx_px "$N/r-hand.pbm.png" 1,0 0,0)" "5x3 000000FF FFFFFFFF" "one typed by hand"
[[ "$(vx_rc r-no.ppm)" != 0 && ! -s "$N/r-no.ppm.png" ]] && pass "a file that is no picture does not open" || fail "no.ppm opened"

# --- 2. the dialogs ------------------------------------------------------------------------
XD="$VX_DUMP.export"; rm -f "$XD"
fld() { grep -m1 "^EXPD 1 " "$XD" | cut -d'|' -f$1; }
bx() { local x y w h; read -r _ _ x y w h _ <<< "$(grep -m1 -E "^EXPD[BT] $1 " "$XD")"; [[ -n "$w" && "$w" != 0 ]] || { fail "no $1 on the dialog"; return 1; }; click $((x + w / 2)) $((y + h / 2)); wait_real 0.5 "$1"; }
vx_relaunch "$N/im3.ppm"; vn_helpers
is "$(grep -c '^LAYERN' "$VX_DUMP")" 1 "it opens in DRAW"
park_mouse; key alt+shift+e; wait_real 1.2 "EXPORT"; bx TAB_COMMON
read -r _ _ x y w h _ <<< "$(grep -m1 '^EXPDB FMT ' "$XD")"; click $((x + 30)) $((y + 8)); wait_real 0.4 "the list"
for i in {1..25}; do [[ "$(fld 3)" == PBM ]] && break; key Down; wait_real 0.25 "next"; done
is "$(fld 3)" PBM "PBM in the list"; is "$(grep -m1 '^EXPDS ' "$XD")" "EXPDS 45 X 31, 195 BYTES*" "its size"; screenshot "netpbm-pbm"
key Up Up; wait_real 0.5 "PPM"; is "$(fld 3)" PPM "PPM"
bx PLAIN; is "$(grep -m1 '^EXPDV PLAIN=' "$XD")" "EXPDV PLAIN=*1" "PLAIN TEXT"; screenshot "netpbm-ppm"
bx OK; wait_real 1.0 "save dialog"; key ctrl+a; type_text "$N/out.ppm"; key Return Return; wait_real 1.5 "written"
is "$(head -c 2 "$N/out.ppm" 2>/dev/null) $(same "$N/out.ppm" "$N/g.png")" "P3 0" "written as text, the same picture"
# saved again: still text
k b; read -r _ x y w h _ <<< "$(grep -m1 '^CANVR ' "$VX_DUMP")"; click $((x + w / 2)) $((y + h / 2)); wait_for 0.6 "a dot in the middle"; vx_settle; key ctrl+s; wait_real 1.5 "saved"
is "$(head -c 2 "$N/im3.ppm")" "P3" "a plain text file saved again is plain text"
a="$(same "$N/im3.ppm" "$N/g.png")"; [[ -n "$a" && "$a" != 0 ]] && pass "with the new dot in it" || fail "nothing was saved"
assert_no_crash
vx_done
