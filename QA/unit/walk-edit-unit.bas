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
    WALK_ZOOM AS STRING
END TYPE
CONST WLL_OLD = "OLD|1", WLL_OLD_ROUND = "OLD|2"
DIM SHARED WLW AS WLW_OBJ, CFG AS CFG_OBJ
DIM SHARED WLW_MS(1 TO 40) AS LONG, WLW_K(1 TO 40) AS INTEGER, WLW_A(1 TO 40) AS LONG, WLW_B(1 TO 40) AS LONG, FR(0 TO 9) AS LONG, FRN AS LONG, WLW_T(1 TO 40) AS STRING, HEAD AS STRING
'$INCLUDE:'../../TOOLS/WALK-MARKS.BI'
'$INCLUDE:'../../TOOLS/WALK-EDIT.BI'
'$INCLUDE:'../../TOOLS/WALK-ZOOM.BI'
DIM n AS LONG, i AS LONG, t AS STRING, bad AS LONG, x AS DOUBLE, y AS DOUBLE
CFG.WALK_ZOOM = WLZ_SET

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
check "no fades", dark$(0), " 0 0 0 0 0"
check "fades at the start and the end (at 0, 250, 3000, 7000, the end)", dark$(1), " 255 128 0 0 255"
check "... and at the cut", dark$(2), " 255 128 0 255 255"
check "... half way into it", STR$(WLV_dark%(6750, 2)) + STR$(WLV_dark%(7250, 2)) + STR$(WLV_dark%(6400, 2)), " 128 128 0"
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

' ----- the zoom (WALK-ZOOM), a picture of 1000 x 500 -----
check "settings: cleaned", WLZ_clean$("off|9|0.75|x|99|always"), "OFF|5.0|0.8|0.0|15|ALWAYS"
check "... none", WLZ_clean$(""), WLZ_SET
WLW.ms = 60000: WLW.n = 0: feed 0, "C", 0, 0, "100 50 800 400"
drag 10000, 300, 200, 12000, 400, 250 ' a stroke
drag 13000, 380, 220, 13500, 420, 240 ' ... one near it, soon after
drag 25000, 300, 200, 25100, 300, 200 ' two clicks: nothing
drag 25500, 300, 200, 25600, 300, 200
FOR i = 0 TO 2: drag 40000 + i * 500, 700, 300, 40050 + i * 500, 700, 300: NEXT i ' three clicks in one place
drag 48000, 20, 20, 49000, 60, 40 ' outside of the canvas
feed 50000, "O", 1, 0, "": drag 50100, 300, 200, 51000, 500, 300: feed 52000, "O", 0, 0, "" ' on a window over it
WLZ_strokes
check "strokes on the canvas", STR$(WLZ_STN), " 7"
WLE_clear: WLE_AUTO = TRUE: replan
check "a drawing, and three clicks", zooms$, "9000-15300 250 360,225;39000-42850 250 700,300;"
WLZ_look 8999: check "before it: all", view$, "0 0 100"
WLZ_look 12000: check "near", view$, "160 125 250"
WLZ_look 15299: check "nearly out again", STR$(WLZ.k < 1.01), "-1"
WLZ_look 9400: check "half way in: the way is even", STR$(CLNG(WLZ.k * 100)), " 158"
' a wide drawing is seen as a whole
WLW.n = 1: drag 10000, 200, 100, 12000, 700, 300: WLZ_strokes: replan
check "a wide one: less near", zooms$, "9000-13800 160 450,200;"
WLW.n = 1: drag 10000, 110, 60, 12000, 890, 440: WLZ_strokes: replan
check "all of the canvas: none", zooms$, ""
' far apart, soon after one another: across
WLW.n = 1: drag 10000, 200, 100, 12000, 260, 140: drag 13000, 800, 300, 15000, 860, 340: WLZ_strokes: replan
check "two places: they touch", zooms$, "9000-12000 250 230,120;12000-16800 250 830,320;"
WLZ_look 12400: check "across, half way", view$, "315 120 250"
WLZ_look 12000: check "... it begins where it was", view$, "30 20 250"
' a bubble
n = WLE_add&(WLE_BUBBLE, 11000, 1000): WLE(n).txt = "x": WLE(n).types = 3: WLE(n).px = 230: WLE(n).py = 120: WLE(n).bx = 240: WLE(n).by = 130
replan: n = 1: check "a bubble in view: it stays near", zooms$, "9000-12000 250 230,120;12000-16800 250 830,320;"
WLE(n).px = 800: replan: check "it points at what is not: out while it shows (what is left is too short)", zooms$, "12000-16800 250 830,320;"
WLE_ZSET = "ON|2.5|0.2|1|4|NEEDED": replan: check "a short glide", zooms$, "9600-11000 250 230,120;12600-16200 250 830,320;"
WLE_ZSET = "ON|2.5|0.8|1|4|STAY": replan: check "STAY", zooms$, "9000-12000 250 230,120;12000-16800 250 830,320;"
WLE(n).px = 230: WLE_ZSET = "ON|2.5|0.2|1|4|ALWAYS": replan: check "ALWAYS OUT", zooms$, "9600-11000 250 230,120;12600-16200 250 830,320;"
WLE(n).d = 4000: replan: check "it stays longer: the next one waits for it", zooms$, "9600-11000 250 230,120;15000-16200 250 830,320;"
WLE_clear: WLE_AUTO = TRUE
' by hand
WLW.n = 1: drag 10000, 300, 200, 12000, 400, 250: drag 30000, 300, 200, 32000, 400, 250: WLZ_strokes: replan
check "two", zooms$, "9000-13800 250 350,225;29000-33800 250 350,225;"
WLE_SEL = 2: WLZ_own 2: WLE(2).zoom = 300: replan
check "changed by hand: it stays and stays picked", zooms$ + STR$(WLE_SEL), "29000-33800 300 350,225*;9000-13800 250 350,225; 1"
WLE(1).t = 40000: replan: check "moved: none comes back where it was", zooms$, "40000-44800 300 350,225*;9000-13800 250 350,225;"
WLE(1).t = 12000: replan: check "over another one: that one makes room", zooms$, "12000-16800 300 350,225*;9000-12000 250 350,225;"
t = WLE_text$: WLE_read t: check "kept as text and read again", WLE_text$, t
check "its settings", STR$(WLE_AUTO) + WLE_OFF, "-129000 33800;"
WLE_SEL = 2: WLZ_own 2: WLE_delete 2: replan: check "removed: gone for good", zooms$, "12000-16800 300 350,225*;"
WLE_AUTO = FALSE: WLE_OFF = "": replan: check "none by themselves: the own one stays", zooms$, "12000-16800 300 350,225*;"
n = WLZ_add&(14000, 600, 100): replan: check "a new one inside it: it ends there", zooms$, "12000-14000 300 350,225*;14000-16800 300 600,100*;"
n = WLZ_add&(20000, 600, 100): replan: check "a new one", zooms$, "12000-14000 300 350,225*;14000-16800 300 600,100*;20000-24000 250 600,100*;"
check "near an end: that one", STR$(WLZ_add&(23900, 1, 1)) + STR$(WLE_N), " 3 3"
' cuts, pauses, the marked part
n = WLE_add&(WLE_PAUSE, 21000, 5000): WLV_plan 0, 0, 0: check "a pause makes it longer", STR$(WLE(3).shown), " 9000"
WLE_MARK = 22000: WLE_MARK_D = 1000: WLV_plan 0, TRUE, 0: WLZ_look 0: check "the marked part begins near", view$, "400 0 250"
WLZ_look 999: check "... and ends so", view$, "400 0 250"
WLE_clear: check "text without any: nothing about them", WLE_text$, "V 1" + CHR$(10)
' opened: only a recording that knows of them gets them
WLW.n = 1: drag 10000, 300, 200, 12000, 400, 250: KEPT = "": HEAD = "": WLE_open: check "an old recording", zooms$, ""
HEAD = "ZOOM=1": WLE_open: check "a new one", zooms$, "9000-13800 250 350,225;"
CFG.WALK_ZOOM = "OFF" + MID$(WLZ_SET, 3): WLE_open: check "OFF", zooms$, "": CFG.WALK_ZOOM = WLZ_SET
' never over the edge, whatever it is
bad = 0
FOR i = 0 TO 400
    n = 100 + i * 2: WLZ_rect WLZ, n, (i * 37) MOD 1000, (i * 91) MOD 500: x = WLZ.x + WLZ.w: y = WLZ.y + 500 / WLZ.k
    IF WLZ.x < 0 _ORELSE WLZ.y < 0 _ORELSE x > 1000.001 _ORELSE y > 500.001 THEN bad = bad + 1
NEXT i
check "never over the picture's edge", STR$(bad), " 0"
WLE_clear: WLW.ms = 10000: WLW.n = 2: WLW_MS(1) = 1500: WLW_MS(2) = 7000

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
' the marks in the words: every run as letters{flags,color}
check "plain words", marks$("Press B."), "Press B.{0,0}"
check "keys", marks$("Press `Ctrl+N`, or `F6`"), "Press {0,0}Ctrl{1,0}+{0,0}N{1,0}, or {0,0}F6{1,0}"
check "the + key", marks$("`Ctrl++` `+`"), "Ctrl{1,0}+{0,0}+{1,0} {0,0}+{1,0}"
check "keys side by side stay two", marks$("`A``B`"), "A{1,0}B{1,0}"
check "the keys ` and \", marks$("`\``: x `\` y"), "`{1,0}: x {0,0}\{1,0} y{0,0}"
check "bold, light, underlined, marked, struck", marks$("**a** *b* __c__ ==d== ~~e~~"), "a{2,0} {0,0}b{4,0} {0,0}c{8,0} {0,0}d{16,0} {0,0}e{32,0}"
check "one in the other", marks$("**a *b* c**"), "a {2,0}b{6,0} c{2,0}"
check "bold and light", marks$("***a***"), "a{6,0}"
check "colors", marks$("[a]{red} [**b**]{Green} [c]{#ff8800} [d]{#FF8800}"), "a{0,1} {0,0}b{2,3} {0,0}c{0,8} {0,0}d{0,8}"
check "... the color", HEX$(WLM_OWN(8)), "FFFF8800"
check "no such color: as it is", marks$("[a]{mud} [b] {red}"), "[a]{mud} [b] {red}{0,0}"
check "no partner: a letter", marks$("The ` key hides it. The \ key. The * key. a == b"), "The ` key hides it. The \ key. The * key. a == b{0,0}"
check "between letters: letters", marks$("2*3*4 = a__b__c, **"), "2*3*4 = a__b__c, **{0,0}"
check "after a \: a letter", marks$("\*a\* \`B\`"), "*a* `B`{0,0}"
check "in a key nothing counts", marks$("**press `*` now**"), "press {2,0}*{3,0} now{2,0}"
check "[ and ] as keys", marks$("`[` and `]`"), "[{1,0} and {0,0}]{1,0}"
WLE_clear: n = WLE_add&(WLE_BUBBLE, 0, 1000): WLE(n).txt = "**ab** `C`": WLE(n).types = 0
check "marks are not typed", STR$(WLE_typing&(n)), STR$(4000 \ 12)

PRINT PASSES; "passed,"; FAILS; "failed"
SYSTEM _IIF(FAILS > 0, 1, 0)

SUB check (what AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN PASSES = PASSES + 1 ELSE FAILS = FAILS + 1: PRINT "FAILED: "; what; ": "; got; " not "; want
END SUB
FUNCTION marks$ (t AS STRING)
    DIM p AS STRING, s AS STRING, i AS LONG, r AS STRING
    WLM_parse t, p, s
    FOR i = 1 TO LEN(p)
        r = r + MID$(p, i, 1)
        IF i = LEN(p) _ORELSE MID$(s, 2 * i - 1, 2) <> MID$(s, 2 * i + 1, 2) THEN r = r + "{" + _TOSTR$(ASC(s, 2 * i - 1) AND 63) + "," + _TOSTR$(ASC(s, 2 * i)) + "}"
    NEXT i
    marks$ = r
END FUNCTION
FUNCTION dark$ (mode AS INTEGER)
    dark$ = STR$(WLV_dark%(0, mode)) + STR$(WLV_dark%(250, mode)) + STR$(WLV_dark%(3000, mode)) + STR$(WLV_dark%(7000, mode)) + STR$(WLV_dark%(WLV_SPAN, mode))
END FUNCTION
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
    IF what = 1 THEN wlk_info& = FRN ELSE wlk_info& = _IIF(what = 6, 500, 1000)
END FUNCTION
FUNCTION wlk_frame_ms& (i AS LONG)
    wlk_frame_ms& = FR(i)
END FUNCTION
FUNCTION wlk_text$ (what AS LONG)
    IF what = 2 THEN wlk_text$ = KEPT
    IF what = 0 THEN wlk_text$ = HEAD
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
SUB WLE_box (i AS LONG, ph AS LONG, w AS LONG, h AS LONG)
    w = ph \ 5 + 0 * i: h = ph \ 10
END SUB
SUB feed (ms AS LONG, k AS STRING, a AS LONG, b AS LONG, t AS STRING)
    WLW.n = WLW.n + 1: WLW_MS(WLW.n) = ms: WLW_K(WLW.n) = ASC(k): WLW_A(WLW.n) = a: WLW_B(WLW.n) = b: WLW_T(WLW.n) = t
END SUB
SUB drag (t AS LONG, x AS LONG, y AS LONG, e AS LONG, x1 AS LONG, y1 AS LONG)
    feed t, "P", x, y, "": feed t, "B", 1, 0, "": IF x1 <> x THEN feed e, "P", x1, y1, ""
    feed e, "B", 0, 0, ""
END SUB
SUB replan
    WLV_plan 0, 0, 0: WLZ_auto: WLV_plan 0, 0, 0
END SUB
FUNCTION zooms$
    DIM i AS LONG, r AS STRING
    FOR i = 1 TO WLE_N: IF WLE(i).kind = WLE_ZOOM THEN r = r + _TOSTR$(WLE(i).t) + "-" + _TOSTR$(WLE(i).t + WLE(i).d) + STR$(WLE(i).zoom) + STR$(WLE(i).px) + "," + _TOSTR$(WLE(i).py) + _IIF(WLE(i).own, "*;", ";")
    NEXT i
    zooms$ = r
END FUNCTION
FUNCTION view$
    view$ = _TOSTR$(CLNG(WLZ.x)) + STR$(CLNG(WLZ.y)) + STR$(CLNG(WLZ.k * 100))
END FUNCTION
'$INCLUDE:'../../TOOLS/WALK-MARKS.BM'
'$INCLUDE:'../../TOOLS/WALK-EDIT.BM'
'$INCLUDE:'../../TOOLS/WALK-ZOOM.BM'
