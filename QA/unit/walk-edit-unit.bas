' =============================================================================
' QA/unit/walk-edit-unit.bas - headless unit test for TOOLS/WALK-EDIT.BM: the plan of a walkthrough
' (cuts, faster parts, pauses, bubbles that hold the picture, still time) and its text.
'   ~/git/qb64pe/qb64pe -w -x -o walk-edit-unit.run walk-edit-unit.bas && env -u DISPLAY -u WAYLAND_DISPLAY ./walk-edit-unit.run
' Exit code 0 = all pass. The recording is a stand-in: WLW.ms long, input at WLW_MS(), pictures at FR().
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
CONST TRUE = -1, FALSE = 0
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER, KEPT AS STRING
TYPE WLW_OBJ
    ms AS LONG
    n AS LONG
END TYPE
TYPE CFG_OBJ
    WALK_BUBBLE_LOOK AS STRING
END TYPE
CONST WLL_OLD = "OLD|1", WLL_OLD_ROUND = "OLD|2"
DIM SHARED WLW AS WLW_OBJ, CFG AS CFG_OBJ
DIM SHARED WLW_MS(1 TO 10) AS LONG, WLW_K(1 TO 10) AS INTEGER, WLW_A(1 TO 10) AS LONG, WLW_B(1 TO 10) AS LONG, FR(0 TO 9) AS LONG, FRN AS LONG
'$INCLUDE:'../../TOOLS/WALK-EDIT.BI'
DIM n AS LONG, i AS LONG, t AS STRING, bad AS LONG

WLW.ms = 10000: FRN = 2: FR(0) = 0: FR(1) = 1000: WLW.n = 2: WLW_MS(1) = 1500: WLW_MS(2) = 7000
WLV_plan 0, 0, 0
check "nothing added: as recorded", plan$, "0-10000"
WLV_plan 1, 0, 0
check "still time shortened", plan$, "0-2500 7000-8000"
check "... its length", STR$(WLV_SPAN), " 3500"
WLV_plan 2, 0, 0
check "still time cut out", plan$, "0-1750 7000-7250"

n = WLE_add&(WLE_PAUSE, 3000, 2000)
WLV_plan 0, 0, 0
check "a pause", plan$, "0-3000 3000x2000 3000-10000"
check "in the pause", STR$(WLV_at&(4000)), " 3000"
check "after it", STR$(WLV_at&(5500)), " 3500"
check "the recording's 3000: where the pause begins", STR$(WLV_of&(3000)), " 3000"
check "the recording's 4000", STR$(WLV_of&(4000)), " 6000"

n = WLE_add&(WLE_CUT, 5000, 1000)
WLV_plan 0, 0, 0
check "a cut after it", plan$, "0-3000 3000x2000 3000-5000 6000-10000"
check "a moment that is cut out", STR$(WLV_of&(5500)), " 7000"
n = WLE_add&(WLE_FAST, 6000, 2000): WLE(n).speed = 4
WLV_plan 0, 0, 0
check "a faster part", plan$, "0-3000 3000x2000 3000-5000 6000-8000/500 8000-10000"
check "in the middle of it", STR$(WLV_at&(7250)), " 7000"
WLE_MARK = 2000: WLE_MARK_D = 2000
WLV_plan 0, TRUE, 0
check "only the marked part", plan$, "2000-3000 3000x2000 3000-4000"
WLE_MARK_D = 1000
WLV_plan 0, TRUE, 0
check "a pause right behind the marked part is not in it", plan$, "2000-3000"
WLV_plan 0, 0, 1
check "without the pause (it is dragged)", plan$, "0-5000 6000-8000/500 8000-10000"

WLE_clear
n = WLE_add&(WLE_BUBBLE, 2000, 4000): WLE(n).txt = STRING$(50, "a") ' (25 a second: 2 s)
WLV_plan 0, 0, 0
check "a bubble holds the picture while it types", plan$, "0-2000 2000x2000 2000-10000"
check "letters at once, half way, at the end, gone", STR$(WLE_letters&(n, 2000)) + STR$(WLE_letters&(n, 3000)) + STR$(WLE_letters&(n, 5999)) + STR$(WLE_letters&(n, 6000)), " 1 26 50-1"
WLV_plan 1, 0, 0
check "still time goes only once the bubble is gone", plan$, "0-2000 2000x2000 2000-4000 7000-8000"
WLE(n).holds = 2
WLV_plan 1, 0, 0
check "held as long as it shows", plan$, "0-2000 2000x4000 2000-2500 7000-8000"
WLE(n).holds = 0: WLE(n).types = 3
WLV_plan 1, 0, 0
check "not held: it shows over the still time", plan$, "0-6000 7000-8000"
WLE(n).txt = STRING$(200, "a"): WLE(n).types = 0
WLV_plan 0, 0, 0
check "it stays at least until it has typed", STR$(WLE(n).shown), " 17366"
WLE(n).t = 3000
WLV_plan 1, 0, 0
check "a bubble that begins in the still time", plan$, "0-2500 3000-10000"

WLE_clear
n = WLE_add&(WLE_BUBBLE, 1200, 3000): WLE(n).txt = "Two" + CHR$(10) + "lines | and \n": WLE(n).bx = 40: WLE(n).by = 50: WLE(n).px = 60: WLE(n).py = 70: WLE(n).look = "A|B"
n = WLE_add&(WLE_CUT, 100, 200): n = WLE_add&(WLE_FAST, 500, 100): WLE(n).speed = 8: WLE_MARK = 7: WLE_MARK_D = 9
t = WLE_text$: WLE_read t
check "kept as text and read again", WLE_text$, t
check "the words", WLE(1).txt, "Two" + CHR$(10) + "lines | and \n"
check "its numbers", STR$(WLE(1).bx) + STR$(WLE(1).py) + " " + WLE(1).look + STR$(WLE(3).speed) + STR$(WLE_MARK_D), " 40 70 A|B 8 9"
WLE_remember: WLE_delete 1: check "deleted", STR$(WLE_N), " 2"
IF WLE_undo% THEN check "Ctrl+Z", STR$(WLE_N) + WLE(1).txt, " 3Two" + CHR$(10) + "lines | and \n" ELSE check "Ctrl+Z", "none", ""

' any mixture: the parts join, their length is the span, and play -> recording -> play comes back
RANDOMIZE 5
FOR i = 1 TO 400
    WLE_clear
    DIM j AS LONG
    FOR j = 1 TO INT(RND * 12): n = WLE_add&(1 + INT(RND * 4), INT(RND * 10001), 1 + INT(RND * 3000)): WLE(n).txt = STRING$(INT(RND * 60), "x"): WLE(n).holds = INT(RND * 3): NEXT j
    WLV_plan INT(RND * 3), 0, 0
    DIM sum AS LONG, v AS LONG, r AS LONG, lastR AS LONG
    sum = 0: lastR = 0
    FOR j = 1 TO WLV_SN
        IF WLV_S(j).v <> sum _ORELSE WLV_S(j).d < 1 _ORELSE WLV_S(j).b < WLV_S(j).a _ORELSE WLV_S(j).a < lastR THEN bad = bad + 1
        sum = sum + WLV_S(j).d: lastR = WLV_S(j).b
    NEXT j
    IF sum <> WLV_SPAN THEN bad = bad + 1
    lastR = 0
    FOR v = 0 TO WLV_SPAN STEP 97
        r = WLV_at&(v): IF r < lastR _ORELSE r > WLW.ms THEN bad = bad + 1
        lastR = r
        IF WLV_of&(r) > v + 1 THEN bad = bad + 1
    NEXT v
NEXT i
check "400 mixtures", STR$(bad), " 0"

WLE_read "B 5 1000 1 1 1 1 2 3 4|round" + CHR$(10) + "B 9 1000 1 0 1 1 2 3 4|box" + CHR$(10)
check "from before there were looks", WLE(1).look + " " + WLE(2).look + " " + WLE(2).txt, "OLD|2 OLD|1 box"
PRINT PASSES; "passed,"; FAILS; "failed"
SYSTEM _IIF(FAILS > 0, 1, 0)

SUB check (what AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN PASSES = PASSES + 1 ELSE FAILS = FAILS + 1: PRINT "FAILED: "; what; ": "; got; " not "; want
END SUB
FUNCTION plan$ ()
    DIM i AS LONG, r AS STRING
    FOR i = 1 TO WLV_SN
        IF WLV_S(i).a = WLV_S(i).b THEN
            r = r + " " + _TOSTR$(WLV_S(i).a) + "x" + _TOSTR$(WLV_S(i).d)
        ELSE
            r = r + " " + _TOSTR$(WLV_S(i).a) + "-" + _TOSTR$(WLV_S(i).b) + _IIF(WLV_S(i).d <> WLV_S(i).b - WLV_S(i).a, "/" + _TOSTR$(WLV_S(i).d), "")
        END IF
    NEXT i
    plan$ = MID$(r, 2)
END FUNCTION
FUNCTION wlk_info& (what AS LONG)
    IF what = 1 THEN wlk_info& = FRN ELSE wlk_info& = 1000
END FUNCTION
FUNCTION wlk_frame_ms& (i AS LONG)
    wlk_frame_ms& = FR(i)
END FUNCTION
FUNCTION wlk_text$ (what AS LONG)
    IF what = 2 THEN wlk_text$ = KEPT
END FUNCTION
FUNCTION wlk_keep& (path AS STRING, t AS STRING)
    IF LEN(path) THEN KEPT = LEFT$(t, LEN(t) - 1): wlk_keep& = 1
END FUNCTION
FUNCTION WALKO_word& (t AS STRING, n AS INTEGER)
    DIM p AS LONG, e AS LONG, i AS INTEGER
    p = 1
    FOR i = 2 TO n
        p = INSTR(p, t, " ") + 1: IF p = 1 THEN EXIT FUNCTION
    NEXT i
    e = INSTR(p, t, " "): IF e = 0 THEN e = LEN(t) + 1
    WALKO_word& = VAL(MID$(t, p, e - p))
END FUNCTION
FUNCTION WALKO_unit% (h AS LONG)
    WALKO_unit% = _MAX(1, h \ 360)
END FUNCTION
FUNCTION WLL_clean$ (t AS STRING, dflt AS STRING)
    WLL_clean$ = _IIF(LEN(t), t, dflt)
END FUNCTION
FUNCTION EXPL_item$ (lst AS STRING, i AS INTEGER)
    DIM t AS STRING, n AS INTEGER, p AS INTEGER
    t = lst + "|"
    FOR n = 1 TO i
        p = INSTR(t, "|"): IF p = 0 THEN EXIT FUNCTION
        IF n = i THEN EXPL_item$ = LEFT$(t, p - 1): EXIT FUNCTION
        t = MID$(t, p + 1)
    NEXT n
END FUNCTION
'$INCLUDE:'../../TOOLS/WALK-EDIT.BM'
