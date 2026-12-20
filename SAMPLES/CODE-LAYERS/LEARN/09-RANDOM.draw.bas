'' LEARN 09 - RANDOM: random, but the same every time.
''
'' A code layer runs again whenever a value changes, the document opens, the size
'' changes... If it used RANDOMIZE TIMER the picture would jump each time. So take
'' a SEED from the form:
''
''     RANDOMIZE USING seed     ' the same seed -> the same RND numbers, every run
''
'' Change SEED and you get a new arrangement; leave it and it stays put.
''
'' The LAYER PROPERTIES bar's RANDOM / GO moves the values toward random ones. In
'' 09-RANDOM.html the SEED row has random="off": GO leaves it alone, so GO changes
'' the LOOK (colours, sizes) while the arrangement stays. Take random="off" away
'' and GO shuffles the arrangement too.
'' Next: 10-FRAMES.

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

DIM seed&, count%, kind$, minS!, maxS!, c1~&, c2~&, c3~&, spread!, alphaV%, sky%
DIM i%, x!, y!, s!, a!, c~&, r%

seed& = DRAW_NUM#("SEED", 1234)
count% = DRAW_NUM#("COUNT", 120)
kind$ = UCASE$(DRAW_IN$("KIND", "CONFETTI"))
minS! = DRAW_NUM#("MINSIZE", 2)
maxS! = DRAW_NUM#("MAXSIZE", 7): IF maxS! < minS! THEN SWAP minS!, maxS!
c1~& = HexColor~&(DRAW_IN$("COLOR1", "#FF4080"))
c2~& = HexColor~&(DRAW_IN$("COLOR2", "#40C0FF"))
c3~& = HexColor~&(DRAW_IN$("COLOR3", "#FFE040"))
spread! = DRAW_NUM#("SPREAD", 100) / 100 ' 100% = all over, less = toward the middle
alphaV% = DRAW_NUM#("ALPHA", 255)
sky% = DRAW_NUM#("SKY", 0)

RANDOMIZE USING seed& ' the line that makes it repeatable

IF sky% THEN LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), _RGB32(10, 12, 30), BF
FOR i% = 1 TO count%
    ' every RND is used in the same order each run: same seed, same picture
    x! = DO_CW& / 2 + (RND - .5) * DO_CW& * spread!
    y! = DO_CH& / 2 + (RND - .5) * DO_CH& * spread!
    s! = minS! + RND * (maxS! - minS!)
    a! = RND * 6.28318
    r% = INT(RND * 3)
    c~& = _IIF(r% = 0, c1~&, _IIF(r% = 1, c2~&, c3~&))
    c~& = _RGBA32(_RED32(c~&), _GREEN32(c~&), _BLUE32(c~&), alphaV%)
    SELECT CASE kind$
        CASE "STARS" ' a dot and a little cross, the bigger ones with longer arms
            PSET (x!, y!), c~&
            IF s! > (minS! + maxS!) / 2 THEN
                LINE (x! - s! / 2, y!)-(x! + s! / 2, y!), c~&
                LINE (x!, y! - s! / 2)-(x!, y! + s! / 2), c~&
            END IF
        CASE "BUBBLES"
            CIRCLE (x!, y!), s!, c~&
            PSET (x! - s! * .4, y! - s! * .4), _RGBA32(255, 255, 255, alphaV%)
        CASE "STROKES" ' short lines at random angles
            LINE (x! - COS(a!) * s!, y! - SIN(a!) * s!)-(x! + COS(a!) * s!, y! + SIN(a!) * s!), c~&
        CASE ELSE ' CONFETTI: little turned rectangles
            Confetti x!, y!, s!, a!, c~&
    END SELECT
NEXT i%

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' A rectangle s long and s/2 wide, turned by a, filled by drawing lines across it.
SUB Confetti (x!, y!, s!, a!, c~&)
    DIM t!, ca!, sa!
    ca! = COS(a!): sa! = SIN(a!)
    FOR t! = -s! / 4 TO s! / 4 STEP .5
        LINE (x! - ca! * s! / 2 - sa! * t!, y! - sa! * s! / 2 + ca! * t!)-(x! + ca! * s! / 2 - sa! * t!, y! + sa! * s! / 2 + ca! * t!), c~&
    NEXT t!
END SUB

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
