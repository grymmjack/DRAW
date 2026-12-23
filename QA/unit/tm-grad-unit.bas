' =============================================================================
' QA/unit/tm-grad-unit.bas - headless unit test for TOOLS/TM-GRAD.BM, the pure
' core of TEXTMODE gradients + patterns (PLANS/TEXTMODE-GRADIENTS.md): the ramp
' and its coverage, the step table from colour stops (shared ends), the legality
' swap, shapes / repeat / curves, the ordering rules, shade and pattern tiles.
' Build + run:
'   ~/git/qb64pe/qb64pe -w -x -o tm-grad-unit.run tm-grad-unit.bas && env -u DISPLAY -u WAYLAND_DISPLAY ./tm-grad-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
CONST TRUE = -1, FALSE = 0
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER
'$INCLUDE:'../../TOOLS/TM-GRAD.BI'

DIM i AS INTEGER, f AS SINGLE, s AS STRING, n AS INTEGER

' --- G1: the ramp, the step table, linear clamp, clean mode ---
check "default ramp", vis$(TGR_ramp_str$), "<32><176><177><178><219>"
check "even ramp pos 2", fx$(TGR_ramp_pos!(2)), "0.500"
TGR_stops_clear: TGR_stop_add 0, 1: TGR_stop_add 1, 4
TGR_build
check "2 stops x 5 glyphs = 5 steps", STR$(TGR.stepN), STR$(5)
check "steps A=1 -> B=4", TGR_steps$, "32,4,1 176,4,1 177,4,1 178,4,1 219,4,1"
check "positions even", fx$(TGR_ST(1).pos) + fx$(TGR_ST(4).pos), "0.2501.000"
TGR_stops_clear: TGR_stop_add 0, 1: TGR_stop_add .5, 2: TGR_stop_add 1, 3
TGR_build
check "3 stops: (3-1) x (5-1) + 1 = 9 steps", STR$(TGR.stepN), STR$(9)
check "the shared end kept once", TGR_steps$, "32,2,1 176,2,1 177,2,1 178,2,1 219,2,1 176,3,2 177,3,2 178,3,2 219,3,2"
check "segment 2 positions", fx$(TGR_ST(5).pos) + " " + fx$(TGR_ST(8).pos), "0.625 1.000"
TGR_stops_clear: TGR_stop_add 0, 1: TGR_stop_add 1, 4: TGR_SMID(0) = .25: TGR_build
check "a midpoint moves the middle step", fx$(TGR_ST(2).pos) + " " + fx$(TGR_ST(4).pos), "0.250 1.000"
TGR_stops_clear: TGR_stop_add 1, 3: TGR_stop_add 0, 1
TGR_build
check "stops sorted by position", TGR_steps$, "32,3,1 176,3,1 177,3,1 178,3,1 219,3,1"
TGR_stops_clear: TGR_stop_add .5, 6: TGR_build
check "one stop: one solid step", TGR_steps$, "219,6,6"
' measured coverage: the steps sit at the glyphs' ink
TGR_stops_clear: TGR_stop_add 0, 0: TGR_stop_add 1, 15
FOR i = 0 TO 4: TGR_ramp_cover i, VAL(MID$("0.00 0.10 0.50 0.60 1.00", i * 5 + 1, 4)): NEXT i
TGR_build
check "measured pos", fx$(TGR_ST(1).pos) + " " + fx$(TGR_ST(2).pos) + " " + fx$(TGR_ST(3).pos), "0.100 0.500 0.600"
TGR_ramp_cover 2, .05 ' (out of order: never below the one before)
check "measured pos monotone", fx$(TGR_ramp_pos!(2)), "0.100"
TGR_ramp_set CHR$(32) + CHR$(176) + CHR$(177) + CHR$(178) + CHR$(219)
check "ramp_set: even again", fx$(TGR_ramp_pos!(1)), "0.250"
' find / clean
TGR_build
i = TGR_find%(0, f): check "find 0", STR$(i) + " " + fx$(f), " 0 0.000"
i = TGR_find%(.3, f): check "find .3", STR$(i) + " " + fx$(f), " 1 0.200"
check "find 1", STR$(TGR_find%(1, f)), STR$(4)
check "find past the end", STR$(TGR_find%(1.5, f)), STR$(4)
check "find before the start", STR$(TGR_find%(-1, f)), STR$(0)
check "clean .3 -> 1", STR$(TGR_clean_at%(.3)), STR$(1)
check "clean .4 -> 2", STR$(TGR_clean_at%(.4)), STR$(2)
' linear, clamp, aspect: a 10 x 1 grid of 8 x 16 cells, drag from x 0 to 80
TGR_set_line 0, 8, 80, 8, 8, 16
check "linear across 10 cells (t .05 .15 ...)", band$(10, 1), "0111223334"
TGR_set_line 0, 8, 40, 8, 8, 16
check "linear clamp past p1", band$(10, 1), "0123444444"
TGR_set_line 40, 8, 0, 8, 8, 16
check "drag right to left", band$(10, 1), "4321000000"
TGR_set_line 8, 0, 8, 80, 8, 16
check "vertical drag, 16 px rows", band$(1, 5), "0|1|2|3|4"
TGR_set_line 5, 5, 5, 5, 8, 16
check "p0 = p1: t 0", band$(3, 1), "000"
TGR_stops_clear: TGR_build
check "no stops: no index", STR$(TGR_index%(0, 0)), STR$(-1)

' --- G2: legality ---
TGR_stops_clear: TGR_stop_add 0, 1: TGR_stop_add .5, 9: TGR_stop_add 1, 4
TGR_build
check "with a bright stop", TGR_steps$, "32,9,1 176,9,1 177,9,1 178,9,1 219,9,1 176,4,9 177,4,9 178,4,9 219,4,9"
n = TGR_legalize%(255, TGR_CS_CP437, 219, 0)
check "no iCE: 4 steps swapped", STR$(n), STR$(4)
check "inverse glyphs, FG / BG exchanged", TGR_steps$, "32,9,1 176,9,1 177,9,1 178,9,1 219,9,1 178,9,4 177,9,4 176,9,4 219,4,0"
TGR_stops_clear: TGR_stop_add 0, 9: TGR_stop_add 1, 12
TGR_build: n = TGR_legalize%(255, TGR_CS_CP437, 219, 0)
check "both bright: solids (half way: the FG)", TGR_steps$, "219,9,0 219,9,0 219,12,0 219,12,0 219,12,0"
TGR_stops_clear: TGR_stop_add 0, 9: TGR_stop_add 1, 2
TGR_build: n = TGR_legalize%(255, TGR_CS_CP437, 219, 0)
check "space on bright = full block in it", TGR_steps$, "219,9,2 178,9,2 177,9,2 176,9,2 219,2,0"
TGR_build: n = TGR_legalize%(65535, TGR_CS_CP437, 219, 0)
check "iCE: nothing changes", STR$(n), STR$(0)
' PETSCII ONE: the screen colour 6 is the only BG
TGR_ramp_set CHR$(32) + CHR$(102) + CHR$(230) + CHR$(160)
TGR_stops_clear: TGR_stop_add 0, 2: TGR_stop_add 1, 6
TGR_build: n = TGR_legalize%(2 ^ 6, TGR_CS_PETSCII, 160, 6)
check "PETSCII ONE: reversed glyphs onto the screen", TGR_steps$, "160,2,6 230,2,6 102,2,6 160,6,6"
TGR_stops_clear: TGR_stop_add 0, 2: TGR_stop_add 1, 5
TGR_build: n = TGR_legalize%(2 ^ 6, TGR_CS_PETSCII, 160, 6)
check "PETSCII ONE, neither stop the screen: full blocks", TGR_steps$, "160,2,6 160,2,6 160,5,6 160,5,6"
check "inverse CP437 medium", STR$(TGR_inverse%(TGR_CS_CP437, 177)), STR$(177)
check "inverse CP437 none", STR$(TGR_inverse%(TGR_CS_CP437, 65)), STR$(-1)
check "inverse PETSCII", STR$(TGR_inverse%(TGR_CS_PETSCII, 1)), STR$(129)
TGR_reset

' --- G3: shapes, repeat, curves ---
TGR_stops_clear: TGR_stop_add 0, 1: TGR_stop_add 1, 4: TGR_build
' radial from the middle of a 9 x 5 grid of 8 x 16 cells, radius 32 px: round, not stretched
TGR.shape = TGR_RADIAL: TGR_set_line 36, 40, 68, 40, 8, 16
check "radial is round in pixels", band$(9, 5), "444444444|443222344|432101234|443222344|444444444"
TGR.shape = TGR_DIAMOND
check "diamond", band$(9, 5), "444444444|444323444|432101234|444323444|444444444"
TGR.shape = TGR_CONICAL: TGR_set_line 36, 40, 68, 40, 8, 16
check "conical: 0 along p1's side, a turn", band$(9, 3), "333333334|223333444|222200000"
TGR.shape = TGR_LINEAR: TGR_set_line 0, 8, 40, 8, 8, 16
TGR.rep = TGR_REPEAT
check "repeat", band$(10, 1), "0123401234"
TGR.rep = TGR_MIRROR
check "mirror", band$(10, 1), "0123443210"
TGR.rep = TGR_CLAMP: TGR.reverse = TRUE
check "reverse", band$(10, 1), "4321000000"
TGR.reverse = FALSE
TGR.curve = TGR_CURVE_IN: check "ease in .5", fx$(TGR_curve!(.5)), "0.250"
TGR.curve = TGR_CURVE_OUT: check "ease out .5", fx$(TGR_curve!(.5)), "0.750"
TGR.curve = TGR_CURVE_INOUT: check "ease in-out .25", fx$(TGR_curve!(.25)), "0.156"
TGR.curve = TGR_CURVE_GAMMA: TGR.gamma = 2: check "gamma 2", fx$(TGR_curve!(.5)), "0.250"
TGR.curve = TGR_CURVE_USER: TGR_curve_clear: TGR_curve_point .5, .1
check "user curve .25", fx$(TGR_curve!(.25)), "0.050"
check "user curve .75", fx$(TGR_curve!(.75)), "0.550"
TGR_curve_point .2, .6 ' (in order of in)
check "user curve, two points, .2", fx$(TGR_curve!(.2)), "0.600"
TGR.curve = TGR_CURVE_NONE
check "repeat, negative t", fx$(TGR_shape_t!(-0.25)), "0.000"
TGR.rep = TGR_REPEAT: check "repeat -0.25 -> .75", fx$(TGR_shape_t!(-0.25)), "0.750"
TGR.rep = TGR_MIRROR: check "mirror 1.25 -> .75", fx$(TGR_shape_t!(1.25)), "0.750"
TGR.rep = TGR_CLAMP

' --- G4: ordering rules ---
' 7 steps: a 4 glyph ramp, 3 stops; 20 cells (t .025 .075 ...)
TGR_ramp_set CHR$(32) + CHR$(176) + CHR$(178) + CHR$(219)
TGR_stops_clear: TGR_stop_add 0, 1: TGR_stop_add .5, 2: TGR_stop_add 1, 3: TGR_build
TGR.shape = TGR_LINEAR: TGR_set_line 0, 8, 160, 8, 8, 16
check "7 steps", STR$(TGR.stepN), STR$(7)
check "none: clean bands", band$(20, 2), "00111222333344455566|00111222333344455566"
TGR.rule = TGR_RULE_STAGGER
check "stagger: brick edges", band$(20, 2), "00112122333344545566|01111222233444455556"
TGR.rule = TGR_RULE_BAYER2
check "bayer 2 thresholds", fx$(TGR_threshold!(0, 0)) + fx$(TGR_threshold!(1, 0)) + fx$(TGR_threshold!(0, 1)) + fx$(TGR_threshold!(1, 1)), "0.1250.6250.8750.375"
check "bayer 2 wraps (negative too)", fx$(TGR_threshold!(-2, 2)) + fx$(TGR_threshold!(-1, 0)), "0.1250.625"
TGR.rule = TGR_RULE_BAYER4
check "bayer 4 [3,3] = 5", fx$(TGR_threshold!(3, 3)), fx$(5.5 / 16)
check "bayer 4 [1,0] = 8", fx$(TGR_threshold!(1, 0)), fx$(8.5 / 16)
TGR.rule = TGR_RULE_USER: TGR_mat_set 2, 1, "0F"
check "user matrix", fx$(TGR_threshold!(0, 5)) + fx$(TGR_threshold!(3, 0)), fx$(.5 / 16) + fx$(15.5 / 16)
TGR_mat_set 0, 0, ""
check "user matrix empty: .5", fx$(TGR_threshold!(0, 0)), "0.500"
TGR.rule = TGR_RULE_BAYER4: TGR.edgeW = 0
s = band$(20, 4)
TGR.edgeW = 1
check "edge only: interiors clean", STR$(band$(20, 4) <> s), STR$(TRUE)
TGR.rule = TGR_RULE_STAGGER: TGR.edgeW = 1
' edge only over 80 cells: a cell whose neighbours round as it does stays clean
TGR_set_line 0, 8, 640, 8, 8, 16: TGR.rule = TGR_RULE_BAYER4: TGR.edgeW = 1
n = 0: f = 0
FOR i = 1 TO 78
    TGR.rule = TGR_RULE_NONE
    IF TGR_index%(i - 1, 0) = TGR_index%(i, 0) _ANDALSO TGR_index%(i + 1, 0) = TGR_index%(i, 0) THEN
        n = TGR_index%(i, 0): TGR.rule = TGR_RULE_BAYER4
        IF TGR_index%(i, 0) <> n THEN f = f + 1
    END IF
NEXT i
TGR.rule = TGR_RULE_BAYER4
check "edge only: band interiors clean", STR$(f), STR$(0)
TGR.edgeW = 0: f = 0
FOR i = 1 TO 78
    TGR.rule = TGR_RULE_NONE: n = TGR_index%(i, 0): TGR.rule = TGR_RULE_BAYER4
    IF TGR_index%(i, 0) <> n THEN f = f + 1
NEXT i
check "without edge only the rule bumps cells", STR$(f > 10), STR$(TRUE)
TGR.rule = TGR_RULE_NONE: TGR.edgeW = 0

' --- shade, tiles ---
TGR_reset
check "shade +1", STR$(TGR_shade_ch%(176, 1)), STR$(177)
check "shade -2 clamps", STR$(TGR_shade_ch%(176, -2)), STR$(32)
check "shade +9 clamps", STR$(TGR_shade_ch%(177, 9)), STR$(219)
check "shade: not in the ramp", STR$(TGR_shade_ch%(65, 1)), STR$(-1)
check "tiles plain", tiles$(0, 0, 0, 0, 3, 2, TGR_STAG_NONE, 0, 0), "0,0 1,0 2,0 0,0 1,0 2,0 0,0|0,1 1,1 2,1 0,1 1,1 2,1 0,1|0,0 1,0 2,0 0,0 1,0 2,0 0,0"
check "tiles offset", tiles$(0, 0, 1, 1, 3, 2, TGR_STAG_NONE, 0, 0), "2,1 0,1 1,1 2,1 0,1 1,1 2,1|2,0 0,0 1,0 2,0 0,0 1,0 2,0|2,1 0,1 1,1 2,1 0,1 1,1 2,1"
check "tiles anchor = offset", tiles$(1, 1, 0, 0, 3, 2, TGR_STAG_NONE, 0, 0), tiles$(0, 0, 1, 1, 3, 2, TGR_STAG_NONE, 0, 0)
check "tiles brick", tiles$(0, 0, 0, 0, 4, 1, TGR_STAG_BRICK, 0, 0), "0,0 1,0 2,0 3,0 0,0 1,0 2,0|2,0 3,0 0,0 1,0 2,0 3,0 0,0|0,0 1,0 2,0 3,0 0,0 1,0 2,0"
check "tiles half-drop", tiles$(0, 0, 0, 0, 1, 2, TGR_STAG_HALFDROP, 0, 0), "0,0 0,1 0,0 0,1 0,0 0,1 0,0|0,1 0,0 0,1 0,0 0,1 0,0 0,1|0,0 0,1 0,0 0,1 0,0 0,1 0,0"
check "tiles mirror X", tiles$(0, 0, 0, 0, 3, 1, TGR_STAG_NONE, TRUE, 0), "0,0 1,0 2,0 2,0x 1,0x 0,0x 0,0|0,0 1,0 2,0 2,0x 1,0x 0,0x 0,0|0,0 1,0 2,0 2,0x 1,0x 0,0x 0,0"
check "tiles mirror Y", tiles$(0, 0, 0, 0, 1, 1, TGR_STAG_NONE, 0, TRUE), "0,0 0,0 0,0 0,0 0,0 0,0 0,0|0,0y 0,0y 0,0y 0,0y 0,0y 0,0y 0,0y|0,0 0,0 0,0 0,0 0,0 0,0 0,0"
check "fdiv / mod negative", STR$(TGR_fdiv%(-1, 3)) + STR$(TGR_mod%(-1, 3)), "-1 2"

PRINT "tm-grad-unit:"; PASSES; "passed,"; FAILS; "failed"
IF FAILS THEN SYSTEM 1
SYSTEM 0

SUB check (label AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN
        PASSES = PASSES + 1
    ELSE
        FAILS = FAILS + 1
        PRINT "FAIL "; label; ": got ["; got; "] want ["; want; "]"
    END IF
END SUB

FUNCTION fx$ (v AS SINGLE)
    DIM o AS STRING
    o = LTRIM$(STR$(INT(v * 1000 + .5) / 1000))
    IF LEFT$(o, 1) = "." THEN o = "0" + o
    IF INSTR(o, ".") = 0 THEN o = o + ".000"
    DO WHILE LEN(o) - INSTR(o, ".") < 3: o = o + "0": LOOP
    fx$ = o
END FUNCTION

FUNCTION vis$ (t AS STRING)
    DIM k AS INTEGER, o AS STRING
    FOR k = 1 TO LEN(t): o = o + "<" + LTRIM$(STR$(ASC(t, k))) + ">": NEXT k
    vis$ = o
END FUNCTION

' The step index of every cell of a w x h grid, rows joined by "|".
FUNCTION band$ (w AS INTEGER, h AS INTEGER)
    DIM c AS INTEGER, r AS INTEGER, o AS STRING
    FOR r = 0 TO h - 1
        IF r THEN o = o + "|"
        FOR c = 0 TO w - 1: o = o + LTRIM$(STR$(TGR_index%(c, r))): NEXT c
    NEXT r
    band$ = o
END FUNCTION

FUNCTION tiles$ (ax AS INTEGER, ay AS INTEGER, ox AS INTEGER, oy AS INTEGER, bw AS INTEGER, bh AS INTEGER, stag AS INTEGER, mx AS INTEGER, my AS INTEGER)
    DIM c AS INTEGER, r AS INTEGER, o AS STRING, sx AS INTEGER, sy AS INTEGER, flx AS INTEGER, fly AS INTEGER
    FOR r = 0 TO 2
        IF r THEN o = o + "|"
        FOR c = 0 TO 6
            IF c THEN o = o + " "
            TGR_tile c, r, ax, ay, ox, oy, bw, bh, stag, mx, my, sx, sy, flx, fly
            o = o + LTRIM$(STR$(sx)) + "," + LTRIM$(STR$(sy)) + _IIF(flx, "x", "") + _IIF(fly, "y", "")
        NEXT c
    NEXT r
    tiles$ = o
END FUNCTION
'$INCLUDE:'../../TOOLS/TM-GRAD.BM'
