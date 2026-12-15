'' UI-PANEL - a panel drawn by code: a header (title bar or line), rows of properties or text, folded or open.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-PANEL.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-PANEL OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 260 180
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 260
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 180
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM title$, icon$, header$, twisty%, isOpen%, closeB%, rows$, body$, rowh!, w!, h!, x!, y!, st$
DIM hh!, tx!, ty!, tw!, inset!, kind$, ink~&, soft~&, ln$(1 TO 64), n%, i%, by!, p%, k$, v$, isz!

' the PANEL tab
title$ = DRAW_TEXT$("TITLE", "PROPERTIES")
icon$ = DRAW_IN$("ICON", "LAYERS")
header$ = UCASE$(DRAW_IN$("HEADER", "BAR")) ' BAR | LINE | NONE
twisty% = DRAW_NUM#("TWISTY", -1) <> 0
isOpen% = DRAW_NUM#("OPEN", -1) <> 0
closeB% = DRAW_NUM#("CLOSEBTN", 0) <> 0
rows$ = UCASE$(DRAW_IN$("ROWS", "PROPERTIES")) ' TEXT | PROPERTIES
body$ = DRAW_TEXT$("BODY", "NAME: LAYER 1\nOPACITY: 100%\nBLEND: NORMAL\nVISIBLE: YES\nLOCKED: NO")
rowh! = DRAW_NUM#("ROWH", 18)
w! = DRAW_NUM#("W", 220): h! = DRAW_NUM#("H", 140)
st$ = RTRIM$(UI.state)

hh! = UI_texth! + 8: IF hh! < 18 THEN hh! = 18 ' the header's height
IF header$ = "NONE" THEN hh! = 0
IF isOpen% = 0 _ANDALSO hh! > 0 THEN h! = hh! ' folded: the header alone

UI_place w!, h!, x!, y!
UI_surface x!, y!, w!, h!, "PANEL", st$

' the header: a title bar inside the BEVEL frame, else at the top edge with its top corners round
inset! = 0: IF RTRIM$(UI.look) = "BEVEL" THEN inset! = 3
tx! = x! + inset!: ty! = y! + inset!: tw! = w! - 2 * inset!
IF header$ = "BAR" THEN
    kind$ = "TITLE"
    IF inset! = 0 _ANDALSO isOpen% THEN UI.corners = 3 ' only the top two corners round
    UI_surface tx!, ty!, tw!, hh! - inset!, kind$, st$
    UI.corners = 15
    hh! = hh! - inset!
ELSE
    kind$ = "PANEL"
END IF
ink~& = UI_ink~&(kind$, st$)
IF header$ <> "NONE" THEN
    isz! = hh! * 0.55
    tx! = tx! + 6
    IF twisty% THEN
        IF isOpen% THEN UI_icon "DOWN", tx! + isz! / 2, ty! + hh! / 2, isz! * 0.9, ink~& ELSE UI_icon "RIGHT", tx! + isz! / 2, ty! + hh! / 2, isz! * 0.9, ink~&
        tx! = tx! + isz! + 4
    END IF
    IF UI_is_icon%(icon$) THEN UI_icon icon$, tx! + isz! / 2, ty! + hh! / 2, isz!, ink~&: tx! = tx! + isz! + 5
    IF closeB% THEN UI_icon "CLOSE", x! + w! - inset! - hh! / 2, ty! + hh! / 2, isz! * 0.8, ink~&
    UI_label tx!, ty!, x! + w! - inset! - tx! - 4 - closeB% * -hh!, hh!, title$, kind$, st$, "L"
    IF header$ = "LINE" THEN UI_rect x! + 6, ty! + hh! - 1, w! - 12, 1, UI_mix~&(UI.edge, UI.accent, 0.6)
END IF

' the body
IF isOpen% _ORELSE header$ = "NONE" THEN
    ink~& = UI_ink~&("PANEL", st$)
    soft~& = UI_mix~&(ink~&, UI.face, 0.4) ' the names, quieter than the values
    by! = ty! + hh! + 4
    IF rows$ = "PROPERTIES" THEN
        n% = UI_wrap%(body$, 100000, ln$()) ' one row a line (no wrapping)
        FOR i% = 1 TO n%
            IF by! + rowh! > y! + h! - inset! - 2 THEN EXIT FOR ' no room left
            p% = INSTR(ln$(i%), ":")
            IF p% THEN k$ = RTRIM$(LEFT$(ln$(i%), p% - 1)): v$ = LTRIM$(MID$(ln$(i%), p% + 1)) ELSE k$ = ln$(i%): v$ = ""
            UI_labelc x! + inset! + 8, by!, w! / 2 - 8, rowh!, k$, soft~&, st$, "L"
            UI_labelc x! + w! / 2, by!, w! / 2 - inset! - 8, rowh!, v$, ink~&, st$, "R"
            IF i% < n% THEN UI_rect x! + inset! + 6, by! + rowh!, w! - 2 * inset! - 12, 1, UI_alpha~&(UI.edge, 90)
            by! = by! + rowh! + 1
        NEXT
    ELSE
        n% = UI_wrap%(body$, w! - 2 * inset! - 16, ln$())
        FOR i% = 1 TO n%
            IF by! + UI_texth! > y! + h! - inset! - 2 THEN EXIT FOR
            UI_labelc x! + inset! + 8, by!, w! - 2 * inset! - 16, UI_texth!, ln$(i%), ink~&, st$, "L"
            by! = by! + UI_texth! + 2
        NEXT
    END IF
END IF

UI_end ' UI.img onto the layer, ZOOM times bigger
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
