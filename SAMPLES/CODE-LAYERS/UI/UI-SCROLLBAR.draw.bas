'' UI-SCROLLBAR - a scroll bar drawn by code: arrows, track, thumb - alone or beside the list it scrolls.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-SCROLLBAR.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-SCROLLBAR OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 240 180
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 240
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 180
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM sp!, thumb!, across%, arrows%, thin%, over$, tk!, length!, content%, st$, lk$
DIM w!, h!, x!, y!, bx!, by!, bw!, bh!, cw!, ch!, tl!, t0!, thl!, toff!, ast$, i%, ry!, nLines%, vis%, first%
DIM c1~&, c2~&, ink~&, rr!, ix!, iy!, c~&

' the SCROLLBAR tab
sp! = UI_clamp!(DRAW_NUM#("POS", 30), 0, 100) ' how far down / along (%)
thumb! = UI_clamp!(DRAW_NUM#("THUMB", 25), 5, 100) ' the share of the content that shows (%)
across% = (UCASE$(DRAW_IN$("ORIENT", "UP")) = "ACROSS")
arrows% = DRAW_NUM#("ARROWS", -1) <> 0
thin% = DRAW_NUM#("THIN", 0) <> 0
over$ = UCASE$(DRAW_IN$("OVER", "THUMB")) ' NONE | THUMB | ARROW 1 | ARROW 2 | TRACK
tk! = DRAW_NUM#("THICK", 14): length! = DRAW_NUM#("LENGTH", 160)
content% = DRAW_NUM#("CONTENT", -1) <> 0
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)
IF thin% THEN arrows% = 0

' the bar, alone, or along the right (bottom) side of a box of lines
IF across% THEN bw! = length!: bh! = tk! ELSE bw! = tk!: bh! = length!
IF content% THEN
    IF across% THEN cw! = length!: ch! = 90 ELSE cw! = 150: ch! = length!
    w! = cw!: h! = ch!
ELSE
    w! = bw!: h! = bh!
END IF
UI_place w!, h!, x!, y!
IF content% THEN
    UI_surface x!, y!, w!, h!, "FIELD", "NORMAL"
    IF across% THEN bx! = x! + 1: by! = y! + h! - tk! - 1: bw! = w! - 2 ELSE bx! = x! + w! - tk! - 1: by! = y! + 1: bh! = h! - 2
ELSE
    bx! = x!: by! = y!
END IF

' the content: numbered lines, as many as the thumb says show
IF content% THEN
    ink~& = UI_ink~&("FIELD", "NORMAL")
    IF across% THEN
        vis% = 6: nLines% = INT(vis% * 100 / thumb!)
        toff! = (nLines% - vis%) * (w! / vis%) * sp! / 100 ' tiles scrolled along
        FOR i% = 0 TO nLines% - 1
            ix! = x! + 4 + i% * (w! / vis%) - toff!
            IF ix! >= x! + 2 _ANDALSO ix! + w! / vis% - 6 <= x! + w! - 2 THEN
                c~& = _RGB32(80 + (i% * 37) MOD 150, 90 + (i% * 53) MOD 140, 150 + (i% * 29) MOD 100)
                UI_box ix!, y! + 6, w! / vis% - 8, h! - tk! - 14, 3, c~&, UI_lit~&(c~&, -0.3)
                UI_textin ix!, y! + 6, w! / vis% - 8, h! - tk! - 14, LTRIM$(STR$(i% + 1)), _RGB32(255, 255, 255), "C"
            END IF
        NEXT
    ELSE
        vis% = INT((h! - 6) / (UI_texth! + 2)): IF vis% < 1 THEN vis% = 1
        nLines% = INT(vis% * 100 / thumb!)
        first% = INT((nLines% - vis%) * sp! / 100) + 1
        FOR i% = 0 TO vis% - 1
            ry! = y! + 3 + i% * (UI_texth! + 2)
            UI_text x! + 6, ry!, "LINE " + LTRIM$(STR$(first% + i%)), ink~&
        NEXT
    END IF
END IF

' the track between the arrow buttons; BEVEL's is a checker of the face and white
IF across% THEN tl! = bw! ELSE tl! = bh!
t0! = 0
IF arrows% THEN tl! = tl! - 2 * tk!: t0! = tk!
IF thin% = 0 THEN
    IF lk$ = "BEVEL" THEN
        c1~& = UI.face: c2~& = UI_lit~&(UI.face, 0.75)
        IF across% THEN Checker bx! + t0!, by!, tl!, tk!, c1~&, c2~& ELSE Checker bx!, by! + t0!, tk!, tl!, c1~&, c2~&
    ELSE
        ast$ = "NORMAL": IF over$ = "TRACK" THEN ast$ = "HOVER"
        rr! = UI.radius: UI.radius = tk! / 2
        IF across% THEN UI_surface bx! + t0!, by!, tl!, tk!, "TRACK", ast$ ELSE UI_surface bx!, by! + t0!, tk!, tl!, "TRACK", ast$
        UI.radius = rr!
    END IF
END IF

' the arrow buttons
IF arrows% THEN
    FOR i% = 1 TO 2
        ast$ = "NORMAL": IF over$ = "ARROW " + LTRIM$(STR$(i%)) THEN ast$ = "HOVER"
        IF st$ = "DISABLED" THEN ast$ = "DISABLED"
        IF across% THEN ix! = bx! + (i% - 1) * (bw! - tk!): iy! = by! ELSE ix! = bx!: iy! = by! + (i% - 1) * (bh! - tk!)
        UI_surface ix!, iy!, tk!, tk!, "BUTTON", ast$
        IF across% THEN
            IF i% = 1 THEN UI_icon "LEFT", ix! + tk! / 2, iy! + tk! / 2, tk! * 0.6, UI_ink~&("BUTTON", ast$) ELSE UI_icon "RIGHT", ix! + tk! / 2, iy! + tk! / 2, tk! * 0.6, UI_ink~&("BUTTON", ast$)
        ELSE
            IF i% = 1 THEN UI_icon "UP", ix! + tk! / 2, iy! + tk! / 2, tk! * 0.6, UI_ink~&("BUTTON", ast$) ELSE UI_icon "DOWN", ix! + tk! / 2, iy! + tk! / 2, tk! * 0.6, UI_ink~&("BUTTON", ast$)
        END IF
    NEXT
END IF

' the thumb: its length is the share that shows, its place the position
thl! = tl! * thumb! / 100: IF thl! < tk! THEN thl! = tk!
toff! = t0! + (tl! - thl!) * sp! / 100
ast$ = st$: IF over$ = "THUMB" _ANDALSO st$ = "NORMAL" THEN ast$ = "HOVER"
rr! = UI.radius
IF thin% THEN ' a thin pill, half see-through
    c~& = UI_alpha~&(UI.text, 110): IF ast$ = "HOVER" THEN c~& = UI_alpha~&(UI.text, 170)
    IF across% THEN UI_box bx! + toff!, by! + tk! * 0.3, thl!, tk! * 0.4, tk! * 0.2, c~&, c~& ELSE UI_box bx! + tk! * 0.3, by! + toff!, tk! * 0.4, thl!, tk! * 0.2, c~&, c~&
ELSE
    IF lk$ <> "BEVEL" _ANDALSO lk$ <> "PIXEL" THEN UI.radius = tk! / 2 - 2
    IF lk$ = "BEVEL" _ORELSE lk$ = "PIXEL" THEN
        IF across% THEN UI_surface bx! + toff!, by!, thl!, tk!, "KNOB", ast$ ELSE UI_surface bx!, by! + toff!, tk!, thl!, "KNOB", ast$
    ELSE ' modern: inside the track, a little narrower
        IF across% THEN UI_surface bx! + toff! + 1, by! + 2, thl! - 2, tk! - 4, "KNOB", ast$ ELSE UI_surface bx! + 2, by! + toff! + 1, tk! - 4, thl! - 2, "KNOB", ast$
    END IF
END IF
UI.radius = rr!

UI_end ' UI.img onto the layer, ZOOM times bigger
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

'' A checker of single pixels: the old scroll bar track.
SUB Checker (x!, y!, w!, h!, c1~&, c2~&)
    DIM px&, py&
    UI_rect x!, y!, w!, h!, c1~&
    FOR py& = INT(y!) TO INT(y! + h!) - 1
        FOR px& = INT(x!) + (py& MOD 2) TO INT(x! + w!) - 1 STEP 2
            UI_plot px&, py&, c2~&, 1
        NEXT
    NEXT
END SUB

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
