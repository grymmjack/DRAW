'' MANDELBROT - the Mandelbrot set, smoothly coloured. Change CX#, CY# and ZOOM#
'' below, save, and DRAW draws it again (REFRESH AUTO).

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 480 320
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

CONST MAXIT = 200
DIM CX AS DOUBLE, CY AS DOUBLE, ZOOM AS DOUBLE
CX = -.6: CY = 0: ZOOM = 1 ' (the middle of the picture and how far in)

DIM px AS LONG, py AS LONG, it AS INTEGER, s AS DOUBLE
DIM x0 AS DOUBLE, y0 AS DOUBLE, zx AS DOUBLE, zy AS DOUBLE, t AS DOUBLE, m AS DOUBLE
DIM r AS INTEGER, g AS INTEGER, b AS INTEGER
s = 3.2 / ZOOM / DO_CW& ' (units per pixel: the whole set across the width)
IF 2.4 / ZOOM / DO_CH& > s THEN s = 2.4 / ZOOM / DO_CH&
FOR py = 0 TO DO_CH& - 1
    FOR px = 0 TO DO_CW& - 1
        x0 = CX + (px - DO_CW& / 2) * s
        y0 = CY + (py - DO_CH& / 2) * s
        zx = 0: zy = 0: it = 0
        DO WHILE zx * zx + zy * zy < 16 _ANDALSO it < MAXIT
            t = zx * zx - zy * zy + x0
            zy = 2 * zx * zy + y0
            zx = t
            it = it + 1
        LOOP
        IF it = MAXIT THEN
            PSET (px, py), _RGB32(8, 4, 20)
        ELSE
            m = it + 1 - LOG(LOG(SQR(zx * zx + zy * zy))) / LOG(2) ' (smooth: no bands)
            r = 128 + 127 * COS(m * .16 + 3.0)
            g = 128 + 127 * COS(m * .16 + 2.2)
            b = 128 + 127 * COS(m * .16 + 1.0)
            PSET (px, py), _RGB32(r, g, b)
        END IF
    NEXT px
NEXT py

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
