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
'$INCLUDE:'../../TOOLS/STR-LANG.BI'
'$INCLUDE:'../../TOOLS/DRAW-STR.BI'
' the slots' variables (DRAW-STR-RUN has the same) and the test's own
DIM SHARED N1 AS DOUBLE, N2 AS DOUBLE, N3 AS DOUBLE, N4 AS DOUBLE, N5 AS DOUBLE, N6 AS DOUBLE, N7 AS DOUBLE, N8 AS DOUBLE
DIM SHARED N9 AS DOUBLE, N10 AS DOUBLE, N11 AS DOUBLE, N12 AS DOUBLE, S1 AS STRING, S2 AS STRING
DIM SHARED TN AS DOUBLE, TM AS DOUBLE, TS AS STRING
DIM SHARED QBPROG AS STRING, QBSEEN AS STRING, QBN AS INTEGER ' Copy as QB64: every case's code in one program (draw-str-qb64.sh builds it)

DIM a AS LONG, b AS LONG, i AS LONG, t AS STRING, ok AS INTEGER, bad AS LONG, agree AS LONG, n AS LONG, pal AS STRING, tries AS LONG, both AS LONG
DIM px AS SINGLE, py AS SINGLE, pens AS LONG, pensChecked AS LONG, k AS LONG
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
check "... a line with no + between the parts: joined anyway", STR$(DSTR_parse%(qt$("R1") + CHR$(10) + qt$("D1"))) + " " + DSTR_S, STR$(TRUE) + " R1D1"
ok = DSTR_parse%("N15 ND15 X + VARPTR$(TEST$)")
check "VARPTR$ typed into a plain string: the text is DRAW's, the + is not", STR$(ok) + " " + qt$(DSTR_S) + STR$(DSTR_VN) + STR$(DSTR_VKIND(1)), STR$(TRUE) + " " + qt$("N15 ND15 X" + CHR$(1) + CHR$(1)) + STR$(1) + STR$(DSTR_K_STR)
ok = DSTR_parse%("R=VARPTR$(n) D5 'c" + CHR$(10) + "U1")
check "... no + at all, then more text and a comment", STR$(ok) + " " + qt$(DSTR_S) + STR$(DSTR_VKIND(1)), STR$(TRUE) + " " + qt$("R=" + CHR$(1) + CHR$(1) + "D5 U1") + STR$(DSTR_K_NUM)
check "... a + at the end is still a mistake", STR$(DSTR_parse%("R10 + VARPTR$(n) +")), STR$(FALSE)
ok = DSTR_parse%(qt$("R10") + " + " + CHR$(34) + "D5")
check "no closing quote: where", STR$(ok) + STR$(DSTR_ERR_AT), STR$(FALSE) + STR$(9)
ok = DSTR_parse%(qt$("R") + " + VARPTR$(n)")
check "VARPTR$ not after = or X", STR$(ok) + " " + DSTR_ERR, STR$(FALSE) + " write =VARPTR$(n) for a number, X then VARPTR$ for a string (F8: put the =)"
' P with two variables (Rick 2026-12-22): QB64's draw_num reads a variable only after an =,
' each number its own - P=VARPTR$(F),VARPTR$(B) is refused (QB64 raises an error), ,= fixes it
ok = DSTR_parse%("P=VARPTR$(FILL),VARPTR$(BORDER)")
check "P=VARPTR$(F),VARPTR$(B): refused, the 2nd VARPTR$ marked, ,= named", STR$(ok) + STR$(DSTR_FIX) + STR$(DSTR_ERR_AT) + " " + LEFT$(DSTR_ERR, 35), STR$(FALSE) + STR$(17) + STR$(17) + " write ,=VARPTR$(BORDER): each numbe"
check "... DSTR_vp_fix$ writes the =", DSTR_vp_fix$("P=VARPTR$(FILL),VARPTR$(BORDER)", DSTR_FIX), "P=VARPTR$(FILL),=VARPTR$(BORDER)"
ok = DSTR_parse%("P=VARPTR$(FILL),=VARPTR$(BORDER)") ' (its own statement: QB64 evaluates arguments in no set order)
check "... which parses", STR$(ok) + STR$(DSTR_FIX), STR$(TRUE) + STR$(0)
t = qt$("P=") + " + VARPTR$(F) + " + qt$(",") + " + VARPTR$(B)"
ok = DSTR_parse%(t)
check "the program's form with no 2nd =: refused, fixed inside the string before the +", STR$(ok) + " " + DSTR_vp_fix$(t, DSTR_FIX), STR$(FALSE) + " " + qt$("P=") + " + VARPTR$(F) + " + qt$(",=") + " + VARPTR$(B)"
check "C VARPTR$(k): the = before it", DSTR_vp_fix$("C VARPTR$(k)", 3), "C =VARPTR$(k)"
check "no VARPTR$ there: no fix", DSTR_vp_fix$("C VARPTR$(k)", 2), ""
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

' --- a number given to X: the message says what X wants ---
ok = DSTR_parse%("R40 X + VARPTR$(TEST)")
DSTR_set_var "TEST", "10"
ok = DSTR_compile%(DSTR_RGB, "", 0, 0, 15, 4, 0)
check "X VARPTR$(TEST) with TEST = 10: refused, the X marked, a number named", STR$(ok) + STR$(DSTR_ERR_AT) + " " + DSTR_ERR, STR$(FALSE) + STR$(5) + " TEST is 10, a number: X runs a string of DRAW commands (a number goes after =, as in R=VARPTR$(TEST))"

' --- steps (the step-through): DSTR_FLAT's first h steps draw what QB64 draws of them ---
ok = DSTR_parse%("C2 R10 BU5 A2 X + VARPTR$(S$) L1")
DSTR_set_var "S$", "D2 NL3"
ok = DSTR_compile%(DSTR_PALETTE, pal, 10, 30, 1, 4, 0)
t = ""
FOR i = 1 TO DSTR_STEPS: t = t + " " + DSTR_STEP_TXT(i) + ":" + _TRIM$(STR$(DSTR_STEP_DEPTH(i))): NEXT i
check "steps: each command, a prefix with its move, the X then its substring one deeper", STR$(ok) + t, STR$(TRUE) + " C2:0 R10:0 BU5:0 A2:0 XS$:0 D2:1 NL3:1 L1:0"
check "... the pen's state: the colour after C2 (as drawn), the angle after A2", STR$(DSTR_STEP_C(1)) + STR$(DSTR_STEP_TA(4)) + STR$(DSTR_STEP_TA(1)) + " " + DSTR_STEP_SUB(6), STR$(&HFF00FF00~&) + STR$(180) + STR$(0) + " S$"
check "... places in the source: BU5, the substring's at its X", STR$(DSTR_STEP_A(3)) + STR$(DSTR_STEP_B(3)) + STR$(DSTR_STEP_A(6)), STR$(8) + STR$(10) + STR$(15)
render a
render_s b, DSTR_FLAT
check "the flat string (X put inline) draws the same pixels", STR$(diff&(a, b)) + STR$(lit&(a) > 10), STR$(0) + STR$(TRUE)
render_s a, LEFT$(DSTR_FLAT, DSTR_STEP_FLAT(6))
ref b, "BM10,30 C" + STR$(&HFF00FF00~&) + " S4 TA0 R10 BU5 A2 D2"
check "the first 6 steps: QB64's pixels of that much", STR$(diff&(a, b)) + STR$(lit&(a) > 5), STR$(0) + STR$(TRUE)
_DEST a: check "... and the pen where QB64 left it (POINT 2 / 3)", STR$(POINT(2)) + STR$(POINT(3)), STR$(20) + STR$(23): _DEST _CONSOLE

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
            ' the pen the checker worked out (DSTR_pen_*) = QB64's, at the end and after a step
            _DEST a: px = POINT(2): py = POINT(3): _DEST _CONSOLE
            IF far%(px, DSTR_PX) _ORELSE far%(py, DSTR_PY) THEN pens = pens + 1: IF pens <= 5 THEN PRINT "  pen differs: [" + t + "] QB64"; px; py; " checker"; DSTR_PX; DSTR_PY
            IF DSTR_STEPS > 0 THEN
                k = INT(RND * DSTR_STEPS) + 1
                render_s a, LEFT$(DSTR_FLAT, DSTR_STEP_FLAT(k))
                _DEST a: px = POINT(2): py = POINT(3): _DEST _CONSOLE
                IF far%(px, DSTR_STEP_PX(k)) _ORELSE far%(py, DSTR_STEP_PY(k)) THEN pens = pens + 1: IF pens <= 5 THEN PRINT "  step pen differs: [" + t + "] step"; k; " QB64"; px; py; " checker"; DSTR_STEP_PX(k); DSTR_STEP_PY(k)
                pensChecked = pensChecked + 1
            END IF
        END IF
    END IF
    tries = tries + 1
NEXT i
check "random strings: the checker agrees with QB64 (" + _TRIM$(STR$(both)) + " drawn)", STR$(bad) + STR$(n), STR$(0) + STR$(0)
check "... and its pen is QB64's, at the end and after a random step (" + _TRIM$(STR$(pensChecked)) + " steps)", STR$(pens), STR$(0)
' (T1) commands as people write them - B / N prefixes, TA, S, A, P, M both ways, C - and
' bytes no one should type (tabs, CR / LF, 128-255, the checker's own marks 1 / 2): the
' same answer as QB64, the same pixels, the pen after EVERY step
RANDOMIZE 11
check "grammar fuzz: 4000 command strings = QB64 (refusals, pixels, every step's pen)", fuzzcmp$(2, 4000, a, b), "ok"
check "byte fuzz: 4000 strings with tabs, CR / LF, high bytes, CHR$(1) / CHR$(2) = QB64", fuzzcmp$(3, 4000, a, b), "ok"
' edge cases
ok = DSTR_parse%(""): n = 0: IF ok THEN n = DSTR_compile%(DSTR_RGB, "", 32, 32, &HFFFFFFFF~&, 4, 0)
check "empty: taken, nothing drawn, no steps", STR$(ok) + STR$(n) + STR$(DSTR_STEPS) + " " + DSTR_ERR, STR$(TRUE) + STR$(TRUE) + STR$(0) + " "
t = "BM0,0 "
FOR i = 1 TO 5000: t = t + _IIF(i MOD 2, "R1", "D1"): NEXT i
t = qbcmp$(t, a, b) ' (then DSTR_ holds its steps: a QB64 call's arguments are not read in order)
check "5000 steps (past DSTR_STEP_MAX): = QB64, the steps stop at the most", t + STR$(DSTR_STEPS), "ok" + STR$(_MIN(5001, DSTR_STEP_MAX))
check "a 400-digit number: as QB64 takes it", qbcmp$("R" + STRING$(400, "1"), a, b), "ok"
check "a decimal number (R1.5): as QB64", qbcmp$("R1.5D2", a, b), "ok"
check "UTF-8 in a string (an e acute): as QB64", qbcmp$("R5" + CHR$(195) + CHR$(169) + "D5", a, b), "ok"
check "CR LF between commands: the lines of one string (what DRAW draws = QB64 without them)", qbcmp$("R5" + CHR$(13) + CHR$(10) + "D5", a, b), "ok"

' --- each step's stroke: from / to / kind (S3: a click on a stroke finds its command) ---
ok = DSTR_parse%("R10 BD5 NL4 TA90 R3 S8 U2 M+2,1 P1,1 M50,60")
ok = DSTR_compile%(DSTR_RGB, "", 10, 20, &HFFFFFFFF~&, 4, 0)
t = ""
FOR i = 1 TO DSTR_STEPS
    t = t + " " + DSTR_STEP_TXT(i) + ":" + _TRIM$(STR$(DSTR_STEP_K(i))) + "@" + _TRIM$(STR$(CINT(DSTR_STEP_X0(i)))) + "," + _TRIM$(STR$(CINT(DSTR_STEP_Y0(i)))) + "-" + _TRIM$(STR$(CINT(DSTR_STEP_X1(i)))) + "," + _TRIM$(STR$(CINT(DSTR_STEP_Y1(i))))
NEXT i
check "strokes: a line, a B move, an N line (the pen back), TA turns R up, S doubles, M+2,1 turned (+2 along R = up, +1 along D = left) and scaled, P at the pen, M absolute", STR$(ok) + t, _
    STR$(TRUE) + " R10:1@10,20-20,20 BD5:2@20,20-20,25 NL4:1@20,25-16,25 TA90:0@20,25-20,25 R3:1@20,25-20,22 S8:0@20,22-20,22 U2:1@20,22-16,22 M+2,1:1@16,22-18,18 P1,1:3@18,18-18,18 M50,60:1@18,18-50,60"

' --- recording (S4b): a mouse stroke as DRAW commands ---
check "rec: a run of one letter merged", rec$("0,0 1,0 2,0 3,0", 0), "R3"
check "rec: a corner each way", rec$("0,0 3,0 3,2 0,2 0,-1", 0), "R3 D2 L3 U3"
check "rec: the diagonals", rec$("0,0 2,-2 4,0 2,2 0,0", 0), "E2 F2 G2 H2"
check "rec: off the 8 directions an M", rec$("0,0 5,2 0,0", 0), "M+5,2 M-5,-2"
check "rec: a pixel staircase is one M", rec$("0,0 1,0 2,1 3,1 4,2", 0), "M+4,2"
check "rec: Shift snaps each part to the nearest of the 8", rec$("0,0 10,1 17,6 17,30", -1), "R10 F6 D24"
check "rec: one point is a dot", rec$("5,5", 0), "R0"
check "rec lead: a B move from the pen", DSTR_rec_lead$(10, 20, 0, 4, 13, 18), "BM+3,-2 "
check "rec lead: turned and scaled -> back to TA0 S4 first", DSTR_rec_lead$(10, 20, 90, 8, 7, 20), "TA0 S4 BM-3,0 "
check "rec lead: at the pen, nothing", qt$(DSTR_rec_lead$(10, 20, 360, 4, 10, 20)), qt$("")
' random strokes drawn by QB64's DRAW after a turned, scaled string: the pen ends at the last point
bad = 0
FOR i = 1 TO 300
    n = INT(RND * 12) + 1
    REDIM rx(1 TO n) AS LONG, ry(1 TO n) AS LONG
    rx(1) = INT(RND * 40) + 10: ry(1) = INT(RND * 40) + 10
    FOR k = 2 TO n
        rx(k) = _MAX(0, _MIN(W - 1, rx(k - 1) + INT(RND * 15) - 7)): ry(k) = _MAX(0, _MIN(H - 1, ry(k - 1) + INT(RND * 15) - 7))
        IF rx(k) = rx(k - 1) _ANDALSO ry(k) = ry(k - 1) THEN rx(k) = rx(k) + 1
    NEXT k
    _DEST a: CLS: PSET (20, 20): DRAW "TA30 S6 R5": px = POINT(2): py = POINT(3)
    t = "TA30 S6 R5 " + DSTR_rec_lead$(CDBL(px), CDBL(py), 30, 6, rx(1), ry(1)) + DSTR_rec_encode$(n, rx(), ry(), 0)
    CLS: PSET (20, 20): DRAW t
    IF CINT(POINT(2)) <> rx(n) _ORELSE CINT(POINT(3)) <> ry(n) THEN bad = bad + 1: IF bad < 4 THEN PRINT "  "; t; " ->"; POINT(2); POINT(3); "want"; rx(n); ry(n)
    _DEST _CONSOLE
    IF INSTR(DSTR_rec_encode$(n, rx(), ry(), -1), "M") THEN bad = bad + 1: PRINT "  snapped has an M: "; DSTR_rec_encode$(n, rx(), ry(), -1)
NEXT i
check "rec: 300 random strokes after TA30 S6 - QB64's pen ends on the last point; snapped: letters only", STR$(bad), STR$(0)

' --- Copy as QB64 (S5a): the layer as QB64 statements; draw-str-qb64.sh compiles them all
' and checks each draws the pixels the layer has ---
pal = MKL$(&HFF000000~&) + MKL$(&HFFFF0000~&) + MKL$(&HFF00FF00~&)
t = qbcase$("A", qt$("R=") + " + VARPTR$(len1%) + " + qt$(" D10 X") + " + VARPTR$(part1$)", "len1%=12|part1$=C4294901760 L6 E2", DSTR_RGB, "", 10, 10, &HFFFFFFFF~&, 4, 0)
check "copy: RGB keeps the user's variables (DIM'd, their values) and expression", t, _
    "' DRAW STRING layer " + qt$("A") + " - made with DRAW TEST|' on a 32-bit screen, e.g. SCREEN _NEWIMAGE(640, 480, 32)|DIM len1%: len1% = 12|DIM part1$: part1$ = " + qt$("C4294901760 L6 E2") + "|" + _
    "DRAW " + qt$("BM10,10 C4294967295 S4 TA0") + " ' where it starts: the pen, its colour, scale and angle|DRAW " + qt$("R=") + " + VARPTR$(len1%) + " + qt$(" D10 X") + " + VARPTR$(part1$)|"
t = qbcase$("P2", "C4294901760 R10 D10 L10 U10 BF5 P=VARPTR$(fc~&),=VARPTR$(bc~&)", "fc~&=4278255360|bc~&=4294901760", DSTR_RGB, "", 30, 30, &HFFFFFFFF~&, 4, 0)
check "copy: P=VARPTR$(fill),=VARPTR$(border) -> each its own = in the program", STR$(INSTR(t, qt$(",=") + " + VARPTR$(bc~&)") > 0) + STR$(INSTR(t, "NOT COMPILED")), STR$(TRUE) + STR$(0)
t = qbcase$("B", "C1 R10 D10 L10 U10 BF5 P2,1 TA30 C2 U20", "", DSTR_PALETTE, pal, 20, 20, 1, 4, 0)
check "copy: palette colours -> baked, the colours 32-bit", t, "' DRAW STRING layer " + qt$("B") + " - made with DRAW TEST|' on a 32-bit screen, e.g. SCREEN _NEWIMAGE(640, 480, 32)|DRAW " + _
    qt$("BM20,20 C4294901760 S4 TA0 C4294901760 R10 D10 L10 U10 BF5 P4278255360,4294901760 TA30 C4278255360 U20") + "|"
t = qbcase$("C", "R=VARPTR$(sz) D5 X VARPTR$(pc$)", "sz=7.5|pc$=E3", DSTR_PALETTE, pal, 5, 40, 2, 4, 0)
check "copy: palette with no colour in it keeps its own form; no suffix -> AS SINGLE", t, "' DRAW STRING layer " + qt$("C") + " - made with DRAW TEST|' on a 32-bit screen, e.g. SCREEN _NEWIMAGE(640, 480, 32)|DIM sz AS SINGLE: sz = 7.5|DIM pc$: pc$ = " + qt$("E3") + "|" + _
    "DRAW " + qt$("BM5,40 C4278255360 S4 TA0") + " ' where it starts: the pen, its colour, scale and angle|DRAW " + qt$("R=") + " + VARPTR$(sz) + " + qt$("D5 X") + " + VARPTR$(pc$)|"
t = qbcase$("D", "C1 M=VARPTR$(mx),20 R5 X VARPTR$(q$)", "mx=-5|q$=D3 NR4", DSTR_PALETTE, pal, 10, 10, 2, 4, 0)
check "copy: baked, a negative absolute M x stays a variable, the substring in place", t, "' DRAW STRING layer " + qt$("D") + " - made with DRAW TEST|' on a 32-bit screen, e.g. SCREEN _NEWIMAGE(640, 480, 32)|' (its variables' values written in: mx = -5, q$ = " + qt$("D3 NR4") + ")|" + _
    "DIM DSTR_N5 AS DOUBLE: DSTR_N5 = -5|DRAW " + qt$("BM10,10 C4278255360 S4 TA0 C4294901760 M=") + " + VARPTR$(DSTR_N5) + " + qt$(",20 R5  D3 NR4 ") + "|"
t = qbcase$("E", "R=VARPTR$(k%) U=VARPTR$(len1%)", "k%=2.5|len1%=3", DSTR_RGB, "", 30, 30, &HFF00FF00~&, 8, 90)
check "copy: a value its type can't hold (k% = 2.5) -> baked; len1% DIM'd before: only set", t, "' DRAW STRING layer " + qt$("E") + " - made with DRAW TEST|' on a 32-bit screen, e.g. SCREEN _NEWIMAGE(640, 480, 32)|' (its variables' values written in: k% = 2.5, len1% = 3)|" + _
    "DRAW " + qt$("BM30,30 C4278255360 S8 TA90 R2.5 U3") + "|"
t = qbcase$("F", "R10 E4 BD3 NG5", "", DSTR_RGB, "", 5, -3, &HFFFFFFFF~&, 8, 270)
check "copy: a negative start y (M's y: a literal is fine)", MID$(t, INSTR(t, "|DRAW ") + 1), "DRAW " + qt$("BM5,-3 C4294967295 S8 TA270") + " ' where it starts: the pen, its colour, scale and angle|DRAW " + qt$("R10 E4 BD3 NG5") + "|"
t = qbcase$("G", "M=VARPTR$(len1%),8 C=VARPTR$(cc#) R6", "len1%=-4|cc#=4294901760", DSTR_RGB, "", 0, 0, &HFFFFFFFF~&, 4, 0)
check "copy: len1% seen again: set, not DIM'd twice", MID$(t, INSTR(t, "|len1%") + 1), "len1% = -4|DIM cc#: cc# = 4294901760|DRAW " + qt$("BM0,0 C4294967295 S4 TA0") + " ' where it starts: the pen, its colour, scale and angle|DRAW " + qt$("M=") + " + VARPTR$(len1%) + " + qt$(",8 C=") + " + VARPTR$(cc#) + " + qt$("R6") + "|"
t = qbcase$("H", "C=VARPTR$(big&) R6", "big&=4294901760", DSTR_RGB, "", 0, 0, &HFFFFFFFF~&, 4, 0)
check "copy: a colour a LONG can't hold (big&) -> baked", MID$(t, INSTR(t, "|DRAW ") + 1), "DRAW " + qt$("BM0,0 C4294967295 S4 TA0 C4294901760 R6") + "|"
' --- Import .bas (S5c): the DRAW statements of a program ---
t = "SCREEN 12" + CHR$(10) + "CONST SIZE = 20" + CHR$(10) + "box$ = " + qt$("R") + " + LTRIM$(STR$(SIZE)) + " + qt$(" D10") + CHR$(13) + CHR$(10)
t = t + "n% = 7" + CHR$(10) + "PSET (100, 50), 4: DRAW " + qt$("C4 ") + " + box$   ' a comment: DRAW " + qt$("U5") + CHR$(10)
t = t + "DRAW " + qt$("R=") + " + VARPTR$(n%) + " + qt$(" E3") + CHR$(10) + "REM DRAW " + qt$("nothing") + CHR$(10)
t = t + "10 DRAW " + qt$("BM200,100 U") + " + _" + CHR$(10) + "   " + qt$("5") + CHR$(10) + "DRAW mystery$" + CHR$(10) + "PRESET (5, 6)" + CHR$(10) + "DRAW " + qt$("L3") + CHR$(10)
n = DSTR_scan_bas%(t)
check "import: 4 DRAWs found, 1 left out (why)", STR$(n) + STR$(DSTR_IMP_SKIPPED) + " " + DSTR_IMP_WHY, STR$(4) + STR$(1) + " line 10: mystery$ is not known (no plain value before)"
check "import: a known string, LTRIM$(STR$(CONST)), the PSET before it", DSTR_IMP_SRC(1) + STR$(DSTR_IMP_HASXY(1)) + STR$(DSTR_IMP_X(1)) + STR$(DSTR_IMP_Y(1)) + STR$(DSTR_IMP_LN(1)), "C4 R20 D10" + STR$(TRUE) + STR$(100) + STR$(50) + STR$(5)
check "import: VARPTR$ kept, its value from n% = 7", DSTR_IMP_SRC(2) + " | " + DSTR_IMP_VARS(2) + STR$(DSTR_IMP_HASXY(2)), qt$("R=") + " + VARPTR$(n%) + " + qt$(" E3") + " | n%=7" + CHR$(10) + STR$(FALSE)
check "import: a line number, a line that goes on ( _); PRESET; SCREEN 12's size", DSTR_IMP_SRC(3) + STR$(DSTR_IMP_LN(3)) + " " + DSTR_IMP_SRC(4) + STR$(DSTR_IMP_X(4)) + STR$(DSTR_IMP_Y(4)) + STR$(DSTR_IMP_SW) + STR$(DSTR_IMP_SH) + STR$(DSTR_IMP_RGB), "BM200,100 U5" + STR$(8) + " L3" + STR$(5) + STR$(6) + STR$(640) + STR$(480) + STR$(FALSE)
t = DSTR_imp_join$
check "import as one: joined, a PSET between becomes BM x,y", t, qt$("C4 R20 D10 R=") + " + VARPTR$(n%) + " + qt$(" E3 BM200,100 U5 BM5,6  L3")
check "... and it parses", STR$(DSTR_parse%(t)) + STR$(DSTR_VN), STR$(TRUE) + STR$(1)
n = DSTR_scan_bas%("img& = _NEWIMAGE(320, 240, 32): SCREEN img&" + CHR$(10) + "c~& = &HFFFF0000" + CHR$(10) + "DRAW " + qt$("C4294901760 R5"))
check "import: _NEWIMAGE(..., 32) -> its size and 32-bit colours", STR$(n) + STR$(DSTR_IMP_SW) + STR$(DSTR_IMP_SH) + STR$(DSTR_IMP_RGB), STR$(1) + STR$(320) + STR$(240) + STR$(TRUE)
n = DSTR_scan_bas%("DRAW " + qt$("R") + " + STR$(k)" + CHR$(10) + "k = 3" + CHR$(10) + "DRAW " + qt$("U") + " + STR$(k) + CHR$(" + "32) + " + qt$("L2"))
check "import: a number not yet known; then known (STR$ = leading space), CHR$", STR$(n) + STR$(DSTR_IMP_SKIPPED) + " " + DSTR_IMP_SRC(1), STR$(1) + STR$(1) + " U 3 L2"

' --- a linked file (EX3): DSTR_link_pick% ---
t = "' a house" + CHR$(13) + CHR$(10) + "  R10 D10" + CHR$(9) + "L10" + CHR$(10) + CHR$(10) + "U10   " + CHR$(10) + "' the end"
check "link .txt: lines joined, ' notes, CR / tabs", STR$(DSTR_link_pick%(t, FALSE, "")) + " [" + DSTR_LINK_SRC + "]", STR$(TRUE) + " [R10 D10 L10 U10]"
check "link .txt: only notes", STR$(DSTR_link_pick%("' nothing" + CHR$(10), FALSE, "")) + " " + DSTR_ERR, STR$(FALSE) + " the file has no DRAW commands"
t = "SCREEN 12" + CHR$(10) + "CONST ROOF$ = " + qt$("E10 F10") + CHR$(10) + "house$ = " + qt$("R20 D20 L20 U20") + CHR$(10) + "DRAW " + qt$("C4 R5") + CHR$(10)
t = t + "DRAW mystery$" + CHR$(10) + "n% = 3: DRAW house$" + CHR$(10) + "DRAW " + qt$("U=") + " + VARPTR$(n%)" + CHR$(10)
check "link .bas: blank = the first DRAW", STR$(DSTR_link_pick%(t, TRUE, "")) + " [" + DSTR_LINK_SRC + "]", STR$(TRUE) + " [C4 R5]"
check "link .bas: 3 = the third DRAW (the one left out counted)", STR$(DSTR_link_pick%(t, TRUE, "3")) + " [" + DSTR_LINK_SRC + "]", STR$(TRUE) + " [R20 D20 L20 U20]"
check "link .bas: 2 cannot be read", STR$(DSTR_link_pick%(t, TRUE, "2")) + " " + DSTR_ERR, STR$(FALSE) + " DRAW 2 of the program uses something DRAW cannot know"
check "link .bas: 9 is past the end", STR$(DSTR_link_pick%(t, TRUE, "9")) + " " + DSTR_ERR, STR$(FALSE) + " the program has 4 DRAW statements"
check "link .bas: by name (DRAW house$; no suffix, any case)", STR$(DSTR_link_pick%(t, TRUE, "House")) + " [" + DSTR_LINK_SRC + "]", STR$(TRUE) + " [R20 D20 L20 U20]"
check "link .bas: a CONST never drawn", STR$(DSTR_link_pick%(t, TRUE, "roof$")) + " [" + DSTR_LINK_SRC + "]", STR$(TRUE) + " [E10 F10]"
check "link .bas: 4 keeps its VARPTR$ and the value", STR$(DSTR_link_pick%(t, TRUE, "4")) + " [" + DSTR_LINK_SRC + "] " + DSTR_LINK_VARS, STR$(TRUE) + " [" + qt$("U=") + " + VARPTR$(n%)] n%=3" + CHR$(10)
check "link .bas: a name it does not have", STR$(DSTR_link_pick%(t, TRUE, "barn")) + " " + DSTR_ERR, STR$(FALSE) + " no DRAW barn in the program"
check "link .bas: no DRAW at all", STR$(DSTR_link_pick%("PRINT 1", TRUE, "")) + " " + DSTR_ERR, STR$(FALSE) + " the program has no DRAW statement"

IF LEN(ENVIRON$("DSTR_QB64_OUT")) THEN
    QBPROG = "$CONSOLE:ONLY" + CHR$(10) + "DIM SHARED qa_img AS LONG, qa_fail AS INTEGER" + CHR$(10) + "qa_img = _NEWIMAGE(64, 64, 32)" + CHR$(10) + "_DEST qa_img" + CHR$(10) + QBPROG
    QBPROG = QBPROG + "IF qa_fail THEN SYSTEM 1" + CHR$(10) + "_DEST _CONSOLE: PRINT " + qt$("all the same pixels") + CHR$(10) + "SYSTEM 0" + CHR$(10)
    QBPROG = QBPROG + "SUB qa_check (n AS INTEGER, want AS _UNSIGNED _INTEGER64)" + CHR$(10) + "    DIM m AS _MEM, i AS LONG, h AS _UNSIGNED _INTEGER64" + CHR$(10) + "    m = _MEMIMAGE(qa_img)" + CHR$(10)
    QBPROG = QBPROG + "    FOR i = 0 TO 64 * 64 - 1: h = (h * 131 + _MEMGET(m, m.OFFSET + i * 4, _UNSIGNED LONG)) MOD 1000000007: NEXT i" + CHR$(10) + "    _MEMFREE m" + CHR$(10)
    QBPROG = QBPROG + "    _DEST _CONSOLE: PRINT " + qt$("case") + "; n; " + qt$(":") + "; h; " + qt$("want") + "; want: _DEST qa_img" + CHR$(10) + "    IF h <> want THEN qa_fail = -1" + CHR$(10) + "END SUB" + CHR$(10)
    OPEN ENVIRON$("DSTR_QB64_OUT") FOR OUTPUT AS #1: PRINT #1, QBPROG;: CLOSE #1
    PRINT "  wrote "; ENVIRON$("DSTR_QB64_OUT")
END IF

' --- the editor's lexer (DSTR_lex -> TOOLS/STR-LANG's SLX_): a group per character
' (0 plain 1 move 2 prefix 3 state 4 paint 5 call 6 number 7 var 8 syntax 9 comment A bad).
' cls$ goes into t first: QB64 may evaluate keys$ / SLX_N before it in one expression.
t = cls$("C4 R10 d5"): check "lex: commands and their numbers", t + " " + keys$, "360166016 C R D"
t = cls$("R 10 20"): check "lex: blanks inside a number are the number's (R 10 20 = R1020)", t + STR$(SLX_N) + " " + SLX_text$(1), "1066066 1 R 10 20"
t = cls$("T A30"): check "lex: T A30 is TA", t + " " + keys$, "30366 TA"
t = cls$("T5"): check "lex: T alone is no command", t + " " + keys$, "AA T ?"
t = cls$("M+5,-3 BU2 NP4,1"): check "lex: M, prefixes, P", t + " " + keys$, "1666660216024666 M B U N P"
t = "DRAW " + qt$("R=") + " + VARPTR$(n%) ' hi"
check "lex: an expression - DRAW, quotes, +, VARPTR$, a comment", cls$(t), "8888081680807777777777709999"
check "... the bytes DRAW gets (a VARPTR$ is 3)", STR$(SLX_BYTES), STR$(5)
check "lex: half typed (no closing quote) still colours", cls$(CHR$(34) + "R10 D5"), "8166016"
check "lex: line breaks are plain", cls$("R1" + CHR$(10) + "U2"), "16016"
' (T1) the lexer on random bytes and random expressions: a group for every character and
' no error (each string then through the checker too: no error trapped)
RANDOMIZE 13
n = 0: k = 0
FOR i = 1 TO 3000
    IF i MOD 3 THEN t = fuzz3$ ELSE t = fuzz2$
    IF i MOD 7 = 0 THEN t = "DRAW " + qt$(t) + " + VARPTR$(n%) + " + qt$(fuzz2$) ' an expression
    pal = cls$(t)
    IF LEN(pal) <> LEN(t) _ORELSE INSTR(pal, "?") THEN n = n + 1: IF n <= 3 THEN PRINT "  lex groups: [" + qprint$(t) + "] -> [" + pal + "]"
    IF i MOD 7 _ANDALSO DSTR_parse%(t) THEN
        IF DSTR_compile%(DSTR_RGB, "", 32, 32, &HFFFFFFFF~&, 4, 0) = 0 _ANDALSO DSTR_ERR_AT > 0 THEN
            k = k + 1 ' (counted: refused strings with a place)
        END IF
    END IF
NEXT i
check "lex fuzz: 3000 strings, a group for each character (" + _TRIM$(STR$(k)) + " refused with a place)", STR$(n), STR$(0)
ok = DSTR_parse%("R10 M5 C2"): ok = DSTR_compile%(DSTR_RGB, "", 0, 0, 15, 4, 0)
DSTR_lex "R10 M5 C2": SLX_set_error DSTR_ERR, DSTR_ERR_AT
check "error underline: the whole token at the place", STR$(SLX_EA) + STR$(SLX_EB), STR$(5) + STR$(6)
check "lex: VARPTR$ typed into a plain string", cls$("X + VARPTR$(T$)"), "5080" + STRING$(11, "7")
DSTR_lex "R20 M+5,-3 TA 30 B"
check "explain: a move", DSTR_explain$(1), "right 20 units (draws; after B it only moves)"
check "explain: a relative M", DSTR_explain$(2), "move +5,-3 from the pen (draws; after B it only moves)"
check "explain: TA", DSTR_explain$(3), "turn to 30 degrees (-360 to 360)"
check "caret just after a token still finds it", STR$(SLX_token_near%(4)) + STR$(SLX_token_at%(4)), STR$(1) + STR$(0)
check "reference card rows", STR$(DSTR_ref_row%("R")) + STR$(DSTR_ref_row%("TA")) + STR$(DSTR_ref_row%("VARPTR$")) + STR$(DSTR_ref_row%("?")), STR$(1) + STR$(10) + STR$(12) + STR$(0)

' --- pixels to DRAW (DSTR_trace$): random pictures traced, then drawn by QB64 = the picture ---
DIM src AS LONG, trPx(0 TO W * H - 1) AS _UNSIGNED LONG, trOk AS LONG, trBad AS STRING, trBytes AS LONG, trPix AS LONG, kind AS INTEGER, ncol AS INTEGER
DIM trCol(0 TO 3) AS _UNSIGNED LONG, x AS LONG, y AS LONG, j AS LONG, trPal AS STRING
src = _NEWIMAGE(W, H, 32)
trCol(0) = &HFFFF0000~&: trCol(1) = &HFF00FF00~&: trCol(2) = &HFF0000FF~&: trCol(3) = &HFFFFFF55~&
RANDOMIZE 7
FOR i = 1 TO 120
    kind = i MOD 5: ncol = 1 + INT(RND * 4)
    CLS_img src: _DEST src
    SELECT CASE kind
        CASE 0 ' sparse dots
            FOR j = 1 TO 150: PSET (INT(RND * W), INT(RND * H)), trCol(INT(RND * ncol)): NEXT j
        CASE 1 ' lines
            FOR j = 1 TO 8: LINE (INT(RND * W), INT(RND * H))-(INT(RND * W), INT(RND * H)), trCol(INT(RND * ncol)): NEXT j
        CASE 2 ' filled boxes and discs
            FOR j = 1 TO 5
                LINE (INT(RND * W), INT(RND * H))-STEP(INT(RND * 20), INT(RND * 20)), trCol(INT(RND * ncol)), BF
                CIRCLE (INT(RND * W), INT(RND * H)), 2 + INT(RND * 10), trCol(INT(RND * ncol))
            NEXT j
        CASE 3 ' noise
            FOR y = 0 TO H - 1: FOR x = 0 TO W - 1
                IF RND < .5 THEN PSET (x, y), trCol(INT(RND * ncol))
            NEXT x, y
        CASE 4 ' a full picture: every pixel lit
            FOR y = 0 TO H - 1: FOR x = 0 TO W - 1: PSET (x, y), trCol((x \ (1 + i MOD 7) + y \ 3) MOD ncol): NEXT x, y
    END SELECT
    _DEST _CONSOLE: _SOURCE src
    FOR y = 0 TO H - 1: FOR x = 0 TO W - 1: trPx(y * W + x) = POINT(x, y): NEXT x, y
    t = DSTR_trace$(W, H, trPx(), "")
    ok = DSTR_parse%(t)
    IF ok THEN ok = DSTR_compile%(DSTR_RGB, "", DSTR_TR_X, DSTR_TR_Y, 4294967295#, 4, 0)
    IF ok THEN ref a, "BM" + _TRIM$(STR$(DSTR_TR_X)) + "," + _TRIM$(STR$(DSTR_TR_Y)) + " S4 TA0 " + t
    IF ok _ANDALSO diff&(a, src) = 0 THEN trOk = trOk + 1 ELSE IF LEN(trBad) = 0 THEN trBad = "picture" + STR$(i) + " kind" + STR$(kind) + ": ok" + STR$(ok) + " " + DSTR_ERR + " diff" + STR$(diff&(a, src)) + " " + LEFT$(t, 60)
    trBytes = trBytes + LEN(t): trPix = trPix + DSTR_TR_PX
NEXT i
check "trace: 120 random pictures (dots, lines, fills, noise, full) drawn back by QB64 = the picture", STR$(trOk) + " " + trBad, STR$(120) + " "
PRINT "       ("; trBytes; "bytes for"; trPix; "pixels:"; INT(trBytes / trPix * 100) / 100; "a pixel)"
' palette numbers: the colours' indices
trPal = MKL$(&HFF000000~&) + MKL$(trCol(2)) + MKL$(trCol(0)) + MKL$(trCol(1)) + MKL$(trCol(3))
CLS_img src: _DEST src: LINE (3, 3)-(20, 3), trCol(0): LINE (3, 5)-(9, 11), trCol(1): CIRCLE (40, 40), 9, trCol(2): PSET (60, 1), trCol(3): _DEST _CONSOLE: _SOURCE src
FOR y = 0 TO H - 1: FOR x = 0 TO W - 1: trPx(y * W + x) = POINT(x, y): NEXT x, y
t = DSTR_trace$(W, H, trPx(), trPal)
check "trace with a palette: C numbers are its indices", STR$(DSTR_TR_RGB) + STR$(DSTR_TR_COLS) + " " + LEFT$(t, 4) + STR$(INSTR(t, "C2") > 0) + STR$(INSTR(t, "C3") > 0) + STR$(INSTR(t, "C1") > 0), STR$(FALSE) + STR$(4) + " C4R0" + STR$(TRUE) + STR$(TRUE) + STR$(TRUE)
ok = DSTR_parse%(t)
IF ok THEN ok = DSTR_compile%(DSTR_PALETTE, trPal, DSTR_TR_X, DSTR_TR_Y, 0, 4, 0)
IF ok THEN render a
check "... drawn through the palette = the picture", STR$(ok) + STR$(diff&(a, src)) + DSTR_ERR, STR$(TRUE) + STR$(0)
FOR j = 0 TO W * H - 1: trPx(j) = 0: NEXT j
FOR j = 3 TO 20: trPx(3 * W + j) = trCol(0): NEXT j
t = DSTR_trace$(W, H, trPx(), "")
check "trace: a line is one run from its end, 32-bit C when there is no palette", t + STR$(DSTR_TR_RGB) + STR$(DSTR_TR_X) + STR$(DSTR_TR_Y), "C" + DSTR_qb_n$(trCol(0)) + "R17" + STR$(TRUE) + STR$(3) + STR$(3)
trPx(30 * W + 30) = trCol(0)
check "... a pixel alone: BM to it, R0", MID$(DSTR_trace$(W, H, trPx(), ""), LEN(t) + 1), "BM+10,+27R0"
trPx(5) = &H80FFFFFF~&: trPx(6) = &H7FFFFFFF~&
t = DSTR_trace$(W, H, trPx(), "")
check "trace: alpha < 128 is empty, more is solid (and counted)", STR$(DSTR_TR_SOFT) + STR$(DSTR_TR_COLS), STR$(1) + STR$(2)
FOR j = 0 TO W * H - 1: trPx(j) = 0: NEXT j
t = DSTR_trace$(W, H, trPx(), "")
check "trace: nothing lit -> empty", "[" + t + "]" + STR$(DSTR_TR_PX), "[]" + STR$(0)

' --- SVG to DRAW (DSTR_svg$) ---
check "svg: a rect (stroke)", svgc$("<rect x='10' y='10' width='40' height='30' stroke='red' fill='none'/>", ""), "10,10 C4294901760R40D30L40U30"
check "svg: a path - relative, H / V, Z", svgc$("<path d='m10 10h20v20h-20z' stroke='#000'/>", ""), "10,10 C4278190080R20D20L20U20"
check "svg: diagonals are letters, other angles M", svgc$("<path d='M0 0L10 10 20 0 30 3' stroke='black'/>", ""), "0,0 C4278190080F10E10M+10,+3"
check "svg: a fill's colour when there is no stroke (default black)", svgc$("<polygon points='5,5 15,5 15,15'/>", ""), "5,5 C4278190080R10D10H10"
check "svg: <g> transform + its stroke inherited, two shapes = one BM", svgc$("<g transform='translate(5,6)' stroke='#00f'><line x1='0' y1='0' x2='10' y2='0'/><line x1='0' y1='4' x2='3' y2='4'/></g>", ""), "5,6 C4278190335R10BM-10,+4R3"
check "svg: viewBox scale", svgc$("<rect x='5' y='5' width='10' height='5' stroke='lime'/>", "viewBox='0 0 32 32'"), "10,10 C4278255360R20D10L20U10"
check "svg: numbers with exponents, flags run together", svgc$("<path d='M1e1,1e1L2e1 10' stroke='red'/><path d='M0 30a5 5 0 00 10 0' stroke='red'/>", "") + "|" + svgc$("<path d='M1e1,1e1L2e1 10' stroke='red'/><path d='M0 30a5 5 0 0 0 10 0' stroke='red'/>", ""), "10,10 C4294901760R10BM-20,+20" + MID$(svgc$("<path d='M0 30a5 5 0 0 0 10 0' stroke='red'/>", ""), 17) + "|" + svgc$("<path d='M1e1,1e1L2e1 10' stroke='red'/><path d='M0 30a5 5 0 0 0 10 0' stroke='red'/>", "")
check "svg: a palette with the colour: its index", svgc$("<rect x='1' y='1' width='3' height='3' stroke='red'/>", "") + "|" + svgp$("<rect x='1' y='1' width='3' height='3' stroke='red'/>", MKL$(&HFF000000~&) + MKL$(&HFFFF0000~&)), "1,1 C4294901760R3D3L3U3|1,1 C1R3D3L3U3"
t = DSTR_svg$("<svg width='64' height='64'><defs><rect x='1' y='1' width='9' height='9'/></defs><text x='3' y='3'>hi <tspan>x</tspan></text><image href='a.png'/><line x1='2' y1='2' x2='9' y2='2' stroke='red'/><g display='none'><rect x='1' y='1' width='9' height='9'/></g></svg>", 0.5, 0, 0, "")
check "svg: <defs> and hidden groups not drawn; <text> / <image> left out and named", t + STR$(DSTR_SVG_N) + STR$(DSTR_SVG_SKIP) + " " + DSTR_SVG_SKIPPED, "C4294901760R7" + STR$(1) + STR$(2) + " <text> <image>"
t = DSTR_svg$("<svg width='640px' height='480px'><rect x='100' y='100' width='200' height='100' stroke='red'/></svg>", 0.5, 64, 48, "")
check "svg: fit into 64 x 48 (640 x 480 at 0.1)", STR$(DSTR_SVG_W) + STR$(DSTR_SVG_H) + STR$(DSTR_SVG_X) + STR$(DSTR_SVG_Y) + " " + t, STR$(64) + STR$(48) + STR$(10) + STR$(10) + " C4294901760R20D10L20U10"
t = DSTR_svg$("<svg width='2in' height='1in'><line x1='0' y1='0' x2='1' y2='0' stroke='red'/></svg>", 0.5, 0, 0, "")
check "svg: units (in = 96 px)", STR$(DSTR_SVG_W) + STR$(DSTR_SVG_H), STR$(192) + STR$(96)
t = DSTR_svg$("<svg width='10' height='10'><rect width='5' height='5' fill='none'/></svg>", 0.5, 0, 0, "")
check "svg: nothing visible -> empty, says why", "[" + t + "] " + DSTR_ERR, "[] nothing it can draw"
t = DSTR_svg$("<html>no</html>", 0.5, 0, 0, "")
check "svg: no <svg>", "[" + t + "] " + DSTR_ERR, "[] no <svg> in it"
' curves drawn by QB64: every lit pixel near the true curve, and the curve covered
check "svg: a circle (r 20) drawn by QB64: on the circle, all round", svgcurve$("<circle cx='32' cy='32' r='20' stroke='red' fill='none'/>", 1), "ok"
check "svg: an ellipse turned 30 degrees", svgcurve$("<ellipse cx='32' cy='32' rx='25' ry='10' transform='rotate(30 32 32)' stroke='red' fill='none'/>", 2), "ok"
check "svg: a cubic", svgcurve$("<path d='M5 50C5 5 60 5 60 50' stroke='red' fill='none'/>", 3), "ok"
check "svg: a quadratic + T (smooth)", svgcurve$("<path d='M4 32Q18 4 32 32T60 32' stroke='red' fill='none'/>", 4), "ok"
check "svg: an arc (sweep 1: over the top)", svgcurve$("<path d='M10 30A20 20 0 0 1 50 30' stroke='red' fill='none'/>", 5), "ok"
check "svg: a rounded rect", svgcurve$("<rect x='8' y='8' width='48' height='40' rx='10' stroke='red' fill='none'/>", 6), "ok"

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

' DSTR_lex src, its groups as one character each (0-9, A = 10)
FUNCTION cls$ (src AS STRING)
    DIM i AS LONG, o AS STRING
    DSTR_lex src
    FOR i = 1 TO LEN(SLX_CLS): o = o + MID$("0123456789A", ASC(SLX_CLS, i) + 1, 1): NEXT i
    cls$ = o
END FUNCTION

' the tokens' help keys in order of their first character
FUNCTION keys$ ()
    DIM p AS LONG, t AS INTEGER, last AS INTEGER, o AS STRING
    FOR p = 1 TO LEN(SLX_SRC)
        t = SLX_token_at%(p)
        IF t <> 0 _ANDALSO t <> last THEN o = o + _IIF(LEN(o), " ", "") + SLX_TK(t)
        IF t <> 0 THEN last = t
    NEXT p
    keys$ = o
END FUNCTION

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
    render_s img, DSTR_OUT
END SUB

SUB render_s (img AS LONG, src AS STRING)
    DIM o AS STRING, p AS LONG, k AS INTEGER, sl AS INTEGER
    o = src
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
        CASE 1: S1 = "": S1 = DSTR_STR(1): sslot$ = VARPTR$(S1) ' (emptied first: DEV/UPSTREAM.md varptr-shorter)
        CASE 2: S2 = "": S2 = DSTR_STR(2): sslot$ = VARPTR$(S2)
    END SELECT
END FUNCTION

' a and b differ by more than POINT's single float keeps (it is a SINGLE)
FUNCTION far% (a AS DOUBLE, b AS DOUBLE)
    far% = (ABS(a - b) > 0.01 + ABS(b) * 0.000001)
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

' Copy as QB64 case: parse src, set vars ("name=value|..."), compile, draw it (the pixels
' the layer has), its code (lines joined with |) - added to QBPROG with that checksum.
FUNCTION qbcase$ (nm AS STRING, src AS STRING, vars AS STRING, mode AS INTEGER, pl AS STRING, x AS DOUBLE, y AS DOUBLE, c AS DOUBLE, s AS DOUBLE, ta AS DOUBLE)
    DIM ok AS INTEGER, p AS LONG, q AS LONG, kv AS STRING, code AS STRING, img AS LONG
    ok = DSTR_parse%(src)
    p = 1
    DO WHILE p <= LEN(vars)
        q = INSTR(p, vars, "|"): IF q = 0 THEN q = LEN(vars) + 1
        kv = MID$(vars, p, q - p): p = q + 1
        DSTR_set_var LEFT$(kv, INSTR(kv, "=") - 1), MID$(kv, INSTR(kv, "=") + 1)
    LOOP
    ok = DSTR_compile%(mode, pl, x, y, c, s, ta)
    IF ok = 0 THEN qbcase$ = "NOT COMPILED: " + DSTR_ERR: EXIT FUNCTION
    img = _NEWIMAGE(64, 64, 32)
    render img
    code = DSTR_qb64$(nm, "DRAW TEST", QBSEEN)
    QBN = QBN + 1
    QBPROG = QBPROG + "CLS , _RGBA32(0, 0, 0, 0)" + CHR$(10) + code + "qa_check" + STR$(QBN) + "," + STR$(qsum~&&(img)) + CHR$(10)
    _FREEIMAGE img
    DO
        p = INSTR(code, CHR$(10)): IF p = 0 THEN EXIT DO
        code = LEFT$(code, p - 1) + "|" + MID$(code, p + 1)
    LOOP
    qbcase$ = code
END FUNCTION

FUNCTION qsum~&& (img AS LONG)
    DIM m AS _MEM, i AS LONG, hs AS _UNSIGNED _INTEGER64
    m = _MEMIMAGE(img)
    FOR i = 0 TO 64 * 64 - 1: hs = (hs * 131 + _MEMGET(m, m.OFFSET + i * 4, _UNSIGNED LONG)) MOD 1000000007: NEXT i
    _MEMFREE m
    qsum~&& = hs
END FUNCTION

' DSTR_rec_encode$ of points written "x,y x,y ..."
FUNCTION rec$ (pts AS STRING, snap AS INTEGER)
    DIM n AS LONG, p AS LONG, q AS LONG, wd AS STRING, s AS STRING
    s = _TRIM$(pts) + " "
    REDIM xs(1 TO 64) AS LONG, ys(1 TO 64) AS LONG
    p = 1
    DO
        q = INSTR(p, s, " ")
        IF q = 0 THEN EXIT DO
        wd = MID$(s, p, q - p): p = q + 1
        IF LEN(wd) THEN n = n + 1: xs(n) = VAL(wd): ys(n) = VAL(MID$(wd, INSTR(wd, ",") + 1))
    LOOP
    rec$ = DSTR_rec_encode$(n, xs(), ys(), snap)
END FUNCTION

' a random string of DRAW's characters, numbers of 1 - 2 digits
''
' Run cnt strings from generator gen (2 = commands, 3 = bytes) through QB64 and the
' checker: "ok", or the first few differences.
FUNCTION fuzzcmp$ (gen AS INTEGER, cnt AS LONG, a AS LONG, b AS LONG)
    DIM i AS LONG, t AS STRING, r AS STRING, o AS STRING, nb AS LONG
    FOR i = 1 TO cnt
        IF gen = 2 THEN t = fuzz2$ ELSE t = fuzz3$
        r = qbcmp$(t, a, b)
        IF r <> "ok" THEN
            nb = nb + 1
            IF nb <= 3 THEN o = o + " [" + qprint$(t) + "]: " + r
        END IF
    NEXT i
    IF nb THEN fuzzcmp$ = _TRIM$(STR$(nb)) + " differ:" + o ELSE fuzzcmp$ = "ok"
END FUNCTION

''
' One string through QB64 (from BM32,32, white, S4, TA0 on b; CR / LF left out, as the
' checker reads them) and the checker (on a): "ok"
' when both refuse it, or both take it with the same pixels and every step's pen = QB64's.
FUNCTION qbcmp$ (t AS STRING, a AS LONG, b AS LONG)
    DIM ok AS INTEGER, k AS LONG, px AS SINGLE, py AS SINGLE, q AS STRING, i AS LONG
    FOR i = 1 TO LEN(t) ' (CR / LF: the lines of one long string - DRAW leaves them out)
        IF ASC(t, i) <> 10 _ANDALSO ASC(t, i) <> 13 THEN q = q + MID$(t, i, 1)
    NEXT i
    CLS_img b: _DEST b
    QBERR = 0
    DRAW "BM32,32C" + STR$(&HFFFFFFFF~&) + "S4TA0"
    DRAW q
    _DEST _CONSOLE
    ok = DSTR_parse%(t)
    IF ok THEN ok = DSTR_compile%(DSTR_RGB, "", 32, 32, &HFFFFFFFF~&, 4, 0)
    IF (QBERR <> 0) = (ok <> 0) THEN qbcmp$ = "QB64 error" + STR$(QBERR) + ", checker" + STR$(ok) + " " + DSTR_ERR: EXIT FUNCTION
    qbcmp$ = "ok"
    IF ok = 0 THEN EXIT FUNCTION
    render a
    IF diff&(a, b) THEN qbcmp$ = "pixels differ": EXIT FUNCTION
    _DEST a: px = POINT(2): py = POINT(3): _DEST _CONSOLE
    IF far%(px, DSTR_PX) _ORELSE far%(py, DSTR_PY) THEN qbcmp$ = "the pen at the end": EXIT FUNCTION
    FOR k = 1 TO _MIN(DSTR_STEPS, 40) ' (every step of a short string; a long one: its first 40)
        render_s a, LEFT$(DSTR_FLAT, DSTR_STEP_FLAT(k))
        _DEST a: px = POINT(2): py = POINT(3): _DEST _CONSOLE
        IF far%(px, DSTR_STEP_PX(k)) _ORELSE far%(py, DSTR_STEP_PY(k)) THEN qbcmp$ = "step" + STR$(k) + "'s pen: QB64" + STR$(px) + STR$(py) + ", checker" + STR$(DSTR_STEP_PX(k)) + STR$(DSTR_STEP_PY(k)): EXIT FUNCTION
    NEXT k
END FUNCTION

FUNCTION qprint$ (t AS STRING)
    DIM i AS LONG, o AS STRING, c AS INTEGER
    FOR i = 1 TO LEN(t)
        c = ASC(t, i)
        IF c < 32 _ORELSE c > 126 THEN o = o + "{" + _TRIM$(STR$(c)) + "}" ELSE o = o + CHR$(c)
    NEXT i
    qprint$ = o
END FUNCTION

''
' A string of commands as people write them (some of them wrong).
FUNCTION fuzz2$ ()
    DIM s AS STRING, n AS INTEGER, j AS INTEGER, r AS INTEGER, c AS STRING
    n = INT(RND * 12) + 1
    FOR j = 1 TO n
        r = INT(RND * 100)
        SELECT CASE r
            CASE IS < 30
                s = s + MID$(" B N BNNB", INT(RND * 5) * 2 + 1, 2) + MID$("UDLREFGH", INT(RND * 8) + 1, 1)
                IF RND < 0.85 THEN s = s + _TRIM$(STR$(INT(RND * 30)))
            CASE IS < 40
                IF RND < 0.5 THEN
                    s = s + "M" + _TRIM$(STR$(INT(RND * 64))) + "," + _TRIM$(STR$(INT(RND * 64)))
                ELSE
                    s = s + "M" + MID$("+-", INT(RND * 2) + 1, 1) + _TRIM$(STR$(INT(RND * 30))) + "," + MID$("+-", INT(RND * 2) + 1, 1) + _TRIM$(STR$(INT(RND * 30)))
                END IF
            CASE IS < 50: s = s + "C" + fz_col$
            CASE IS < 58: s = s + "S" + _TRIM$(STR$(INT(RND * 17)))
            CASE IS < 66: s = s + "A" + _TRIM$(STR$(INT(RND * 5)))
            CASE IS < 76: s = s + "TA" + _TRIM$(STR$(INT(RND * 741) - 370))
            CASE IS < 82: c = fz_col$: s = s + "P" + c + "," + _IIF(RND < 0.5, c, fz_col$)
            CASE IS < 92: s = s + MID$(" ;  ", INT(RND * 4) + 1, 1)
            CASE ELSE: s = s + MID$("QZM5,XK", INT(RND * 7) + 1, 1)
        END SELECT
    NEXT j
    fuzz2$ = s
END FUNCTION

FUNCTION fz_col$ ()
    SELECT CASE INT(RND * 5)
        CASE 0: fz_col$ = "0"
        CASE 1: fz_col$ = _TRIM$(STR$(INT(RND * 16)))
        CASE 2: fz_col$ = _TRIM$(STR$(&HFFFFFFFF~&))
        CASE 3: fz_col$ = _TRIM$(STR$(&HFF00FF00~&))
        CASE ELSE: fz_col$ = _TRIM$(STR$(&HFFFF0000~&))
    END SELECT
END FUNCTION

''
' A string of bytes: DRAW's letters and numbers with tabs, CR / LF, high bytes, 1 and 2.
FUNCTION fuzz3$ ()
    DIM s AS STRING, n AS INTEGER, j AS INTEGER, r AS INTEGER, al AS STRING
    al = "UDLREFGHMBNCPSATudlr,+-; " + CHR$(9) + CHR$(10) + CHR$(13) + CHR$(1) + CHR$(2) + CHR$(160) + CHR$(200) + CHR$(255) + CHR$(195) + CHR$(169)
    n = INT(RND * 10) + 1
    FOR j = 1 TO n
        r = INT(RND * 10)
        IF r < 4 THEN s = s + _TRIM$(STR$(INT(RND * 40))) ELSE s = s + MID$(al, INT(RND * LEN(al)) + 1, 1)
    NEXT j
    fuzz3$ = s
END FUNCTION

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

'$INCLUDE:'../../TOOLS/STR-LANG.BM'
'$INCLUDE:'../../TOOLS/DRAW-STR.BM'

' DSTR_svg$ of a 64 x 64 svg around body (extra: more <svg> attributes) as "x,y string"
FUNCTION svgc$ (body AS STRING, extra AS STRING)
    svgc$ = svgp$(body + CHR$(0) + extra, "")
END FUNCTION

FUNCTION svgp$ (bx AS STRING, pal AS STRING)
    DIM body AS STRING, extra AS STRING, t AS STRING
    body = bx
    IF INSTR(bx, CHR$(0)) THEN body = LEFT$(bx, INSTR(bx, CHR$(0)) - 1): extra = MID$(bx, INSTR(bx, CHR$(0)) + 1)
    t = DSTR_svg$("<svg xmlns='http://www.w3.org/2000/svg' width='64' height='64' " + extra + ">" + body + "</svg>", 0.5, 0, 0, pal)
    svgp$ = _TRIM$(STR$(DSTR_SVG_X)) + "," + _TRIM$(STR$(DSTR_SVG_Y)) + " " + t
END FUNCTION

' shape (a curve test, k = which) through DSTR_svg$ and QB64's DRAW: "ok", or what is wrong.
' Each lit pixel within 1.2 px of the true curve; each sample of the curve within 1.5 px of a lit pixel.
FUNCTION svgcurve$ (body AS STRING, k AS INTEGER)
    DIM t AS STRING, i AS LONG, n AS LONG, x AS LONG, y AS LONG, px(0 TO 1999) AS DOUBLE, py(0 TO 1999) AS DOUBLE, best AS DOUBLE, dd AS DOUBLE, j AS LONG
    DIM th AS DOUBLE, u AS DOUBLE, cs AS DOUBLE, sn AS DOUBLE, ex AS DOUBLE, ey AS DOUBLE, nLit AS LONG, found AS INTEGER, img AS LONG, r AS STRING
    t = DSTR_svg$("<svg width='64' height='64'>" + body + "</svg>", 0.5, 0, 0, "")
    IF LEN(t) = 0 THEN svgcurve$ = "nothing: " + DSTR_ERR: EXIT FUNCTION
    n = 2000
    FOR i = 0 TO n - 1 ' the true curve
        u = i / (n - 1)
        SELECT CASE k
            CASE 1: th = u * 2 * _PI: px(i) = 32 + 20 * COS(th): py(i) = 32 + 20 * SIN(th)
            CASE 2: th = u * 2 * _PI: cs = COS(_PI / 6): sn = SIN(_PI / 6): ex = 25 * COS(th): ey = 10 * SIN(th): px(i) = 32 + ex * cs - ey * sn: py(i) = 32 + ex * sn + ey * cs
            CASE 3: px(i) = (1 - u) ^ 3 * 5 + 3 * (1 - u) ^ 2 * u * 5 + 3 * (1 - u) * u ^ 2 * 60 + u ^ 3 * 60: py(i) = (1 - u) ^ 3 * 50 + 3 * (1 - u) ^ 2 * u * 5 + 3 * (1 - u) * u ^ 2 * 5 + u ^ 3 * 50
            CASE 4
                IF u < .5 THEN u = u * 2: px(i) = (1 - u) ^ 2 * 4 + 2 * (1 - u) * u * 18 + u * u * 32: py(i) = (1 - u) ^ 2 * 32 + 2 * (1 - u) * u * 4 + u * u * 32 _
                ELSE u = u * 2 - 1: px(i) = (1 - u) ^ 2 * 32 + 2 * (1 - u) * u * 46 + u * u * 60: py(i) = (1 - u) ^ 2 * 32 + 2 * (1 - u) * u * 60 + u * u * 32
            CASE 5: th = _PI + u * _PI: px(i) = 30 + 20 * COS(th): py(i) = 30 + 20 * SIN(th)
            CASE 6 ' the rounded rect's outline: sides + quarter circles
                dd = u * 4
                IF dd < 1 THEN
                    th = _PI + dd * _PI / 2: px(i) = 18 + 10 * COS(th): py(i) = 18 + 10 * SIN(th)
                ELSEIF dd < 2 THEN
                    th = 1.5 * _PI + (dd - 1) * _PI / 2: px(i) = 46 + 10 * COS(th): py(i) = 18 + 10 * SIN(th)
                ELSEIF dd < 3 THEN
                    th = (dd - 2) * _PI / 2: px(i) = 46 + 10 * COS(th): py(i) = 38 + 10 * SIN(th)
                ELSE
                    th = _PI / 2 + (dd - 3) * _PI / 2: px(i) = 18 + 10 * COS(th): py(i) = 38 + 10 * SIN(th)
                END IF
        END SELECT
    NEXT i
    img = _NEWIMAGE(64, 64, 32)
    ref img, "BM" + _TRIM$(STR$(DSTR_SVG_X)) + "," + _TRIM$(STR$(DSTR_SVG_Y)) + " S4 TA0 " + t
    _SOURCE img
    FOR y = 0 TO 63
        FOR x = 0 TO 63
            IF POINT(x, y) <> 0 THEN
                nLit = nLit + 1: best = 1E+9
                FOR i = 0 TO n - 1
                    dd = (px(i) - x) ^ 2 + (py(i) - y) ^ 2
                    IF dd < best THEN best = dd
                NEXT i
                IF k = 6 THEN ' (the straight sides too)
                    IF (x >= 18 _ANDALSO x <= 46) _ANDALSO (y = 8 _ORELSE y = 48) THEN best = 0
                    IF (y >= 18 _ANDALSO y <= 38) _ANDALSO (x = 8 _ORELSE x = 56) THEN best = 0
                END IF
                IF best > 1.2 * 1.2 THEN r = "pixel" + STR$(x) + STR$(y) + " is" + STR$(INT(SQR(best) * 10) / 10) + " px off: " + LEFT$(t, 60): GOTO svgDone
            END IF
        NEXT x
    NEXT y
    FOR i = 0 TO n - 1 STEP 10
        found = FALSE
        FOR y = _MAX(0, INT(py(i)) - 2) TO _MIN(63, INT(py(i)) + 2)
            FOR x = _MAX(0, INT(px(i)) - 2) TO _MIN(63, INT(px(i)) + 2)
                IF POINT(x, y) <> 0 THEN
                    IF (px(i) - x) ^ 2 + (py(i) - y) ^ 2 <= 1.5 * 1.5 THEN found = TRUE
                END IF
            NEXT x
        NEXT y
        IF found = 0 THEN r = "the curve at" + STR$(INT(px(i))) + STR$(INT(py(i))) + " has no pixel: " + LEFT$(t, 60): GOTO svgDone
        j = j + 1
    NEXT i
    r = "ok"
    IF nLit < 20 THEN r = "only" + STR$(nLit) + " pixels"
    svgDone:
    _SOURCE _CONSOLE: _FREEIMAGE img
    svgcurve$ = r
END FUNCTION

