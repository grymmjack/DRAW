'' UI-MENU - menus drawn by code: a menu bar, a drop-down or a right-click menu, with icons, ticks, shortcuts and a submenu.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-MENU.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-MENU OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 360 240
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 360
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 240
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM kind$, bar$, opened%, button$, items$, icons$, over%, subItems$, minW!, rowh!, st$, lk$
DIM it$(1 TO 64), n%, ic$(1 TO 64), nic%, i%, mw!, mh!, x!, y!, w!, h!, mx!, my!, bh!, b$(1 TO 32), nb%
DIM bx!, subY!, subW!, subH!, sb$(1 TO 32), nsb%, totW!, totH!, ox!, oy!, overRow%

' the MENU tab
kind$ = UCASE$(DRAW_IN$("KIND", "MENUBAR")) ' MENUBAR | DROPDOWN | CONTEXT
bar$ = UCASE$(DRAW_TEXT$("BAR", "FILE EDIT VIEW HELP"))
opened% = DRAW_NUM#("OPENED", 1)
button$ = DRAW_TEXT$("BUTTON", "OPTIONS")
items$ = DRAW_TEXT$("ITEMS", "NEW|CTRL+N\nOPEN...|CTRL+O\nSAVE|CTRL+S\n-\n*SHOW GRID|G\n~PRINT|CTRL+P\n>EXPORT AS\n-\nQUIT|CTRL+Q")
icons$ = UCASE$(DRAW_TEXT$("ICONS", "NEW OPEN SAVE - GRID NONE DOWNLOAD - CLOSE"))
over% = DRAW_NUM#("OVER", 7)
subItems$ = DRAW_TEXT$("SUB", "PNG|GIF|BMP|QB64 SOURCE")
minW! = DRAW_NUM#("W", 170): rowh! = DRAW_NUM#("ROWH", 20)
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)

n% = UI_wrap%(items$, 100000, it$()) ' one item a line
nic% = UI_split%(icons$, " ", ic$())
MenuSize it$(), n%, minW!, rowh!, mw!, mh!
' the submenu: shown when the mouse is on a > item
overRow% = 0
IF over% >= 1 _ANDALSO over% <= n% THEN
    IF INSTR(MenuFlags$(it$(over%)), ">") THEN overRow% = over%
END IF
nsb% = 0: subW! = 0: subH! = 0
IF overRow% THEN
    nsb% = UI_split%(subItems$, "|", sb$())
    MenuSize sb$(), nsb%, 80, rowh!, subW!, subH!
    subY! = MenuRowY!(it$(), overRow%, rowh!) - 3
END IF
totW! = mw! + subW! - 4 * (subW! > 0) * -1
totH! = mh!: IF subY! + subH! > totH! THEN totH! = subY! + subH!

SELECT CASE kind$
    CASE "MENUBAR" ' a bar across the top; the open menu under its name
        bh! = UI_texth! + 8
        nb% = UI_split%(bar$, " ", b$())
        w! = UI.w - 2 * UI.margin: h! = bh! + 2 + totH! * -(opened% > 0)
        UI_place w!, h!, x!, y!
        UI_surface x!, y!, w!, bh!, "BAR", "NORMAL"
        bx! = x! + 4: mx! = x!
        FOR i% = 1 TO nb%
            IF LEN(b$(i%)) THEN
                IF i% = opened% THEN
                    UI_surface bx!, y! + 2, UI_textw!(b$(i%)) + 14, bh! - 4, "ITEM", "PRESSED": mx! = bx!
                    UI_label bx!, y!, UI_textw!(b$(i%)) + 14, bh!, b$(i%), "ITEM", "PRESSED", "C"
                ELSE
                    UI_label bx!, y!, UI_textw!(b$(i%)) + 14, bh!, b$(i%), "BAR", "NORMAL", "C"
                END IF
                bx! = bx! + UI_textw!(b$(i%)) + 14
            END IF
        NEXT
        my! = y! + bh! + 1
        IF opened% > 0 THEN DrawMenu mx!, my!, mw!, it$(), n%, ic$(), nic%, over%, rowh!, st$
    CASE "DROPDOWN" ' a button, the menu open under it
        bh! = UI_texth! + 10
        w! = totW!: h! = bh! + 3 + totH!
        UI_place w!, h!, x!, y!
        bx! = UI_textw!(button$) + 34
        UI_surface x!, y!, bx!, bh!, "BUTTON", "PRESSED"
        UI_label x! + 10, y!, bx! - 30, bh!, button$, "BUTTON", "PRESSED", "L"
        UI_icon "DOWN", x! + bx! - 13 + UI_push!("PRESSED"), y! + bh! / 2 + UI_push!("PRESSED"), bh! * 0.45, UI_ink~&("BUTTON", "PRESSED")
        mx! = x!: my! = y! + bh! + 3
        DrawMenu mx!, my!, mw!, it$(), n%, ic$(), nic%, over%, rowh!, st$
    CASE ELSE ' CONTEXT: where the mouse was right-clicked, the pointer over its corner
        w! = totW! + 4: h! = totH! + 4
        UI_place w!, h!, x!, y!
        mx! = x! + 2: my! = y! + 2
        DrawMenu mx!, my!, mw!, it$(), n%, ic$(), nic%, over%, rowh!, st$
END SELECT
IF overRow% THEN
    ox! = mx! + mw! - 4: oy! = my! + subY!
    DrawMenu ox!, oy!, subW!, sb$(), nsb%, b$(), 0, 0, rowh!, "NORMAL"
END IF
IF kind$ = "CONTEXT" THEN Pointer x!, y!, rowh! * 0.9

UI_end ' UI.img onto the layer, ZOOM times bigger
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

'' An item's marks: the * ~ > in front of it (and - alone is a line).
FUNCTION MenuFlags$ (t$)
    DIM i%, f$
    FOR i% = 1 TO LEN(t$)
        IF INSTR("*~>", MID$(t$, i%, 1)) = 0 THEN EXIT FOR
        f$ = f$ + MID$(t$, i%, 1)
    NEXT
    MenuFlags$ = f$
END FUNCTION

'' An item's text and shortcut, the marks taken off.
SUB MenuParts (t$, txt$, key$)
    DIM s$, p%
    s$ = MID$(t$, LEN(MenuFlags$(t$)) + 1)
    p% = INSTR(s$, "|")
    IF p% THEN txt$ = LEFT$(s$, p% - 1): key$ = MID$(s$, p% + 1) ELSE txt$ = s$: key$ = ""
END SUB

'' A menu's size: wide enough for its widest text + shortcut, at least minW.
SUB MenuSize (it$(), n%, minW!, rowh!, mw!, mh!)
    DIM i%, txt$, key$, tw!, kw!
    tw! = 0: kw! = 0: mh! = 6
    FOR i% = 1 TO n%
        IF LTRIM$(it$(i%)) = "-" THEN
            mh! = mh! + 7
        ELSE
            mh! = mh! + rowh!
            MenuParts it$(i%), txt$, key$
            IF UI_textw!(txt$) > tw! THEN tw! = UI_textw!(txt$)
            IF UI_textw!(key$) > kw! THEN kw! = UI_textw!(key$)
        END IF
    NEXT
    mw! = 6 + rowh! + 4 + tw! + 24 + kw! + 16
    IF mw! < minW! THEN mw! = minW!
END SUB

'' Where row r starts, from the menu's top.
FUNCTION MenuRowY! (it$(), r%, rowh!)
    DIM i%, yy!
    yy! = 3
    FOR i% = 1 TO r% - 1
        IF LTRIM$(it$(i%)) = "-" THEN yy! = yy! + 7 ELSE yy! = yy! + rowh!
    NEXT
    MenuRowY! = yy!
END FUNCTION

'' A menu at (mx, my): rows, lines, an icon column, ticks, shortcuts, submenu arrows.
SUB DrawMenu (mx!, my!, mw!, it$(), n%, ic$(), nic%, over%, rowh!, st$)
    DIM i%, ry!, f$, txt$, key$, ist$, ink~&, soft~&, mh!, kw!, lo~&, hi~&, ix!
    MenuSize it$(), n%, mw!, rowh!, kw!, mh!
    UI_surface mx!, my!, mw!, mh!, "MENU", "NORMAL"
    lo~& = UI_alpha~&(UI.edge, 140): hi~& = 0
    IF RTRIM$(UI.look) = "BEVEL" THEN lo~& = UI_lit~&(UI.face, -0.45): hi~& = UI_lit~&(UI.face, 0.8)
    ry! = my! + 3
    FOR i% = 1 TO n%
        IF LTRIM$(it$(i%)) = "-" THEN
            UI_rect mx! + 6, ry! + 3, mw! - 12, 1, lo~&
            IF hi~& THEN UI_rect mx! + 6, ry! + 4, mw! - 12, 1, hi~&
            ry! = ry! + 7
        ELSE
            f$ = MenuFlags$(it$(i%))
            MenuParts it$(i%), txt$, key$
            ist$ = "NORMAL"
            IF i% = over% THEN ist$ = "HOVER": IF st$ <> "NORMAL" _ANDALSO st$ <> "FOCUSED" THEN ist$ = st$
            IF INSTR(f$, "~") THEN ist$ = "DISABLED"
            IF ist$ = "HOVER" _ORELSE ist$ = "PRESSED" THEN UI_surface mx! + 3, ry!, mw! - 6, rowh!, "ITEM", ist$
            ink~& = UI_ink~&("ITEM", ist$)
            IF ist$ = "DISABLED" THEN ink~& = UI_mix~&(UI.text, UI.face, 0.6)
            soft~& = UI_mix~&(ink~&, UI_face~&("MENU", "NORMAL"), 0.4): IF ist$ = "HOVER" THEN soft~& = ink~&
            ix! = mx! + 3 + rowh! / 2 + 2
            IF INSTR(f$, "*") THEN
                UI_icon "CHECK", ix!, ry! + rowh! / 2, rowh! * 0.6, ink~&
            ELSEIF i% <= nic% THEN
                IF UI_is_icon%(ic$(i%)) THEN UI_icon ic$(i%), ix!, ry! + rowh! / 2, rowh! * 0.6, ink~&
            END IF
            UI_labelc mx! + 3 + rowh! + 6, ry!, mw! - rowh! - 40, rowh!, txt$, ink~&, ist$, "L"
            IF LEN(key$) THEN UI_labelc mx! + mw! - 20 - UI_textw!(key$), ry!, UI_textw!(key$), rowh!, key$, soft~&, ist$, "R"
            IF INSTR(f$, ">") THEN UI_icon "RIGHT", mx! + mw! - 11, ry! + rowh! / 2, rowh! * 0.45, ink~&
            ry! = ry! + rowh!
        END IF
    NEXT
END SUB

'' The mouse pointer: a white arrow with a black edge, its tip at (px, py).
SUB Pointer (px!, py!, s!)
    DIM i%, k!
    k! = s! / 18
    DATA 0,0,0,16,4,12,7,18,9,17,6,11,11,11
    RESTORE
    FOR i% = 1 TO 7
        READ UI_PX!(i%), UI_PY!(i%)
        UI_PX!(i%) = px! + UI_PX!(i%) * k!: UI_PY!(i%) = py! + UI_PY!(i%) * k!
    NEXT
    UI_poly 7, _RGB32(0, 0, 0)
    FOR i% = 1 TO 7 ' a smaller white one inside
        UI_PX!(i%) = px! + (UI_PX!(i%) - px!) * 0.82 + k! * 1.3: UI_PY!(i%) = py! + (UI_PY!(i%) - py!) * 0.82 + k! * 2.2
    NEXT
    UI_poly 7, _RGB32(255, 255, 255)
END SUB

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
