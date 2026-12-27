#!/bin/bash
# =============================================================================
# textmode-import-formats.sh — QA test: TEXTMODE [IMPORT] of the text-art formats
# beyond plain .ans (Rick 2026-12-07: SAUCE picks iCE / 9 px / the font; XBIN
# and friends bring their own font and palette, as kaleidotron reads them).
#
#   - SAUCE font "Amiga Topaz 2+" (9 px flag set): the Topaz a1200 font, 8 px
#     (an Amiga font is 8 wide whatever the flag says)
#   - SAUCE "IBM VGA50": QB64 8x8 (cells 8 high); "IBM EGA": QB64 8x14
#   - .xb (XBIN) with a palette and a font: the font is written to the user
#     fonts (FONTS/ANSI Imports) and is the layer's font; palette entry 1 red
#   - .adf (ArtWorx): 80 columns, its palette (DAC slot 1 = entry 1, green)
#   - .idf (iCEDraw): width from the header, RLE runs
#   - .pcb (PCBoard @X codes): @X1F = bright white on blue
#   - a plain text layer made first keeps its font by name while the imports
#     rescan the font list (FONT_LIST_remap; dump TXTFONT slot chars |first|default)
#
# The imports go through the Text bar's [IMPORT] (the file dialog's name field;
# LAST_DIR_IMPORT points it at the fixtures). A scratch XDG_DATA_HOME keeps the
# XBIN font out of the user's own fonts.
# Dump: TMB / TMG / TMR / TMC / TMPAL (GUI/TEXTMODE-BAR TMB_dump$).
# QA-TIMEOUT: 400
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

tm_read() { read -r _ TM_ON TM_KIND TM_CANVAS TM_FONTSEL TM_ICE TM_NINE TM_DD TM_SLOT _ <<< "$(grep -m1 '^TMB ' "$DK_DUMP")"; tg_read; cv_read; }
tm_ctl() { local l; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; CY=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
tm_click() { tm_ctl "$1" || { fail "control $1 not shown"; return 1; }; click "$CX" "$CY"; wait_for 0.4 "click control $1"; dk_park; dk_settle; tm_read; }
tg_read() {
    local l; l=$(grep -m1 '^TMG ' "$DK_DUMP")
    read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH G_KIND G_ICE G_NINE G_CC G_CR _ <<< "$l"
    G_FONT=$(sed 's/^[^|]*|//' <<< "$l")
}
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
cv_click() { cv_read; click $(( CR_X + $1 * CR_W / CV_W )) $(( CR_Y + $2 * CR_H / CV_H )); wait_for 0.4 "click canvas $1,$2"; dk_park; dk_settle; tm_read; }
cell_click() { cv_click $(( $1 * G_CW + G_CW / 2 )) $(( $2 * G_CH + G_CH / 2 )); } # COL ROW of the edited grid
tr_row() { local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done; sed 's/^[^|]*|//' <<< "$l"; }
pal_at() { local -a p; read -r -a p <<< "$(grep -m1 '^TMPAL ' "$DK_DUMP")"; echo "${p[$(( $1 + 2 ))]}"; } # INDEX -> RRGGBB
tm_import() { # FILE: [IMPORT], type the name, Return; then the dump
    key Escape; wait_for 0.4 "nothing being edited"; dk_park; dk_settle
    tm_click 5 || return 1; wait_for 1.0 "the IMPORT dialog"
    type_text "$1"; wait_for 0.4 "typed"; key Return Return; wait_for 1.5 "imported $1"; dk_park; dk_settle; tm_read
    # (a file with its own font: the font list is read again, over 1.5 s on titan)
    local i; for (( i = 0; i < 20 && ${TM_SLOT:-0} <= 0; i++ )); do wait_real 0.4 "the font list"; dk_settle; tm_read; done
    (( TM_SLOT > 0 )) || { fail "$1: no TEXTMODE layer being edited after the import"; screenshot "textmode-import-${1%.*}"; return 1; }
}

info "=== TEXTMODE import formats ==="
TI_DIR="/tmp/draw-qa-tmformats-$$"
mkdir -p "$TI_DIR/files" "$TI_DIR/data"
python3 - "$TI_DIR/files" <<'PY'
import struct, sys, os
D = sys.argv[1]
def f(t, n): return t.encode().ljust(n, b" ")
def sauce(size, dtype, ftype, t1, t2, flags, font):
    return (b"\x1aSAUCE00" + f("QA", 35) + f("QA", 20) + f("QA", 20) + b"20261207"
            + struct.pack("<IBBHHHHBB", size, dtype, ftype, t1, t2, 0, 0, 0, flags) + f(font, 22))
E = b"\x1b["
art = E + b"0;37mHELLO" + E + b"0m\r\n"
for name, flags, font in (("topaz.ans", 4, "Amiga Topaz 2+"), ("vga50.ans", 0, "IBM VGA50"), ("ega.ans", 0, "IBM EGA")):
    open(os.path.join(D, name), "wb").write(art + sauce(len(art), 1, 1, 80, 1, flags, font))
VGA = [(0,0,0),(0,0,42),(0,42,0),(0,42,42),(42,0,0),(42,0,42),(42,21,0),(42,42,42),
       (21,21,21),(21,21,63),(21,63,21),(21,63,63),(63,21,21),(63,21,63),(63,63,21),(63,63,63)]
font = bytes((0x18 if (g & 1) else 0x3C) for g in range(256) for _ in range(16))
# XBIN: 4 x 2, palette + font (flags 1 | 2), entry 1 = pure red
pal = list(VGA); pal[1] = (63, 0, 0)
xb = b"XBIN\x1a" + struct.pack("<HHBB", 4, 2, 16, 3) + bytes(c for rgb in pal for c in rgb) + font
xb += b"".join(bytes([ord(ch), at]) for ch, at in zip("ABCDEFGH", [0x01, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07]))
open(os.path.join(D, "qa.xb"), "wb").write(xb)
# ArtWorx: version, 64 x 3 DAC (slot 1 = entry 1 = green), the font, 80-column pairs
dac = [0] * 192
for i, slot in enumerate([0, 1, 2, 3, 4, 5, 20, 7, 56, 57, 58, 59, 60, 61, 62, 63]):
    dac[slot * 3:slot * 3 + 3] = VGA[i]
dac[3:6] = [0, 63, 0]
cells = [(ord(c), 0x01) for c in "ADF"] + [(32, 0x07)] * 77
open(os.path.join(D, "qa.adf"), "wb").write(bytes([1]) + bytes(dac) + font + b"".join(bytes(p) for p in cells))
# iCEDraw: 0x04 "1.4", x1 y1 x2 y2 (x2 = 39: 40 wide), a run of five Q, one R
idf = b"\x041.4" + struct.pack("<HHHH", 0, 0, 39, 0)
idf += bytes([1, 0, 5, 0, ord("Q"), 0x07]) + bytes([ord("R"), 0x07])
idf += font + bytes(c for rgb in VGA for c in rgb)
open(os.path.join(D, "qa.idf"), "wb").write(idf)
# PCBoard: @X codes
open(os.path.join(D, "qa.pcb"), "wb").write(b"@X1FHI@X07 there @X4Eyo@X07\r\n")
PY

# a user bitmap font named to sort after the imported fonts ("qa ..." join the
# same tier), and a DEFAULT New Image preset that makes it the Text tool's font
mkdir -p "$TI_DIR/data/DRAW/FONTS/ANSI Imports" "$TI_DIR/data/DRAW/NEW-IMAGE-PRESETS"
cp "$DRAW_ROOT/ASSETS/FONTS/BITMAP/FONTRAPTION/Topaz_a1200.F16" "$TI_DIR/data/DRAW/FONTS/ANSI Imports/zz remap.F16"
printf 'NAME=DEFAULT\nWIDTH=320\nHEIGHT=200\nTOOL=TEXT\nFONT=zz remap 8x16\nTEXTMODE=0\n' > "$TI_DIR/data/DRAW/NEW-IMAGE-PRESETS/DEFAULT.nip"
TI_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$TI_DIR/data"
draw_quit; draw_settle
DRAW_EXTRA_ARGS="--option LAST_DIR_IMPORT=$TI_DIR/files"; draw_launch 15; wait_for 1.5 "fresh, a scratch data folder"; assert_no_crash
dk_begin
# an ordinary text layer first, in "zz remap 8x16" (File > New's DEFAULT preset):
# the imports below rescan + re-sort the font list (their own fonts join it, ahead
# of it), and its characters must keep their font (R4-3)
rm -f "$DK_DUMP.newimg"; key ctrl+n; wait_for 1.5 "File > New (DEFAULT: the Text tool in zz remap)"
read -r _ _ NOX NOY NOW NOH <<< "$(grep -m1 '^NEWIMGC OK ' "$DK_DUMP.newimg" 2>/dev/null)"
if [[ -n "$NOH" ]]; then click $(( NOX + NOW / 2 )) $(( NOY + NOH / 2 )); else key Return; fi
wait_for 1.0 "made"; dk_park; dk_settle
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
cv_click 10 10; type_text "Font"; wait_for 0.5 "typed"; key Escape; wait_for 0.5 "committed"; dk_park; dk_settle
TF_SLOT=$(grep -m1 '^TXTFONT ' "$DK_DUMP" | awk '{print $2}')
TF_BEFORE=$(grep -m1 '^TXTFONT ' "$DK_DUMP" | sed 's/^[^|]*|//')
[[ "$TF_BEFORE" == "zz remap 8x16|"* ]] && pass "a plain text layer in zz remap 8x16 (sorted after where the imports land)" || fail "plain layer font: [$TF_BEFORE] (the DEFAULT preset's FONT did not take?)"
tm_click 1
(( TM_ON == -1 )) && pass "TEXTMODE on" || fail "TEXTMODE: on=$TM_ON"

# --- SAUCE fonts --------------------------------------------------------------------
if tm_import topaz.ans; then
    [[ "$G_FONT" == Topaz\ a1200* && "$G_NINE $G_CW" == "0 8" ]] && pass "SAUCE Amiga Topaz 2+: the Topaz a1200 font, 8 px (the 9 px flag is for IBM fonts)" || fail "topaz: font [$G_FONT] nine $G_NINE cell $G_CW x $G_CH"
    [[ "$(tr_row 0 | cut -c1-5)" == HELLO ]] && pass "topaz: its text" || fail "topaz row 0: [$(tr_row 0 | cut -c1-8)]"
    screenshot "textmode-import-topaz"
fi
if tm_import vga50.ans; then
    [[ "$G_FONT" == "QB64 8x8" && "$G_CH" == 8 ]] && pass "SAUCE IBM VGA50: QB64 8x8, cells 8 high" || fail "vga50: font [$G_FONT] cell $G_CW x $G_CH"
fi
if tm_import ega.ans; then
    [[ "$G_FONT" == "QB64 8x14" && "$G_CH" == 14 ]] && pass "SAUCE IBM EGA: QB64 8x14, cells 14 high" || fail "ega: font [$G_FONT] cell $G_CW x $G_CH"
fi

# --- XBIN: its own font and palette -----------------------------------------------------
if tm_import qa.xb; then
    TI_FONTS=$(ls "$TI_DIR/data/DRAW/FONTS/ANSI Imports/" 2>/dev/null | tr '\n' ' ')
    [[ -n "$TI_FONTS" ]] && pass "XBIN: its font written to the user fonts (ANSI Imports: $TI_FONTS)" || fail "XBIN: no font in $TI_DIR/data/DRAW/FONTS/ANSI Imports"
    [[ -n "$G_FONT" && "$G_FONT" != QB64* && "$G_CW $G_CH" == "8 16" ]] && pass "XBIN: the layer's font is the file's own ($G_FONT)" || fail "XBIN font: [$G_FONT] cell $G_CW x $G_CH"
    [[ "$(pal_at 1)" == FF0000 ]] && pass "XBIN: its palette (entry 1 red)" || fail "XBIN palette 1: [$(pal_at 1)] ($(grep -m1 '^TMPAL ' "$DK_DUMP" | cut -c1-60))"
    [[ "$G_COLS $(tr_row 0 | cut -c1-4) $(tr_row 1 | cut -c1-4)" == "4 ABCD EFGH" ]] && pass "XBIN: 4 columns, its cells" || fail "XBIN: cols $G_COLS rows [$(tr_row 0)] [$(tr_row 1)]"
    cell_click 1 0; C_A=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
    [[ "$C_A" == "65 1 0" ]] && pass "XBIN: A in palette entry 1 on 0" || fail "XBIN A: [$C_A]"
    screenshot "textmode-import-xbin"
fi

# --- ArtWorx ---------------------------------------------------------------------------
if tm_import qa.adf; then
    [[ "$G_COLS $(tr_row 0 | cut -c1-3)" == "80 ADF" ]] && pass "ADF: 80 columns, its cells" || fail "ADF: cols $G_COLS row 0 [$(tr_row 0 | cut -c1-6)]"
    [[ "$(pal_at 1)" == 00FF00 ]] && pass "ADF: its palette (DAC slot 1 -> entry 1, green)" || fail "ADF palette 1: [$(pal_at 1)]"
    [[ -n "$G_FONT" && "$G_FONT" != QB64* ]] && pass "ADF: its own font ($G_FONT)" || fail "ADF font: [$G_FONT]"
fi

# --- iCEDraw -----------------------------------------------------------------------------
if tm_import qa.idf; then
    [[ "$G_COLS $(tr_row 0 | cut -c1-6)" == "40 QQQQQR" ]] && pass "IDF: 40 wide (the header), the run of five Q then R" || fail "IDF: cols $G_COLS row 0 [$(tr_row 0 | cut -c1-8)]"
fi

# --- PCBoard -------------------------------------------------------------------------------
if tm_import qa.pcb; then
    [[ "$(tr_row 0 | cut -c1-2)" == HI ]] && pass "PCB: the @X codes are not text" || fail "PCB row 0: [$(tr_row 0 | cut -c1-12)]"
    cell_click 1 0; C_H=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
    [[ "$C_H" == "72 15 1" ]] && pass "PCB: @X1F is bright white on blue" || fail "PCB H: [$C_H]"
    screenshot "textmode-import-pcb"
fi

key Escape; wait_for 0.4 "done"; dk_park; dk_settle
TF_AFTER=$(grep -m1 "^TXTFONT ${TF_SLOT:-x} " "$DK_DUMP" | sed 's/^[^|]*|//')
[[ -n "$TF_BEFORE" && "$TF_BEFORE" != *"?"* && "$TF_AFTER" == "$TF_BEFORE" ]] && pass "the plain text layer keeps its font through the rescans ($TF_AFTER)" || fail "text layer font: before [$TF_BEFORE] after [$TF_AFTER]"
assert_no_crash
assert_window_exists
DRAW_EXTRA_ARGS=""
draw_quit; draw_settle
if [[ "$TI_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$TI_OLD_XDG_DATA"; fi
rm -rf "${TI_DIR:?}"
info "=== TEXTMODE import formats done ==="
