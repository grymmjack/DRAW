'' LEARN 02 - INPUTS: every kind of '$UX:INPUT line, and the exact text each one
'' hands the program.
''
'' A line is   '$UX:INPUT NAME TYPE arguments "LABEL"
''
''   RANGE  min max default step     a slider             -> "12", "0.5"
''   NUMBER min max default step     a number box         -> "5"
''   CHECK  TRUE|FALSE               a checkbox           -> "-1" (on) or "0"
''   SWITCH TRUE|FALSE               a switch             -> "-1" or "0"
''   SELECT a|b|c default            a dropdown           -> "b"
''   RADIO  a|b|c default            radio buttons        -> "a"
''   COLOR  #RRGGBB                  a swatch + hex field -> "#FF8800"
''   TEXT   "default"                a text box           -> the text
''   FILE   filter / FOLDER          a path + "..." browse -> the path
''   KEY    "CTRL+K"                 press a key          -> "CTRL+K"
''   SECTION "TITLE"                 a heading that folds the lines after it
''
'' The bottom of the picture lists each DRAW_<NAME> as the program got it -
'' change a control and watch its line. Every value arrives as TEXT: VAL() it for
'' a number (DRAW_NUM# does), compare it for a choice.
'' Next: 03-LAYOUT (drawing at any size).

'$UX:INPUT SECTION "SHAPES"
'$UX:INPUT SHAPE  SELECT CIRCLE|SQUARE|DIAMOND|STAR CIRCLE "SHAPE"
'$UX:INPUT COUNT  NUMBER 1 12 5 1 "COUNT"
'$UX:INPUT SIZE   RANGE 4 40 18 1 "SIZE"
'$UX:INPUT LAYOUT RADIO ROW|RING|ZIGZAG ROW "LAYOUT"
'$UX:INPUT FILLED CHECK TRUE "FILLED"
'$UX:INPUT GLOW   SWITCH FALSE "GLOW"
'$UX:INPUT SECTION "COLORS"
'$UX:INPUT INK    COLOR #40C0FF "INK"
'$UX:INPUT PAPER  COLOR #182030 "PAPER"
'$UX:INPUT SECTION "TEXT AND PATHS"
'$UX:INPUT CAPTION TEXT "EVERY INPUT" "CAPTION"
'$UX:INPUT PICTURE FILE "*.png" "A FILE"
'$UX:INPUT PLACE  FOLDER "A FOLDER"
'$UX:INPUT HOTKEY KEY "CTRL+K" "A KEY"

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 360 300
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 360
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 300
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM shape$, count%, size!, layout$, filled%, glow%, ink~&, paper~&, caption$
DIM i%, cx!, cy!, a!, top&, listY&, nm$(1 TO 12), y&

' Numbers: DRAW_NUM#. Choices and text: DRAW_IN$. A checkbox is -1 / 0, so
' DRAW_NUM# gives a value IF can test directly.
shape$ = UCASE$(DRAW_IN$("SHAPE", "CIRCLE"))
count% = DRAW_NUM#("COUNT", 5)
size! = DRAW_NUM#("SIZE", 18)
layout$ = UCASE$(DRAW_IN$("LAYOUT", "ROW"))
filled% = DRAW_NUM#("FILLED", -1)
glow% = DRAW_NUM#("GLOW", 0)
ink~& = HexColor~&(DRAW_IN$("INK", "#40C0FF"))
paper~& = HexColor~&(DRAW_IN$("PAPER", "#182030"))
caption$ = DRAW_TEXT$("CAPTION", "EVERY INPUT") ' (text that may be empty: DRAW_TEXT$)

LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), paper~&, BF

' the caption
_FONT 16
COLOR ink~&, _RGBA32(0, 0, 0, 0)
_PRINTSTRING ((DO_CW& - _PRINTWIDTH(caption$)) \ 2, 6), caption$

' the shapes: COUNT of them, SIZE big, placed by LAYOUT
top& = 28: listY& = DO_CH& - 12 * 10 - 6
FOR i% = 1 TO count%
    SELECT CASE layout$
        CASE "RING"
            a! = 6.2832 * (i% - 1) / count% - 1.5708
            cx! = DO_CW& / 2 + COS(a!) * (listY& - top&) * .32
            cy! = (top& + listY&) / 2 + SIN(a!) * (listY& - top&) * .32
        CASE "ZIGZAG"
            cx! = DO_CW& * i% / (count% + 1)
            cy! = (top& + listY&) / 2 + (size! * .8) * (1 - 2 * (i% MOD 2))
        CASE ELSE ' ROW
            cx! = DO_CW& * i% / (count% + 1)
            cy! = (top& + listY&) / 2
    END SELECT
    IF glow% THEN ' outlines around it, fainter as they go out (never PAINT a see-through colour:
        FOR a! = 1 TO 6 '  the blended outline no longer matches it, and the PAINT floods everything)
            DrawShape shape$, cx!, cy!, size! + a!, _RGBA32(_RED32(ink~&), _GREEN32(ink~&), _BLUE32(ink~&), 120 - a! * 18), 0
        NEXT a!
    END IF
    DrawShape shape$, cx!, cy!, size!, ink~&, filled%
NEXT i%

' what each input sent, word for word
nm$(1) = "SHAPE": nm$(2) = "COUNT": nm$(3) = "SIZE": nm$(4) = "LAYOUT"
nm$(5) = "FILLED": nm$(6) = "GLOW": nm$(7) = "INK": nm$(8) = "PAPER"
nm$(9) = "CAPTION": nm$(10) = "PICTURE": nm$(11) = "PLACE": nm$(12) = "HOTKEY"
LINE (0, listY& - 4)-(DO_CW& - 1, DO_CH& - 1), _RGBA32(0, 0, 0, 160), BF
_FONT 8
FOR i% = 1 TO 12
    y& = listY& + (i% - 1) * 10
    COLOR _RGB32(150, 160, 180): _PRINTSTRING (6, y&), "DRAW_" + nm$(i%)
    COLOR _RGB32(255, 255, 255): _PRINTSTRING (6 + 14 * 8, y&), LEFT$(Shown$(ENVIRON$("DRAW_" + nm$(i%))), (DO_CW& - 124) \ 8)
NEXT i%

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' A value as shown in the list: quoted, (NOT SET) when the program runs alone.
FUNCTION Shown$ (v$)
    IF LEN(v$) = 0 THEN Shown$ = "(NOT SET)" ELSE Shown$ = CHR$(34) + v$ + CHR$(34)
END FUNCTION

SUB DrawShape (shape$, cx!, cy!, r!, c~&, filled%)
    DIM k%, n%, a!, rr!, x1!, y1!, x2!, y2!
    SELECT CASE shape$
        CASE "SQUARE"
            IF filled% THEN LINE (cx! - r!, cy! - r!)-(cx! + r!, cy! + r!), c~&, BF ELSE LINE (cx! - r!, cy! - r!)-(cx! + r!, cy! + r!), c~&, B
        CASE "DIAMOND", "STAR"
            ' a polygon: 4 points for a diamond, 10 (in and out) for a star
            n% = 4: IF shape$ = "STAR" THEN n% = 10
            FOR k% = 0 TO n%
                IF shape$ = "STAR" THEN
                    a! = 6.2832 * k% / 10 - 1.5708: rr! = _IIF(k% MOD 2, r! * .45, r!)
                ELSE
                    a! = 6.2832 * k% / n% - 1.5708: rr! = r!
                END IF
                x2! = cx! + COS(a!) * rr!: y2! = cy! + SIN(a!) * rr!
                IF k% > 0 THEN LINE (x1!, y1!)-(x2!, y2!), c~&
                x1! = x2!: y1! = y2!
            NEXT k%
            IF filled% THEN FillFrom cx!, cy!, c~&
        CASE ELSE ' CIRCLE
            CIRCLE (cx!, cy!), r!, c~&
            IF filled% THEN FillFrom cx!, cy!, c~&
    END SELECT
END SUB

' PAINT the inside of an outline drawn in c~& (the outline is the border).
SUB FillFrom (x!, y!, c~&)
    PAINT (x!, y!), c~&, c~&
END SUB

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
