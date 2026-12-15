'' A DRAW code layer. DRAW compiles this with QB64-PE, runs it, and puts the PNG
'' it writes to OUTPUT$ on the layer. Edit, save, and DRAW refreshes the layer.
''
'' Directives (one-line comments starting in column 1):
''   '$DRAW:LAYER                       required - this file is a code layer
''   '$DRAW:SIZE 320 200                canvas size when opened on its own
''   '$DRAW:REFRESH AUTO                MANUAL | AUTO | EVERY n (seconds)
''   '$DRAW:EMBED AUTO                  MANUAL | AUTO | SIZE < n KB | NETWORK
''   '$DRAW:OVERRIDES ALLOW             ALLOW | DENY Settings > CODE overriding these
''
'' Every DRAW value (canvas, grid, layer...) is in DRAW-LAYER.BI (ASSETS/CODE).
''
'' Inputs: each '$UX:INPUT line is a control in the LAYER PROPERTIES panel; change it
'' and the layer redraws. The program reads it as DRAW_<NAME> (DRAW-LAYER.BM helps):
''   '$UX:INPUT SIZE RANGE 1 100 50 1 "SIZE"    RANGE / NUMBER min max default step
''   '$UX:INPUT FILL CHECK TRUE "FILLED"        CHECK / SWITCH, SELECT a|b|c, RADIO,
''   '$UX:INPUT INK COLOR #FFFFFF "INK"         COLOR, TEXT, FILE, FOLDER

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed ' an error ends the run with its message (DRAW shows it on the layer)
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' DRAW CODE LAYER processing here...
LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), _RGB32(255, 255, 255), B

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE ' the message to the console (DRAW's log), not into the picture
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
