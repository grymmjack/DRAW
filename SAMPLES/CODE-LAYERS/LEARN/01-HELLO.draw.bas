'' LEARN 01 - HELLO: the smallest code layer that has a form.
''
'' A code layer is a QB64-PE program. DRAW compiles it, runs it as
''
''     01-HELLO.draw  OUTPUT.PNG  WIDTH  HEIGHT
''
'' and puts the PNG it wrote on the layer. That is the whole contract: write a
'' WIDTH x HEIGHT picture to the file named first on the command line.
''
'' The two '$UX:INPUT lines below are the form: DRAW shows them in the LAYER
'' PROPERTIES panel (under the Layers panel). Change one and DRAW runs the
'' program again with the new value in the environment as DRAW_<NAME> -
'' DRAW_WORDS and DRAW_INK here. Nothing is compiled again for a new value.
''
'' Try: open this file in DRAW (File > Open, or drop it on the canvas), type in
'' WORDS, pick an INK. Then edit this file and save it: DRAW compiles it again.
'' Next: 02-INPUTS (every kind of '$UX:INPUT line).

'$UX:INPUT WORDS TEXT "HELLO, DRAW!" "WORDS"
'$UX:INPUT INK COLOR #FFD040 "INK"

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' The frame every code layer starts with (ASSETS/CODE/NEW-CODE-LAYER.draw.bas).
'$DRAW:LAYER
'$DRAW:SIZE 320 120
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed ' an error ends the run with its message (DRAW shows it on the layer)
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG" ' run by hand: a file here
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 120
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32) ' 32 = RGBA: a layer can be see-through
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0) ' start clear: alpha 0 everywhere
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM words$, ink~&, x&, y&

' Read the form. DRAW_IN$ (from DRAW-LAYER.BM, included at the end) gives the
' value, or the default here when the program runs on its own (or the value is "").
' DRAW_TEXT$ is for text that may be left empty: "" stays "" inside DRAW.
words$ = DRAW_TEXT$("WORDS", "HELLO, DRAW!")
ink~& = HexColor~&(DRAW_IN$("INK", "#FFD040"))

' A box with a border, then the words in the middle of it.
LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), _RGBA32(20, 24, 40, 230), BF
LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), ink~&, B
_FONT 16
COLOR ink~&, _RGBA32(0, 0, 0, 0) ' a clear background behind the letters
x& = (DO_CW& - _PRINTWIDTH(words$)) \ 2
y& = (DO_CH& - _FONTHEIGHT) \ 2
_PRINTSTRING (x&, y&), words$

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0 ' 0 = it worked
LayerFailed:
_DEST _CONSOLE ' the message to the console (DRAW's log), not into the picture
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1 ' not 0 = it failed: DRAW shows the message on the layer
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' #RRGGBB (what a COLOR input gives) as a colour QB64 can draw with.
FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM' ' DRAW_IN$ / DRAW_NUM# - a copy of ASSETS/CODE/DRAW-LAYER.BM
