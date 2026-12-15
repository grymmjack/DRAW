'' LEARN 10 - FRAMES: a code layer in an animation.
''
'' When the document has frames (ANIM: a sprite sheet), two ways to move:
''
''  1. KEYFRAMES: click the diamond left of X (in LAYER PROPERTIES) to key it on
''     this frame, go to another frame, drag X: DRAW runs the program once PER FRAME
''     with that frame's value, blended between the keys. The program does nothing
''     special: it just reads DRAW_X as always.
''  2. FRAME: the program reads DRAW_FRAME (1, 2 ...) and DRAW_FRAMES and moves
''     things itself - MOTION below. t = (FRAME - 1) / FRAMES goes 0 -> 1 once
''     round, so the last frame leads back into the first: a seamless loop.
''
'' DRAW draws once per frame only while the layer has at least one key. Without one
'' it draws once, the whole canvas, with DRAW_FRAME = 0 - this program then says
'' so on the picture. (Key anything: even LABEL's checkbox.)
'' Each run gets one frame's size (DO_CW x DO_CH), not the whole sheet's.
'' Next: 11-ERRORS.

'$UX:INPUT SECTION "BALL (KEY THESE)"
'$UX:INPUT X      RANGE 0 100 50 1 "X %"
'$UX:INPUT Y      RANGE 0 100 50 1 "Y %"
'$UX:INPUT SIZE   RANGE 2 50 20 1 "SIZE %"
'$UX:INPUT INK    COLOR #FF6030 "COLOR"
'$UX:INPUT SECTION "MOTION (FROM DRAW_FRAME)"
'$UX:INPUT MOTION SELECT NONE|BOUNCE|ORBIT|PULSE|SLIDE BOUNCE "MOTION"
'$UX:INPUT AMOUNT RANGE 0 100 40 1 "HOW FAR %"
'$UX:INPUT LOOPS  NUMBER 1 8 1 1 "TIMES ROUND"
'$UX:INPUT TRAIL  NUMBER 0 8 3 1 "TRAIL (FRAMES)"
'$UX:INPUT SECTION "SHOW"
'$UX:INPUT LABEL  CHECK TRUE "FRAME NUMBER"
'$UX:INPUT FLOOR  CHECK TRUE "FLOOR LINE"

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 160 120
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 160
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 120
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM frame&, frames&, motion$, amount!, loops%, trail%, ink~&, i%, t!, bx!, by!, br!, fl&, a%

frame& = DRAW_NUM#("FRAME", 0) ' 0 = not drawing frame by frame
frames& = DRAW_NUM#("FRAMES", 1): IF frames& < 1 THEN frames& = 1
motion$ = UCASE$(DRAW_IN$("MOTION", "BOUNCE"))
amount! = DRAW_NUM#("AMOUNT", 40) / 100
loops% = DRAW_NUM#("LOOPS", 1)
trail% = DRAW_NUM#("TRAIL", 3)
ink~& = HexColor~&(DRAW_IN$("INK", "#FF6030"))
fl& = DO_CH& - 1 - DO_CH& \ 12 ' the floor's y

IF DRAW_NUM#("FLOOR", -1) THEN LINE (0, fl& + 1)-(DO_CW& - 1, fl& + 1), _RGBA32(255, 255, 255, 90)

' the trail: the ball where it was on the frames before this one, fainter each
IF frame& > 0 THEN
    FOR i% = trail% TO 1 STEP -1
        ' (frame 1's trail is the last frames: the loop goes round)
        Place ((frame& - 1 - i% + frames& * 8) MOD frames&) + 1, frames&, motion$, amount!, loops%, fl&, bx!, by!, br!
        a% = 110 * (trail% + 1 - i%) / (trail% + 1)
        Ball bx!, by!, br! * .9, ink~&, a%
    NEXT i%
END IF

Place frame&, frames&, motion$, amount!, loops%, fl&, bx!, by!, br!
Ball bx!, by!, br!, ink~&, 255

IF DRAW_NUM#("LABEL", -1) THEN
    _FONT 8: COLOR _RGB32(255, 255, 255), _RGBA32(0, 0, 0, 160)
    IF frame& = 0 THEN
        _PRINTSTRING (1, 1), "FRAME 0: ONE PICTURE"
        IF frames& > 1 THEN _PRINTSTRING (1, 10), "KEY A VALUE TO ANIMATE"
    ELSE
        t! = (frame& - 1) / frames&
        _PRINTSTRING (1, 1), LTRIM$(STR$(frame&)) + "/" + LTRIM$(STR$(frames&)) + " T=" + LEFT$(LTRIM$(STR$(INT(t! * 100) / 100)) + "   ", 4)
    END IF
END IF

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' Where the ball is on frame f: X / Y / SIZE from the form (keyed or not), moved
' by MOTION through t = how far round the loop frame f is (0 -> 1).
SUB Place (f&, frames&, motion$, amount!, loops%, fl&, bx!, by!, br!)
    DIM w&, h&, t!, ph!, ff&
    w& = VAL(COMMAND$(2)): IF w& < 1 THEN w& = 160
    h& = VAL(COMMAND$(3)): IF h& < 1 THEN h& = 120
    bx! = w& * DRAW_NUM#("X", 50) / 100
    by! = h& * DRAW_NUM#("Y", 50) / 100
    br! = _MIN(w&, h&) * DRAW_NUM#("SIZE", 20) / 200
    ff& = f& ' (a copy: QB64 passes the caller's own variable - never change a parameter)
    IF ff& < 1 THEN EXIT SUB ' frame 0: no motion
    t! = (ff& - 1) / frames&
    ph! = t! * loops% * 6.28318
    SELECT CASE motion$
        CASE "BOUNCE" ' up and down off the floor: |sin| is a bounce
            by! = fl& - br! - ABS(SIN(ph! / 2)) * h& * amount!
        CASE "ORBIT"
            bx! = bx! + COS(ph!) * w& * amount! / 2
            by! = by! + SIN(ph!) * h& * amount! / 2
        CASE "PULSE"
            br! = br! * (1 + amount! * SIN(ph!))
        CASE "SLIDE" ' left to right and back
            bx! = bx! + SIN(ph!) * w& * amount! / 2
    END SELECT
END SUB

' A shaded ball: each pixel lit from the top left (a = its alpha, 255 = solid).
SUB Ball (x!, y!, r!, c~&, a%)
    DIM px&, py&, d!, l!, sh~&
    IF r! < .5 THEN EXIT SUB
    FOR py& = INT(y! - r!) TO INT(y! + r!) + 1
        FOR px& = INT(x! - r!) TO INT(x! + r!) + 1
            d! = SQR((px& + .5 - x!) ^ 2 + (py& + .5 - y!) ^ 2)
            IF d! <= r! THEN
                ' light: 1 near the highlight (up-left of the middle), less away from it
                l! = 1 - SQR((px& + .5 - x! + r! * .35) ^ 2 + (py& + .5 - y! + r! * .35) ^ 2) / (r! * 1.7)
                IF l! < 0 THEN l! = 0
                IF l! > .75 THEN sh~& = MixColor~&(c~&, _RGB32(255, 255, 255), (l! - .75) * 2.4) ELSE sh~& = MixColor~&(_RGB32(_RED32(c~&) \ 3, _GREEN32(c~&) \ 3, _BLUE32(c~&) \ 3), c~&, l! / .75)
                PSET (px&, py&), _RGBA32(_RED32(sh~&), _GREEN32(sh~&), _BLUE32(sh~&), a%)
            END IF
        NEXT px&
    NEXT py&
END SUB

FUNCTION MixColor~& (a~&, b~&, t!)
    MixColor~& = _RGB32(_RED32(a~&) + (_RED32(b~&) - _RED32(a~&)) * t!, _GREEN32(a~&) + (_GREEN32(b~&) - _GREEN32(a~&)) * t!, _BLUE32(a~&) + (_BLUE32(b~&) - _BLUE32(a~&)) * t!)
END FUNCTION

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
