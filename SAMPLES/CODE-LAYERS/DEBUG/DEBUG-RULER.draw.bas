'' DEBUG-RULER - rulers, a grid, guides and a crosshair: where things are, in pixels.
''
'' Put it on top while you place things (in a code layer of your own or by hand):
''  - rulers along the edges, a tick every STEP pixels, a number every LABEL ticks
''  - a grid every GRID pixels - or the document's own grid (DRAW_DO_GRD_W / _H)
''  - the middle lines, thirds, a safe-area margin
''  - a crosshair at X, Y with its coordinates (key X / Y on frames to follow a thing)
'' Turn the layer's opacity down, or hide it, when done. Nothing here changes pixels
'' below: it is all on its own see-through layer.

'$UX:INPUT SECTION "RULERS"
'$UX:INPUT RULERS SELECT ALL SIDES|TOP + LEFT|NONE TOP + LEFT "RULERS"
'$UX:INPUT STEP   NUMBER 2 100 10 1 "TICK EVERY (PX)"
'$UX:INPUT LABEL  NUMBER 1 20 5 1 "A NUMBER EVERY (TICKS)"
'$UX:INPUT SECTION "GRID"
'$UX:INPUT GRID   SELECT NONE|EVERY|DOCUMENT GRID EVERY "GRID"
'$UX:INPUT GRIDW  NUMBER 2 256 16 1 "GRID WIDTH"
'$UX:INPUT GRIDH  NUMBER 2 256 16 1 "GRID HEIGHT"
'$UX:INPUT DOTS   CHECK FALSE "DOTS, NOT LINES"
'$UX:INPUT SECTION "GUIDES"
'$UX:INPUT MIDDLE CHECK TRUE "MIDDLE LINES"
'$UX:INPUT THIRDS CHECK FALSE "THIRDS"
'$UX:INPUT SAFE   RANGE 0 25 0 1 "SAFE MARGIN %"
'$UX:INPUT SECTION "CROSSHAIR"
'$UX:INPUT CROSS  CHECK TRUE "CROSSHAIR"
'$UX:INPUT X      NUMBER 0 4096 100 1 "X"
'$UX:INPUT Y      NUMBER 0 4096 60 1 "Y"
'$UX:INPUT SECTION "COLORS"
'$UX:INPUT INK    COLOR #40E0FF "LINES"
'$UX:INPUT ALPHA  RANGE 20 255 140 1 "LINE ALPHA"
'$UX:INPUT HAIR   COLOR #FF4060 "CROSSHAIR"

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

DIM rulers$, stp%, lab%, grid$, gw%, gh%, dots%, ink~&, al%, lc~&, faint~&, hair~&
DIM x&, y&, i&, t%, m&, t$, cx&, cy&, tx&, ty&

rulers$ = UCASE$(DRAW_IN$("RULERS", "TOP + LEFT"))
stp% = _MAX(2, DRAW_NUM#("STEP", 10))
lab% = _MAX(1, DRAW_NUM#("LABEL", 5))
grid$ = UCASE$(DRAW_IN$("GRID", "EVERY"))
gw% = DRAW_NUM#("GRIDW", 16): gh% = DRAW_NUM#("GRIDH", 16)
IF grid$ = "DOCUMENT GRID" THEN gw% = DRAW_NUM#("DO_GRD_W", 8): gh% = DRAW_NUM#("DO_GRD_H", 8)
IF gw% < 2 THEN gw% = 2 ' (never step by 0: a FOR ... STEP 0 never ends)
IF gh% < 2 THEN gh% = 2
dots% = DRAW_NUM#("DOTS", 0)
ink~& = HexColor~&(DRAW_IN$("INK", "#40E0FF"))
al% = DRAW_NUM#("ALPHA", 140)
lc~& = _RGBA32(_RED32(ink~&), _GREEN32(ink~&), _BLUE32(ink~&), al%)
faint~& = _RGBA32(_RED32(ink~&), _GREEN32(ink~&), _BLUE32(ink~&), al% \ 2)
hair~& = HexColor~&(DRAW_IN$("HAIR", "#FF4060"))

' the grid
IF grid$ <> "NONE" THEN
    IF dots% THEN
        FOR y& = 0 TO DO_CH& - 1 STEP gh%
            FOR x& = 0 TO DO_CW& - 1 STEP gw%
                PSET (x&, y&), lc~&
            NEXT x&
        NEXT y&
    ELSE
        FOR x& = gw% TO DO_CW& - 1 STEP gw%: LINE (x&, 0)-(x&, DO_CH& - 1), faint~&: NEXT x&
        FOR y& = gh% TO DO_CH& - 1 STEP gh%: LINE (0, y&)-(DO_CW& - 1, y&), faint~&: NEXT y&
    END IF
END IF

' guides
IF DRAW_NUM#("MIDDLE", -1) THEN
    LINE (DO_CW& \ 2, 0)-(DO_CW& \ 2, DO_CH& - 1), lc~&, , &HF0F0
    LINE (0, DO_CH& \ 2)-(DO_CW& - 1, DO_CH& \ 2), lc~&, , &HF0F0
END IF
IF DRAW_NUM#("THIRDS", 0) THEN
    FOR t% = 1 TO 2
        LINE (DO_CW& * t% \ 3, 0)-(DO_CW& * t% \ 3, DO_CH& - 1), lc~&, , &HCCCC
        LINE (0, DO_CH& * t% \ 3)-(DO_CW& - 1, DO_CH& * t% \ 3), lc~&, , &HCCCC
    NEXT t%
END IF
m& = _MIN(DO_CW&, DO_CH&) * DRAW_NUM#("SAFE", 0) / 100
IF m& > 0 THEN LINE (m&, m&)-(DO_CW& - 1 - m&, DO_CH& - 1 - m&), _RGBA32(255, 200, 60, al%), B

' rulers: a band, ticks (long at each numbered one), the numbers
_FONT 8
IF rulers$ <> "NONE" THEN
    LINE (0, 0)-(DO_CW& - 1, 11), _RGBA32(0, 0, 0, 150), BF
    LINE (0, 12)-(11, DO_CH& - 1), _RGBA32(0, 0, 0, 150), BF
    IF rulers$ = "ALL SIDES" THEN
        LINE (0, DO_CH& - 12)-(DO_CW& - 1, DO_CH& - 1), _RGBA32(0, 0, 0, 150), BF
        LINE (DO_CW& - 12, 12)-(DO_CW& - 1, DO_CH& - 13), _RGBA32(0, 0, 0, 150), BF
    END IF
    COLOR _RGB32(230, 230, 230), _RGBA32(0, 0, 0, 0)
    FOR i& = 0 TO _MAX(DO_CW&, DO_CH&) STEP stp%
        t% = _IIF((i& \ stp%) MOD lab% = 0, 6, 3)
        IF i& < DO_CW& THEN
            LINE (i&, 0)-(i&, t% - 1), ink~&
            IF rulers$ = "ALL SIDES" THEN LINE (i&, DO_CH& - t%)-(i&, DO_CH& - 1), ink~&
            IF t% = 6 _ANDALSO i& > 0 THEN Num i&, i& + 2, 3
        END IF
        IF i& < DO_CH& _ANDALSO i& >= 12 THEN
            LINE (0, i&)-(t% - 1, i&), ink~&
            IF rulers$ = "ALL SIDES" THEN LINE (DO_CW& - t%, i&)-(DO_CW& - 1, i&), ink~&
            IF t% = 6 THEN Num i&, 1, i& + 1 ' (written small: a 3-digit number fits the band below its tick)
        END IF
    NEXT i&
END IF

' the crosshair and where it is
IF DRAW_NUM#("CROSS", -1) THEN
    cx& = DRAW_NUM#("X", 100): cy& = DRAW_NUM#("Y", 60)
    LINE (cx&, 0)-(cx&, DO_CH& - 1), _RGBA32(_RED32(hair~&), _GREEN32(hair~&), _BLUE32(hair~&), 110)
    LINE (0, cy&)-(DO_CW& - 1, cy&), _RGBA32(_RED32(hair~&), _GREEN32(hair~&), _BLUE32(hair~&), 110)
    CIRCLE (cx&, cy&), 4, hair~&
    t$ = LTRIM$(STR$(cx&)) + "," + LTRIM$(STR$(cy&))
    tx& = cx& + 6: ty& = cy& + 6
    IF tx& + LEN(t$) * 8 > DO_CW& THEN tx& = cx& - 6 - LEN(t$) * 8
    IF ty& + 8 > DO_CH& THEN ty& = cy& - 14
    COLOR _RGB32(255, 255, 255), _RGBA32(0, 0, 0, 190): _PRINTSTRING (tx&, ty&), t$
END IF

' the size, bottom left (clear of the left ruler)
t$ = LTRIM$(STR$(DO_CW&)) + "X" + LTRIM$(STR$(DO_CH&))
COLOR _RGB32(255, 255, 255), _RGBA32(0, 0, 0, 190)
_PRINTSTRING (_IIF(rulers$ = "NONE", 1, 13), DO_CH& - _IIF(rulers$ = "ALL SIDES", 21, 9)), t$

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' A ruler number in a 3x5 pixel font (8x8 letters would not fit the band).
SUB Num (v&, x&, y&)
    STATIC glyph$(9), ready%
    DIM s$, i%, d%, r%, c%, bits$
    IF ready% = 0 THEN ' each digit: 5 rows of 3 pixels, 1 = on
        glyph$(0) = "111101101101111": glyph$(1) = "010110010010111": glyph$(2) = "111001111100111"
        glyph$(3) = "111001111001111": glyph$(4) = "101101111001001": glyph$(5) = "111100111001111"
        glyph$(6) = "111100111101111": glyph$(7) = "111001010010010": glyph$(8) = "111101111101111"
        glyph$(9) = "111101111001111": ready% = -1
    END IF
    s$ = LTRIM$(STR$(v&))
    FOR i% = 1 TO LEN(s$)
        d% = VAL(MID$(s$, i%, 1)): bits$ = glyph$(d%)
        FOR r% = 0 TO 4
            FOR c% = 0 TO 2
                IF MID$(bits$, r% * 3 + c% + 1, 1) = "1" THEN PSET (x& + (i% - 1) * 4 + c%, y& + r%), _RGB32(235, 235, 235)
            NEXT c%
        NEXT r%
    NEXT i%
END SUB

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
