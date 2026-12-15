'' A DRAW effect (EFFECTS > CODE EFFECT...). DRAW writes the picture to work on - the
'' current layer, or the selection's box of it - to a PNG named in DRAW_INPUT, runs this
'' program, and puts the PNG it writes to OUTPUT$ (the same size) back on the layer as
'' one undo step. Save this file and the dialog runs it again.
''
'' Directives (one-line comments starting in column 1):
''   '$DRAW:EFFECT                      required - this file is an effect
'' Inputs: each '$UX:INPUT line is a control in the dialog; the program reads it as
'' DRAW_<NAME> (DrawIn$ below). The preview runs this program too: on a big picture it
'' gets a crop of it and DRAW_PREVIEW = 1 (do less work then, if you like).
''   '$UX:INPUT SIZE RANGE 1 100 50 1 "SIZE"    RANGE / NUMBER min max default step
''   '$UX:INPUT FILL CHECK TRUE "FILLED"        CHECK / SWITCH, SELECT a|b|c, RADIO,
''   '$UX:INPUT INK COLOR #FFFFFF "INK"         COLOR, TEXT, FILE, FOLDER
'' Every other DRAW value (the canvas, the layer...) is DRAW_<NAME> too - see
'' ASSETS/CODE/DRAW-LAYER.BI. Run by hand, the program makes a test picture.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:EFFECT
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$UX:INPUT TINT COLOR #FFFFFF "TINT"
$CONSOLE:ONLY
DIM SHARED OUTPUT$, IN_FILE$, SRC&, W&, H&
ON ERROR GOTO EffectFailed ' an error ends the run with its message (DRAW shows it)
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
IN_FILE$ = ENVIRON$("DRAW_INPUT") ' the picture to work on (the layer, or the selection's box of it)
IF LEN(IN_FILE$) THEN SRC& = _LOADIMAGE(IN_FILE$, 32)
IF SRC& >= -1 THEN SRC& = TestPicture&(160, 100) ' run by hand: a test picture
W& = _WIDTH(SRC&): H& = _HEIGHT(SRC&)
REDIM SHARED PX(0 TO W& * H& - 1) AS _UNSIGNED LONG ' its pixels, &HAARRGGBB
GetPixels SRC&, PX()
'

' DRAW EFFECT processing here: an inverse, AMOUNT of the way, through a TINT
DIM amount AS SINGLE, tint AS _UNSIGNED LONG, i AS LONG, c AS _UNSIGNED LONG
amount = VAL(DrawIn$("AMOUNT", "100")) / 100
tint = HexColor~&(DrawIn$("TINT", "#FFFFFF"))
FOR i = 0 TO W& * H& - 1
    c = PX(i)
    PX(i) = _RGBA32(Mix&(_RED32(c), (255 - _RED32(c)) * _RED32(tint) \ 255, amount), _
                    Mix&(_GREEN32(c), (255 - _GREEN32(c)) * _GREEN32(tint) \ 255, amount), _
                    Mix&(_BLUE32(c), (255 - _BLUE32(c)) * _BLUE32(tint) \ 255, amount), _ALPHA32(c))
NEXT i

'
PutPixels SRC&, PX()
_SAVEIMAGE OUTPUT$, SRC&, "PNG"
SYSTEM 0
EffectFailed:
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'

FUNCTION Mix& (a AS LONG, b AS LONG, t AS SINGLE)
    Mix& = CLNG(a + (b - a) * t)
END FUNCTION

'' "#RRGGBB" as a colour.
FUNCTION HexColor~& (h$)
    DIM s$
    s$ = h$: IF LEFT$(s$, 1) = "#" THEN s$ = MID$(s$, 2)
    HexColor~& = _RGB32(VAL("&H" + MID$(s$, 1, 2)), VAL("&H" + MID$(s$, 3, 2)), VAL("&H" + MID$(s$, 5, 2)))
END FUNCTION

FUNCTION Clamp255& (v AS SINGLE)
    IF v < 0 THEN v = 0
    IF v > 255 THEN v = 255
    Clamp255& = CLNG(v)
END FUNCTION

'' The input nm$ DRAW gives (DRAW_<NAME>), else dflt$ (the program run by hand).
FUNCTION DrawIn$ (nm$, dflt$)
    DIM v$
    v$ = ENVIRON$("DRAW_" + nm$)
    IF LEN(v$) = 0 THEN v$ = dflt$
    DrawIn$ = v$
END FUNCTION

SUB GetPixels (img&, p() AS _UNSIGNED LONG)
    DIM m AS _MEM, a AS _MEM
    m = _MEMIMAGE(img&): a = _MEM(p())
    _MEMCOPY m, m.OFFSET, m.SIZE TO a, a.OFFSET
    _MEMFREE m: _MEMFREE a
END SUB

SUB PutPixels (img&, p() AS _UNSIGNED LONG)
    DIM m AS _MEM, a AS _MEM
    m = _MEMIMAGE(img&): a = _MEM(p())
    _MEMCOPY a, a.OFFSET, m.SIZE TO m, m.OFFSET
    _MEMFREE m: _MEMFREE a
END SUB

'' A picture to work on when there is none (the program run by hand).
FUNCTION TestPicture& (w&, h&)
    DIM img&, x&, y&, d&
    img& = _NEWIMAGE(w&, h&, 32)
    d& = _DEST: _DEST img&
    CLS , _RGBA32(0, 0, 0, 0)
    FOR y& = 0 TO h& - 1 STEP 10: FOR x& = 0 TO w& - 1 STEP 10
        IF ((x& + y&) \ 10) MOD 2 THEN LINE (x&, y&)-STEP(9, 9), _RGB32(x& * 255 \ w&, y& * 255 \ h&, 160), BF
    NEXT x&: NEXT y&
    CIRCLE (w& \ 2, h& \ 2), h& \ 3, _RGB32(255, 255, 255)
    PAINT (w& \ 2, h& \ 2), _RGB32(255, 220, 64), _RGB32(255, 255, 255)
    _DEST d&
    TestPicture& = img&
END FUNCTION
