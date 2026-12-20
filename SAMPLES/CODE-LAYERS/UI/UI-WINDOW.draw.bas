'' UI-WINDOW - a window drawn by code: title bar and buttons, menu bar, content, status bar, size grip.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-WINDOW.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-WINDOW OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 360 260
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 360
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 260
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM title$, icon$, btns$, talign$, active%, th!, menus$, content$, status$, grip%, w!, h!, x!, y!
DIM st$, tst$, inset!, tx!, ty!, tw!, ink~&, bsz!, bx!, i%, k%, tok$(1 TO 32), n%, mh!, sh!, cy!, sy!
DIM ax!, ay!, aw!, ah!, lx!, c~&, c2~&, lk$, cell!, rx!, ry!, j%, ln$(1 TO 64), fx!

' the WINDOW tab
title$ = DRAW_TEXT$("TITLE", "UNTITLED - PAINT")
icon$ = DRAW_IN$("ICON", "BRUSH")
btns$ = UCASE$(DRAW_IN$("BUTTONS", "MIN MAX CLOSE")) ' MIN MAX CLOSE | CLOSE | DOTS | NONE
talign$ = UCASE$(DRAW_IN$("TALIGN", "LEFT"))
active% = DRAW_NUM#("ACTIVE", -1) <> 0
th! = DRAW_NUM#("TITLEH", 20)
menus$ = UCASE$(DRAW_TEXT$("MENUBAR", "FILE EDIT VIEW HELP"))
content$ = UCASE$(DRAW_IN$("CONTENT", "CANVAS")) ' EMPTY | TEXT | LIST | GRID | CANVAS
status$ = DRAW_TEXT$("STATUS", "READY")
grip% = DRAW_NUM#("GRIP", -1) <> 0
w! = DRAW_NUM#("W", 320): h! = DRAW_NUM#("H", 220)
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)
tst$ = st$: IF active% = 0 THEN tst$ = "DISABLED" ' a window in the back: a greyed title bar

UI_place w!, h!, x!, y!
UI_surface x!, y!, w!, h!, "WINDOW", st$

' the title bar: inside BEVEL's thick frame, else along the top edge (top corners round)
inset! = 0: IF lk$ = "BEVEL" THEN inset! = 3
tx! = x! + inset!: ty! = y! + inset!: tw! = w! - 2 * inset!
IF inset! = 0 THEN UI.corners = 3
UI_surface tx!, ty!, tw!, th!, "TITLE", tst$
UI.corners = 15
ink~& = UI_ink~&("TITLE", tst$)

' its buttons: on the right (MIN MAX CLOSE), or three dots on the left
bsz! = th! - 6: lx! = tx! + 6
IF btns$ = "DOTS" THEN
    FOR i% = 0 TO 2
        c~& = _RGB32(255, 95, 87): IF i% = 1 THEN c~& = _RGB32(254, 188, 46)
        IF i% = 2 THEN c~& = _RGB32(40, 200, 64)
        IF active% = 0 THEN c~& = UI_grey~&(c~&, 0.8)
        UI_disc lx! + bsz! / 2 + i% * (bsz! + 4), ty! + th! / 2, bsz! / 2 - 0.5, c~&
    NEXT
    lx! = lx! + 3 * (bsz! + 4) + 4
ELSEIF btns$ <> "NONE" THEN
    n% = UI_split%(btns$, " ", tok$())
    bx! = tx! + tw! - 3
    FOR i% = n% TO 1 STEP -1
        IF lk$ = "BEVEL" _ORELSE lk$ = "PIXEL" THEN ' small raised buttons, as they were
            bx! = bx! - bsz! - 2
            UI_surface bx!, ty! + 3, bsz! + 2, bsz!, "BUTTON", "NORMAL"
            UI_icon tok$(i%), bx! + (bsz! + 2) / 2, ty! + th! / 2, bsz! * 0.7, UI_ink~&("BUTTON", "NORMAL")
            IF tok$(i%) = "CLOSE" THEN bx! = bx! - 2
        ELSE ' bare icons; CLOSE on red when the window has the mouse (HOVER)
            bx! = bx! - th!
            IF tok$(i%) = "CLOSE" _ANDALSO st$ = "HOVER" THEN UI_box bx!, ty!, th!, th!, 0, _RGB32(214, 50, 50), _RGB32(214, 50, 50)
            UI_icon tok$(i%), bx! + th! / 2, ty! + th! / 2, th! * 0.45, ink~&
        END IF
    NEXT
END IF
IF btns$ <> "DOTS" _ANDALSO UI_is_icon%(icon$) THEN UI_icon icon$, lx! + th! * 0.3, ty! + th! / 2, th! * 0.62, ink~&: lx! = lx! + th! * 0.6 + 6
IF talign$ = "CENTER" THEN
    UI_label tx!, ty!, tw!, th!, title$, "TITLE", tst$, "C"
ELSE
    UI_label lx!, ty!, tx! + tw! - lx! - th! * 3, th!, title$, "TITLE", tst$, "L"
END IF
cy! = ty! + th!

' the menu bar: each menu's first letter underlined in BEVEL (its Alt key)
IF LEN(menus$) THEN
    mh! = UI_texth! + 6
    UI_surface tx!, cy!, tw!, mh!, "BAR", "NORMAL"
    n% = UI_split%(menus$, " ", tok$())
    fx! = tx! + 4
    FOR i% = 1 TO n%
        IF LEN(tok$(i%)) THEN
            UI_label fx! + 6, cy!, UI_textw!(tok$(i%)), mh!, tok$(i%), "BAR", "NORMAL", "L"
            IF lk$ = "BEVEL" THEN UI_rect fx! + 6, cy! + (mh! + UI_texth!) / 2 - 1, UI_textw!(LEFT$(tok$(i%), 1)), 1, UI_ink~&("BAR", "NORMAL")
            fx! = fx! + UI_textw!(tok$(i%)) + 12
        END IF
    NEXT
    cy! = cy! + mh!
END IF

' the status bar along the bottom (bottom corners round)
sy! = y! + h! - inset!
IF LEN(status$) THEN
    sh! = UI_texth! + 6
    sy! = sy! - sh!
    IF inset! = 0 THEN UI.corners = 12
    UI_surface tx!, sy!, tw!, sh!, "BAR", "NORMAL"
    UI.corners = 15
    UI_label tx! + 6, sy!, tw! - 30, sh!, status$, "BAR", "NORMAL", "L"
END IF

' the content, in a sunken area
ax! = tx! + 3: ay! = cy! + 3: aw! = tw! - 6: ah! = sy! - cy! - 6
IF ah! > 4 THEN
    UI_surface ax!, ay!, aw!, ah!, "FIELD", "NORMAL"
    ink~& = UI_ink~&("FIELD", "NORMAL")
    SELECT CASE content$
        CASE "TEXT"
            n% = UI_wrap%("THE QUICK BROWN FOX JUMPS OVER THE LAZY DOG. PACK MY BOX WITH FIVE DOZEN LIQUOR JUGS. SPHINX OF BLACK QUARTZ, JUDGE MY VOW.\n\nHOW VEXINGLY QUICK DAFT ZEBRAS JUMP!", aw! - 12, ln$())
            FOR i% = 1 TO n%
                IF ay! + 4 + i% * (UI_texth! + 1) > ay! + ah! - 2 THEN EXIT FOR
                UI_text ax! + 6, ay! + 4 + (i% - 1) * (UI_texth! + 1), ln$(i%), ink~&
            NEXT
        CASE "LIST"
            ry! = ay! + 2: i% = 0
            DO WHILE ry! + UI_texth! + 4 <= ay! + ah! - 2
                i% = i% + 1
                IF i% = 3 THEN UI_box ax! + 2, ry!, aw! - 4, UI_texth! + 4, 0, UI.accent, UI.accent ELSE IF i% MOD 2 = 0 THEN UI_box ax! + 2, ry!, aw! - 4, UI_texth! + 4, 0, UI_alpha~&(ink~&, 18), UI_alpha~&(ink~&, 18)
                c~& = ink~&: IF i% = 3 THEN c~& = UI_on~&(UI.accent)
                IF i% < 3 THEN UI_icon "FOLDER", ax! + 12, ry! + (UI_texth! + 4) / 2, UI_texth! * 0.8, c~& ELSE UI_icon "FILE", ax! + 12, ry! + (UI_texth! + 4) / 2, UI_texth! * 0.8, c~&
                IF i% < 3 THEN UI_text ax! + 24, ry! + 2, MID$("SKETCHES  REFERENCES", (i% - 1) * 10 + 1, 10), c~& ELSE UI_text ax! + 24, ry! + 2, "PICTURE" + LTRIM$(STR$(i% - 2)) + ".DRAW", c~&
                ry! = ry! + UI_texth! + 4
            LOOP
        CASE "GRID" ' a spreadsheet: lettered columns, numbered rows
            cell! = UI_texth! + 4
            c~& = UI_alpha~&(ink~&, 60)
            UI_box ax!, ay!, aw!, cell!, 0, UI_alpha~&(ink~&, 24), UI_alpha~&(ink~&, 24)
            UI_box ax!, ay!, 24, ah!, 0, UI_alpha~&(ink~&, 24), UI_alpha~&(ink~&, 24)
            FOR rx! = ax! + 24 TO ax! + aw! - 1 STEP 48
                UI_rect rx!, ay!, 1, ah!, c~&
                j% = (rx! - ax! - 24) / 48
                IF rx! + 30 < ax! + aw! THEN UI_textin rx!, ay! + 2, 48, cell! - 4, CHR$(65 + j%), ink~&, "C"
            NEXT
            k% = 0
            FOR ry! = ay! + cell! TO ay! + ah! - 1 STEP cell!
                UI_rect ax!, ry!, aw!, 1, c~&
                k% = k% + 1
                IF ry! + cell! <= ay! + ah! THEN UI_textin ax!, ry! + 2, 24, cell! - 4, LTRIM$(STR$(k%)), ink~&, "C"
            NEXT
            IF aw! > 120 _ANDALSO ah! > cell! * 3 THEN UI_ring ax! + 72, ay! + cell! * 2, 49, cell! + 1, 0, 2, UI.accent ' the cell cursor
        CASE "CANVAS" ' a picture on a see-through checkerboard
            FOR ry! = ay! + 2 TO ay! + ah! - 3 STEP 8
                FOR rx! = ax! + 2 TO ax! + aw! - 3 STEP 8
                    c2~& = _RGB32(204, 204, 204): IF ((rx! - ax!) \ 8 + (ry! - ay!) \ 8) MOD 2 THEN c2~& = _RGB32(160, 160, 160)
                    UI_rect rx!, ry!, UI_mn!(8, ax! + aw! - 2 - rx!), UI_mn!(8, ay! + ah! - 2 - ry!), c2~&
                NEXT
            NEXT
            UI_disc ax! + aw! * 0.38, ay! + ah! * 0.5, UI_mn!(aw!, ah!) * 0.28, _RGB32(255, 196, 40)
            UI_box ax! + aw! * 0.5, ay! + ah! * 0.3, aw! * 0.3, ah! * 0.45, 4, _RGBA32(60, 120, 255, 200), _RGBA32(150, 60, 255, 200)
            UI_seg ax! + aw! * 0.15, ay! + ah! * 0.85, ax! + aw! * 0.85, ay! + ah! * 0.15, 3, _RGB32(230, 40, 90)
    END SELECT
END IF

' a size grip in the bottom right corner: three short slanted lines
IF grip% THEN
    c~& = UI_lit~&(UI.face, -0.45): c2~& = UI_lit~&(UI.face, 0.5)
    FOR i% = 1 TO 3
        UI_seg x! + w! - inset! - 3 - i% * 4, y! + h! - inset! - 3, x! + w! - inset! - 3, y! + h! - inset! - 3 - i% * 4, 1, c~&
        UI_seg x! + w! - inset! - 2 - i% * 4, y! + h! - inset! - 3, x! + w! - inset! - 3, y! + h! - inset! - 2 - i% * 4, 1, c2~&
    NEXT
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
