'' CLOCK - an analog clock with the time it is now, drawn again every 5 seconds
'' (REFRESH EVERY 5) on a transparent layer. Hide the layer and it stops.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:REFRESH EVERY 5
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

CONST PI2 = 6.283185
DIM cx AS LONG, cy AS LONG, rad AS LONG, i AS INTEGER, a AS SINGLE, l AS SINGLE
DIM hh AS INTEGER, mm AS INTEGER, ss AS INTEGER, t AS STRING
cx = DO_CW& \ 2: cy = DO_CH& \ 2
rad = _MIN(DO_CW&, DO_CH&) * .45
t = TIME$: hh = VAL(LEFT$(t, 2)): mm = VAL(MID$(t, 4, 2)): ss = VAL(RIGHT$(t, 2))

CIRCLE (cx, cy), rad, _RGB32(30, 34, 48)
PAINT (cx, cy), _RGB32(30, 34, 48), _RGB32(30, 34, 48)
CIRCLE (cx, cy), rad, _RGB32(220, 220, 230)
FOR i = 0 TO 59 ' ticks: long on the hours
    a = i * PI2 / 60
    l = rad * _IIF(i MOD 5 = 0, .82, .92)
    LINE (cx + SIN(a) * l, cy - COS(a) * l)-(cx + SIN(a) * rad * .97, cy - COS(a) * rad * .97), _RGB32(200, 200, 215)
NEXT i
a = ((hh MOD 12) + mm / 60) * PI2 / 12 ' hour
LINE (cx, cy)-(cx + SIN(a) * rad * .5, cy - COS(a) * rad * .5), _RGB32(255, 255, 255)
a = (mm + ss / 60) * PI2 / 60 ' minute
LINE (cx, cy)-(cx + SIN(a) * rad * .78, cy - COS(a) * rad * .78), _RGB32(255, 255, 255)
a = ss * PI2 / 60 ' second
LINE (cx, cy)-(cx + SIN(a) * rad * .85, cy - COS(a) * rad * .85), _RGB32(240, 70, 70)
CIRCLE (cx, cy), 2, _RGB32(240, 70, 70)

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
