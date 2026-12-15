'' LEARN 03 - LAYOUT: drawing that fits any canvas.
''
'' DRAW runs the program with the canvas size (COMMAND$(2) x COMMAND$(3), also
'' DRAW_DO_CW x DRAW_DO_CH). A different document, a frame of a sprite sheet, a
'' CODE EFFECT preview: the size changes. So work in parts of the size, not in
'' fixed pixels:
''
''     margin = DO_CW * 5 / 100          ' 5% of the width
''     boxW   = (DO_CW - 2 * margin) * W / 100
''     x      = margin + (room - boxW) * 0.5   ' 0 = left, 0.5 = middle, 1 = right
''
'' The ANCHOR picks where the box sits (0, 0.5 or 1 across and down). Make the
'' document bigger or smaller (Image > Canvas Size) and the layer redraws to fit.
'' '$DRAW:SIZE below is only the size this file opens at on its own.
'' Next: 04-HTML-FORM (a form written in HTML).

'$UX:INPUT SECTION "BOX"
'$UX:INPUT ANCHOR SELECT TOP-LEFT|TOP|TOP-RIGHT|LEFT|MIDDLE|RIGHT|BOTTOM-LEFT|BOTTOM|BOTTOM-RIGHT MIDDLE "ANCHOR"
'$UX:INPUT BOXW   RANGE 5 100 40 1 "WIDTH %"
'$UX:INPUT BOXH   RANGE 5 100 40 1 "HEIGHT %"
'$UX:INPUT SQUARE CHECK FALSE "KEEP IT SQUARE"
'$UX:INPUT MARGIN RANGE 0 25 6 1 "MARGIN %"
'$UX:INPUT SECTION "GUIDES"
'$UX:INPUT GUIDES CHECK TRUE "MARGIN + MIDDLE LINES"
'$UX:INPUT THIRDS CHECK FALSE "RULE OF THIRDS"
'$UX:INPUT NUMBERS CHECK TRUE "SHOW THE NUMBERS"
'$UX:INPUT BOXCOLOR COLOR #FF7040 "BOX"
'$UX:INPUT GUIDECOLOR COLOR #50D0FF "GUIDES"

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

DIM anchor$, ax!, ay!, mx&, my&, roomW&, roomH&, bw&, bh&, bx&, by&
DIM boxC~&, guideC~&, faint~&, i%, t$, lx&

anchor$ = UCASE$(DRAW_IN$("ANCHOR", "MIDDLE"))
boxC~& = HexColor~&(DRAW_IN$("BOXCOLOR", "#FF7040"))
guideC~& = HexColor~&(DRAW_IN$("GUIDECOLOR", "#50D0FF"))
faint~& = _RGBA32(_RED32(guideC~&), _GREEN32(guideC~&), _BLUE32(guideC~&), 110)

' the anchor as two fractions: 0 = left / top, .5 = middle, 1 = right / bottom
ax! = .5: ay! = .5
IF INSTR(anchor$, "LEFT") THEN ax! = 0
IF INSTR(anchor$, "RIGHT") THEN ax! = 1
IF LEFT$(anchor$, 3) = "TOP" THEN ay! = 0
IF LEFT$(anchor$, 6) = "BOTTOM" THEN ay! = 1

' the margin is a part of the SMALLER side, so it looks the same both ways
mx& = _MIN(DO_CW&, DO_CH&) * DRAW_NUM#("MARGIN", 6) / 100: my& = mx&
roomW& = DO_CW& - 2 * mx&: roomH& = DO_CH& - 2 * my&
bw& = roomW& * DRAW_NUM#("BOXW", 40) / 100
bh& = roomH& * DRAW_NUM#("BOXH", 40) / 100
IF DRAW_NUM#("SQUARE", 0) THEN bw& = _MIN(bw&, bh&): bh& = bw&
bx& = mx& + (roomW& - bw&) * ax!
by& = my& + (roomH& - bh&) * ay!

' guides first, the box over them
IF DRAW_NUM#("GUIDES", -1) THEN
    LINE (mx&, my&)-(DO_CW& - 1 - mx&, DO_CH& - 1 - my&), guideC~&, B
    LINE (DO_CW& \ 2, 0)-(DO_CW& \ 2, DO_CH& - 1), faint~&, , &HF0F0 ' dashed: a line style
    LINE (0, DO_CH& \ 2)-(DO_CW& - 1, DO_CH& \ 2), faint~&, , &HF0F0
END IF
IF DRAW_NUM#("THIRDS", 0) THEN
    FOR i% = 1 TO 2
        LINE (DO_CW& * i% \ 3, 0)-(DO_CW& * i% \ 3, DO_CH& - 1), faint~&, , &HAAAA
        LINE (0, DO_CH& * i% \ 3)-(DO_CW& - 1, DO_CH& * i% \ 3), faint~&, , &HAAAA
    NEXT i%
END IF
LINE (bx&, by&)-(bx& + bw& - 1, by& + bh& - 1), _RGBA32(_RED32(boxC~&), _GREEN32(boxC~&), _BLUE32(boxC~&), 150), BF
LINE (bx&, by&)-(bx& + bw& - 1, by& + bh& - 1), boxC~&, B

IF DRAW_NUM#("NUMBERS", -1) THEN
    _FONT 8
    COLOR _RGB32(255, 255, 255), _RGBA32(0, 0, 0, 170)
    t$ = LTRIM$(STR$(DO_CW&)) + " X" + STR$(DO_CH&) + " CANVAS"
    _PRINTSTRING (2, DO_CH& - 9), t$
    t$ = "BOX" + STR$(bx&) + "," + STR$(by&) + " " + LTRIM$(STR$(bw&)) + "X" + LTRIM$(STR$(bh&))
    ' the box's label inside it when it fits, else above / below it
    ' (kept inside the canvas: x no further right than its width allows)
    lx& = _MAX(0, _MIN(bx&, DO_CW& - _PRINTWIDTH(t$)))
    IF _PRINTWIDTH(t$) <= bw& - 4 _ANDALSO bh& >= 12 THEN
        _PRINTSTRING (bx& + 2, by& + 2), t$
    ELSEIF by& >= 10 THEN
        _PRINTSTRING (lx&, by& - 9), t$
    ELSE
        _PRINTSTRING (lx&, by& + bh& + 1), t$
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
