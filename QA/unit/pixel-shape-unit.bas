' =============================================================================
' QA/unit/pixel-shape-unit.bas - headless unit test for CORE/PIXEL-SHAPE.BM.
'   ~/git/qb64pe/qb64pe -w -x -o pixel-shape-unit.run pixel-shape-unit.bas && env -u DISPLAY -u WAYLAND_DISPLAY ./pixel-shape-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER
'$INCLUDE:'../../CORE/PIXEL-SHAPE.BI'
'$INCLUDE:'../../OUTPUT/PIXEL-VIEW.BI'
DIM w AS INTEGER, h AS INTEGER
PXS_parse "5:12", w, h: check "5:12", PXS_text$(w, h), "5:12"
PXS_parse "", w, h: check "nothing", PXS_text$(w, h), "1:1"
PXS_parse "0:9", w, h: check "0:9", PXS_text$(w, h), "1:1"
PXS_parse "x", w, h: check "x", PXS_text$(w, h), "1:1"
PXS_parse "5:999", w, h: check "too big", PXS_text$(w, h), "1:1"
' picture, its pixels, the screen's pixels, the screen, made to fit
check "320 x 240 for a C=128", size$(320, 240, 1, 1, 5, 12, 640, 200, 1), "768x240"
check "one that fits is doubled", size$(320, 200, 1, 1, 5, 12, 640, 200, 1), "640x200"
check "a small one too", size$(100, 50, 1, 1, 5, 12, 640, 200, 1), "200x50"
check "the screen's own size", size$(640, 200, 1, 1, 5, 12, 640, 200, 1), "same"
check "that twice", size$(1280, 400, 1, 1, 5, 12, 640, 200, 1), "same"
check "the same pixels", size$(300, 100, 5, 12, 5, 12, 640, 200, 1), "same"
check "a small one for a VGA screen: pixel for pixel", size$(160, 100, 1, 1, 5, 6, 320, 200, 1), "same"
check "640 x 480 for a VGA screen", size$(640, 480, 1, 1, 5, 6, 320, 200, 1), "768x480"
check "one to one: whole numbers", size$(800, 600, 1, 1, 5, 12, 640, 200, 0), "1600x600"
check "one to one, nearly square: as it is", size$(800, 600, 1, 1, 5, 6, 320, 200, 0), "same"
check "a C=128 picture made square", size$(640, 200, 5, 12, 1, 1, 0, 0, 1), "640x480"
check "a Minitel one", size$(80, 48, 1, 2, 1, 1, 0, 0, 1), "80x96"
check "wide pixels made square", size$(320, 480, 2, 1, 1, 1, 0, 0, 1), "640x480"
check "from a C=128 to a PC", size$(640, 200, 5, 12, 5, 6, 320, 200, 1), "640x400"
' how it is drawn (View > TRUE PIXEL SHAPE), and SHIFT's square seen on screen
check "square pixels", factors$(1, 1), "1000 1000"
check "a C=128's: taller", factors$(15, 32), "1000 2133"
check "8:7: wider", factors$(8, 7), "1143 1000"
check "square, the longer side", square$(10, -30, 1, 1, 1), "30 -30"
check "square, the shorter side", square$(-10, 30, 0, 1, 1), "-10 10"
check "square on a C=128's screen", square$(100, 10, 1, 15, 32), "100 47"
check "... dragged down", square$(-10, 60, 1, 15, 32), "-128 60"
check "... the shorter side", square$(100, 10, 0, 15, 32), "21 10"
check "square with wide pixels", square$(7, 50, 1, 2, 1), "25 50"
PRINT _TOSTR$(PASSES) + " passed, " + _TOSTR$(FAILS) + " failed"
SYSTEM SGN(FAILS)

FUNCTION size$ (w AS LONG, h AS LONG, aw AS INTEGER, ah AS INTEGER, bw AS INTEGER, bh AS INTEGER, sw AS LONG, sh AS LONG, fits AS INTEGER)
    DIM nw AS LONG, nh AS LONG
    IF PXS_size%(w, h, aw, ah, bw, bh, sw, sh, fits, nw, nh) THEN size$ = _TOSTR$(nw) + "x" + _TOSTR$(nh) ELSE size$ = "same"
END FUNCTION

FUNCTION factors$ (w AS INTEGER, h AS INTEGER)
    DIM x AS SINGLE, y AS SINGLE
    PXV_factors w, h, x, y: factors$ = _TOSTR$(CINT(x * 1000)) + " " + _TOSTR$(CINT(y * 1000))
END FUNCTION

FUNCTION square$ (a AS INTEGER, b AS INTEGER, grow AS INTEGER, w AS INTEGER, h AS INTEGER)
    DIM x AS SINGLE, y AS SINGLE, dx AS INTEGER, dy AS INTEGER
    PXV_factors w, h, x, y: dx = a: dy = b
    PXV_square dx, dy, grow, x, y: square$ = _TOSTR$(dx) + " " + _TOSTR$(dy)
END FUNCTION

SUB check (what AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN PASSES = PASSES + 1 ELSE FAILS = FAILS + 1: PRINT "FAIL " + what + ": " + got + ", wanted " + want
END SUB
'$INCLUDE:'../../CORE/PIXEL-SHAPE.BM'
