'' DEBUG-COLORS - test pictures for colour and alpha.
''
''  TEST CARD    colour bars, a grey ramp, an alpha ramp, a circle (round = not
''               stretched) and corner marks (all four show = nothing cut off)
''  ALPHA RAMP   INK from clear to solid, numbered: does a layer's opacity, a blend
''               mode or an export keep the in-between alphas?
''  GRAY STEPS   STEPS greys, numbered 0-255: banding, gamma, a palette's reach
''  HUE SWEEP    every hue across, light to dark down
''  SWATCH       INK filling the layer, with its numbers: #RRGGBB, R G B, H S V,
''               and the 32-bit number _RGBA32 makes (what DRAW's DO_C_ values are)
''  BLEND CHECK  three see-through circles over black, grey and white: set the
''               layer's blend mode and compare
'' Run it on a layer over your picture, or alone and export it.

'$UX:INPUT SECTION "PATTERN"
'$UX:INPUT PATTERN SELECT TEST CARD|ALPHA RAMP|GRAY STEPS|HUE SWEEP|SWATCH|BLEND CHECK TEST CARD "PATTERN"
'$UX:INPUT STEPS   NUMBER 2 64 16 1 "STEPS (RAMPS)"
'$UX:INPUT LABELS  CHECK TRUE "NUMBERS"
'$UX:INPUT SECTION "COLOR"
'$UX:INPUT INK     COLOR #FF8020 "INK"
'$UX:INPUT ALPHA   RANGE 0 255 160 1 "ALPHA (SWATCH, BLEND)"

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

DIM pattern$, steps%, labels%, ink~&, al%, i%, x&, y&, x2&, w!, v%, c~&, h!, s!, b!
DIM r%, g%, bl%, t$, each%, bars~&(1 TO 7), y1&, y2&, rad!

pattern$ = UCASE$(DRAW_IN$("PATTERN", "TEST CARD"))
steps% = DRAW_NUM#("STEPS", 16): IF steps% < 2 THEN steps% = 2
labels% = DRAW_NUM#("LABELS", -1)
ink~& = HexColor~&(DRAW_IN$("INK", "#FF8020"))
al% = DRAW_NUM#("ALPHA", 160)
_FONT 8

SELECT CASE pattern$
    CASE "ALPHA RAMP"
        w! = DO_CW& / steps%: each% = INT(28 / w!) + 1 ' number every each-th step: "255" needs 24 px
        FOR i% = 0 TO steps% - 1
            v% = 255 * i% / (steps% - 1)
            LINE (i% * w!, 0)-((i% + 1) * w! - 1, DO_CH& - 1), _RGBA32(_RED32(ink~&), _GREEN32(ink~&), _BLUE32(ink~&), v%), BF
        NEXT i%
        IF labels% THEN ' the numbers after every step is drawn (a step drawn later would cover one)
            FOR i% = 0 TO steps% - 1 STEP each%
                Label i% * w! + 1, DO_CH& - 10, LTRIM$(STR$(CINT(255 * i% / (steps% - 1)))), w! * each%
            NEXT i%
        END IF
    CASE "GRAY STEPS"
        w! = DO_CW& / steps%: each% = INT(28 / w!) + 1
        FOR i% = 0 TO steps% - 1
            v% = 255 * i% / (steps% - 1)
            LINE (i% * w!, 0)-((i% + 1) * w! - 1, DO_CH& - 1), _RGB32(v%, v%, v%), BF
        NEXT i%
        IF labels% THEN ' the numbers after every step is drawn (a step drawn later would cover one)
            FOR i% = 0 TO steps% - 1 STEP each%
                Label i% * w! + 1, DO_CH& - 10, LTRIM$(STR$(CINT(255 * i% / (steps% - 1)))), w! * each%
            NEXT i%
        END IF
    CASE "HUE SWEEP"
        FOR x& = 0 TO DO_CW& - 1
            FOR y& = 0 TO DO_CH& - 1
                h! = 360 * x& / DO_CW&: b! = 1 - y& / DO_CH&
                Hsv h!, 1, b!, r%, g%, bl%
                PSET (x&, y&), _RGB32(r%, g%, bl%)
            NEXT y&
        NEXT x&
        IF labels% THEN
            FOR i% = 0 TO 5: Label DO_CW& * i% / 6 + 1, 1, LTRIM$(STR$(i% * 60)), 99: NEXT i%
        END IF
    CASE "SWATCH"
        c~& = _RGBA32(_RED32(ink~&), _GREEN32(ink~&), _BLUE32(ink~&), al%)
        LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), c~&, BF
        IF labels% THEN
            r% = _RED32(ink~&): g% = _GREEN32(ink~&): bl% = _BLUE32(ink~&)
            ToHsv r%, g%, bl%, h!, s!, b!
            y& = 4
            Label 4, y&, "HEX  #" + RIGHT$("00000" + HEX$(ink~& AND &HFFFFFF), 6) + " ALPHA" + STR$(al%), 999: y& = y& + 10
            Label 4, y&, "RGB " + STR$(r%) + STR$(g%) + STR$(bl%), 999: y& = y& + 10
            Label 4, y&, "HSV " + STR$(INT(h!)) + STR$(INT(s! * 100)) + "%" + STR$(INT(b! * 100)) + "%", 999: y& = y& + 10
            Label 4, y&, "_RGBA32 =" + STR$(c~&) + " (&H" + HEX$(c~&) + ")", 999
        END IF
    CASE "BLEND CHECK"
        LINE (0, 0)-(DO_CW& \ 3 - 1, DO_CH& - 1), _RGB32(0, 0, 0), BF
        LINE (DO_CW& \ 3, 0)-(2 * DO_CW& \ 3 - 1, DO_CH& - 1), _RGB32(128, 128, 128), BF
        LINE (2 * DO_CW& \ 3, 0)-(DO_CW& - 1, DO_CH& - 1), _RGB32(255, 255, 255), BF
        rad! = _MIN(DO_CW&, DO_CH&) * .28
        Disc DO_CW& * .42, DO_CH& * .4, rad!, _RGBA32(255, 0, 0, al%)
        Disc DO_CW& * .58, DO_CH& * .4, rad!, _RGBA32(0, 255, 0, al%)
        Disc DO_CW& * .5, DO_CH& * .62, rad!, _RGBA32(0, 0, 255, al%)
        IF labels% THEN Label 2, 2, "ALPHA" + STR$(al%), 999
    CASE ELSE ' TEST CARD
        bars~&(1) = _RGB32(192, 192, 192): bars~&(2) = _RGB32(192, 192, 0): bars~&(3) = _RGB32(0, 192, 192)
        bars~&(4) = _RGB32(0, 192, 0): bars~&(5) = _RGB32(192, 0, 192): bars~&(6) = _RGB32(192, 0, 0)
        bars~&(7) = _RGB32(0, 0, 192)
        y1& = DO_CH& * .6: y2& = DO_CH& * .8
        FOR i% = 1 TO 7
            x& = DO_CW& * (i% - 1) / 7: x2& = DO_CW& * i% / 7 - 1
            LINE (x&, 0)-(x2&, y1& - 1), bars~&(i%), BF
        NEXT i%
        FOR x& = 0 TO DO_CW& - 1 ' a grey ramp, then INK from clear to solid
            v% = 255 * x& / (DO_CW& - 1)
            LINE (x&, y1&)-(x&, y2& - 1), _RGB32(v%, v%, v%)
            LINE (x&, y2&)-(x&, DO_CH& - 1), _RGBA32(_RED32(ink~&), _GREEN32(ink~&), _BLUE32(ink~&), v%)
        NEXT x&
        rad! = _MIN(DO_CW&, DO_CH&) * .35
        CIRCLE (DO_CW& / 2, DO_CH& / 2), rad!, _RGB32(255, 255, 255)
        LINE (DO_CW& / 2 - 6, DO_CH& / 2)-(DO_CW& / 2 + 6, DO_CH& / 2), _RGB32(255, 255, 255)
        LINE (DO_CW& / 2, DO_CH& / 2 - 6)-(DO_CW& / 2, DO_CH& / 2 + 6), _RGB32(255, 255, 255)
        Corner 0, 0, 1, 1: Corner DO_CW& - 1, 0, -1, 1: Corner 0, DO_CH& - 1, 1, -1: Corner DO_CW& - 1, DO_CH& - 1, -1, -1
        IF labels% THEN
            t$ = LTRIM$(STR$(DO_CW&)) + "X" + LTRIM$(STR$(DO_CH&))
            Label (DO_CW& - LEN(t$) * 8) \ 2, DO_CH& \ 2 + 8, t$, 999
        END IF
END SELECT

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' Text on a dark box, only when it fits in w! pixels and inside the picture.
SUB Label (x!, y!, t$, w!)
    IF LEN(t$) * 8 > w! _ORELSE x! + LEN(t$) * 8 > _WIDTH THEN EXIT SUB ' (_WIDTH: of _DEST, the picture)
    COLOR _RGB32(255, 255, 255), _RGBA32(0, 0, 0, 170)
    _PRINTSTRING (x!, y!), t$
END SUB

' An L in a corner, pointing in (dx, dy = 1 or -1).
SUB Corner (x&, y&, dx%, dy%)
    LINE (x&, y&)-(x& + dx% * 9, y&), _RGB32(255, 40, 40)
    LINE (x&, y&)-(x&, y& + dy% * 9), _RGB32(255, 40, 40)
END SUB

' A filled circle, blended (PAINT can't fill a see-through colour: rows of LINE do).
SUB Disc (cx!, cy!, r!, c~&)
    DIM y&, hw!
    FOR y& = INT(cy! - r!) TO INT(cy! + r!)
        hw! = r! * r! - (y& + .5 - cy!) ^ 2
        IF hw! > 0 THEN hw! = SQR(hw!): LINE (CINT(cx! - hw!), y&)-(CINT(cx! + hw!) - 1, y&), c~&
    NEXT y&
END SUB

SUB Hsv (h!, s!, v!, r%, g%, b%)
    DIM f!, p!, q!, t!, i%, hh!
    hh! = h! - 360 * INT(h! / 360)
    i% = INT(hh! / 60): f! = hh! / 60 - i%
    p! = v! * (1 - s!): q! = v! * (1 - s! * f!): t! = v! * (1 - s! * (1 - f!))
    SELECT CASE i%
        CASE 0: r% = 255 * v!: g% = 255 * t!: b% = 255 * p!
        CASE 1: r% = 255 * q!: g% = 255 * v!: b% = 255 * p!
        CASE 2: r% = 255 * p!: g% = 255 * v!: b% = 255 * t!
        CASE 3: r% = 255 * p!: g% = 255 * q!: b% = 255 * v!
        CASE 4: r% = 255 * t!: g% = 255 * p!: b% = 255 * v!
        CASE ELSE: r% = 255 * v!: g% = 255 * p!: b% = 255 * q!
    END SELECT
END SUB

SUB ToHsv (r%, g%, b%, h!, s!, v!)
    DIM mx!, mn!, d!
    mx! = _MAX(r%, _MAX(g%, b%)) / 255: mn! = _MIN(r%, _MIN(g%, b%)) / 255
    d! = mx! - mn!: v! = mx!
    IF mx! > 0 THEN s! = d! / mx! ELSE s! = 0
    IF d! = 0 THEN
        h! = 0
    ELSEIF mx! = r% / 255 THEN
        h! = 60 * ((g% - b%) / 255 / d!)
    ELSEIF mx! = g% / 255 THEN
        h! = 60 * ((b% - r%) / 255 / d! + 2)
    ELSE
        h! = 60 * ((r% - g%) / 255 / d! + 4)
    END IF
    IF h! < 0 THEN h! = h! + 360
END SUB

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
