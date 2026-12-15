'' LEARN 08 - IMAGES: a picture file on the layer - fitted, filled, tiled, sharp.
''
''  - A FILE input gives a path. A relative one is from the program's folder:
''    DRAW runs the program there, and tells it the folder too (DRAW_S_PN).
''  - _LOADIMAGE(f$, 32) loads it (< -1 = it loaded). Free it when done.
''  - _PUTIMAGE (x1, y1)-(x2, y2), img& draws it scaled. QB64 scales with the
''    nearest pixel by default: pixel art stays sharp. A whole-number SCALE keeps
''    every pixel the same size.
''  - No file, or a file that won't load: say so ON the picture and still exit 0 -
''    a missing picture is the user's to fix, not an error in the program.
''
'' The default is the butterfly in SAMPLES (two folders up). Pick any picture with
'' the "..." button. (BORDER, not FRAME: an input can't take the name of one of
'' DRAW's own values - DRAW_FRAME is the animation frame. 10-FRAMES uses it.)
'' Next: 09-RANDOM.

'$UX:INPUT SECTION "PICTURE"
'$UX:INPUT PICTURE FILE "*.png;*.jpg;*.gif;*.bmp" "PICTURE"
'$UX:INPUT FIT     SELECT FIT|FILL|STRETCH|CENTER|TILE FIT "FIT"
'$UX:INPUT SCALE   RANGE 1 8 1 1 "SCALE (CENTER / TILE)"
'$UX:INPUT WHOLE   CHECK TRUE "WHOLE PIXELS (FIT / FILL)"
'$UX:INPUT SECTION "LOOK"
'$UX:INPUT ALPHA   RANGE 0 255 255 1 "ALPHA"
'$UX:INPUT TINT    COLOR #FFFFFF "TINT (WHITE = NONE)"
'$UX:INPUT BORDER  NUMBER 0 16 0 1 "BORDER (PIXELS)"
'$UX:INPUT BORDERCOLOR COLOR #F0E0B0 "BORDER COLOR"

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

DIM f$, fit$, sc%, whole%, alpha%, tint~&, fw%, fc~&, img&, iw&, ih&
DIM k!, w&, h&, x&, y&, ax&, ay&, aw&, ah&, m AS _MEM, o AS _OFFSET, p~&, last AS _OFFSET

f$ = DRAW_IN$("PICTURE", "../../BUTTERFLY-DAZZLEDRAW.PNG") ' none picked: the butterfly
fit$ = UCASE$(DRAW_IN$("FIT", "FIT"))
sc% = DRAW_NUM#("SCALE", 1): IF sc% < 1 THEN sc% = 1
whole% = DRAW_NUM#("WHOLE", -1)
alpha% = DRAW_NUM#("ALPHA", 255)
tint~& = HexColor~&(DRAW_IN$("TINT", "#FFFFFF"))
fw% = DRAW_NUM#("BORDER", 0)
fc~& = HexColor~&(DRAW_IN$("BORDERCOLOR", "#F0E0B0"))

' a relative path: from the program's folder
IF LEN(f$) _ANDALSO LEFT$(f$, 1) <> "/" _ANDALSO MID$(f$, 2, 1) <> ":" THEN f$ = ENVIRON$("DRAW_S_PN") + f$
IF LEN(f$) _ANDALSO _FILEEXISTS(f$) THEN img& = _LOADIMAGE(f$, 32)
IF img& >= -1 THEN ' nothing to show: say why, on the picture
    _FONT 8: COLOR _RGB32(255, 220, 120), _RGBA32(0, 0, 0, 200)
    IF LEN(ENVIRON$("DRAW_PICTURE")) = 0 THEN ' (none picked: the default was missing)
        _PRINTSTRING (4, 4), "PICK A PICTURE (PICTURE ...)"
    ELSE
        _PRINTSTRING (4, 4), "CAN'T LOAD:": _PRINTSTRING (4, 14), LEFT$(f$, DO_CW& \ 8 - 1)
    END IF
    GOTO done
END IF
iw& = _WIDTH(img&): ih& = _HEIGHT(img&)

' the area inside the border
ax& = fw%: ay& = fw%: aw& = DO_CW& - 2 * fw%: ah& = DO_CH& - 2 * fw%
IF aw& < 1 _ORELSE ah& < 1 THEN GOTO done

' the look first, on the picture itself: tint (multiply) and alpha, with _MEM
IF tint~& <> _RGB32(255, 255, 255) _ORELSE alpha% < 255 THEN
    m = _MEMIMAGE(img&): o = m.OFFSET: last = m.OFFSET + m.SIZE
    DO WHILE o < last
        p~& = _MEMGET(m, o, _UNSIGNED LONG)
        p~& = _RGBA32(_RED32(p~&) * _RED32(tint~&) \ 255, _GREEN32(p~&) * _GREEN32(tint~&) \ 255, _BLUE32(p~&) * _BLUE32(tint~&) \ 255, _ALPHA32(p~&) * alpha% \ 255)
        _MEMPUT m, o, p~&
        o = o + 4
    LOOP
    _MEMFREE m
END IF

SELECT CASE fit$
    CASE "STRETCH" ' the whole area, its shape changed
        _PUTIMAGE (ax&, ay&)-(ax& + aw& - 1, ay& + ah& - 1), img&
    CASE "CENTER", "TILE"
        w& = iw& * sc%: h& = ih& * sc%
        IF fit$ = "CENTER" THEN
            x& = ax& + (aw& - w&) \ 2: y& = ay& + (ah& - h&) \ 2
            _PUTIMAGE (x&, y&)-(x& + w& - 1, y& + h& - 1), img&
        ELSE
            FOR y& = ay& TO ay& + ah& - 1 STEP h&
                FOR x& = ax& TO ax& + aw& - 1 STEP w&
                    _PUTIMAGE (x&, y&)-(x& + w& - 1, y& + h& - 1), img&
                NEXT x&
            NEXT y&
        END IF
    CASE ELSE ' FIT (all of it shows) / FILL (no gaps; some is cut off)
        IF fit$ = "FILL" THEN k! = _MAX(aw& / iw&, ah& / ih&) ELSE k! = _MIN(aw& / iw&, ah& / ih&)
        IF whole% _ANDALSO k! >= 1 THEN ' a whole number: FIT rounds down, FILL up
            IF fit$ = "FILL" THEN k! = -INT(-k!) ELSE k! = INT(k!)
        END IF
        w& = iw& * k!: h& = ih& * k!
        x& = ax& + (aw& - w&) \ 2: y& = ay& + (ah& - h&) \ 2
        _PUTIMAGE (x&, y&)-(x& + w& - 1, y& + h& - 1), img&
END SELECT
_FREEIMAGE img&

done:
' the border last: drawing over the picture's edges (TILE and FILL spill into it)
IF fw% > 0 THEN
    LINE (0, 0)-(DO_CW& - 1, fw% - 1), fc~&, BF
    LINE (0, DO_CH& - fw%)-(DO_CW& - 1, DO_CH& - 1), fc~&, BF
    LINE (0, 0)-(fw% - 1, DO_CH& - 1), fc~&, BF
    LINE (DO_CW& - fw%, 0)-(DO_CW& - 1, DO_CH& - 1), fc~&, BF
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
