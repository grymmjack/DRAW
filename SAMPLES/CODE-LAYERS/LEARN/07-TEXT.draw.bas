'' LEARN 07 - TEXT: fonts, lines, alignment, outline and shadow.
''
''  - The built-in fonts: _FONT 8 (8x8) and _FONT 16 (8x16). Always there.
''  - A TTF / OTF: _LOADFONT(file$, size, "MONOSPACE") gives a handle (> 0 when it
''    loaded). DRAW tells the program where DRAW is (DRAW_D_PN), so DRAW's own
''    ASSETS/FONTS can be used by name; FONTFILE takes any font file you pick.
''  - A <textarea> gives several lines: the value has real line breaks (CHR$(10)).
''  - _PRINTWIDTH(t$) measures a line in the current font: that is how alignment
''    works. Outline = the text drawn 8 times around, then once on top.
''
'' The form is 07-TEXT.html (a textarea, a dropdown with groups, a file picker).
'' Next: 08-IMAGES.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 320 180
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 180
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

CONST MAXL = 40
DIM words$, fontName$, fontFile$, fsize%, fh&, alignH$, alignV$, gap%, pad%
DIM ink~&, edge~&, outline%, shadow%, shadC~&, box%, boxC~&, boxA%
DIM lines$(1 TO MAXL), n%, i%, c$, tw&, th&, x&, y&, lh&, note$

words$ = DRAW_TEXT$("WORDS", "HELLO" + CHR$(10) + "CODE LAYERS")
fontName$ = UCASE$(DRAW_IN$("FONT", "8X16"))
fontFile$ = DRAW_IN$("FONTFILE", "")
fsize% = DRAW_NUM#("SIZE", 16)
alignH$ = UCASE$(DRAW_IN$("ALIGN", "CENTER"))
alignV$ = UCASE$(DRAW_IN$("VALIGN", "MIDDLE"))
gap% = DRAW_NUM#("GAP", 2)
pad% = DRAW_NUM#("PAD", 8)
ink~& = HexColor~&(DRAW_IN$("INK", "#FFFFFF"))
outline% = DRAW_NUM#("OUTLINE", -1)
edge~& = HexColor~&(DRAW_IN$("EDGE", "#203060"))
shadow% = DRAW_NUM#("SHADOW", 2)
shadC~& = HexColor~&(DRAW_IN$("SHADOWCOLOR", "#000000"))
box% = DRAW_NUM#("BOX", 0)
boxC~& = HexColor~&(DRAW_IN$("BOXCOLOR", "#4060C0"))
boxA% = DRAW_NUM#("BOXALPHA", 160)

' the font: a file you picked, else one of DRAW's by name, else a built-in one
fh& = 0
IF LEN(fontFile$) THEN fh& = LoadFont&(fontFile$, fsize%): IF fh& <= 0 THEN note$ = "CAN'T LOAD " + fontFile$
IF fh& <= 0 THEN
    SELECT CASE fontName$
        CASE "8X8": fh& = 8
        CASE "8X16": fh& = 16
        CASE "PICO-8": fh& = LoadFont&(ENVIRON$("DRAW_D_PN") + "ASSETS/FONTS/PICO-8.ttf", fsize%)
        CASE "TINY5": fh& = LoadFont&(ENVIRON$("DRAW_D_PN") + "ASSETS/FONTS/Tiny5-Regular.ttf", fsize%)
        CASE "PUBLIC PIXEL": fh& = LoadFont&(ENVIRON$("DRAW_D_PN") + "ASSETS/FONTS/RETRO/PublicPixel.ttf", fsize%)
        CASE "UNSCII": fh& = LoadFont&(ENVIRON$("DRAW_D_PN") + "ASSETS/FONTS/RETRO/unscii-16.ttf", fsize%)
        CASE "MIXELATE": fh& = LoadFont&(ENVIRON$("DRAW_D_PN") + "ASSETS/FONTS/MIXELATE.TTF", fsize%)
        CASE "HYPERSPACE": fh& = LoadFont&(ENVIRON$("DRAW_D_PN") + "ASSETS/FONTS/VECTORISH/Hyperspace.otf", fsize%)
        CASE "ALAGARD": fh& = LoadFont&(ENVIRON$("DRAW_D_PN") + "ASSETS/FONTS/AMIGA/alagard.ttf", fsize%)
    END SELECT
    IF fh& <= 0 THEN fh& = 16: IF LEN(note$) = 0 _ANDALSO fontName$ <> "8X16" THEN note$ = "NO FONT " + fontName$ + " (RUN BY HAND? SET DRAW_D_PN)"
END IF
_FONT fh&

' PICO-8's font draws its letters on the LOWER case keys (its capitals are symbols)
IF fontName$ = "PICO-8" _ANDALSO LEN(fontFile$) = 0 THEN words$ = LCASE$(words$)

' split the text into lines at each line break
n% = 1
FOR i% = 1 TO LEN(words$)
    c$ = MID$(words$, i%, 1)
    IF c$ = CHR$(10) THEN
        IF n% < MAXL THEN n% = n% + 1
    ELSEIF c$ <> CHR$(13) THEN
        lines$(n%) = lines$(n%) + c$
    END IF
NEXT i%

' the block's size: the widest line, and the lines' heights
lh& = _FONTHEIGHT + gap%
tw& = 0
FOR i% = 1 TO n%
    IF _PRINTWIDTH(lines$(i%)) > tw& THEN tw& = _PRINTWIDTH(lines$(i%))
NEXT i%
th& = n% * lh& - gap%

' where the block's top goes
SELECT CASE alignV$
    CASE "TOP": y& = pad%
    CASE "BOTTOM": y& = DO_CH& - pad% - th&
    CASE ELSE: y& = (DO_CH& - th&) \ 2
END SELECT

IF box% THEN ' a see-through box behind the block
    x& = BlockX&(tw&, alignH$, pad%)
    LINE (x& - pad% \ 2 - 2, y& - pad% \ 2 - 2)-(x& + tw& + pad% \ 2 + 2, y& + th& + pad% \ 2 + 2), _RGBA32(_RED32(boxC~&), _GREEN32(boxC~&), _BLUE32(boxC~&), boxA%), BF
END IF

FOR i% = 1 TO n%
    ' each line aligned on its own inside the block's side of the canvas
    SELECT CASE alignH$
        CASE "LEFT": x& = pad%
        CASE "RIGHT": x& = DO_CW& - pad% - _PRINTWIDTH(lines$(i%))
        CASE ELSE: x& = (DO_CW& - _PRINTWIDTH(lines$(i%))) \ 2
    END SELECT
    FancyText x&, y&, lines$(i%), ink~&, outline%, edge~&, shadow%, shadC~&
    y& = y& + lh&
NEXT i%

IF LEN(note$) THEN ' say what went wrong ON the picture: the program still worked
    _FONT 8: COLOR _RGB32(255, 90, 90), _RGBA32(0, 0, 0, 200)
    _PRINTSTRING (0, 0), LEFT$(note$, DO_CW& \ 8)
END IF

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' A font file at a size, or 0 when it is not there / can't be read.
FUNCTION LoadFont& (f$, size%)
    IF _FILEEXISTS(f$) = 0 THEN EXIT FUNCTION
    LoadFont& = _LOADFONT(f$, size%, "MONOSPACE")
END FUNCTION

FUNCTION BlockX& (w&, alignH$, pad%)
    DIM cw&
    cw& = VAL(COMMAND$(2)): IF cw& < 1 THEN cw& = 320
    SELECT CASE alignH$
        CASE "LEFT": BlockX& = pad%
        CASE "RIGHT": BlockX& = cw& - pad% - w&
        CASE ELSE: BlockX& = (cw& - w&) \ 2
    END SELECT
END FUNCTION

' Text with a shadow (sh pixels down-right) and an outline, then the ink on top.
SUB FancyText (x&, y&, t$, ink~&, outline%, edge~&, sh%, shadC~&)
    DIM dx%, dy%
    _PRINTMODE _KEEPBACKGROUND
    IF sh% > 0 THEN
        COLOR shadC~&
        IF outline% THEN ' the shadow of the outlined shape
            FOR dy% = -1 TO 1: FOR dx% = -1 TO 1: _PRINTSTRING (x& + sh% + dx%, y& + sh% + dy%), t$: NEXT dx%, dy%
        ELSE
            _PRINTSTRING (x& + sh%, y& + sh%), t$
        END IF
    END IF
    IF outline% THEN
        COLOR edge~&
        FOR dy% = -1 TO 1: FOR dx% = -1 TO 1: IF dx% <> 0 _ORELSE dy% <> 0 THEN _PRINTSTRING (x& + dx%, y& + dy%), t$
        NEXT dx%, dy%
    END IF
    COLOR ink~&: _PRINTSTRING (x&, y&), t$
END SUB

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
