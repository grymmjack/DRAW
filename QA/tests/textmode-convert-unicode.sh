#!/bin/bash
# =============================================================================
# textmode-convert-unicode.sh - QA test: CONVERT TO UNICODE (GUI/TEXTCONV + native/unicode_conv.h;
# mockup and answers Rick, 2026-12-25).
#   1. it opens on OCTANT in 24-BIT, FIT; DRAW WITH, COLORS and PAGES change what it makes
#   2. CONVERT: a UNICODE layer above the picture, its pixels the picture's own; one undo
#   3. a preset keeps DRAW WITH, COLORS, BEHIND LETTERS and the pages; wide characters over two cells
#   4. IMPORT IMAGE onto the UNICODE layer comes in as UNICODE too
# Dumps: <dump>.tconv TCY way colours paln letters pages; TMU parts page colours; TMUR row |codepoints
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=TRUE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/convert-lib.sh"
. "$DRAW_ROOT/QA/fx-window-lib.sh"
info "=== CONVERT TO UNICODE ==="
U_DIR="$(mktemp -d /tmp/draw-qa-uconv-XXXXXX)"
# 320 x 192: every octant pattern is in the first 7 rows (2 x 4 blocks of 4 px in two colours),
# a smooth blend of many colours below, the last two rows (32 px) see-through
python3 - "$U_DIR/pic.ppm" <<'P'
import sys
W,H=320,160; d=bytearray()
for y in range(H):
    for x in range(W):
        c,r=x//8,y//16
        if r<7:
            on=(r*40+c)%256>>((y%16//4)*2+x%8//4)&1; d+=bytes((200,30,60) if on else (20,90,180))
        else: d+=bytes((x*255//319,(y-112)*255//47,120))
open(sys.argv[1],'wb').write(b'P6 %d %d 255\n'%(W,H)+d)
P
magick "$U_DIR/pic.ppm" -background none -extent 320x192 "PNG32:$U_DIR/pic.png"
magick -size 64x32 xc:'#0A7BC1' "PNG32:$U_DIR/stamp.png"
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "uconv-fail"; }; }
tcy() { grep -m1 '^TCY ' "$TC_F" 2>/dev/null | cut -d' ' -f"$(( $1 + 1 ))"; }
tcs() { grep -m1 '^TCS ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }
rowu() { sed -n "s/^TMUR $1 |//p" "$DK_DUMP" | head -1; }
nlayers() { grep -c '^LAYERN ' "$DK_DUMP"; }
cmd() { dk_park; key question; wait_for 0.8 "command palette"; type_text "$1"; wait_for 0.6 "typed"; key Return; wait_for 1.2 "$1"; }
at() { # LABEL: the canvas as its own 320 x 192 pixels -> CANV
    read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; snap_region "$CR_X" "$CR_Y" "$CR_W" "$CR_H" "$1"
    CANV="$U_DIR/$1.png"; magick "$SNAP_RESULT" -sample 320x192! "$CANV"
}

DRAW_EXTRA_ARGS="--option LAST_DIR_IMPORT=$U_DIR $U_DIR/pic.png"; fx_own_data; DRAW_EXTRA_ARGS=""
dk_begin; dk_park; dk_settle; N0=$(nlayers)
at "uconv-pic"; PIC="$CANV"

# --- 1. the window ---
rm -f "$TC_F"; cmd "Convert to Unicode"
is "$(tcd | cut -d' ' -f1,3-7)" "1 3 40 12 8 16" "UNICODE, 40 x 12 cells of 8 x 16"
is "$(tcy 1) $(tcy 2)" "3 0" "OCTANT, 24-BIT"
is "$(grep -m1 '^TCN ' "$TC_F" | cut -d' ' -f2)" 0 "no 9 px cells"
is "$(tcs | cut -d' ' -f3)" 80 "see-through: 80 clear cells"
is "$(tcy 3)" 256 "many colours: 256"
screenshot "uconv-octant"
tc_click U:0; is "$(tcy 1)" 0 "HALF"
# (drawn again: the see-through rows show the box on both sides of the line)
read -r _ _ PX PY PW PH _ <<< "$(grep -m1 '^TCC PV ' "$TC_F")"; snap_region "$PX" "$PY" "$PW" "$PH" "uconv-pv"
C="$(magick "$SNAP_RESULT" -format '%[hex:u.p{w*0.45,h/2+(h>400?170:85)}] %[hex:u.p{w*0.55,h/2+(h>400?170:85)}]' info:)"; is "${C% *}" "${C#* }" "clear rows look the same left and right of the line"
tc_click U:5; is "$(tcy 1)" 5 "LETTERS"; L0=$(tcy 4); (( L0 > 250 )) && pass "Latin and box drawing: $L0 characters" || fail "$L0 characters"
screenshot "uconv-letters"
tc_click W:2; tc_click PG:16; (( $(tcy 4) > L0 + 200 )) && pass "BRAILLE ticked: $(tcy 4)" || fail "a page ticked: $(tcy 4), was $L0"
is "$(grep -m1 '^TCY ' "$TC_F" | cut -d' ' -f6-)" "1 13 16" "the pages"
tcb() { grep -m1 '^TCYB ' "$TC_F" | cut -d' ' -f"$(( $1 + 1 ))"; }
is "$(tcb 1) $(tcb 2)" "1 0" "BEHIND LETTERS: COLOR; no wide characters on these pages"
tc_click PG:12; for p in 1 13 16; do tc_click PG:$p; done   # (Braille and boxes fit most of this picture better)
(( $(tcb 2) > 20 )) && pass "ENCLOSED + OCR alone: $(tcb 2) characters over two cells" || fail "wide characters: $(tcb 2)"; screenshot "uconv-wide"
for p in 1 13 16 12; do tc_click PG:$p; done; tc_click BH:0; is "$(tcb 1)" 0 "BEHIND LETTERS: BLACK"; screenshot "uconv-black"
screenshot "uconv-pages"
tc_click C:2; screenshot "uconv-palette"; is "$(tcy 2)" 2 "COLORS: PALETTE"; (( $(tcy 3) < 60 )) && pass "the strip's colours only: $(tcy 3)" || fail "PALETTE: $(tcy 3) colours"

# --- 3. a preset ---
tc_click ASPECT; tc_click P:SAVEAS; wait_for 0.5 "its name"; key ctrl+a; type_text "mine"; key Return Return; wait_for 0.8 "saved"
F="$FX_DATA/DRAW/CONVERT-PRESETS/UNICODE/mine.tcp"
grep -q '^WAY=5' "$F" && grep -q '^COLORS=2' "$F" && grep -q '^ASPECT=0' "$F" && grep -q '^BEHIND=0' "$F" && grep -q '^PAGES=1 13 16' "$F" && pass "the preset file" || fail "the preset: $(cat "$F" 2>&1)"
tc_click RESET; is "$(tcy 1) $(tcy 2) $(grep -m1 '^TCY ' "$TC_F" | cut -d' ' -f6-)" "3 0 1 13" "RESET"
tc_click P:NEXT; is "$(tcy 1) $(tcy 2) $(grep -m1 '^TCY ' "$TC_F" | cut -d' ' -f6-)" "5 2 1 13 16" "the preset again"
tc_click RESET

# --- 2. CONVERT ---
key Return; wait_for 1.5 "converted"; dk_park; dk_settle
is "$(nlayers)" $(( N0 + 1 )) "a new layer"
is "$(grep -m1 '^TMG ' "$DK_DUMP" | cut -d' ' -f3-7)" "40 12 8 16 3" "a UNICODE layer, 40 x 12"
is "$(grep -m1 '^TMU ' "$DK_DUMP" | cut -d' ' -f4)" 256 "its colours"
grep -q '1CD' <<< "$(rowu 1)$(rowu 2)$(rowu 3)" && pass "octants in it" || fail "no octants: $(rowu 1)"
key Escape; wait_for 0.5 "editing ends"; dk_park; dk_settle
# the picture hidden by the layer: the patterns are pixel for pixel what they were
at "uconv-layer"
D=$(compare -metric AE -fuzz 2% \( "$PIC" -crop 320x112+0+0 +repage \) \( "$CANV" -crop 320x112+0+0 +repage \) null: 2>&1 | cut -d' ' -f1)
is "${D%%.*}" 0 "all 256 patterns as in the picture (pixels that differ)"
screenshot "uconv-layer"

# --- 4. a picture stamped onto it ---
key ctrl+z; wait_for 0.8 "undo"; dk_park; dk_settle; is "$(nlayers)" "$N0" "one undo"
key ctrl+y; wait_for 0.8 "redo"; dk_park; dk_settle; is "$(nlayers)" $(( N0 + 1 )) "redo"
rm -f "$TC_F"; cmd "Import Image"; type_text "stamp.png"; wait_for 0.4 "typed"; key Return Return; wait_for 1.5 "import"
is "$(tcd | cut -d' ' -f1,3-5)" "1 3 8 2" "IMPORT IMAGE onto it: UNICODE, 8 x 2 cells"
for k in Return space Escape Escape; do key $k; wait_for 0.6 "$k"; dk_park; dk_settle; done
at "uconv-stamped"; C="$(magick "$CANV" -format '%[hex:u.p{60,2}]' info: | cut -c1-6)"
(( 0x${C:0:2} < 0x20 && 0x${C:2:2} > 0x50 && 0x${C:2:2} < 0x90 && 0x${C:4:2} > 0xA0 )) && pass "the stamp's color on the layer ($C)" || fail "the stamp: $C, not near 0A7BC1"
screenshot "uconv-stamped"
assert_no_crash
rm -rf "$U_DIR"
fx_own_data_end
