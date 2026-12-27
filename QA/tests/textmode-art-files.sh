#!/bin/bash
# =============================================================================
# textmode-art-files.sh — QA test: TEXTMODE ART, IMPORT / EXPORT (.ans .bin .asc + SAUCE), EDIT SAUCE, PETSCII (.seq / .bas)
# (split from textmode-art.sh; helpers: QA/textmode-art-lib.sh)
#
# QA-COV-AS: textmode-art   (split from it: its coverage until the map is rebuilt)
# QA-TIMEOUT: 600   # Linux ~150 s; Windows (thinkpad) ~3x
# QA-LAUNCH: self   (it starts DRAW with its own arguments)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1 TEXTMODE_PETSCII_FG=-1 TEXTMODE_PETSCII_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-art-lib.sh"

info "=== TEXTMODE ART: files ==="
# --- [IMPORT]: an .ans opens as an editable TEXTMODE layer, its SAUCE kept -----------------
TM_IMP="/tmp/draw-qa-tmimport-$$"; mkdir -p "$TM_IMP"
python3 - "$TM_IMP/qa.ans" <<'PY'
import struct, sys
E = b"\x1b["
art = E + b"0;1;31mHI" + E + b"0;44m  " + E + b"0mX\r\n" + E + b"0;33;45mZ" + E + b"0m\r\n"
def f(t, n): return t.encode().ljust(n, b" ")
comnt = b"COMNT" + f("HELLO COMMENT", 64)
sauce = b"SAUCE00" + f("QA TEST", 35) + f("RICK", 20) + f("DRAW", 20) + b"20261206"
sauce += struct.pack("<IBBHHHHBB", len(art), 1, 1, 80, 2, 0, 0, 1, 1 | 4) + f("IBM VGA", 22)
open(sys.argv[1], "wb").write(art + b"\x1a" + comnt + sauce)
PY
DRAW_EXTRA_ARGS="--option LAST_DIR_IMPORT=$TM_IMP"; draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
tm_click 1; tm_click 5; wait_for 1.0 "the IMPORT dialog"
type_text "qa.ans"; wait_for 0.4 "typed"; key Return Return; wait_for 1.5 "imported"; dk_park; dk_settle; tm_read
(( TM_SLOT > 0 )) && [[ "$G_COLS $G_ICE $G_NINE $G_CW $G_CH" == "80 -1 -1 9 16" ]] && pass "IMPORT: a TEXTMODE layer, 80 columns, iCE + 9 px from SAUCE" || fail "import: slot $TM_SLOT grid $G_COLS x $G_ROWS ice $G_ICE nine $G_NINE cell $G_CW x $G_CH"
[[ "$(tr_row 0 | cut -c1-6) $(tr_row 1 | cut -c1-2)" == "HI  X. Z." ]] && pass "its cells: HI, two blue spaces, X / Z" || fail "rows: [$(tr_row 0 | cut -c1-8)] [$(tr_row 1 | cut -c1-4)]"
cell_click 1 0; C_H=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 3 0; C_SP=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 1 1; C_Z=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
[[ "$C_H|$C_SP|$C_Z" == "72 12 0|32 7 1|90 6 5" ]] && pass "colours in VGA order: H bright red, the space's BG blue, Z brown on magenta" || fail "cells H [$C_H] space [$C_SP] Z [$C_Z]"
SA_BAD=""; SA=$(grep -m1 '^TMSA ' "$DK_DUMP")
for kv in "TITLE=QA TEST" "AUTHOR=RICK" "GROUP=DRAW" "DATE=20261206" "TINFO1=80" "TFLAGS=5" "FONT=IBM VGA" "COMMENTS=1" "COMMENT1=HELLO COMMENT"; do
    [[ "|$SA|" == *"|$kv|"* ]] || { fail "SAUCE: no [$kv] in $SA"; SA_BAD=1; }
done
[[ -z "$SA_BAD" ]] && pass "the SAUCE record kept on the layer (title, author, group, date, width, flags, font, comment)"
screenshot "textmode-import"

# --- [EXPORT]: .ans / .bin / .asc with SAUCE, and the .ans back in gives the same cells -----
tm_export() { # NAME: [EXPORT], the save dialog takes $TM_IMP/NAME
    local i; tm_click 6; wait_for 1.0 "the EXPORT dialog"
    for (( i = 0; i < 40; i++ )); do key BackSpace; done
    type_text "$TM_IMP/$1"; wait_for 0.3 "typed"; key Return Return; wait_for 1.5 "exported"; dk_park; dk_settle; tm_read
}
tm_export out.ans; tm_export out.bin; tm_export out.asc
TMX=$(python3 - "$TM_IMP" <<'PY'
import struct, sys, os
d = sys.argv[1]; out = []
def sauce(b):
    r = b[-128:]
    if r[:7] != b"SAUCE00": return None
    t = r[7:42].rstrip(b" ").decode(); dt, ft = r[94], r[95]
    w, h = struct.unpack("<HH", r[96:100]); n, tf = r[104], r[105]
    font = r[106:128].rstrip(b"\0").decode()
    cm = b[-128 - 5 - 64 * n:-128] if n else b""
    return t, dt, ft, w, h, n, tf, font, cm[5:].rstrip(b" ").decode() if cm[:5] == b"COMNT" else ""
for f in ("out.ans", "out.bin", "out.asc"):
    p = os.path.join(d, f)
    if not os.path.exists(p): out.append(f + ":missing"); continue
    b = open(p, "rb").read(); sa = sauce(b)
    if f == "out.bin": body = b[:160 * 2]; out.append("bin:%d,%d,%d,%d" % (body[0], body[1], body[4], body[5]))
    if f == "out.asc": out.append("asc:" + b.split(b"\r\n")[0].decode())
    if f == "out.ans": out.append("ans:" + ("HI" in b.decode("latin-1")).__str__())
    out.append("%s|%s|%d|%d|%d|%d|%d|%d|%s|%s" % ((f,) + sa) if sa else f + ":nosauce")
print(" ".join(out).replace(" |", "|"))
PY
)
info "exported: $TMX"
[[ "$TMX" == *"ans:True"* && "$TMX" == *"out.ans|QA TEST|1|1|80|2|1|5|IBM VGA|HELLO COMMENT"* ]] && pass "EXPORT .ans: the art + SAUCE (title, ANSi, 80 x 2, iCE + 9 px flags, font, the comment)" || fail "out.ans: $TMX"
[[ "$TMX" == *"bin:72,12,32,23"* && "$TMX" == *"out.bin|QA TEST|5|40|0|0|1|5|"* ]] && pass "EXPORT .bin: char + attribute pairs (H bright red, a grey-on-blue space), Binary Text SAUCE (width 80 / 2)" || fail "out.bin: $TMX"
[[ "$TMX" == *"asc:HI  X"* && "$TMX" == *"out.asc|QA TEST|1|0|"* ]] && pass "EXPORT .asc: plain text rows, ASCII SAUCE" || fail "out.asc: $TMX"
tkey Escape
tm_click 5; wait_for 1.0 "the IMPORT dialog"
type_text "out.ans"; wait_for 0.4 "typed"; key Return Return; wait_for 1.5 "re-imported"; dk_park; dk_settle; tm_read
cell_click 1 0; C_H2=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 3 0; C_SP2=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 1 1; C_Z2=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
[[ "$(tr_row 0 | cut -c1-6) $(tr_row 1 | cut -c1-2) $G_ICE $G_NINE|$C_H2|$C_SP2|$C_Z2" == "HI  X. Z. -1 -1|72 12 0|32 7 1|90 6 5" ]] && pass "the exported .ans imports back to the same cells, colours and flags" || fail "round trip: [$(tr_row 0 | cut -c1-6)] [$(tr_row 1 | cut -c1-2)] ice $G_ICE nine $G_NINE H [$C_H2] sp [$C_SP2] Z [$C_Z2]"

# --- [EDIT SAUCE]: the dialog filled from the layer; OK writes the fields + flags back --------
SD_F="$DK_DUMP.sauce"; rm -f "$SD_F"
sd_ctl() { # NAME -> CX CY (the control's centre), from <dump>.sauce
    local l x y w h; l=$(grep -m1 "^SAUCEC $1 " "$SD_F" 2>/dev/null) || { fail "EDIT SAUCE: no control $1"; return 1; }
    read -r _ _ x y w h <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + h / 2 ))
}
sd_click() { sd_ctl "$1" || return 1; click "$CX" "$CY"; wait_for 0.4 "click $1"; }
tm_click 9; wait_for 1.0 "EDIT SAUCE"
SD_LINE=$(grep -m1 '^SAUCED ' "$SD_F" 2>/dev/null)
[[ "$SD_LINE" == "SAUCED 1 0 1 1 1 0" ]] && pass "EDIT SAUCE opens on the layer: TITLE focused, iCE + 9 PX on" || fail "EDIT SAUCE open: [$SD_LINE]"
screenshot "textmode-sauce-dialog"
type_text "NEW TITLE"; key Tab; wait_for 0.2 "tab"; type_text "ME"; wait_for 0.3 "typed"
sd_click ICE; sd_click LS:8; sd_click OK
wait_for 0.6 "closed"; dk_park; dk_settle; tm_read
SA=$(grep -m1 '^TMSA ' "$DK_DUMP"); SA_BAD=""
for kv in "TITLE=NEW TITLE" "AUTHOR=ME" "GROUP=DRAW" "COMMENT1=HELLO COMMENT" "COMMENTS=1" "TFLAGS=2"; do
    [[ "|$SA|" == *"|$kv|"* ]] || { fail "EDIT SAUCE: no [$kv] in $SA"; SA_BAD=1; }
done
[[ -z "$SA_BAD" ]] && pass "OK: title + author typed, the rest kept, the flags iCE off / 8 px"
[[ "$G_ICE $G_NINE $G_CW" == "0 0 8" ]] && pass "... and the layer follows: iCE off, 8 px cells" || fail "layer after OK: ice $G_ICE nine $G_NINE cell w $G_CW"
tm_click 9; wait_for 1.0 "EDIT SAUCE again"
sd_line() { grep -m1 "^$1 " "$SD_F" | cut -d' ' -f2-; }
sd_click DATE; key ctrl+a; type_text "20260230"; wait_for 0.4 "a date there is not"
[[ "$(sd_line SAUCEE)" == "DATE: "* ]] && pass "30 February: $(sd_line SAUCEE)" || fail "no word about the date: [$(sd_line SAUCEE)]"
key Return; wait_for 0.4 "Enter"; [[ "$(sd_line SAUCED)" == "1 "* ]] && pass "Enter: the window waits" || fail "closed with a wrong date: $(sd_line SAUCED)"
sd_click TODAY; [[ "$(sd_line SAUCEE)|$(sd_line SAUCEV)" == "|$(date +%Y-%m-%d)|"* ]] && pass "TODAY: right again, shown as $(sd_line SAUCEV)" || fail "TODAY: [$(sd_line SAUCEE)] [$(sd_line SAUCEV)]"
sd_click COMMENTS; key ctrl+End; key Return; type_text "Second line, longer than the sixty four characters a record has room for in one"; wait_for 0.4 "typed"
[[ "$(sd_line SAUCEN)" == "9/35 3 OF 255 LINES" ]] && pass "Enter is a new line, the long one goes on in the next: $(sd_line SAUCEN)" || fail "the counters: $(sd_line SAUCEN)"
screenshot "textmode-sauce-comments"; key ctrl+Return; wait_for 0.6 "Ctrl+Enter"; dk_park; dk_settle; tm_read
SA="$(grep -m1 '^TMSA ' "$DK_DUMP")|"
[[ "$SA" == *"|COMMENT1=HELLO COMMENT|"* && "$SA" == *"|COMMENT2=Second line, longer than the sixty four characters a record has|"* && "$SA" == *"|COMMENT3=room for in one|"* && "$SA" == *"|COMMENTS=3|"* ]] && pass "Ctrl+Enter keeps them: 3 lines, capitals and small letters as typed" || fail "the comments: $SA"
tkey ctrl+z
tm_click 9; wait_for 1.0 "EDIT SAUCE once more"
type_text "DISCARDED"; key Escape; wait_for 0.6 "cancelled"; dk_park; dk_settle; tm_read
[[ "$(grep -m1 '^TMSA ' "$DK_DUMP")" == *"|TITLE=NEW TITLE|"* ]] && pass "Esc: nothing changes" || fail "after Esc: $(grep -m1 '^TMSA ' "$DK_DUMP")"
tkey ctrl+z
[[ "$(grep -m1 '^TMSA ' "$DK_DUMP")" == *"|TITLE=QA TEST|"* && "$G_NINE" == "-1" ]] && pass "Ctrl+Z: the SAUCE edit undone (title, 9 px back)" || fail "after Ctrl+Z: nine $G_NINE $(grep -m1 '^TMSA ' "$DK_DUMP")"
tkey Escape
assert_no_crash
draw_quit; draw_settle

# --- [PETSCII]: C=64 colours, typed letters as screen codes, .seq + .bas out, .seq in ------
python3 - "$TM_IMP/c64.seq" <<'PY'
import sys
# CLR, lower case, red "Ab", RVS ON "C", CR (RVS off), white "x", cursor right x2, "1"
open(sys.argv[1], "wb").write(bytes([147, 14, 28]) + b"Ab" + bytes([18]) + b"C" + bytes([13, 5]) + b"x" + bytes([29, 29]) + b"1")
PY
DRAW_EXTRA_ARGS="--option LAST_DIR_IMPORT=$TM_IMP"; draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
tm_click 1; tm_pick 2 2; cv_click 20 20
PAL=$(grep -m1 '^TMPAL ' "$DK_DUMP")
[[ "$G_COLS $G_ROWS $G_CW $G_CH $G_KIND" == "40 25 8 8 2" && "$PAL" == "TMPAL 16 000000 FFFFFF 813338 75CEC8 "* ]] && pass "a PETSCII layer: 40 x 25 cells of 8 x 8, the C=64's palette in its own order" || fail "PETSCII layer: $G_COLS x $G_ROWS $G_CW x $G_CH kind $G_KIND [$PAL]"
tkey ctrl+2; tkey ctrl+1; tkey alt+6 # (Ctrl+n on FG n already gives n + 8)
[[ "$K_FG $K_BG" == "1 6" ]] && pass "Ctrl+1 / Alt+6: white on blue (C=64 colour numbers)" || fail "colour keys: fg $K_FG bg $K_BG"
cell_click 0 0; ttype "Hi @1"
cell_click 1 0; C_P1=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 2 0; C_P2=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4)
cell_click 4 0; C_P4=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4)
cell_click 5 0; C_P5=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4)
[[ "$C_P1|$C_P2|$C_P4|$C_P5" == "8 1 6|9|0|49" ]] && pass "typed as screen codes: H 8, i 9, @ 0, 1 49 (white on blue)" || fail "screen codes: H [$C_P1] i [$C_P2] @ [$C_P4] 1 [$C_P5]"
cell_click 5 0; tkey alt+2; ttype "Z"
tm_export out.seq; tm_export out.bas
TMS=$(python3 - "$TM_IMP" <<'PY'
import sys, os
d = sys.argv[1]; out = []
p = os.path.join(d, "out.seq")
if os.path.exists(p):
    b = open(p, "rb").read()
    out.append("seq:" + ",".join(str(x) for x in b[:16]))
else: out.append("seq:missing")
p = os.path.join(d, "out.bas")
if os.path.exists(p):
    t = open(p, "rb").read().decode("latin-1").splitlines()
    data = [l for l in t if l.startswith("DATA ")]
    out.append("bas:%d:%s:%s" % (len(data), data[0][5:21], [l for l in t if l.startswith("CONST ")][0]))
else: out.append("bas:missing")
print(" ".join(out))
PY
)
info "PETSCII out: $TMS"
[[ "$TMS" == *"seq:147,142,5,72,73,32,64,49,18,28,90"* ]] && pass "EXPORT .seq: CLR, upper case, white, HI @1 as PETSCII, then Z on red as RVS ON + red" || fail ".seq: $TMS"
[[ "$TMS" == *"bas:32:000000,FFFFFF,81:CONST COLS = 40, ROWS = 25, CW = 8, CH = 8, NPAL = 16, NGLYPH = 6, ND = 2"* ]] && pass "EXPORT .bas: the palette, 6 glyphs + 25 rows as DATA" || fail ".bas: $TMS"
tkey Escape
tm_click 5; wait_for 1.0 "the IMPORT dialog"
type_text "c64.seq"; wait_for 0.4 "typed"; key Return Return; wait_for 1.5 "imported"; dk_park; dk_settle; tm_read
cell_click 1 0; C_S1=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6)
cell_click 2 0; C_S2=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-5)
cell_click 3 0; C_S3=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-5)
cell_click 1 1; C_S4=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-5)
cell_click 4 1; C_S5=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-5)
TMGF=$(grep -m1 '^TMG ' "$DK_DUMP" | sed 's/.*|//')
[[ "$G_COLS $G_ROWS $G_KIND|$TMGF" == "40 25 2|PETSCII shifted 8x8" ]] && pass "IMPORT .seq: a 40 x 25 PETSCII layer, the lower case set" || fail ".seq layer: $G_COLS x $G_ROWS kind $G_KIND font [$TMGF]"
[[ "$C_S1|$C_S2|$C_S3|$C_S4|$C_S5" == "1 2 6|66 2|131 2|88 1|49 1" ]] && pass "... printed as a C=64 does: red A b, reversed C, CR ends RVS, white x (88), the cursor right twice, 1" || fail ".seq cells: [$C_S1] [$C_S2] [$C_S3] [$C_S4] [$C_S5]"
screenshot "textmode-petscii"
tm_pick 2 1
cell_click 1 0; C_K=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6); PAL=$(grep -m1 '^TMPAL ' "$DK_DUMP")
[[ "$G_KIND $G_COLS $G_CH|$C_K|$PAL" == "1 80 16|1 8 1|TMPAL 16 000000 0000AA "* ]] && pass "kind ANSI on the edited layer: 80 x 25 of 8 x 16, EGA, the cells moved to the nearest colours (red -> 8, blue -> 1)" || fail "PETSCII -> ANSI: kind $G_KIND $G_COLS cols ch $G_CH cell [$C_K] [$PAL]"
tkey ctrl+z
cell_click 1 0; C_K=$(grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4-6); PAL=$(grep -m1 '^TMPAL ' "$DK_DUMP")
[[ "$G_KIND $G_COLS $G_CH|$C_K|$PAL" == "2 40 8|1 2 6|TMPAL 16 000000 FFFFFF "* ]] && pass "Ctrl+Z: PETSCII again, its palette and colours back" || fail "undo kind: kind $G_KIND $G_COLS cols ch $G_CH cell [$C_K] [$PAL]"
tkey Escape
assert_no_crash
[[ -n "${QA_TM_KEEP:-}" ]] || rm -rf "${TM_IMP:?}"
draw_quit; draw_settle
DRAW_EXTRA_ARGS=""

info "=== TEXTMODE ART: done ==="
