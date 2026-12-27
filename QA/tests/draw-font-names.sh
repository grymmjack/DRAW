#!/bin/bash
# =============================================================================
# draw-font-names.sh — QA test: a .draw keeps its text layers' fonts by NAME
# (v32 font name table). The font list is sorted by tier + name, so a font set
# with one more font that sorts ahead (an imported font, another machine's
# fonts) shifts every index after it; a .draw that stored only the index then
# opened its text in the wrong font.
#
#   1 a text layer in "zz remap 8x16" (a scratch user bitmap font; the DEFAULT
#     New Image preset makes it the Text tool's font), saved as a .draw
#   2 "aa first.F16" added (sorts ahead of it) -> reopen: still zz remap 8x16
#   3 zz remap removed -> reopen: QB64 8x16 (not whatever took its index)
#   4 a deleted text layer, then a font import (XBIN, re-sorts the list), then
#     undo: back in its own font (undo payloads carry the names too, "TFN1")
#
# A scratch XDG_DATA_HOME keeps these fonts out of the user's own.
# Dump: TXTFONT slot chars |first char's font|layer default font (GUI/DOCK).
# QA-TIMEOUT: 360
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1 CANVAS_RECORDING=FALSE
# (CANVAS_RECORDING off: typed text is recorded since R4-39, and Save As would then ask to keep it)
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== .draw text layer fonts by name ==="
FN_DIR="/tmp/draw-qa-fontnames-$$"
FN_FONTS="$FN_DIR/data/DRAW/FONTS/QA"
FN_FILE="$HOME/draw-qa-fontnames-$$.draw"
mkdir -p "$FN_FONTS" "$FN_DIR/data/DRAW/NEW-IMAGE-PRESETS"
cp "$DRAW_ROOT/ASSETS/FONTS/BITMAP/FONTRAPTION/Topaz_a1200.F16" "$FN_FONTS/zz remap.F16"
printf 'NAME=DEFAULT\nWIDTH=320\nHEIGHT=200\nTOOL=TEXT\nFONT=zz remap 8x16\nTEXTMODE=0\n' > "$FN_DIR/data/DRAW/NEW-IMAGE-PRESETS/DEFAULT.nip"
rm -f "$FN_FILE" "$FN_FILE.png"
FN_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$FN_DIR/data"

txtfont() { # -> FN_SLOT FN_FONTS ("first|default")
    local l n
    for n in 1 2 3 4 5; do l=$(grep -m1 '^TXTFONT ' "$DK_DUMP" 2>/dev/null) && break; sleep 0.2; done
    FN_SLOT=$(awk '{print $2}' <<< "$l"); FN_FONT=$(sed 's/^[^|]*|//' <<< "$l")
}

# 1 make + save
draw_quit; draw_settle
DRAW_EXTRA_ARGS=""; draw_launch 15; wait_for 1.5 "fresh, a scratch data folder"; assert_no_crash
dk_begin
rm -f "$DK_DUMP.newimg"; key ctrl+n; wait_for 1.5 "File > New (DEFAULT: the Text tool in zz remap)"
read -r _ _ NOX NOY NOW NOH <<< "$(grep -m1 '^NEWIMGC OK ' "$DK_DUMP.newimg" 2>/dev/null)"
if [[ -n "$NOH" ]]; then click $(( NOX + NOW / 2 )) $(( NOY + NOH / 2 )); else key Return; fi
wait_for 1.0 "made"; dk_park; dk_settle
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 10 * CR_W / CV_W )) $(( CR_Y + 10 * CR_H / CV_H )); wait_for 0.5 "text layer"
type_text "Font"; wait_for 0.5 "typed"; key Escape; wait_for 0.5 "committed"; dk_park; dk_settle
txtfont
if [[ "$FN_FONT" == "zz remap 8x16|zz remap 8x16" ]]; then pass "a text layer in zz remap 8x16"; else fail "made the layer in [$FN_FONT] (the DEFAULT preset's FONT did not take?)"; fi
wake_draw
key ctrl+s; wait_for 1.2 "Save dialog (no file yet)"
type_text "$(basename "$FN_FILE")"; wait_for 0.3 "name typed"; key Return Return; wait_for 1.8 "saved"
assert_no_crash
[[ -s "$FN_FILE" ]] && pass "saved $FN_FILE" || fail "no $FN_FILE"

# 2 a font that sorts ahead of it -> its index moves; the name still finds it
cp "$FN_FONTS/zz remap.F16" "$FN_FONTS/aa first.F16"
draw_quit; draw_settle
DRAW_EXTRA_ARGS="$FN_FILE"; draw_launch 15; wait_for 1.5 "the .draw opened"; assert_no_crash
dk_begin; dk_park; dk_settle; txtfont
if [[ "$FN_FONT" == "zz remap 8x16|zz remap 8x16" ]]; then pass "reopened with a font ahead of it: still zz remap 8x16"; else fail "reopened with aa first ahead: [$FN_FONT] (the saved index, not the name?)"; fi
screenshot "draw-font-names-reopened"

# 3 the font gone -> QB64 8x16, not the font that took its index
rm -f "$FN_FONTS/zz remap.F16"
draw_quit; draw_settle
DRAW_EXTRA_ARGS="$FN_FILE"; draw_launch 15; wait_for 1.5 "the .draw opened"; assert_no_crash
dk_begin; dk_park; dk_settle; txtfont
if [[ "$FN_FONT" == "QB64 8x16|QB64 8x16" ]]; then pass "its font missing: QB64 8x16"; else fail "font missing: [$FN_FONT]"; fi

# 4 an undo payload made before a font import (which re-sorts the list): the
#   deleted layer comes back in its own font (the payload's "TFN1" names)
cp "$DRAW_ROOT/ASSETS/FONTS/BITMAP/FONTRAPTION/Topaz_a1200.F16" "$FN_FONTS/zz remap.F16"
rm -f "$FN_FONTS/aa first.F16"
mkdir -p "$FN_DIR/files"
python3 - "$FN_DIR/files/qa.xb" <<'PY'
import struct, sys
VGA = [(0,0,0),(0,0,42),(0,42,0),(0,42,42),(42,0,0),(42,0,42),(42,21,0),(42,42,42),
       (21,21,21),(21,21,63),(21,63,21),(21,63,63),(63,21,21),(63,63,21),(63,21,63),(63,63,63)]
font = bytes((0x18 if (g & 1) else 0x3C) for g in range(256) for _ in range(16))
xb = b"XBIN\x1a" + struct.pack("<HHBB", 6, 1, 16, 3) + bytes(c for rgb in VGA for c in rgb) + font
xb += b"".join(bytes([ord(ch), 0x07]) for ch in "ABCDEF")
open(sys.argv[1], "wb").write(xb)
PY
draw_quit; draw_settle
DRAW_EXTRA_ARGS="--option LAST_DIR_IMPORT=$FN_DIR/files"; draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
rm -f "$DK_DUMP.newimg"; key ctrl+n; wait_for 1.5 "File > New (DEFAULT)"
read -r _ _ NOX NOY NOW NOH <<< "$(grep -m1 '^NEWIMGC OK ' "$DK_DUMP.newimg" 2>/dev/null)"
if [[ -n "$NOH" ]]; then click $(( NOX + NOW / 2 )) $(( NOY + NOH / 2 )); else key Return; fi
wait_for 1.0 "made"; dk_park; dk_settle
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 10 * CR_W / CV_W )) $(( CR_Y + 10 * CR_H / CV_H )); wait_for 0.5 "text layer"
type_text "Font"; wait_for 0.5 "typed"; key Escape; wait_for 0.5 "committed"; dk_park; dk_settle
txtfont
[[ "$FN_FONT" == "zz remap 8x16|zz remap 8x16" ]] && pass "undo case: a text layer in zz remap 8x16" || fail "undo case layer: [$FN_FONT]"
wake_draw; key ctrl+shift+Delete; wait_for 0.8 "layer deleted"; dk_park; dk_settle
grep -q '^TXTFONT ' "$DK_DUMP" && fail "the text layer is still there after Ctrl+Shift+Delete" || pass "text layer deleted"
l=$(grep -m1 '^TMBC 1 ' "$DK_DUMP")
if [[ -z "$l" ]]; then fail "no [TEXTMODE] control in the dump"; else
    read -r _ _ x y w _ <<< "$l"; click $(( x + w / 2 )) $(( y + 6 )); wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle
    l=$(grep -m1 '^TMBC 5 ' "$DK_DUMP"); read -r _ _ x y w _ <<< "$l"
    click $(( x + w / 2 )) $(( y + 6 )); wait_for 1.0 "the IMPORT dialog"
    type_text "qa.xb"; wait_for 0.4 "typed"; key Return Return; wait_for 1.5 "imported (a font rescan)"; dk_park; dk_settle
    command ls "$FN_DIR/data/DRAW/FONTS/ANSI Imports/" >/dev/null 2>&1 && pass "XBIN imported, its font in the list" || fail "XBIN import: no ANSI Imports font"
    key Escape; wait_for 0.4 "not editing"; dk_park; dk_settle
    FN_FONT=""
    for n in $(seq 1 12); do
        wake_draw; key ctrl+z; wait_for 0.5 "undo $n"; dk_park; dk_settle
        l=$(grep '^TXTFONT ' "$DK_DUMP" | awk '$3 == 4' | head -1)
        [[ -n "$l" ]] && { FN_FONT=$(sed 's/^[^|]*|//' <<< "$l"); break; }
    done
    if [[ "$FN_FONT" == "zz remap 8x16|zz remap 8x16" ]]; then pass "undo past the import: the layer is back in zz remap 8x16 ($n undos)"; else fail "undo past the import: [$FN_FONT] after $n undos"; fi
    screenshot "draw-font-names-undo"
fi

assert_window_exists
DRAW_EXTRA_ARGS=""
draw_quit; draw_settle
if [[ "$FN_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$FN_OLD_XDG_DATA"; fi
rm -f "$FN_FILE" "$FN_FILE.png"
rm -rf "${FN_DIR:?}"
info "=== .draw text layer fonts by name done ==="
