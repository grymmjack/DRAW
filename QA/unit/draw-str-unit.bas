' =============================================================================
' QA/unit/draw-str-unit.bas - headless unit test for TOOLS/DRAW-STR.BM (DRAW STRING
' layers): the checker against QB64-PE's own DRAW - a random string QB64 refuses
' (error 5) must be refused, one it takes must be taken and draw the same pixels -,
' VARPTR$ variables (= and X), palette colours, the start state. Build + run:
'   ~/git/qb64pe/qb64pe -w -x -o draw-str-unit.run draw-str-unit.bas && ./draw-str-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
ON ERROR GOTO oops
CONST TRUE = -1, FALSE = 0
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER, QBERR AS INTEGER
'$INCLUDE:'../../TOOLS/DRAW-STR.BI'
' the slots' variables (DRAW-STR-RUN has the same) and the test's own
DIM SHARED N1 AS DOUBLE, N2 AS DOUBLE, N3 AS DOUBLE, N4 AS DOUBLE, N5 AS DOUBLE, N6 AS DOUBLE, N7 AS DOUBLE, N8 AS DOUBLE
DIM SHARED N9 AS DOUBLE, N10 AS DOUBLE, N11 AS DOUBLE, N12 AS DOUBLE, S1 AS STRING, S2 AS STRING
DIM SHARED TN AS DOUBLE, TM AS DOUBLE, TS AS STRING

DIM a AS LONG, b AS LONG, i AS LONG, t AS STRING, ok AS INTEGER, bad AS LONG, agree AS LONG, n AS LONG, pal AS STRING, tries AS LONG, both AS LONG
CONST W = 64, H = 64
a = _NEWIMAGE(W, H, 32): b = _NEWIMAGE(W, H, 32)

' --- parsing ---
check "a plain string", STR$(DSTR_parse%("C4 R10 d5")) + " " + DSTR_S + STR$(DSTR_EXPR), STR$(TRUE) + " C4 R10 d5" + STR$(FALSE)
ok = DSTR_parse%("DRAW " + qt$("R=") + " + VARPTR$(size%) + " + qt$("X") + "+VARPTR$( sub$ )  ' a comment")
check "an expression: DRAW, literals, VARPTR$", STR$(ok) + STR$(DSTR_VN) + " " + DSTR_VNAME(1) + STR$(DSTR_VKIND(1)) + " " + DSTR_VNAME(2) + STR$(DSTR_VKIND(2)), STR$(TRUE) + STR$(2) + " size%" + STR$(DSTR_K_NUM) + " sub$" + STR$(DSTR_K_STR)
check "... the field names", DSTR_var_field$("size%") + " " + DSTR_var_field$("sub$"), "V_SIZE V_SUB"
check "lines: spaces to DRAW (a long string in the textarea)", STR$(DSTR_parse%("C4 R10" + CHR$(10) + "D5" + CHR$(13) + CHR$(10) + "L2")) + " " + DSTR_S, STR$(TRUE) + " C4 R10D5L2"
ok = DSTR_parse%(qt$("R=") + " + VARPTR$(a%) ' first" + CHR$(10) + "' a whole line" + CHR$(10) + "  + " + qt$("D=") + " + VARPTR$(b%)")
check "an expression over lines, ' to the end of its line", STR$(ok) + STR$(DSTR_VN) + " " + DSTR_VNAME(2), STR$(TRUE) + STR$(2) + " b%"
check "... a line with no + between the parts", STR$(DSTR_parse%(qt$("R1") + CHR$(10) + qt$("D1"))) + " " + DSTR_ERR, STR$(FALSE) + " expected + between the parts"
ok = DSTR_parse%(qt$("R10") + " + " + CHR$(34) + "D5")
check "no closing quote: where", STR$(ok) + STR$(DSTR_ERR_AT), STR$(FALSE) + STR$(9)
ok = DSTR_parse%(qt$("R") + " + VARPTR$(n)")
check "VARPTR$ not after = or X", STR$(ok) + " " + DSTR_ERR, STR$(FALSE) + " VARPTR$(n) has to come right after = or X"
check "a number and a string at once", STR$(DSTR_parse%(qt$("R=") + " + VARPTR$(n) + " + qt$("X") + " + VARPTR$(n)")), STR$(FALSE)
ok = DSTR_parse%(qt$("R=") + " + VARPTR$(n)"): DSTR_set_var "n", "7"
ok = DSTR_parse%(qt$("D=") + " + VARPTR$(N)")
check "a value kept across parses (case ignored)", DSTR_VVAL(1), "7"

' --- errors, with their place ---
t = ""
FOR i = 0 TO 29: t = t + _IIF(i, " + ", "") + qt$("TA" + _TRIM$(STR$(i * 12)) + " NU=") + " + VARPTR$(ray%)": NEXT i
ok = DSTR_parse%(t): DSTR_set_var "ray%", "9"
ok = DSTR_compile%(DSTR_RGB, "", 0, 0, 15, 4, 0)
check "one variable read 30 times (a sunburst): one slot, not 30", STR$(ok) + STR$(DSTR_NN), STR$(TRUE) + STR$(4) ' (0 for X, Y and TA, 15, 4, 9)
ok = DSTR_parse%("R10 M5 C2")
ok = DSTR_compile%(DSTR_RGB, "", 0, 0, 15, 4, 0)
check "M with no comma: refused at M", STR$(ok) + STR$(DSTR_ERR_AT) + " " + DSTR_ERR, STR$(FALSE) + STR$(5) + " M needs a comma: x,y"
ok = DSTR_parse%("R10 Q2")
ok = DSTR_compile%(DSTR_RGB, "", 0, 0, 15, 4, 0)
check "an unknown command", STR$(ok) + STR$(DSTR_ERR_AT), STR$(FALSE) + STR$(5)
pal = MKL$(&HFF000000~&) + MKL$(&HFFFF0000~&) + MKL$(&HFF00FF00~&)
ok = DSTR_parse%("C3 R4")
ok = DSTR_compile%(DSTR_PALETTE, pal, 0, 0, 1, 4, 0)
check "a colour not in the palette", STR$(ok) + " " + DSTR_ERR, STR$(FALSE) + " colour 3 is not in the palette (0 - 2)"

' --- the same pixels as QB64's own DRAW ---
ok = DSTR_parse%("C1 R10 D10 L10 U10 BF5 P2,1 TA30 C2 U20")
ok = DSTR_compile%(DSTR_PALETTE, pal, 20, 20, 1, 4, 0)
render a
ref b, "BM20,20 C" + STR$(&HFFFF0000~&) + " S4 TA0 R10 D10 L10 U10 BF5 P" + STR$(&HFF00FF00~&) + "," + STR$(&HFFFF0000~&) + " TA30 C" + STR$(&HFF00FF00~&) + " U20"
check "palette colours, a fill, an angle: QB64's pixels", STR$(diff&(a, b)) + STR$(lit&(a) > 40), STR$(0) + STR$(TRUE)
ok = DSTR_parse%(qt$("R=") + " + VARPTR$(n%) + " + qt$("D3X") + " + VARPTR$(s$) + " + qt$("M=") + " + VARPTR$(m) + " + qt$(",4"))
DSTR_set_var "n%", "9": DSTR_set_var "s$", "C4294901760 L6 E2": DSTR_set_var "m", "-5"
ok = DSTR_compile%(DSTR_RGB, "", 30, 10, &HFFFFFFFF~&, 4, 0)
render a
TN = 9: TS = "C4294901760 L6 E2": TM = -5
ref b, "BM30,10 C" + STR$(&HFFFFFFFF~&) + " R=" + VARPTR$(TN) + "D3X" + VARPTR$(TS) + "M=" + VARPTR$(TM) + ",4"
check "= and X variables, M= with a negative x (absolute): QB64's pixels", STR$(ok) + STR$(diff&(a, b)) + STR$(lit&(a) > 10), STR$(TRUE) + STR$(0) + STR$(TRUE)
ok = DSTR_parse%("R10")
ok = DSTR_compile%(DSTR_RGB, "", 5, -3, &HFFFFFFFF~&, 8, 270)
render a
CLS_img b: _DEST b: PSET (5, -3), 0: DRAW "C" + STR$(&HFFFFFFFF~&) + "S8TA270R10": _DEST _CONSOLE
check "the start: a negative y stays absolute, scale 8, angle 270", STR$(diff&(a, b)) + STR$(lit&(a)), STR$(0) + STR$(18)

' --- random strings: refused exactly when QB64 refuses them, else its pixels ---
RANDOMIZE 7
FOR i = 1 TO 6000
    t = fuzz$
    CLS_img b: _DEST b
    QBERR = 0
    DRAW "BM32,32C" + STR$(&HFFFFFFFF~&) + "S4TA0"
    DRAW t
    _DEST _CONSOLE
    ok = DSTR_parse%(t)
    IF ok THEN ok = DSTR_compile%(DSTR_RGB, "", 32, 32, &HFFFFFFFF~&, 4, 0)
    IF (QBERR <> 0) = (ok <> 0) THEN
        bad = bad + 1
        IF bad <= 5 THEN PRINT "  disagree: [" + t + "] QB64 error"; QBERR; " checker"; ok; " "; DSTR_ERR
    ELSE
        agree = agree + 1
        IF ok THEN
            both = both + 1
            render a
            IF diff&(a, b) THEN n = n + 1: IF n <= 5 THEN PRINT "  pixels differ: [" + t + "]"
        END IF
    END IF
    tries = tries + 1
NEXT i
check "random strings: the checker agrees with QB64 (" + _TRIM$(STR$(both)) + " drawn)", STR$(bad) + STR$(n), STR$(0) + STR$(0)

PRINT PASSES; "passed,"; FAILS; "failed"
IF FAILS THEN SYSTEM 1
SYSTEM 0
oops:
IF ERR = 5 THEN QBERR = 5: RESUME NEXT
PRINT "ERROR"; ERR; "line"; _ERRORLINE; _INCLERRORFILE$; _INCLERRORLINE
SYSTEM 1

SUB check (what AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN PASSES = PASSES + 1: PRINT "ok   "; what: EXIT SUB
    FAILS = FAILS + 1: PRINT "FAIL "; what; ": got ["; got; "] want ["; want; "]"
END SUB

FUNCTION qt$ (s AS STRING)
    qt$ = CHR$(34) + s + CHR$(34)
END FUNCTION

SUB CLS_img (img AS LONG)
    DIM d AS LONG
    d = _DEST: _DEST img: CLS , _RGBA32(0, 0, 0, 0): _DEST d
END SUB

' QB64's DRAW of s on a clear img
SUB ref (img AS LONG, s AS STRING)
    CLS_img img
    _DEST img: DRAW s: _DEST _CONSOLE
END SUB

' DSTR_OUT drawn on a clear img: its marks swapped for VARPTR$ of the slots' variables
SUB render (img AS LONG)
    DIM o AS STRING, p AS LONG, k AS INTEGER, sl AS INTEGER
    o = DSTR_OUT
    p = 1
    DO WHILE p <= LEN(o)
        k = ASC(o, p)
        IF k = 1 _ORELSE k = 2 THEN
            sl = ASC(o, p + 1)
            IF k = 1 THEN o = LEFT$(o, p - 1) + nslot$(sl) + MID$(o, p + 2): p = p + 3 ELSE o = LEFT$(o, p - 1) + sslot$(sl) + MID$(o, p + 2): p = p + 3
        ELSE
            p = p + 1
        END IF
    LOOP
    CLS_img img
    _DEST img: DRAW o: _DEST _CONSOLE
END SUB

FUNCTION nslot$ (i AS INTEGER)
    DIM v AS DOUBLE
    v = DSTR_NUM(i)
    SELECT CASE i
        CASE 1: N1 = v: nslot$ = VARPTR$(N1)
        CASE 2: N2 = v: nslot$ = VARPTR$(N2)
        CASE 3: N3 = v: nslot$ = VARPTR$(N3)
        CASE 4: N4 = v: nslot$ = VARPTR$(N4)
        CASE 5: N5 = v: nslot$ = VARPTR$(N5)
        CASE 6: N6 = v: nslot$ = VARPTR$(N6)
        CASE 7: N7 = v: nslot$ = VARPTR$(N7)
        CASE 8: N8 = v: nslot$ = VARPTR$(N8)
        CASE 9: N9 = v: nslot$ = VARPTR$(N9)
        CASE 10: N10 = v: nslot$ = VARPTR$(N10)
        CASE 11: N11 = v: nslot$ = VARPTR$(N11)
        CASE 12: N12 = v: nslot$ = VARPTR$(N12)
    END SELECT
END FUNCTION

FUNCTION sslot$ (i AS INTEGER)
    SELECT CASE i
        CASE 1: S1 = DSTR_STR(1): sslot$ = VARPTR$(S1)
        CASE 2: S2 = DSTR_STR(2): sslot$ = VARPTR$(S2)
    END SELECT
END FUNCTION

FUNCTION diff& (x AS LONG, y AS LONG)
    DIM m1 AS _MEM, m2 AS _MEM, i AS LONG, n AS LONG
    m1 = _MEMIMAGE(x): m2 = _MEMIMAGE(y)
    FOR i = 0 TO W * H - 1
        IF _MEMGET(m1, m1.OFFSET + i * 4, _UNSIGNED LONG) <> _MEMGET(m2, m2.OFFSET + i * 4, _UNSIGNED LONG) THEN n = n + 1
    NEXT i
    _MEMFREE m1: _MEMFREE m2
    diff& = n
END FUNCTION

FUNCTION lit& (x AS LONG)
    DIM m1 AS _MEM, i AS LONG, n AS LONG
    m1 = _MEMIMAGE(x)
    FOR i = 0 TO W * H - 1
        IF _MEMGET(m1, m1.OFFSET + i * 4, _UNSIGNED LONG) THEN n = n + 1
    NEXT i
    _MEMFREE m1
    lit& = n
END FUNCTION

' a random string of DRAW's characters, numbers of 1 - 2 digits
FUNCTION fuzz$ ()
    DIM s AS STRING, n AS INTEGER, j AS INTEGER, r AS INTEGER, al AS STRING
    al = "UDLREFGHMBNCPSATXudlrmc,.+-; ="
    n = INT(RND * 9) + 1
    FOR j = 1 TO n
        r = INT(RND * 10)
        IF r < 4 THEN
            s = s + _TRIM$(STR$(INT(RND * 40)))
        ELSE
            s = s + MID$(al, INT(RND * LEN(al)) + 1, 1)
        END IF
    NEXT j
    fuzz$ = s
END FUNCTION

'$INCLUDE:'../../TOOLS/DRAW-STR.BM'
