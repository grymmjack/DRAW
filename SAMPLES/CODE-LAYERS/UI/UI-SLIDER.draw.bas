'' UI-SLIDER - a slider drawn by code: track, fill, one or two knobs, ticks, the value or a tip.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-SLIDER.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-SLIDER OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 280 160
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 280
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 160
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM v1!, v2!, two%, label$, show$, units$, up%, knob$, ks!, tk!, ticks%, filled%, length!, st$, lk$
DIM lw!, vw!, tipH!, w!, h!, x!, y!, ax!, ay!, a0!, tl!, p1!, p2!, i%, t!, c~&, rr!, vt$, k%

' the SLIDER tab: VALUE (and VALUE2) in 0..100 along the track
v1! = UI_clamp!(DRAW_NUM#("VALUE", 40), 0, 100)
two% = DRAW_NUM#("TWO", 0) <> 0
v2! = UI_clamp!(DRAW_NUM#("VALUE2", 80), 0, 100)
IF two% _ANDALSO v2! < v1! THEN SWAP v1!, v2!
label$ = DRAW_TEXT$("LABEL", "VOLUME")
show$ = UCASE$(DRAW_IN$("SHOW", "VALUE")) ' NONE | VALUE | TIP
units$ = DRAW_TEXT$("UNITS", "%")
up% = (UCASE$(DRAW_IN$("ORIENT", "ACROSS")) = "UP")
knob$ = UCASE$(DRAW_IN$("KNOB", "ROUND")) ' ROUND | SQUARE | BAR | ARROW
ks! = DRAW_NUM#("KNOBSIZE", 16): tk! = DRAW_NUM#("TRACK", 6)
ticks% = DRAW_NUM#("TICKS", 0)
filled% = DRAW_NUM#("FILLED", -1) <> 0
length! = DRAW_NUM#("LENGTH", 200)
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)

' the room around the track: a label before it, the value after it, a tip over the knob
vt$ = LTRIM$(STR$(INT(v1!))) + units$: IF two% THEN vt$ = LTRIM$(STR$(INT(v1!))) + "-" + LTRIM$(STR$(INT(v2!))) + units$
lw! = 0: IF LEN(label$) THEN lw! = UI_textw!(label$) + 10
vw! = 0: IF show$ = "VALUE" THEN vw! = UI_textw!("100-100" + units$) + 8: IF two% = 0 THEN vw! = UI_textw!("100" + units$) + 8
tipH! = 0: IF show$ = "TIP" THEN tipH! = UI_texth! + 12
' a slider longer than the layer has room for gets shorter
IF up% THEN
    t! = UI.h - 2 * UI.margin: IF LEN(label$) THEN t! = t! - UI_texth! - 6
    IF show$ = "VALUE" THEN t! = t! - UI_texth! - 6
ELSE
    t! = UI.w - 2 * UI.margin - lw! - vw!
END IF
IF length! > t! THEN length! = t!
IF length! < ks! * 2 THEN length! = ks! * 2
IF up% THEN
    w! = ks!: IF tipH! > 0 THEN w! = ks! + UI_textw!("100" + units$) + 18
    IF lw! > w! THEN w! = lw!
    h! = length!: IF LEN(label$) THEN h! = h! + UI_texth! + 6
    IF show$ = "VALUE" THEN h! = h! + UI_texth! + 6
ELSE
    w! = lw! + length! + vw!
    h! = ks!: IF ticks% > 0 THEN h! = h! + 8
    h! = h! + tipH!: IF h! < UI_texth! THEN h! = UI_texth!
END IF
UI_place w!, h!, x!, y!

' the track: ax, ay = its start, tl = its length (the knob's half stays inside at each end)
IF up% THEN
    ax! = x! + w! / 2: IF tipH! > 0 THEN ax! = x! + ks! / 2 ' the track down the middle (left of a tip)
    a0! = y! + h! - ks! / 2: IF show$ = "VALUE" THEN a0! = a0! - UI_texth! - 6
    tl! = length! - ks!
    ay! = a0!
    IF LEN(label$) THEN UI_label ax! - 40, y!, 80, UI_texth!, label$, "PANEL", st$, "C"
ELSE
    ax! = x! + lw! + ks! / 2: ay! = y! + tipH! + ks! / 2
    tl! = length! - ks!
    IF LEN(label$) THEN UI_label x!, ay! - UI_texth! / 2, lw! - 10, UI_texth!, label$, "PANEL", st$, "L"
END IF
p1! = tl! * v1! / 100: p2! = tl! * v2! / 100
rr! = UI.radius
IF rr! > tk! / 2 THEN UI.radius = tk! / 2
IF up% THEN
    UI_surface ax! - tk! / 2, a0! - tl! - ks! / 4, tk!, tl! + ks! / 2, "TRACK", st$
    IF filled% THEN
        IF two% THEN UI_surface ax! - tk! / 2, a0! - p2!, tk!, p2! - p1!, "FILL", st$ ELSE UI_surface ax! - tk! / 2, a0! - p1!, tk!, p1! + ks! / 4, "FILL", st$
    END IF
ELSE
    UI_surface ax! - ks! / 4, ay! - tk! / 2, tl! + ks! / 2, tk!, "TRACK", st$
    IF filled% THEN
        IF two% THEN UI_surface ax! + p1!, ay! - tk! / 2, p2! - p1!, tk!, "FILL", st$ ELSE UI_surface ax! - ks! / 4, ay! - tk! / 2, p1! + ks! / 4, tk!, "FILL", st$
    END IF
END IF
UI.radius = rr!

' tick marks beside the track
IF ticks% > 0 THEN
    c~& = UI_mix~&(UI.text, UI.face, 0.35)
    FOR i% = 0 TO ticks%
        t! = tl! * i% / ticks%
        IF up% THEN UI_rect ax! + ks! / 2 + 2, a0! - t!, 4, 1, c~& ELSE UI_rect ax! + t!, ay! + ks! / 2 + 2, 1, 4, c~&
    NEXT
END IF

' the knob(s)
FOR k% = 1 TO 1 - two%
    IF k% = 1 THEN t! = p1! ELSE t! = p2!
    IF up% THEN DrawKnob ax!, a0! - t!, ks!, knob$, up%, st$ ELSE DrawKnob ax! + t!, ay!, ks!, knob$, up%, st$
NEXT

' the value: after the track, or in a tip over the knob
IF show$ = "VALUE" THEN
    IF up% THEN UI_label ax! - 40, a0! + ks! / 2 + 4, 80, UI_texth!, vt$, "PANEL", st$, "C" ELSE UI_label x! + w! - vw! + 4, ay! - UI_texth! / 2, vw! - 4, UI_texth!, vt$, "PANEL", st$, "R"
ELSEIF show$ = "TIP" THEN
    vt$ = LTRIM$(STR$(INT(v1!))) + units$
    IF up% THEN Tip ax! + ks! / 2 + 6, a0! - p1!, vt$, -1 ELSE Tip ax! + p1!, ay! - ks! / 2 - 4, vt$, 0
END IF

UI_end ' UI.img onto the layer, ZOOM times bigger
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

'' A knob at (cx, cy): ROUND, SQUARE, BAR (long across the track), ARROW (points at it).
SUB DrawKnob (cx!, cy!, ks!, shape$, up%, st$)
    DIM rr!, kw!, kh!, f~&, e~&
    rr! = UI.radius
    SELECT CASE shape$
        CASE "SQUARE"
            IF UI.radius > ks! / 4 THEN UI.radius = ks! / 4
            UI_surface cx! - ks! / 2, cy! - ks! / 2, ks!, ks!, "KNOB", st$
        CASE "BAR"
            kw! = ks! * 0.55: kh! = ks! * 1.3
            IF up% THEN SWAP kw!, kh!
            IF UI.radius > kw! / 3 THEN UI.radius = kw! / 3
            UI_surface cx! - kw! / 2, cy! - kh! / 2, kw!, kh!, "KNOB", st$
        CASE "ARROW" ' a pentagon: a box with a point toward the track
            f~& = UI_face~&("KNOB", st$): e~& = UI.edge
            IF RTRIM$(UI.look) = "NEON" THEN f~& = UI_mix~&(f~&, _RGB32(0, 0, 0), 0.7): e~& = UI.accent
            IF up% THEN
                UI_PX!(1) = cx! - ks! / 2: UI_PY!(1) = cy!: UI_PX!(2) = cx!: UI_PY!(2) = cy! - ks! / 2
                UI_PX!(3) = cx! + ks! / 2: UI_PY!(3) = cy! - ks! / 2: UI_PX!(4) = cx! + ks! / 2: UI_PY!(4) = cy! + ks! / 2: UI_PX!(5) = cx!: UI_PY!(5) = cy! + ks! / 2
            ELSE
                UI_PX!(1) = cx! - ks! / 2: UI_PY!(1) = cy! - ks! / 2: UI_PX!(2) = cx! + ks! / 2: UI_PY!(2) = cy! - ks! / 2
                UI_PX!(3) = cx! + ks! / 2: UI_PY!(3) = cy!: UI_PX!(4) = cx!: UI_PY!(4) = cy! + ks! / 2: UI_PX!(5) = cx! - ks! / 2: UI_PY!(5) = cy!
            END IF
            UI_poly 5, f~&
            Outline 5, e~&
        CASE ELSE ' ROUND
            UI.radius = ks! / 2
            UI_surface cx! - ks! / 2, cy! - ks! / 2, ks!, ks!, "KNOB", st$
    END SELECT
    UI.radius = rr!
END SUB

'' The polygon UI_PX / UI_PY's edges as lines (UI_poly moves nothing: it is still there).
SUB Outline (n%, c~&)
    DIM i%, j%
    FOR i% = 1 TO n%
        j% = i% + 1: IF j% > n% THEN j% = 1
        UI_seg UI_PX!(i%), UI_PY!(i%), UI_PX!(j%), UI_PY!(j%), 1, c~&
    NEXT
END SUB

'' A small tip with t$ in it, pointing down at (px, py) - or left, when side% is set.
SUB Tip (px!, py!, t$, side%)
    DIM tw!, th!, bx!, by!, f~&
    tw! = UI_textw!(t$) + 10: th! = UI_texth! + 4
    IF side% THEN bx! = px! + 5: by! = py! - th! / 2 ELSE bx! = px! - tw! / 2: by! = py! - th! - 5
    UI_surface bx!, by!, tw!, th!, "TIP", "NORMAL"
    f~& = UI_face~&("TIP", "NORMAL")
    IF RTRIM$(UI.look) = "NEON" THEN f~& = UI_alpha~&(UI_mix~&(f~&, _RGB32(0, 0, 0), 0.8), 235)
    IF side% THEN UI_tri bx! + 1, py! - 4, bx! + 1, py! + 4, px!, py!, f~& ELSE UI_tri px! - 4, by! + th! - 1, px! + 4, by! + th! - 1, px!, py!, f~&
    UI_label bx!, by!, tw!, th!, t$, "TIP", "NORMAL", "C"
END SUB

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
