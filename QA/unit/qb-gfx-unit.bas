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

'$INCLUDE:'../../TOOLS/QB-GFX.BM'
