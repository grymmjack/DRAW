'' UI-TABS - tabs drawn by code: folder tabs, pills, an underline or a joined bar, over (or under) a page.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-TABS.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-TABS OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 320 180
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 180
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM tabs$, icons$, active%, over%, style$, bottom%, closeX%, shareW%, page%, pageText$, w!, h!, x!, y!, tabh!
DIM st$, lk$, t$(1 TO 32), ic$(1 TO 32), n%, ni%, i%, tw!(1 TO 32), tx!(1 TO 32), tot!, isz!, py!, ph!, ty!
DIM kd$, ist$, cx!, ink~&, c~&, ln$(1 TO 64), nl%, j%, sel%, inset!, rr!, liftY!, liftH!

' the TABS tab
tabs$ = DRAW_TEXT$("TABS", "HOME|VIEW|SOUND|ABOUT")
icons$ = UCASE$(DRAW_TEXT$("ICONS", "HOME EYE BELL INFO"))
active% = DRAW_NUM#("ACTIVE", 1): over% = DRAW_NUM#("OVER", 3)
style$ = UCASE$(DRAW_IN$("STYLE", "FOLDER")) ' FOLDER | PILLS | LINE | JOINED
bottom% = (UCASE$(DRAW_IN$("SIDE", "TOP")) = "BOTTOM")
closeX% = DRAW_NUM#("CLOSEX", 0) <> 0
shareW% = DRAW_NUM#("SHARE", 0) <> 0
page% = DRAW_NUM#("PAGE", -1) <> 0
pageText$ = DRAW_TEXT$("PAGETEXT", "THE PAGE OF THE ACTIVE TAB.")
w! = DRAW_NUM#("W", 300): h! = DRAW_NUM#("H", 150): tabh! = DRAW_NUM#("TABH", 22)
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)
IF page% = 0 THEN h! = tabh! + 2

n% = UI_split%(tabs$, "|", t$()): IF n% > 32 THEN n% = 32
ni% = UI_split%(icons$, " ", ic$())
UI_place w!, h!, x!, y!

' each tab's width: its text, an icon, a close X - or all the same, sharing the width
isz! = tabh! * 0.55
tot! = 0
FOR i% = 1 TO n%
    tw!(i%) = UI_textw!(t$(i%)) + 16
    IF i% <= ni% _ANDALSO UI_is_icon%(ic$(i%)) THEN tw!(i%) = tw!(i%) + isz! + 5
    IF closeX% THEN tw!(i%) = tw!(i%) + isz! + 4
    tot! = tot! + tw!(i%)
NEXT
IF style$ = "PILLS" THEN tot! = tot! + (n% - 1) * 4
IF shareW% _ORELSE tot! > w! - 8 THEN ' share the width
    FOR i% = 1 TO n%: tw!(i%) = INT((w! - 8 - IIF_gap!(style$) * (n% - 1)) / n%): NEXT
END IF
cx! = x! + 4: IF style$ = "JOINED" _ORELSE style$ = "LINE" THEN cx! = x!
FOR i% = 1 TO n%
    tx!(i%) = cx!: cx! = cx! + tw!(i%) + IIF_gap!(style$)
NEXT

' where the page and the tabs are
IF bottom% THEN
    ty! = y! + h! - tabh!: py! = y!: ph! = h! - tabh! + 1
ELSE
    ty! = y!: py! = y! + tabh! - 1: ph! = h! - tabh! + 1
END IF
IF style$ = "PILLS" _ORELSE style$ = "JOINED" THEN ' the page sits apart from them
    IF bottom% THEN ph! = ph! - 5 ELSE py! = py! + 5: ph! = ph! - 5
END IF
IF page% THEN UI_surface x!, py!, w!, ph!, "PANEL", "NORMAL"

' the tabs: inactive ones first, the active one last (on top, joined to the page)
FOR j% = 1 TO 2
    FOR i% = 1 TO n%
        sel% = (i% = active%)
        IF (j% = 1 _ANDALSO sel% = 0) _ORELSE (j% = 2 _ANDALSO sel%) THEN
            ist$ = "NORMAL": IF i% = over% _ANDALSO sel% = 0 THEN ist$ = "HOVER"
            IF sel% _ANDALSO st$ <> "NORMAL" THEN ist$ = st$
            SELECT CASE style$
                CASE "PILLS"
                    rr! = UI.radius: UI.radius = tabh! / 2
                    IF sel% THEN
                        kd$ = "PRIMARY": UI_surface tx!(i%), ty!, tw!(i%), tabh!, kd$, ist$
                    ELSE ' the rest bare; under the mouse a faint pill
                        kd$ = "PANEL"
                        IF ist$ = "HOVER" THEN UI_box tx!(i%), ty!, tw!(i%), tabh!, UI.radius, UI_alpha~&(UI.text, 36), UI_alpha~&(UI.text, 36)
                    END IF
                    UI.radius = rr!
                CASE "LINE"
                    kd$ = "ITEM": IF ist$ = "HOVER" THEN UI_rect tx!(i%) + 4, ty! + tabh! - 2 - bottom% * -(2 - tabh!), tw!(i%) - 8, 1, UI_alpha~&(UI.text, 120)
                    IF sel% THEN
                        IF bottom% THEN UI_rect tx!(i%) + 2, ty!, tw!(i%) - 4, 2, UI.accent ELSE UI_rect tx!(i%) + 2, ty! + tabh! - 2, tw!(i%) - 4, 2, UI.accent
                    END IF
                    ist$ = "NORMAL"
                CASE "JOINED" ' segmented: the outer corners round only
                    IF n% = 1 THEN UI.corners = 15 ELSE IF i% = 1 THEN UI.corners = 9 ELSE IF i% = n% THEN UI.corners = 6 ELSE UI.corners = 0
                    IF sel% THEN kd$ = "PRIMARY" ELSE kd$ = "BUTTON"
                    UI_surface tx!(i%), ty!, tw!(i%), tabh!, kd$, ist$
                    UI.corners = 15
                CASE ELSE ' FOLDER: round on the page's far side; the active one taller, over the page's edge
                    IF bottom% THEN UI.corners = 12 ELSE UI.corners = 3
                    liftY! = ty! + 2: liftH! = tabh! - 2
                    IF bottom% THEN liftY! = ty!
                    IF sel% THEN
                        kd$ = "PANEL": liftY! = ty!: liftH! = tabh! + 1
                        IF bottom% THEN liftY! = ty! - 1
                    ELSE
                        kd$ = "TAB"
                    END IF
                    UI_surface tx!(i%), liftY!, tw!(i%), liftH!, kd$, ist$
                    UI.corners = 15
                    IF sel% _ANDALSO page% _ANDALSO lk$ <> "NEON" THEN ' join it to the page: cover the page's edge under it
                        inset! = UI.borderW: IF lk$ = "BEVEL" THEN inset! = 2
                        c~& = UI_face~&("PANEL", "NORMAL")
                        IF lk$ = "ROUNDED" THEN c~& = UI_lit~&(c~&, 0.1 - 0.18 * bottom% * -1)
                        IF lk$ = "GLASS" THEN c~& = UI_lit~&(c~&, -0.04)
                        IF bottom% THEN UI_rect tx!(i%) + inset!, ty! - 3, tw!(i%) - 2 * inset!, 4, c~& ELSE UI_rect tx!(i%) + inset!, py! - 1, tw!(i%) - 2 * inset!, 4, c~&
                    END IF
            END SELECT
            ' the tab's icon, text and close X
            ink~& = UI_ink~&(kd$, ist$)
            IF style$ = "LINE" THEN
                ink~& = UI_mix~&(UI.text, UI.face, 0.35): IF sel% THEN ink~& = UI.accent
            END IF
            cx! = tx!(i%) + 8
            IF tw!(i%) < UI_textw!(t$(i%)) + 16 THEN cx! = tx!(i%) + 3
            IF i% <= ni% _ANDALSO UI_is_icon%(ic$(i%)) THEN UI_icon ic$(i%), cx! + isz! / 2, ty! + tabh! / 2, isz!, ink~&: cx! = cx! + isz! + 5
            UI_labelc cx!, ty!, tx!(i%) + tw!(i%) - cx! - 4 + closeX% * (isz! + 4), tabh!, t$(i%), ink~&, ist$, "L"
            IF closeX% THEN UI_icon "CLOSE", tx!(i%) + tw!(i%) - 6 - isz! / 2, ty! + tabh! / 2, isz! * 0.7, UI_alpha~&(ink~&, 180)
        END IF
    NEXT
NEXT
IF style$ = "LINE" THEN ' the line under all of them
    IF bottom% THEN UI_rect x!, ty!, w!, 1, UI_alpha~&(UI.edge, 200) ELSE UI_rect x!, ty! + tabh! - 1, w!, 1, UI_alpha~&(UI.edge, 200)
END IF

' the page: the active tab's name, then its text
IF page% _ANDALSO active% >= 1 _ANDALSO active% <= n% THEN
    ink~& = UI_ink~&("PANEL", "NORMAL")
    j% = py! + 10: IF bottom% = 0 _ANDALSO (style$ = "FOLDER" _ORELSE style$ = "LINE") THEN j% = py! + 10
    UI_bold x! + 10, j%, w! - 20, UI_texth!, t$(active%), ink~&, "L"
    nl% = UI_wrap%(pageText$, w! - 20, ln$())
    FOR i% = 1 TO nl%
        IF j% + (i% + 1) * (UI_texth! + 2) > py! + ph! - 4 THEN EXIT FOR
        UI_labelc x! + 10, j% + i% * (UI_texth! + 2) + 4, w! - 20, UI_texth!, ln$(i%), UI_mix~&(ink~&, UI.face, 0.25), "NORMAL", "L"
    NEXT
END IF

UI_end ' UI.img onto the layer, ZOOM times bigger
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

'' The gap between tabs in a style: PILLS stand apart, the rest touch.
FUNCTION IIF_gap! (style$)
    IF style$ = "PILLS" THEN IIF_gap! = 4 ELSE IIF_gap! = 0
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
