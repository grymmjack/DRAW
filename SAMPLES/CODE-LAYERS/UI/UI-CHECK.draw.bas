'' UI-CHECK - check boxes, radio buttons, switches or toggle buttons drawn by code, one a line.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-CHECK.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-CHECK OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 260 150
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 260
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 150
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM kind$, items$, mark$, over%, focus%, group$, across%, textLeft%, bs!, gap!, st$, lk$
DIM it$(1 TO 64), n%, i%, isOn%(1 TO 64), isOff%(1 TO 64), t$, iw!, rh!, tw!, w!, h!, x!, y!, pad!, top!
DIM cx!, cy!, ist$, rr!, kw!, ink~&, mk~&, bx!, tx!, maxW!, tot!, kd$

' the CHECKS tab: one item a line; *ON  -GREYED
kind$ = UCASE$(DRAW_IN$("KIND", "CHECK")) ' CHECK | RADIO | SWITCH | TOGGLE
items$ = DRAW_TEXT$("ITEMS", "*WI-FI\nBLUETOOTH\n*SOUND\n-AIRPLANE MODE")
mark$ = UCASE$(DRAW_IN$("MARK", "CHECK")) ' CHECK | CROSS | DOT | FILL
over% = DRAW_NUM#("OVER", 0): focus% = DRAW_NUM#("FOCUS", 0)
group$ = DRAW_TEXT$("GROUP", "OPTIONS")
across% = (UCASE$(DRAW_IN$("ORIENT", "DOWN")) = "ACROSS")
textLeft% = (UCASE$(DRAW_IN$("SIDE", "TEXT RIGHT")) = "TEXT LEFT")
bs! = DRAW_NUM#("BOX", 14): gap! = DRAW_NUM#("GAP", 6)
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)

' the items: * and - in front, either order
n% = 0
FOR i% = 1 TO UI_wrap%(items$, 100000, it$())
    t$ = it$(i%)
    IF LEN(LTRIM$(t$)) THEN
        n% = n% + 1: isOn%(n%) = 0: isOff%(n%) = 0
        DO WHILE LEFT$(t$, 1) = "*" _ORELSE LEFT$(t$, 1) = "-"
            IF LEFT$(t$, 1) = "*" THEN isOn%(n%) = -1 ELSE isOff%(n%) = -1
            t$ = MID$(t$, 2)
        LOOP
        it$(n%) = LTRIM$(t$)
    END IF
NEXT

' measure: the mark's width (a switch is wider), a row's height, the widest text
kw! = bs!: IF kind$ = "SWITCH" THEN kw! = INT(bs! * 1.8)
rh! = bs!: IF UI_texth! > rh! THEN rh! = UI_texth!
IF kind$ = "TOGGLE" THEN rh! = UI_texth! + 10
maxW! = 0: tot! = 0
FOR i% = 1 TO n%
    IF kind$ = "TOGGLE" THEN iw! = UI_textw!(it$(i%)) + 20 ELSE iw! = kw! + 6 + UI_textw!(it$(i%))
    IF iw! > maxW! THEN maxW! = iw!
    tot! = tot! + iw!
NEXT
IF kind$ = "TOGGLE" THEN gap! = 0 ' toggle buttons sit side by side, one joined bar
IF across% THEN
    IF kind$ = "TOGGLE" THEN w! = tot! ELSE w! = tot! + (n% - 1) * gap! * 2
    h! = rh!
ELSE
    w! = maxW!: h! = n% * rh! + (n% - 1) * gap!
END IF

' a group box around them, its title on top
pad! = 0: top! = 0
IF LEN(group$) THEN pad! = 10: top! = UI_texth! + 4
UI_place w! + 2 * pad!, h! + 2 * pad! + top!, x!, y!
IF LEN(group$) THEN
    UI_surface x!, y!, w! + 2 * pad!, h! + 2 * pad! + top!, "PANEL", "NORMAL"
    UI_bold x! + pad!, y! + 6, w!, UI_texth!, group$, UI_ink~&("PANEL", "NORMAL"), "L"
END IF
cx! = x! + pad!: cy! = y! + pad! + top!
rr! = UI.radius

FOR i% = 1 TO n%
    ' this item's state: greyed > the keyboard > the mouse > the STATE
    ist$ = st$
    IF i% = over% THEN ist$ = "HOVER"
    IF i% = focus% THEN ist$ = "FOCUSED"
    IF isOff%(i%) THEN ist$ = "DISABLED"
    ink~& = UI_ink~&("PANEL", ist$)
    tw! = UI_textw!(it$(i%))
    IF textLeft% _ANDALSO kind$ <> "TOGGLE" THEN
        IF across% THEN tx! = cx!: bx! = cx! + tw! + 6 ELSE tx! = cx!: bx! = cx! + w! - kw!
    ELSE
        bx! = cx!: tx! = cx! + kw! + 6
    END IF
    SELECT CASE kind$
        CASE "TOGGLE" ' joined buttons: only the outer corners round
            iw! = tw! + 20
            IF across% = 0 THEN iw! = w!
            IF n% = 1 THEN
                UI.corners = 15
            ELSEIF i% = 1 THEN
                IF across% THEN UI.corners = 9 ELSE UI.corners = 3
            ELSEIF i% = n% THEN
                IF across% THEN UI.corners = 6 ELSE UI.corners = 12
            ELSE
                UI.corners = 0
            END IF
            kd$ = "BUTTON": IF isOn%(i%) THEN kd$ = "PRIMARY"
            IF isOn%(i%) _ANDALSO lk$ = "BEVEL" THEN kd$ = "BUTTON": IF ist$ = st$ THEN ist$ = "PRESSED"
            UI_surface cx!, cy!, iw!, rh!, kd$, ist$
            UI.corners = 15
            UI_label cx!, cy!, iw!, rh!, it$(i%), kd$, ist$, "C"
        CASE "RADIO"
            IF lk$ = "BEVEL" THEN ' a round well, lit from the top left
                UI_disc bx! + bs! / 2, cy! + rh! / 2, bs! / 2 - 0.5, UI_face~&("FIELD", ist$)
                UI_arc bx! + bs! / 2, cy! + rh! / 2, bs! / 2 - 1, 135, 315, 1.5, UI_lit~&(UI.face, -0.5)
                UI_arc bx! + bs! / 2, cy! + rh! / 2, bs! / 2 - 1, 315, 495, 1.5, UI_lit~&(UI.face, 0.8)
                IF isOn%(i%) THEN UI_disc bx! + bs! / 2, cy! + rh! / 2, bs! * 0.2, UI_ink~&("FIELD", ist$)
            ELSE
                UI.radius = bs! / 2
                UI_surface bx!, cy! + (rh! - bs!) / 2, bs!, bs!, "FIELD", ist$
                IF isOn%(i%) THEN
                    UI_surface bx!, cy! + (rh! - bs!) / 2, bs!, bs!, "FILL", ist$
                    UI_disc bx! + bs! / 2, cy! + rh! / 2, bs! * 0.2, UI_on~&(UI.accent)
                END IF
                UI.radius = rr!
            END IF
        CASE "SWITCH" ' a pill track and a round knob: on = right, in the accent
            UI.radius = bs! / 2
            IF isOn%(i%) THEN kd$ = "FILL" ELSE kd$ = "TRACK"
            UI_surface bx!, cy! + (rh! - bs!) / 2, kw!, bs!, kd$, ist$
            IF lk$ = "BEVEL" THEN UI.radius = 0
            IF isOn%(i%) THEN tot! = bx! + kw! - bs! + 2 ELSE tot! = bx! + 2
            UI_surface tot!, cy! + (rh! - bs!) / 2 + 2, bs! - 4, bs! - 4, "KNOB", ist$
            UI.radius = rr!
        CASE ELSE ' CHECK
            IF UI.radius > bs! / 4 THEN UI.radius = bs! / 4 ' a box stays a box
            UI_surface bx!, cy! + (rh! - bs!) / 2, bs!, bs!, "FIELD", ist$
            IF isOn%(i%) THEN
                mk~& = UI_ink~&("FIELD", ist$)
                IF lk$ <> "BEVEL" _ANDALSO (mark$ = "CHECK" _ORELSE mark$ = "CROSS") THEN
                    UI_surface bx!, cy! + (rh! - bs!) / 2, bs!, bs!, "FILL", ist$
                    mk~& = UI_on~&(UI.accent)
                END IF
                SELECT CASE mark$
                    CASE "CROSS": UI_icon "CLOSE", bx! + bs! / 2, cy! + rh! / 2, bs! * 0.85, mk~&
                    CASE "DOT": UI_disc bx! + bs! / 2, cy! + rh! / 2, bs! * 0.2, UI.accent
                    CASE "FILL": UI_box bx! + 3, cy! + (rh! - bs!) / 2 + 3, bs! - 6, bs! - 6, UI.radius / 2, UI.accent, UI.accent
                    CASE ELSE: UI_icon "CHECK", bx! + bs! / 2, cy! + rh! / 2, bs! * 0.95, mk~&
                END SELECT
            END IF
            UI.radius = rr!
    END SELECT
    IF kind$ <> "TOGGLE" THEN UI_labelc tx!, cy!, tw!, rh!, it$(i%), ink~&, ist$, "L"
    IF across% THEN
        IF kind$ = "TOGGLE" THEN cx! = cx! + tw! + 20 ELSE cx! = cx! + kw! + 6 + tw! + gap! * 2
    ELSE
        cy! = cy! + rh! + gap!
    END IF
NEXT

UI_end ' UI.img onto the layer, ZOOM times bigger
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
