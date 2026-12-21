' =============================================================================
' QA/unit/qb-gfx-unit.bas - headless unit test for TOOLS/QB-GFX.BM (BSAVE files,
' SCREEN memory layouts, GET arrays, palettes). GET arrays are checked against
' QB64-PE's own GET, byte for byte. Build + run:
'   ~/git/qb64pe/qb64pe -w -x -f:SplitObjectfiles=true -o qb-gfx-unit.run qb-gfx-unit.bas && ./qb-gfx-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
ON ERROR GOTO oops
CONST TRUE = -1, FALSE = 0
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER
'$INCLUDE:'../../TOOLS/QB-GFX.BI'
'$INCLUDE:'../../TOOLS/QB-FORM.BI'

DIM a AS STRING, b AS STRING, m AS INTEGER, i AS LONG, w AS LONG, h AS LONG, nc AS INTEGER, pl AS INTEGER, k AS INTEGER
DIM modes AS STRING

' --- the header ---
a = QBG_file$(&HA000&, 640, STRING$(6400, 7))
check "file length", STR$(LEN(a)), STR$(6407)
check "signature + words", hexs$(LEFT$(a, 7)), "FD00A080020019"
k = QBG_head%(a) ' (on its own line: C++ may read the globals before it calls the function)
check "reads back", STR$(k) + STR$(QBG_SEG) + STR$(QBG_OFS) + STR$(QBG_LEN), STR$(TRUE) + STR$(40960) + STR$(640) + STR$(6400)
check "DOS QB's trailing 1A", STR$(QBG_head%(a + CHR$(26))), STR$(TRUE)
check "a cut-off file is not one", STR$(QBG_head%(LEFT$(a, 5000))), STR$(FALSE)
check "FD and unrelated bytes are not one", STR$(QBG_head%(CHR$(253) + STRING$(5000, 65))), STR$(FALSE)
check "too short", STR$(QBG_head%(CHR$(253) + "ab")), STR$(FALSE)
k = QBG_head%(QBG_file$(&HA000&, 0, STRING$(65536, 1)))
check "64 K (QB64-PE's length 0)", STR$(k) + STR$(QBG_LEN), STR$(TRUE) + STR$(65536)

' --- every mode: picture -> memory -> picture, and what kind of file it is ---
modes = CHR$(1) + CHR$(2) + CHR$(7) + CHR$(8) + CHR$(9) + CHR$(11) + CHR$(12) + CHR$(13)
FOR i = 1 TO LEN(modes)
    m = ASC(modes, i)
    k = QBG_mode%(m, w, h, nc)
    a = picture$(w, h, nc)
    b = ""
    FOR pl = 0 TO QBG_mode_planes%(m) - 1
        b = b + QBG_to_screen$(a, m, pl)
    NEXT pl
    SELECT CASE m
        CASE 13
            check "SCREEN 13 bytes", STR$(LEN(b)), STR$(64000)
            check "SCREEN 13 kind", STR$(QBG_kind%(QBG_file$(&HA000&, 0, b))), STR$(QBG_K_S13)
            b = QBG_from_s13$(b, 0)
        CASE 1, 2
            check "CGA bytes", STR$(LEN(b)), STR$(16384)
            check "CGA kind", STR$(QBG_kind%(QBG_file$(&HB800&, 0, b))), STR$(QBG_K_CGA)
            b = QBG_from_cga$(b, m)
        CASE ELSE
            check "plane bytes, SCREEN" + STR$(m), STR$(LEN(b)), STR$((w \ 8) * h * QBG_mode_planes%(m))
            check "plane kind, SCREEN" + STR$(m), STR$(QBG_kind%(QBG_file$(&HA000&, 0, LEFT$(b, (w \ 8) * h)))), STR$(QBG_K_PLANE)
            b = QBG_from_planes$(b, (w \ 8) * h, QBG_mode_planes%(m), w, h)
    END SELECT
    check "size, SCREEN" + STR$(m), STR$(QBG_W) + STR$(QBG_H), STR$(w) + STR$(h)
    checkb "round trip, SCREEN" + STR$(m), b, a
    check "mode for its size", STR$(QBG_mode_for%(w, h, nc)), STR$(m)
NEXT i

' --- known bytes: the bit order of each layout ---
a = STRING$(64000, 0): ASC(a, 1) = 3: ASC(a, 4) = 1: ASC(a, 321) = 2
b = QBG_to_screen$(a, 1, 0)
check "SCREEN 1: pixel 0 = 3, pixel 3 = 1", HEX$(ASC(b, 1)), "C1"
check "SCREEN 1: row 1 is at &H2000", HEX$(ASC(b, 8193)), "80"
a = STRING$(64000, 0): ASC(a, 1) = 5: ASC(a, 8) = 8
check "SCREEN 7: planes of colour 5 and 8", hexs$(LEFT$(QBG_to_screen$(a, 7, 0), 1) + LEFT$(QBG_to_screen$(a, 7, 1), 1) + LEFT$(QBG_to_screen$(a, 7, 2), 1) + LEFT$(QBG_to_screen$(a, 7, 3), 1)), "80008001"

' --- SCREEN 1 or 2 ---
check "colours in runs: SCREEN 1", STR$(QBG_cga_mode%(QBG_to_screen$(picture$(320, 200, 4), 1, 0))), STR$(1)
a = STRING$(128000, 0) ' slanted one-pixel lines, as line art has
FOR i = 0 TO 199: FOR k = 0 TO 600 STEP 9: ASC(a, i * 640 + k + (i MOD 9) + 1) = 1: NEXT k: NEXT i
check "one-pixel lines: SCREEN 2", STR$(QBG_cga_mode%(QBG_to_screen$(a, 2, 0))), STR$(2)

' --- SCREEN 13 parts ---
a = QBG_from_s13$(STRING$(6400, 9), 640)
check "20 rows from row 2", STR$(QBG_W) + STR$(QBG_H) + STR$(LEN(a)), STR$(320) + STR$(20) + STR$(6400)
a = QBG_from_s13$(STRING$(10, 9), 325)
check "ten bytes from x 5", STR$(QBG_H) + hexs$(MID$(a, 5, 2)) + hexs$(MID$(a, 15, 2)), STR$(1) + "0009" + "0900"
a = QBG_from_s13$(STRING$(65535, 9), 0)
check "bytes past the screen are dropped", STR$(QBG_H), STR$(200)

' --- text pages ---
a = "": FOR i = 1 TO 2000: a = a + CHR$(_IIF(i MOD 6 = 0, 32, 65 + i MOD 26)) + CHR$(31): NEXT i
check "a page is text", STR$(QBG_kind%(QBG_file$(&HB800&, 0, a))), STR$(QBG_K_TEXT)
check "16 K of text pages is text", STR$(QBG_kind%(QBG_file$(&HB800&, 0, a + STRING$(12384, 0)))), STR$(QBG_K_TEXT)
check "an array", STR$(QBG_kind%(QBG_file$(&H5F16&, 0, a))), STR$(QBG_K_ARRAY)

' --- GET arrays against QB64-PE's GET ---
get_test 13, 17, 9
get_test 13, 1, 1
get_test 7, 17, 9
get_test 9, 8, 5
get_test 12, 33, 7
get_test 2, 13, 6
get_test 11, 16, 3
get_test 1, 16, 5 ' (QB64-PE writes a wrong last byte for widths that are no multiple of 4)
a = picture$(7, 3, 4)
checkb "SCREEN 1, 7 wide: round trip", QBG_get_decode$(QBG_get_encode$(a, 7, 3, 1), 1, 1), a
check "no picture: too big for the data", QBG_get_decode$(QBG_mk16$(800) + QBG_mk16$(100) + "abc", 1, 13), ""
check "no picture: 13's width is whole pixels", QBG_get_decode$(QBG_mk16$(9) + QBG_mk16$(1) + STRING$(20, 0), 1, 13), ""

' --- palettes ---
a = STRING$(768, 0): ASC(a, 4) = 63: ASC(a, 5) = 21
check "768 bytes, 6-bit", hexs$(MID$(QBG_palette$(a), 4, 3)), "FF5500"
ASC(a, 6) = 200
check "768 bytes, 8-bit", hexs$(MID$(QBG_palette$(a), 4, 3)), "3F15C8"
a = STRING$(1024, 0): MID$(a, 5, 4) = MKL$(42 * 65536 + 63)
check "1,024 bytes: LONGs for PALETTE USING", hexs$(MID$(QBG_palette$(a), 4, 3)), "FF00AA"
check "BSAVEd LONGs", hexs$(MID$(QBG_palette$(QBG_file$(&H1234&, 0, a)), 4, 3)), "FF00AA"
check "another length is no palette", QBG_palette$(STRING$(700, 1)), ""
FOR i = 0 TO 63
    IF QBG_dac6%(QBG_dac8%(CINT(i))) <> i THEN check "6 -> 8 -> 6 bit" + STR$(i), "", "same"
NEXT i
check "raw .PAL", hexs$(QBG_palette_raw$(CHR$(255) + CHR$(85) + CHR$(0))), "3F1500"

' --- arrays of several sprites: packed, of one size at a distance, mixed sizes ---
a = "": FOR i = 1 TO 5: a = a + QBG_get_encode$(picture$(16, 11, 256), 16, 11, 13): NEXT i
check "5 packed SCREEN 13 sprites", STR$(QBG_get_walk%(a, 0)), STR$(13)
check "... found", STR$(QBG_NREC) + STR$(QBG_REC(5)), STR$(5) + STR$(4 * 180 + 1)
a = "": FOR i = 1 TO 22: a = a + QBG_get_encode$(picture$(39, 43, 16), 39, 43, 9) + STRING$(36, 0): NEXT i
check "22 of 39 x 43 in 900 bytes each (kongmjy)", STR$(QBG_get_walk%(a, 0)), STR$(9)
check "... found", STR$(QBG_NREC) + STR$(QBG_REC(22)), STR$(22) + STR$(18901)
a = "": FOR i = 1 TO 9: a = a + QBG_get_encode$(picture$(i * 2, 8, 256), i * 2, 8, 13): NEXT i
check "a font: 9 widths", STR$(QBG_get_walk%(a, 0)), STR$(13)
check "... found", STR$(QBG_NREC), STR$(9)
a = QBG_get_encode$(picture$(21, 9, 4), 21, 9, 1)
k = QBG_get_walk%(a, 0)
check "an even bit width: SCREEN 1", STR$(k) + STR$(QBG_NREC), STR$(1) + STR$(1)
a = QBG_get_encode$(picture$(21, 9, 2), 21, 9, 2)
check "an odd one: SCREEN 2", STR$(QBG_get_walk%(a, 0)), STR$(2)
a = QBG_get_encode$(picture$(64, 16, 16), 64, 16, 12)
check "a width SCREEN 13 could have, 4 planes of it: 16 colours", STR$(QBG_get_walk%(a, 0)), STR$(9)
check "text is no array", STR$(QBG_get_walk%("The quick brown fox jumps over the lazy dog, twice.", 0)), STR$(0)
check "zeros are none", STR$(QBG_get_walk%(STRING$(500, 0), 0)), STR$(0)

' --- PAINT tiles, against QB64-PE's own PAINT ---
tile_test 9, 8, 6
tile_test 12, 4, 16
tile_test 1, 4, 5
tile_test 2, 8, 9
tile_test 13, 1, 7
check "9 wide is no tile", QBG_tile$(picture$(9, 4, 2), 9, 4, 2), ""
check "17 rows of 4 planes are none", QBG_tile$(picture$(8, 17, 16), 8, 17, 9), ""

' --- PIXELplus 256: screen designs against QB64-PE's own PUT, gradient styles ---
design_test
a = QBG_get_encode$(picture$(8, 8, 256), 8, 8, 13)
check "a GET array is no design", STR$(QBG_design_items%(a + STRING$(4, 0))), STR$(0)
a = STRING$(8, 0) + QBG_mk16$(1) + QBG_mk16$(0) + QBG_mk16$(0) + QBG_mk16$(6)
check "action 6 is none", STR$(QBG_design_items%(a)), STR$(0)
MID$(a, 15, 2) = QBG_mk16$(&H305)
check "the high byte of the action is not looked at", STR$(QBG_design_items%(a)), STR$(1)
a = STRING$(10000, 0): FOR i = 1 TO 10000: ASC(a, i) = (i * 7) MOD 8: NEXT i
check "a gradient style", STR$(QBG_is_gradient%(a)), STR$(TRUE)
ASC(a, 77) = 8
check "a colour over 7: no gradient style", STR$(QBG_is_gradient%(a)), STR$(FALSE)
check "steps unused: no gradient style", STR$(QBG_is_gradient%(STRING$(10000, 3))), STR$(FALSE)

' --- DirectQB: the manual's own examples (appendix C), datafile packets ---
a = STRING$(2305, 0): MID$(a, 65 * 8 + 1, 8) = CHR$(&H10) + CHR$(&H38) + CHR$(&H6C) + CHR$(&H6C) + CHR$(&HC6) + CHR$(&HFE) + CHR$(&HC6) + CHR$(0)
ASC(a, 2305) = 7: ASC(a, 2049 + 65) = 7
check "a DirectQB font", STR$(QBG_dqb_font_ok%(a)), STR$(TRUE)
b = QBG_dqb_glyph$(a, 65)
check "its A: 8 x 7, bit 7 on the left", STR$(QBG_W) + STR$(QBG_H) + " " + hexs$(MID$(b, 9, 8)) + hexs$(MID$(b, 41, 8)), STR$(8) + STR$(7) + " 0000010101000000" + "0101010101010100"
ASC(a, 2049 + 3) = 9
check "a width over 8: no font", STR$(QBG_dqb_font_ok%(a)), STR$(FALSE)
a = ""
FOR i = 1 TO 64: a = a + CHR$(VAL("&H" + MID$("FF3FFF1FFF0FFF07FF03FF01FF007F003F007F00FF0FFFBFFFFFFFFFFFFFFFFF00000040006000700078007C007E007F807F0070004000000000000000000000", i * 2 - 1, 2))): NEXT i
b = QBG_dqb_cursor$(a)
check "the default arrow: rows 1, 2, 9", hexs$(LEFT$(b, 4)) + " " + hexs$(MID$(b, 17, 4)) + " " + hexs$(MID$(b, 129, 11)), "00000202 00010002 0001010101010101010002"
b = "IMG" + CHR$(254) + QBG_mk16$(5) + QBG_mk16$(2) + CHR$(7) + CHR$(255) + CHR$(1) + CHR$(255) + CHR$(255) + CHR$(4) + CHR$(9) + CHR$(1) + CHR$(1)
a = "DQBPaCk" + CHR$(1) + MKL$(1032) + MKL$(1032 + LEN(b)) + STRING$(1016, 0) + b + "PAL" + CHR$(254)
check "a datafile of 2 packets", STR$(QBG_dqb_count%(a)), STR$(2)
check "packet 0: 255, n, b = n times b", hexs$(QBG_dqb_unpack$(a, 0, "")), hexs$("IMG" + CHR$(254) + QBG_mk16$(5) + QBG_mk16$(2) + CHR$(7) + CHR$(255) + STRING$(4, 9) + CHR$(1) + CHR$(1))
check "... ends where packet 1 starts", hexs$(QBG_dqb_unpack$(a, 1, "")), hexs$("PAL" + CHR$(254))
FOR i = 1 TO LEN(b): ASC(b, i) = (ASC(b, i) + ASC("KEY", (i - 1) MOD 3 + 1)) AND 255: NEXT i
MID$(a, 1033, LEN(b)) = b
check "a password: its characters taken off again", hexs$(LEFT$(QBG_dqb_unpack$(a, 0, "KEY"), 8)), hexs$("IMG" + CHR$(254) + QBG_mk16$(5) + QBG_mk16$(2))
check "not a datafile", STR$(QBG_dqb_count%("DQBPACK" + STRING$(2000, 0))), STR$(0)

' --- QuickScreen: a .SCR's screen, a .PSL library ---
b = CHR$(2) + CHR$(3) + CHR$(3) + CHR$(6) + "A" + CHR$(&H1F) + CHR$(7) + CHR$(2) + "B" + CHR$(&H1E) + CHR$(7) + CHR$(3) + "C" + CHR$(&H30)
a = QBG_qs_page$(CHR$(26) + CHR$(0) + CHR$(4) + CHR$(25) + b, 1)
check "a .SCR: an 80 x 25 page", STR$(LEN(a)), STR$(4000)
check "... its rows 2 - 3, columns 3 - 6; 7, n = n + 1 cells", MID$(a, 160 + 5, 8) + "|" + MID$(a, 320 + 5, 8) + "|" + MID$(a, 160 + 3, 2) + "|" + MID$(a, 160 + 13, 2), "A" + CHR$(&H1F) + "B" + CHR$(&H1E) + "B" + CHR$(&H1E) + "B" + CHR$(&H1E) + "|" + "C0C0C0C0" + "|" + " " + CHR$(7) + "|" + " " + CHR$(7)
k = LEN(QBG_qs_screen$(b + "XX", 1)) > 0
check "it ends where its cells do", STR$(k) + STR$(QBG_QS_END), STR$(TRUE) + STR$(LEN(b) + 1)
check "a screen cut short: none", QBG_qs_page$(CHR$(26) + CHR$(0) + CHR$(4) + CHR$(25) + LEFT$(b, LEN(b) - 4), 1), ""
a = CHR$(1) + CHR$(1) + CHR$(1) + CHR$(1) + "Z" + CHR$(7)
a = QBG_mk16$(2) + STRING$(12, 0) + QBG_mk16$(0) + QBG_mk16$(LEN(b)) + CHR$(0) + CHR$(25) + "FIRST" + STRING$(3, 0) + QBG_mk16$(0) + QBG_mk16$(LEN(a)) + CHR$(0) + CHR$(25) + "TWO" + STRING$(5, 0) + b + a
check "a .PSL of 2 screens, their names", STR$(QBG_qs_lib%(a)) + " " + QBG_qs_name$(a, 1) + " " + QBG_qs_name$(a, 2), STR$(2) + " FIRST TWO"
check "... the second", LEFT$(QBG_qs_page$(a, 2), 2), "Z" + CHR$(7)
check "a length that is not the screen's: no library", STR$(QBG_qs_lib%(LEFT$(a, 16) + CHR$(LEN(b) + 1) + MID$(a, 18))), STR$(0)

' --- bitmap fonts: Future.Library (width, height, 256 x h), headerless 256 x h ---
a = QBG_mk16$(8) + QBG_mk16$(14) + STRING$(256 * 14, 0)
MID$(a, 5 + 65 * 14, 3) = CHR$(&H80) + CHR$(&H41) + CHR$(1)
check "a Future.Library font, 8 x 14", STR$(QBG_fl_font_h%(a)), STR$(14)
b = QBG_bit_glyph$(a, 5, 14, 14, 65)
check "its A: rows 0 - 2", STR$(QBG_W) + STR$(QBG_H) + " " + hexs$(LEFT$(b, 24)), STR$(8) + STR$(14) + " 010000000000000000010000000000010000000000000001"
check "... wrongly long: none", STR$(QBG_fl_font_h%(a + "x")), STR$(0)
check "a width of 9: none", STR$(QBG_fl_font_h%(QBG_mk16$(9) + MID$(a, 3))), STR$(0)
check "256 x 16 bytes: an 8 x 16 font", STR$(QBG_raw_font_h%(STRING$(4096, 0))), STR$(16)
check "256 x 5 bytes: too short for a font", STR$(QBG_raw_font_h%(STRING$(1280, 0))), STR$(0)

' --- VBDOS forms saved as text ---
a = "Version 1.00|BEGIN Form frmT|  BackColor = QBColor(1)|  BorderStyle = 3|  Caption = 'Hi'|  ForeColor = QBColor(15)|  Height = Char(10)|  Left = Char(2)|  Top = Char(1)|  Width = Char(30)"
a = a + "|  BEGIN Label lbl|    BackColor = QBColor(1)|    Caption = 'Say ''x'''|    ForeColor = QBColor(14)|    Height = Char(1)|    Left = Char(1)|    Top = Char(0)|    Width = Char(10)|  END"
a = a + "|  BEGIN CommandButton cmdOK|    Caption = '&OK'|    Height = Char(1)|    Left = Char(2)|    Top = Char(6)|    Width = Char(8)|  END"
a = a + "|  BEGIN Frame fra|    Caption = 'Opt'|    Height = Char(4)|    Left = Char(14)|    Top = Char(1)|    Width = Char(12)"
a = a + "|    BEGIN OptionButton opt1|      Caption = 'One'|      Height = Char(1)|      Left = Char(1)|      Top = Char(1)|      Value = -1|      Width = Char(8)|    END|  END"
a = a + "|  BEGIN CheckBox chk|    Caption = 'Chk'|    Left = Char(1)|    Top = Char(2)|    Value = 1|    Visible = 0|    Width = Char(7)|  END|END|"
FOR i = 1 TO LEN(a)
    IF ASC(a, i) = 124 THEN ASC(a, i) = 10
    IF ASC(a, i) = 39 THEN ASC(a, i) = 34
NEXT i
check "a form", STR$(QBF_is_form%(a)) + STR$(QBF_is_form%("Version 1.00" + CHR$(10) + "Begin VB.Form x")), STR$(TRUE) + STR$(FALSE)
b = QBF_page$(a)
check "its page, its controls", STR$(LEN(b)) + STR$(QBF_ROWS) + STR$(QBF_N) + " " + QBF_NAME(5) + STR$(QBF_UP(5)), STR$(4000) + STR$(25) + STR$(6) + " opt1" + STR$(4)
check "a double border, the caption centred", MID$(b, 161 + 4, 2) + MID$(b, 161 + 30, 8) + MID$(b, 161 + 62, 2), CHR$(201) + CHR$(&H1F) + " " + CHR$(&H1F) + "H" + CHR$(&H1F) + "i" + CHR$(&H1F) + " " + CHR$(&H1F) + CHR$(187) + CHR$(&H1F)
check "the label inside it, a quote in its caption", MID$(b, 321 + 8, 16), "S" + CHR$(&H1E) + "a" + CHR$(&H1E) + "y" + CHR$(&H1E) + " " + CHR$(&H1E) + CHR$(34) + CHR$(&H1E) + "x" + CHR$(&H1E) + CHR$(34) + CHR$(&H1E) + " " + CHR$(&H1E)
check "a button: < OK >, its access key bright", MID$(b, 161 * 1 + 160 * 7 + 10, 16), "<" + CHR$(&H70) + " " + CHR$(&H70) + " " + CHR$(&H70) + "O" + CHR$(&H7F) + "K" + CHR$(&H70) + " " + CHR$(&H70) + " " + CHR$(&H70) + ">" + CHR$(&H70)
check "a frame inside the form, its caption in its top line", MID$(b, 161 + 160 * 2 + 34, 12), CHR$(218) + CHR$(&H70) + " " + CHR$(&H70) + "O" + CHR$(&H70) + "p" + CHR$(&H70) + "t" + CHR$(&H70) + " " + CHR$(&H70)
check "an option button in the frame, its left inside the frame's", MID$(b, 161 + 160 * 4 + 38, 8), "(" + CHR$(&H70) + CHR$(7) + CHR$(&H70) + ")" + CHR$(&H70) + " " + CHR$(&H70)
check "Visible = 0: not drawn", MID$(b, 161 + 160 * 4 + 8, 2), " " + CHR$(&H1F)
check "round the form: spaces on 7", LEFT$(b, 2) + MID$(b, 161 + 160 * 10 + 4, 2), " " + CHR$(7) + " " + CHR$(7)
check "no form in it", QBF_page$("Version 1.00" + CHR$(10) + "BEGIN Frame x" + CHR$(10) + "END"), ""

PRINT PASSES; "passed,"; FAILS; "failed"
IF FAILS THEN SYSTEM 1
SYSTEM 0
oops:
PRINT "ERROR"; ERR; "line"; _ERRORLINE; _INCLERRORFILE$; _INCLERRORLINE
SYSTEM 1

SUB check (what AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN PASSES = PASSES + 1 ELSE FAILS = FAILS + 1: PRINT "FAIL "; what; ": got ["; got; "] want ["; want; "]"
END SUB

' (long binary strings: the first difference)
SUB checkb (what AS STRING, got AS STRING, want AS STRING)
    DIM i AS LONG
    IF got = want THEN PASSES = PASSES + 1: EXIT SUB
    FAILS = FAILS + 1
    PRINT "FAIL "; what; ": length"; LEN(got); "want"; LEN(want);
    FOR i = 1 TO _MIN(LEN(got), LEN(want))
        IF ASC(got, i) <> ASC(want, i) THEN PRINT ", byte"; i; ":"; ASC(got, i); "want"; ASC(want, i);: EXIT FOR
    NEXT i
    PRINT
END SUB

FUNCTION hexs$ (s AS STRING)
    DIM i AS LONG, o AS STRING
    FOR i = 1 TO LEN(s): o = o + RIGHT$("0" + HEX$(ASC(s, i)), 2): NEXT i
    hexs$ = o
END FUNCTION

' a picture with every colour in it, rows that follow each other, and detail
FUNCTION picture$ (w AS LONG, h AS LONG, nc AS INTEGER)
    DIM o AS STRING, x AS LONG, y AS LONG, p AS LONG
    o = SPACE$(w * h): p = 1
    FOR y = 0 TO h - 1
        FOR x = 0 TO w - 1
            ASC(o, p) = ((x \ 5) + (y \ 9) + _IIF((x * 7 + y * 3) MOD 41 = 0, 1, 0)) MOD nc
            p = p + 1
        NEXT x
    NEXT y
    picture$ = o
END FUNCTION

SUB tile_test (m AS INTEGER, w AS LONG, h AS LONG)
    DIM img AS LONG, idx AS STRING, x AS LONG, y AS LONG, nc AS INTEGER, mw AS LONG, mh AS LONG, k AS INTEGER, oldD AS LONG, oldS AS LONG, bad AS LONG, t AS STRING
    k = QBG_mode%(m, mw, mh, nc)
    idx = SPACE$(w * h)
    FOR x = 0 TO w * h - 1: ASC(idx, x + 1) = (x * 5 + x \ w) MOD (nc - (nc > 2) * -1): NEXT x
    t = QBG_tile$(idx, w, h, m)
    img = _NEWIMAGE(mw, mh, m)
    oldD = _DEST: oldS = _SOURCE
    _DEST img: _SOURCE img
    IF LEN(t) THEN PAINT (5, 5), t
    FOR y = 0 TO 47: FOR x = 0 TO 47
        IF POINT(x, y) <> ASC(idx, (y MOD h) * w + (x MOD w) + 1) THEN bad = bad + 1
    NEXT x: NEXT y
    _DEST oldD: _SOURCE oldS
    _FREEIMAGE img
    check "PAINT tile in SCREEN" + STR$(m) + STR$(w) + " x" + STR$(h), STR$(bad), STR$(0)
END SUB

SUB get_test (m AS INTEGER, w AS LONG, h AS LONG)
    DIM img AS LONG, idx AS STRING, x AS LONG, y AS LONG, n AS LONG, nc AS INTEGER, mw AS LONG, mh AS LONG, k AS INTEGER
    DIM mine AS STRING, theirs AS STRING, oldD AS LONG, oldS AS LONG
    REDIM arr(0 TO 9999) AS INTEGER
    k = QBG_mode%(m, mw, mh, nc)
    idx = picture$(w, h, nc)
    img = _NEWIMAGE(mw, mh, m)
    oldD = _DEST: oldS = _SOURCE
    _DEST img: _SOURCE img
    FOR y = 0 TO h - 1: FOR x = 0 TO w - 1: PSET (x + 3, y + 2), ASC(idx, y * w + x + 1): NEXT x: NEXT y
    GET (3, 2)-(w + 2, h + 1), arr(0)
    _DEST oldD: _SOURCE oldS
    _FREEIMAGE img
    n = QBG_get_size&(w, h, m)
    FOR x = 0 TO (n + 1) \ 2 - 1: theirs = theirs + MKI$(arr(x)): NEXT x
    mine = QBG_get_encode$(idx, w, h, m)
    checkb "GET in SCREEN" + STR$(m) + STR$(w) + " x" + STR$(h), mine, LEFT$(theirs, n)
    checkb "... and back", QBG_get_decode$(theirs, 1, m), idx
END SUB

''
' A design of every action, overlapping, partly off the screen and with an image the
' file lacks, drawn by QBG_design$ and by QB64-PE's PUT (_CLIP: DOS QB would stop).
SUB design_test
    DIM img AS LONG, x AS LONG, y AS LONG, i AS INTEGER, imgs AS STRING, des AS STRING, got AS STRING, oldD AS LONG, oldS AS LONG
    DIM it AS STRING, at(1 TO 2) AS LONG, v(1 TO 4) AS LONG, j AS INTEGER, q AS LONG, bad AS LONG
    REDIM arr(0 TO 9999) AS INTEGER
    imgs = QBG_get_encode$(picture$(13, 7, 256), 13, 7, 13)
    IF LEN(imgs) AND 1 THEN imgs = imgs + CHR$(0)
    at(1) = 0: at(2) = LEN(imgs) \ 2
    imgs = imgs + QBG_get_encode$(picture$(6, 9, 256), 6, 9, 13)
    FOR i = 0 TO LEN(imgs) \ 2 - 1: arr(i) = CVI(MID$(imgs, i * 2 + 1, 2)): NEXT i
    img = _NEWIMAGE(320, 200, 13)
    oldD = _DEST: oldS = _SOURCE
    _DEST img: _SOURCE img
    des = STRING$(8, 0)
    it = "1,10,20,1,2,14,22,3,1,12,24,4,2,15,18,5,1,30,30,2,2,316,195,1,1,-5,-3,3,9,40,40,1,2,11,21,2,"
    q = 1
    DO WHILE q < LEN(it)
        FOR j = 1 TO 4
            v(j) = VAL(MID$(it, q)): q = INSTR(q, it, ",") + 1
            des = des + QBG_mk16$(v(j) AND 65535)
        NEXT j
        IF v(1) <= 2 THEN
            SELECT CASE v(4)
                CASE 1: PUT (v(2), v(3)), arr(at(v(1))), _CLIP PSET
                CASE 2: PUT (v(2), v(3)), arr(at(v(1))), _CLIP PRESET
                CASE 3: PUT (v(2), v(3)), arr(at(v(1))), _CLIP OR
                CASE 4: PUT (v(2), v(3)), arr(at(v(1))), _CLIP XOR
                CASE 5: PUT (v(2), v(3)), arr(at(v(1))), _CLIP AND
            END SELECT
        END IF
    LOOP
    got = QBG_design$(des, imgs, 320, 200)
    check "a design: its items, the one missing", STR$(QBG_design_items%(des)) + STR$(QBG_MISSING), STR$(9) + STR$(1)
    IF LEN(got) <> 64000 THEN bad = -1
    FOR y = 0 TO 199
        FOR x = 0 TO 319
            IF bad >= 0 THEN IF ASC(got, y * 320 + x + 1) <> POINT(x, y) THEN bad = bad + 1
        NEXT x
    NEXT y
    _DEST oldD: _SOURCE oldS
    _FREEIMAGE img
    check "a design, every action: pixels unlike PUT's", STR$(bad), STR$(0)
END SUB

'$INCLUDE:'../../TOOLS/QB-GFX.BM'
'$INCLUDE:'../../TOOLS/QB-FORM.BM'
