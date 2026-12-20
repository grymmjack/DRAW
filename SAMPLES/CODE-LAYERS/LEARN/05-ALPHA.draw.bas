'' LEARN 05 - ALPHA: see-through pixels. A spotlight: a cover over the layers below
'' with a soft hole in it (or, INVERTED, a soft glow on nothing).
''
'' Every pixel of a layer has an alpha: 0 = clear, 255 = solid. Three things to know:
''
''  1. Start clear:  CLS , _RGBA32(0, 0, 0, 0)  (the frame every code layer has).
''  2. Drawing BLENDS by default: a half see-through pixel drawn over another mixes
''     with it - you can't make a pixel MORE see-through by drawing on it. To set a
''     pixel's alpha exactly, switch blending off:  _DONTBLEND ... _BLEND
''  3. The layer's own Opacity (Layers panel) is on top of the pixels' alpha.
''
'' Here every pixel's alpha is worked out from how far it is from the hole's middle,
'' and set with PSET under _DONTBLEND. (Many pixels? 06-PIXELS does it with _MEM.)
'' Next: 06-PIXELS.

'$UX:INPUT SECTION "HOLE"
'$UX:INPUT SHAPE  RADIO CIRCLE|OVAL|BOX CIRCLE "SHAPE"
'$UX:INPUT X      RANGE 0 100 50 1 "X %"
'$UX:INPUT Y      RANGE 0 100 50 1 "Y %"
'$UX:INPUT SIZE   RANGE 5 100 35 1 "SIZE %"
'$UX:INPUT SOFT   RANGE 0 100 40 1 "SOFT EDGE %"
'$UX:INPUT INVERT CHECK FALSE "INVERT (A GLOW)"
'$UX:INPUT SECTION "COVER"
'$UX:INPUT COVER  COLOR #000010 "COLOR"
'$UX:INPUT ALPHA  RANGE 0 255 210 1 "ALPHA (0-255)"
'$UX:INPUT RIM    CHECK FALSE "A RING AT THE EDGE"
'$UX:INPUT RIMCOLOR COLOR #FFE0A0 "RING COLOR"

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 320 200
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM shape$, hx!, hy!, rx!, ry!, soft!, invert%, cover~&, maxA%, rim%, rimC~&
DIM x&, y&, dx!, dy!, d!, a!, inner!

shape$ = UCASE$(DRAW_IN$("SHAPE", "CIRCLE"))
hx! = DO_CW& * DRAW_NUM#("X", 50) / 100
hy! = DO_CH& * DRAW_NUM#("Y", 50) / 100
rx! = _MIN(DO_CW&, DO_CH&) * DRAW_NUM#("SIZE", 35) / 100 ' a circle: the same both ways
ry! = rx!
IF shape$ <> "CIRCLE" THEN rx! = DO_CW& * DRAW_NUM#("SIZE", 35) / 100: ry! = DO_CH& * DRAW_NUM#("SIZE", 35) / 100
soft! = DRAW_NUM#("SOFT", 40) / 100
invert% = DRAW_NUM#("INVERT", 0)
cover~& = HexColor~&(DRAW_IN$("COVER", "#000010"))
maxA% = DRAW_NUM#("ALPHA", 210)
rim% = DRAW_NUM#("RIM", 0)
rimC~& = HexColor~&(DRAW_IN$("RIMCOLOR", "#FFE0A0"))
inner! = 1 - soft! ' where the soft edge starts (1 = a hard edge)

_DONTBLEND ' from here PSET writes the alpha as given, no mixing
FOR y& = 0 TO DO_CH& - 1
    FOR x& = 0 TO DO_CW& - 1
        dx! = (x& + .5 - hx!) / rx!: dy! = (y& + .5 - hy!) / ry!
        ' d = 0 in the middle, 1 at the hole's edge (a box measures the larger side)
        IF shape$ = "BOX" THEN d! = _MAX(ABS(dx!), ABS(dy!)) ELSE d! = SQR(dx! * dx! + dy! * dy!)
        ' a = 0 inside the hole, 1 outside it, a smooth ramp across the soft edge
        IF d! <= inner! THEN
            a! = 0
        ELSEIF d! >= 1 THEN
            a! = 1
        ELSE
            a! = (d! - inner!) / (1 - inner!)
            a! = a! * a! * (3 - 2 * a!) ' smoothstep: eases in and out
        END IF
        IF invert% THEN a! = 1 - a!
        PSET (x&, y&), _RGBA32(_RED32(cover~&), _GREEN32(cover~&), _BLUE32(cover~&), maxA% * a!)
    NEXT x&
NEXT y&
_BLEND ' back to normal: what is drawn next mixes with what is there

' the ring blends over the cover (that is what _BLEND is for)
IF rim% THEN
    IF shape$ = "BOX" THEN
        LINE (hx! - rx!, hy! - ry!)-(hx! + rx!, hy! + ry!), rimC~&, B
    ELSE
        CIRCLE (hx!, hy!), _MAX(rx!, ry!), rimC~&, , , ry! / rx!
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

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
