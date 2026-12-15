'' UI-TOOLBAR - a toolbar drawn by code: icon buttons, dividers, pressed / greyed / under the mouse.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-TOOLBAR.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-TOOLBAR OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 320 160
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 160
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM items$, onList$, overList$, offList$, across%, bs!, isz!, gap!, labels%, bar%, quiet%
DIM tok$(1 TO 64), n%, i%, nb%, nd%, bw!, bh!, along!, pad!, w!, h!, x!, y!, cx!, cy!, st$, nm$
DIM ink~&, dw!, ox!, lo~&, hi~&, sc!

' the TOOLBAR tab: icon names with spaces between, | for a divider
items$ = UCASE$(DRAW_TEXT$("ITEMS", "NEW OPEN SAVE | CUT COPY PASTE | UNDO REDO"))
onList$ = " " + UCASE$(DRAW_TEXT$("ON", "SAVE")) + " " '   pressed
overList$ = " " + UCASE$(DRAW_TEXT$("OVER", "COPY")) + " " ' the mouse over
offList$ = " " + UCASE$(DRAW_TEXT$("OFF", "REDO")) + " " '  greyed out
across% = (UCASE$(DRAW_IN$("ORIENT", "ACROSS")) <> "DOWN")
bs! = DRAW_NUM#("BTN", 28): isz! = DRAW_NUM#("ICONSIZE", 16): gap! = DRAW_NUM#("GAP", 2)
labels% = DRAW_NUM#("LABELS", 0) <> 0
bar% = DRAW_NUM#("BAR", -1) <> 0
quiet% = DRAW_NUM#("QUIET", -1) <> 0

' the tokens: icon names and | (a | stuck to a name counts too)
n% = 0
FOR i% = 1 TO UI_split%(items$, " ", tok$())
    nm$ = LTRIM$(RTRIM$(tok$(i%)))
    IF LEN(nm$) THEN n% = n% + 1: tok$(n%) = nm$
NEXT

' the size of a button (taller with a name under the icon), the bar around them all
bw! = bs!: bh! = bs!
IF labels% THEN
    bh! = bs! + UI_texth! - 2
    FOR i% = 1 TO n%
        IF tok$(i%) <> "|" _ANDALSO UI_textw!(tok$(i%)) + 6 > bw! THEN bw! = UI_textw!(tok$(i%)) + 6
    NEXT
END IF
dw! = gap! * 2 + 6 ' a divider's room
FOR i% = 1 TO n%
    IF tok$(i%) = "|" THEN nd% = nd% + 1 ELSE nb% = nb% + 1
NEXT
IF across% THEN along! = nb% * bw! + (nb% - 1) * gap! + nd% * dw! ELSE along! = nb% * bh! + (nb% - 1) * gap! + nd% * dw!
pad! = 0: IF bar% THEN pad! = 4
' too long for the layer: everything smaller, to fit
IF across% THEN sc! = (UI.w - 2 * UI.margin - 2 * pad!) / along! ELSE sc! = (UI.h - 2 * UI.margin - 2 * pad!) / along!
IF sc! < 1 _ANDALSO sc! > 0 THEN
    bw! = INT(bw! * sc!): bh! = INT(bh! * sc!): bs! = INT(bs! * sc!): isz! = isz! * sc!: gap! = INT(gap! * sc!): dw! = INT(dw! * sc!)
    IF across% THEN along! = nb% * bw! + (nb% - 1) * gap! + nd% * dw! ELSE along! = nb% * bh! + (nb% - 1) * gap! + nd% * dw!
END IF
IF across% THEN w! = along! + 2 * pad!: h! = bh! + 2 * pad! ELSE w! = bw! + 2 * pad!: h! = along! + 2 * pad!

UI_place w!, h!, x!, y!
IF bar% THEN UI_surface x!, y!, w!, h!, "BAR", "NORMAL"

lo~& = UI_lit~&(UI.face, -0.4): hi~& = UI_lit~&(UI.face, 0.2) ' a divider: a dark and a light line
IF RTRIM$(UI.look) = "NEON" THEN lo~& = UI_alpha~&(UI.accent, 110): hi~& = 0
cx! = x! + pad!: cy! = y! + pad!
FOR i% = 1 TO n%
    nm$ = tok$(i%)
    IF nm$ = "|" THEN
        IF across% THEN
            UI_rect cx! + dw! / 2 - 1, cy! + 3, 1, bh! - 6, lo~&: UI_rect cx! + dw! / 2, cy! + 3, 1, bh! - 6, hi~&
            cx! = cx! + dw!
        ELSE
            UI_rect cx! + 3, cy! + dw! / 2 - 1, bw! - 6, 1, lo~&: UI_rect cx! + 3, cy! + dw! / 2, bw! - 6, 1, hi~&
            cy! = cy! + dw!
        END IF
    ELSE
        ' each button's state: greyed > pressed > the mouse over > the STATE for the rest
        st$ = RTRIM$(UI.state)
        IF INSTR(overList$, " " + nm$ + " ") THEN st$ = "HOVER"
        IF INSTR(onList$, " " + nm$ + " ") THEN st$ = "PRESSED"
        IF INSTR(offList$, " " + nm$ + " ") THEN st$ = "DISABLED"
        ' a quiet toolbar draws a button's body only while it is pressed / under the mouse
        IF quiet% = 0 _ORELSE (st$ <> "NORMAL" _ANDALSO st$ <> "DISABLED") THEN UI_surface cx!, cy!, bw!, bh!, "BUTTON", st$
        ink~& = UI_ink~&("BUTTON", st$)
        ox! = UI_push!(st$)
        IF UI_is_icon%(nm$) THEN
            UI_icon nm$, cx! + bw! / 2 + ox!, cy! + bs! / 2 + ox!, isz!, ink~&
        ELSE ' not an icon: its name, small
            UI_label cx!, cy!, bw!, bs!, LEFT$(nm$, 3), "BUTTON", st$, "C"
        END IF
        IF labels% THEN UI_label cx!, cy! + bs! - 4, bw!, UI_texth!, nm$, "BUTTON", st$, "C"
        IF across% THEN cx! = cx! + bw! + gap! ELSE cy! = cy! + bh! + gap!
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
