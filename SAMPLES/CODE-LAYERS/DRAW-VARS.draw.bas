'' DRAW-VARS - what DRAW tells a code layer, printed on the layer. Every value is
'' in the program's environment as DRAW_<NAME> (Settings > CODE > VARS lists them;
'' ASSETS/CODE/DRAW-LAYER.BI reads them all into DRAW_<NAME> variables).

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 640 400
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM nm(1 TO 24) AS STRING, i AS INTEGER, y AS LONG, v AS STRING
nm(1) = "DO_CW": nm(2) = "DO_CH": nm(3) = "DO_NUMLAY": nm(4) = "DO_ZOOM"
nm(5) = "DO_GRD": nm(6) = "DO_GRD_W": nm(7) = "DO_GRD_H": nm(8) = "DO_GRD_O"
nm(9) = "DO_C_G": nm(10) = "DO_C_T1": nm(11) = "DO_C_T2": nm(12) = "DO_HAS_TM"
nm(13) = "DO_HAS_RI": nm(14) = "DO_LGN": nm(15) = "DL_NAME": nm(16) = "DL_VIS"
nm(17) = "DL_BMODE": nm(18) = "DL_OPAC": nm(19) = "DL_ZINDEX": nm(20) = "DL_CACHED"
nm(21) = "DL_CTIME": nm(22) = "S_FN": nm(23) = "D_FN": nm(24) = "OUTPUT"

_FONT 8 ' (the 8x8 font: more lines fit)
_PRINTMODE _KEEPBACKGROUND
LINE (2, 2)-(DO_CW& - 3, 14 + 10 * 24), _RGBA32(0, 0, 40, 200), BF
COLOR _RGB32(255, 220, 90)
_PRINTSTRING (8, 6), "DRAW_<NAME> IN THIS PROGRAM'S ENVIRONMENT:"
FOR i = 1 TO 24
    y = 6 + i * 10
    IF y + 8 > DO_CH& THEN EXIT FOR
    v = ENVIRON$("DRAW_" + nm(i))
    COLOR _RGB32(140, 200, 255): _PRINTSTRING (8, y), nm(i)
    COLOR _RGB32(255, 255, 255): _PRINTSTRING (8 + 11 * 8, y), LEFT$(v, (DO_CW& - 104) \ 8)
NEXT i

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
