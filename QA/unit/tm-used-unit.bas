' =============================================================================
' QA/unit/tm-used-unit.bas - headless unit test for TOOLS/TM-USED.BM (the characters and colors a
' TEXTMODE layer uses: counts, order, names, the .txt / .csv list). Run it from the repo's folder:
'   ~/git/qb64pe/qb64pe -w -x -o /tmp/tm-used-unit.run QA/unit/tm-used-unit.bas && /tmp/tm-used-unit.run
' Exit code 0 = all pass.
' =============================================================================
'$DYNAMIC
$CONSOLE:ONLY
OPTION _EXPLICIT
CONST TRUE = -1, FALSE = 0
CONST TEXT_LAYER_POOL_SIZE = 4
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER
'$INCLUDE:'../../TOOLS/TEXTMODE.BI'
'$INCLUDE:'../../INPUT/ANS-PARSE.BI'
'$INCLUDE:'../../TOOLS/TM-USED.BI'
DIM t AS STRING, c AS INTEGER, code AS INTEGER, fg AS INTEGER, bg AS INTEGER
CHDIM_repo

' 6 x 2 = 12 cells: A A block block space(blue) empty / 0 on black, B clear BG, shadow, 3 x A
TM_on 1, 6, 2, 8, 16, TM_KIND_ANSI
TM_put 1, 0, 0, 65, 7, 0, 0: TM_put 1, 1, 0, 65, 7, 1, 0
TM_put 1, 2, 0, 219, 14, 0, 0: TM_put 1, 3, 0, 219, 14, 14, 0
TM_put 1, 4, 0, 32, 7, 1, 0
TM_put 1, 0, 1, 0, 7, 0, 0: TM_put 1, 1, 1, 66, 4, 3, TM_F_CLEARBG: TM_put 1, 2, 1, 65, 7, 0, TM_F_SHADE
FOR c = 3 TO 5: TM_put 1, c, 1, 65, 7, 0, 0: NEXT c
TXU_count 1, 0, 0, 5, 1
check "cells, ink, characters, colors", _TOSTR$(TXU_CELLS) + STR$(TXU_INK) + STR$(TXU_NCH) + STR$(TXU_NCO), "12 8 3 5"
TXU_list 1, 0, 0, 5, 1, TXU_CHARS, TRUE: check "characters, most first", rlst$, "65:5 32:4 219:2 66:1"
TXU_list 1, 0, 0, 5, 1, TXU_CHARS, FALSE: check "characters by code", rlst$, "32:4 65:5 66:1 219:2"
TXU_list 1, 0, 0, 5, 1, TXU_COLORS, FALSE: check "colors: text + behind, a cell once", rlstfb$, "0:6/0/6 1:2/0/2 4:1/1/0 7:5/5/0 14:2/2/1"
TXU_list 1, 0, 0, 5, 1, TXU_PAIRS, TRUE
check "pairs", rlst$, _TOSTR$(7 * 257 + 1) + ":4 " + _TOSTR$(4 * 257) + ":1 " + _TOSTR$(7 * 257 + 2) + ":1 " + _TOSTR$(14 * 257 + 1) + ":1 " + _TOSTR$(14 * 257 + 15) + ":1"
TXU_count 1, 2, 0, 3, 0: check "a part of it", _TOSTR$(TXU_CELLS) + STR$(TXU_NCH) + STR$(TXU_NCO), "2 1 2"
TXU_cell 1, 1, 1, code, fg, bg: check "a clear BG", _TOSTR$(code) + STR$(fg) + STR$(bg), "66 4-1"
check "in its rows", STR$(TXU_has%(TXU_CHARS, 66, code, fg, bg)) + STR$(TXU_has%(TXU_COLORS, 3, code, fg, bg)) + STR$(TXU_has%(TXU_PAIRS, 4 * 257, code, fg, bg)), "-1 0-1"
' names, numbers
check "a name", TXU_char_name$(1, 219), "FULL BLOCK"
check "no name", TXU_uni_name$(&H10FFFE), ""
check "blank", TXU_char_name$(1, 32), "BLANK"
check "colors by name", TXU_color_name$(1, 14) + "/" + TXU_color_name$(1, 6) + "/" + TXU_color_name$(1, -1), "YELLOW/BROWN/CLEAR"
TM_PAL(1, 14) = _RGB32(1, 2, 3): check "a changed color has its number", TXU_color_name$(1, 14), "COLOR 14"
check "a pair", TXU_row_name$(1, TXU_PAIRS, 7 * 257 + 2), "LIGHT GRAY ON BLUE"
check "percent", TXU_pct$(1, 3) + " " + TXU_pct$(1, 2000) + " " + TXU_pct$(5, 5) + " " + TXU_pct$(0, 0), "33.3% 0.05% 100.0% -"
' the files
t = TXU_file$(1, 0, 0, 5, 1, 1 + 8, TRUE, TRUE, ""): check "csv", lineof$(t, 1) + "/" + lineof$(t, 2), "kind,code,unicode,shown,name,count,percent,fg_count,bg_count/character,65,U+0041,A,LATIN CAPITAL LETTER A,5,41.67,,"
t = TXU_file$(1, 0, 0, 5, 1, 2, TRUE, TRUE, ""): check "csv: a color, no names", lineof$(t, 2), "color,0,,#000000,6,50.00,0,6"
TM_put 1, 0, 0, 44, 7, 0, 0: t = TXU_file$(1, 0, 0, 0, 0, 1, TRUE, TRUE, ""): check "csv: a comma", lineof$(t, 2), "character,44,U+002C," + CHR$(34) + "," + CHR$(34) + ",1,100.00,,"
t = TXU_file$(1, 2, 0, 3, 0, 1 + 4 + 8, TRUE, FALSE, "ART")
check "text", lineof$(t, 1) + "/" + lineof$(t, 2) + "/" + lineof$(t, 3), "ART/6 x 2 cells, ANSI, 2 with ink, 0 without/counted: column 3 to 4, row 1 to 1"
check "text: a row", lineof$(t, 7), " " + CHR$(226) + CHR$(150) + CHR$(136) + "  219    DB  U+2588         2  100.0%  full block"
' PETSCII: 0 is a character, one screen color behind everything
TM_on 2, 3, 1, 8, 8, TM_KIND_PETSCII
TM_put 2, 0, 0, 0, 1, 5, 0: TM_put 2, 1, 0, 160, 1, 5, 0: TM_put 2, 2, 0, 32, 1, 5, 0
TXU_count 2, 0, 0, 2, 0: check "PETSCII", _TOSTR$(TXU_INK) + STR$(TXU_NCH), "2 2"
check "PETSCII names", TXU_char_name$(2, 0) + "/" + TXU_char_name$(2, 129) + "/" + TXU_char_name$(2, 100), "COMMERCIAL AT/REVERSED LETTER A/GRAPHIC 100"
' a big one is quick
DIM q AS DOUBLE
TM_on 3, 160, 500, 8, 16, TM_KIND_ANSI: q = TIMER(.001): TXU_count 3, 0, 0, 159, 499: q = TIMER(.001) - q
check "80000 cells", _TOSTR$(TXU_CC(32)), "80000": PRINT USING "80000 cells: #.### s"; q
PRINT _TOSTR$(PASSES) + " passed," + STR$(FAILS) + " failed"
SYSTEM _IIF(FAILS, 1, 0)

SUB CHDIM_repo ' ($CONSOLE programs start in the binary's folder)
    IF _FILEEXISTS("ASSETS/FONTS/UNIFONT/unicode-names.txt") = 0 THEN CHDIR _STARTDIR$
END SUB
SUB check (label AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN PASSES = PASSES + 1 ELSE FAILS = FAILS + 1: PRINT "FAIL "; label; ": got ["; got; "] want ["; want; "]"
END SUB
FUNCTION rlst$
    DIM i AS LONG, r AS STRING
    FOR i = 1 TO TXU_N: r = r + " " + _TOSTR$(TXU_R(i).k) + ":" + _TOSTR$(TXU_R(i).n): NEXT i
    rlst$ = LTRIM$(r)
END FUNCTION
FUNCTION rlstfb$
    DIM i AS LONG, r AS STRING
    FOR i = 1 TO TXU_N: r = r + " " + _TOSTR$(TXU_R(i).k) + ":" + _TOSTR$(TXU_R(i).n) + "/" + _TOSTR$(TXU_R(i).f) + "/" + _TOSTR$(TXU_R(i).b): NEXT i
    rlstfb$ = LTRIM$(r)
END FUNCTION
FUNCTION lineof$ (t AS STRING, n AS INTEGER)
    DIM i AS INTEGER, p AS LONG, e AS LONG
    p = 1
    FOR i = 2 TO n: p = INSTR(p, t, CHR$(10)) + 1: NEXT i
    e = INSTR(p, t, CHR$(10)): IF e = 0 THEN e = LEN(t) + 1
    lineof$ = MID$(t, p, e - p)
END FUNCTION
' stubs: TOOLS/TEXTMODE-UNI, TEXTMODE-EDIT
FUNCTION TMU_cp& (code AS INTEGER)
    TMU_cp& = ANS_cp437_to_unicode&(code)
END FUNCTION
FUNCTION TMU_hex$ (code AS INTEGER)
    TMU_hex$ = "U+" + RIGHT$("000" + HEX$(TMU_cp&(code)), 4)
END FUNCTION
FUNCTION TM_color_name$ (s AS INTEGER, i AS INTEGER)
    TM_color_name$ = "COLOR " + _TOSTR$(i) + LEFT$("", s)
END FUNCTION
'$INCLUDE:'../../TOOLS/TEXTMODE.BM'
'$INCLUDE:'../../INPUT/ANS-PARSE.BM'
'$INCLUDE:'../../TOOLS/TM-USED.BM'
