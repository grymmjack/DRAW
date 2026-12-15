'' DEBUG-FRAMES - which frame is this, and when was it drawn?
''
'' For animated code layers (see LEARN/10-FRAMES). Each frame shows:
''  - its number, big, and FRAME / FRAMES
''  - a bar and a dot that move one step per frame (a gap or a jump = a frame drawn
''    out of order, or with the wrong FRAME)
''  - the time it was drawn and how long the run took: refreshes you did not expect
''    show as new times
''  - PROBE, a value to key: its number on each frame shows the blend between keys
''    (key it 0 on frame 1 and 100 on the last, step through, read the numbers)
'' Remember: DRAW draws frame by frame only while the layer has a key. With none,
'' FRAME is 0 and this says so.

'$UX:INPUT SECTION "SHOW"
'$UX:INPUT BIG    CHECK TRUE "BIG FRAME NUMBER"
'$UX:INPUT BAR    CHECK TRUE "PROGRESS BAR + DOT"
'$UX:INPUT CLOCK  CHECK TRUE "WHEN + HOW LONG"
'$UX:INPUT BORDER CHECK TRUE "OUTLINE THE FRAME"
'$UX:INPUT SECTION "PROBE (KEY IT)"
'$UX:INPUT PROBE  RANGE 0 100 0 1 "PROBE"
'$UX:INPUT PROBECOLOR COLOR #FFC040 "PROBE COLOR"
'$UX:INPUT SECTION "LOOK"
'$UX:INPUT INK    COLOR #FFFFFF "INK"
'$UX:INPUT BACK   COLOR #202040 "BACKGROUND"
'$UX:INPUT BACKA  RANGE 0 255 160 1 "BACKGROUND ALPHA"

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 128 96
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 128
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 96
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM t0#, frame&, frames&, ink~&, back~&, pc~&, t$, sc%, w&, tmp&, x&, y&, f!, probe!, ms&

t0# = TIMER(.001)
frame& = DRAW_NUM#("FRAME", 0)
frames& = DRAW_NUM#("FRAMES", 1): IF frames& < 1 THEN frames& = 1
ink~& = HexColor~&(DRAW_IN$("INK", "#FFFFFF"))
back~& = HexColor~&(DRAW_IN$("BACK", "#202040"))
back~& = _RGBA32(_RED32(back~&), _GREEN32(back~&), _BLUE32(back~&), DRAW_NUM#("BACKA", 160))
pc~& = HexColor~&(DRAW_IN$("PROBECOLOR", "#FFC040"))
probe! = DRAW_NUM#("PROBE", 0)

LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), back~&, BF
IF DRAW_NUM#("BORDER", -1) THEN LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), ink~&, B

_FONT 8
COLOR ink~&, _RGBA32(0, 0, 0, 0)
IF frame& = 0 THEN
    _PRINTSTRING (3, 3), "FRAME 0"
    _PRINTSTRING (3, 13), "(NO KEYS: ONE"
    _PRINTSTRING (3, 23), " PICTURE)"
ELSE
    _PRINTSTRING (3, 3), LTRIM$(STR$(frame&)) + " OF" + STR$(frames&)
END IF

' the number, big: the 8x16 font drawn into a small image, scaled up sharp
IF DRAW_NUM#("BIG", -1) _ANDALSO frame& > 0 THEN
    t$ = LTRIM$(STR$(frame&))
    w& = LEN(t$) * 8
    sc% = _MAX(1, _MIN((DO_CW& - 8) \ w&, (DO_CH& - 34) \ 16))
    tmp& = _NEWIMAGE(w&, 16, 32)
    _DEST tmp&: _FONT 16: COLOR ink~&, _RGBA32(0, 0, 0, 0): _PRINTSTRING (0, 0), t$
    _DEST OUTPUT_IMAGE&
    x& = (DO_CW& - w& * sc%) \ 2: y& = (DO_CH& - 16 * sc%) \ 2
    _PUTIMAGE (x&, y&)-STEP(w& * sc% - 1, 16 * sc% - 1), tmp&
    _FREEIMAGE tmp&
END IF

' a bar filling frame by frame, and a dot stepping across
IF DRAW_NUM#("BAR", -1) _ANDALSO frame& > 0 THEN
    f! = frame& / frames&
    LINE (3, DO_CH& - 7)-(DO_CW& - 4, DO_CH& - 4), _RGBA32(255, 255, 255, 60), BF
    LINE (3, DO_CH& - 7)-(3 + (DO_CW& - 7) * f!, DO_CH& - 4), ink~&, BF
    x& = 3 + (DO_CW& - 10) * (frame& - 1) / _MAX(1, frames& - 1)
    LINE (x&, 13)-STEP(3, 3), pc~&, BF
END IF

' the probe: its value as a number and a level at the right
LINE (DO_CW& - 6, 14)-(DO_CW& - 4, DO_CH& - 12), _RGBA32(255, 255, 255, 50), BF
y& = DO_CH& - 12 - (DO_CH& - 26) * probe! / 100
LINE (DO_CW& - 7, y&)-(DO_CW& - 3, y& + 1), pc~&, BF
COLOR pc~&: t$ = "P" + LTRIM$(STR$(INT(probe! * 10 + .5) / 10))
_PRINTSTRING (DO_CW& - 9 - LEN(t$) * 8, 3), t$

IF DRAW_NUM#("CLOCK", -1) THEN
    ms& = (TIMER(.001) - t0#) * 1000: IF ms& < 0 THEN ms& = 0
    COLOR _RGBA32(_RED32(ink~&), _GREEN32(ink~&), _BLUE32(ink~&), 200)
    _PRINTSTRING (3, DO_CH& - 18), RIGHT$(TIME$, 8) + _IIF(DO_CW& >= 120, STR$(ms&) + "MS", "")
END IF

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
