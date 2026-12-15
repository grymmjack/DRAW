'' LEARN 04 - HTML FORM: the same values as '$UX:INPUT lines, from a form written in
'' HTML. This program has no '$UX:INPUT lines at all: 04-HTML-FORM.html beside it is
'' its form (DRAW finds it by the name), with LEARN.css and 04-HTML-FORM.css for the
'' look. Open the .html in a web browser and it shows there too.
''
'' In the HTML, every control with a name= is an input:
''     <input type="range" name="POINTS" min="3" max="24" value="5">
'' reaches this program as DRAW_POINTS, exactly like an '$UX:INPUT line would.
'' What HTML adds: any layout, segmented buttons, show-if / enable-if, {expressions}
'' in text, status hints, tooltips, your own CSS. Read the comments in the .html.
''
'' The picture: a badge (a star, a seal, a shield, a ribbon) with a gradient, an
'' outline, a shadow and a word on it. The shape is filled by FillPoly, a scanline
'' fill (no PAINT: see 02-INPUTS for why PAINT and see-through colours don't mix).
'' Next: 05-ALPHA (see-through pixels).

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 240 240
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 240
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 240
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

CONST MAXP = 200
DIM SHARED px!(MAXP), py!(MAXP), np%
DIM shape$, points%, depth!, turn!, c1~&, c2~&, edge~&, edgeW%, shadow%, shDist!
DIM words$, wordC~&, cx!, cy!, r!, s!, k%, steps%, t!, w&, tmp&, sc!

shape$ = UCASE$(DRAW_IN$("SHAPE", "STAR"))
points% = DRAW_NUM#("POINTS", 5)
depth! = DRAW_NUM#("DEPTH", 45) / 100 ' how far in a star's inner points go
turn! = DRAW_NUM#("TURN", 0)
c1~& = HexColor~&(DRAW_IN$("INNER", "#FFE070"))
c2~& = HexColor~&(DRAW_IN$("OUTER", "#E07010"))
edge~& = HexColor~&(DRAW_IN$("EDGE", "#402000"))
edgeW% = DRAW_NUM#("EDGEW", 2)
shadow% = DRAW_NUM#("SHADOW", -1)
shDist! = DRAW_NUM#("SHADOWDIST", 6)
words$ = DRAW_TEXT$("WORDS", "NEW!") ' (DRAW_TEXT$: an empty WORDS stays empty)
wordC~& = HexColor~&(DRAW_IN$("WORDCOLOR", "#401800"))

cx! = DO_CW& / 2: cy! = DO_CH& / 2
r! = _MIN(DO_CW&, DO_CH&) / 2 - edgeW% - 2
IF shadow% THEN r! = r! - shDist! / 2: cx! = cx! - shDist! / 4: cy! = cy! - shDist! / 4

' the shadow: the shape once, see-through black, moved down and right
IF shadow% THEN
    MakeShape shape$, cx! + shDist!, cy! + shDist!, r!, points%, depth!, turn!
    FillPoly _RGBA32(0, 0, 0, 90)
END IF
' the outline: the shape a little bigger, in the edge colour
IF edgeW% > 0 THEN
    MakeShape shape$, cx!, cy!, r! + edgeW%, points%, depth!, turn!
    FillPoly edge~&
END IF
' the gradient: the shape smaller and smaller, OUTER colour to INNER colour
steps% = 32
FOR k% = 0 TO steps% - 1
    t! = k% / (steps% - 1): s! = 1 - t! * .92
    MakeShape shape$, cx!, cy!, r! * s!, points%, depth!, turn!
    FillPoly MixColor~&(c2~&, c1~&, t!)
NEXT k%

' the words in the middle, 16 px letters made bigger with _PUTIMAGE
IF LEN(words$) THEN
    _FONT 16
    w& = _PRINTWIDTH(words$)
    tmp& = _NEWIMAGE(w&, 16, 32)
    _DEST tmp&: CLS , _RGBA32(0, 0, 0, 0)
    _FONT 16: COLOR wordC~&, _RGBA32(0, 0, 0, 0): _PRINTSTRING (0, 0), words$
    _DEST OUTPUT_IMAGE&
    sc! = INT(_MIN(r! * 1.1 / w&, r! * .5 / 16) * 2) / 2 ' whole or half sizes stay crisp
    IF sc! < 1 THEN sc! = 1
    _PUTIMAGE (cx! - w& * sc! / 2, cy! - 8 * sc!)-STEP(w& * sc! - 1, 16 * sc! - 1), tmp&
    _FREEIMAGE tmp&
END IF

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' The outline of the shape into px! / py! (np% corners).
SUB MakeShape (shape$, cx!, cy!, r!, points%, depth!, turn!)
    DIM k%, a!, rr!, n%, start!
    start! = (turn! - 90) * 3.14159 / 180 ' the first point straight up, then TURN
    np% = 0
    SELECT CASE shape$
        CASE "SEAL" ' a round seal with POINTS * 2 small teeth
            n% = _MAX(12, points% * 4)
            FOR k% = 0 TO n% - 1
                a! = start! + 6.28318 * k% / n%
                rr! = r! * _IIF(k% MOD 2, 1 - (1 - depth!) * .25, 1)
                AddPt cx! + COS(a!) * rr!, cy! + SIN(a!) * rr!
            NEXT k%
        CASE "SHIELD" ' flat top, straight down, then curving in to a point
            AddPt cx! - r! * .8, cy! - r! * .85
            AddPt cx! + r! * .8, cy! - r! * .85
            FOR k% = 0 TO 12 ' the right side: t = 0 at the top of the curve, 1 at the point
                a! = k% / 12
                AddPt cx! + r! * .8 * (1 - a! * a!), cy! - r! * .1 + r! * 1.1 * a!
            NEXT k%
            FOR k% = 11 TO 0 STEP -1 ' the left side, back up
                a! = k% / 12
                AddPt cx! - r! * .8 * (1 - a! * a!), cy! - r! * .1 + r! * 1.1 * a!
            NEXT k%
        CASE "RIBBON" ' a banner with notched ends
            AddPt cx! - r!, cy! - r! * .3
            AddPt cx! + r!, cy! - r! * .3
            AddPt cx! + r! * (.75 + depth! * .25), cy!
            AddPt cx! + r!, cy! + r! * .3
            AddPt cx! - r!, cy! + r! * .3
            AddPt cx! - r! * (.75 + depth! * .25), cy!
        CASE ELSE ' STAR: POINTS points, the inner corners DEPTH of the way in
            FOR k% = 0 TO points% * 2 - 1
                a! = start! + 3.14159 * k% / points%
                rr! = r! * _IIF(k% MOD 2, depth!, 1)
                AddPt cx! + COS(a!) * rr!, cy! + SIN(a!) * rr!
            NEXT k%
    END SELECT
END SUB

SUB AddPt (x!, y!)
    IF np% > MAXP THEN EXIT SUB
    px!(np%) = x!: py!(np%) = y!: np% = np% + 1
END SUB

' Fill the polygon in px! / py! (even-odd): each row, where the edges cross it.
SUB FillPoly (c~&)
    DIM y&, i%, j%, n%, xs!(MAXP), t!, ymin!, ymax!, a!, b!
    ymin! = py!(0): ymax! = py!(0)
    FOR i% = 1 TO np% - 1
        IF py!(i%) < ymin! THEN ymin! = py!(i%)
        IF py!(i%) > ymax! THEN ymax! = py!(i%)
    NEXT i%
    FOR y& = INT(ymin!) TO INT(ymax!) + 1
        n% = 0
        FOR i% = 0 TO np% - 1
            j% = (i% + 1) MOD np%
            a! = py!(i%): b! = py!(j%)
            IF (a! <= y& + .5 _ANDALSO b! > y& + .5) _ORELSE (b! <= y& + .5 _ANDALSO a! > y& + .5) THEN
                xs!(n%) = px!(i%) + (y& + .5 - a!) / (b! - a!) * (px!(j%) - px!(i%)): n% = n% + 1
            END IF
        NEXT i%
        ' sort the crossings, then fill between each pair
        FOR i% = 1 TO n% - 1
            t! = xs!(i%): j% = i% - 1
            DO WHILE j% >= 0
                IF xs!(j%) <= t! THEN EXIT DO
                xs!(j% + 1) = xs!(j%): j% = j% - 1
            LOOP
            xs!(j% + 1) = t!
        NEXT i%
        FOR i% = 0 TO n% - 2 STEP 2
            IF xs!(i% + 1) - xs!(i%) >= .5 THEN LINE (CINT(xs!(i%)), y&)-(CINT(xs!(i% + 1)) - 1, y&), c~&
        NEXT i%
    NEXT y&
END SUB

FUNCTION MixColor~& (a~&, b~&, t!)
    MixColor~& = _RGB32(_RED32(a~&) + (_RED32(b~&) - _RED32(a~&)) * t!, _GREEN32(a~&) + (_GREEN32(b~&) - _GREEN32(a~&)) * t!, _BLUE32(a~&) + (_BLUE32(b~&) - _BLUE32(a~&)) * t!)
END FUNCTION

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
