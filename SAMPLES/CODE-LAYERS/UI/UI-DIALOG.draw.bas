'' UI-DIALOG - a message box drawn by code: icon, title, message, a check box, buttons, a dimmed backdrop.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-DIALOG.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-DIALOG OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 360 200
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 360
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM kind$, title$, msg$, btns$, dflt%, balign$, check$, checked%, titleBar%, dimA%, w!, h!, x!, y!
DIM st$, lk$, inset!, tx!, ty!, tw!, th!, cy!, x0!, isz!, ic~&, ln$(1 TO 64), n%, i%, b$(1 TO 16), nb%
DIM bw!(1 TO 16), bh!, by!, tot!, bx!, gap!, kd$, bst$, cb!, ink~&, rr!

' the DIALOG tab
kind$ = UCASE$(DRAW_IN$("KIND", "WARN")) ' the icon: NONE | INFO | WARN | ERROR | QUESTION
title$ = DRAW_TEXT$("TITLE", "SAVE CHANGES?")
msg$ = DRAW_TEXT$("MESSAGE", "YOUR PICTURE HAS CHANGES THAT ARE NOT SAVED. SAVE THEM BEFORE CLOSING?")
btns$ = DRAW_TEXT$("BUTTONS", "SAVE|DON'T SAVE|CANCEL")
dflt% = DRAW_NUM#("DEFAULT", 1)
balign$ = UCASE$(DRAW_IN$("BALIGN", "RIGHT"))
check$ = DRAW_TEXT$("CHECK", "DON'T ASK AGAIN")
checked% = DRAW_NUM#("CHECKED", 0) <> 0
titleBar% = DRAW_NUM#("TITLEBAR", -1) <> 0
dimA% = DRAW_NUM#("DIM", 0)
w! = DRAW_NUM#("W", 320): h! = DRAW_NUM#("H", 150)
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)

IF dimA% > 0 THEN UI_rect 0, 0, UI.w, UI.h, _RGBA32(0, 0, 0, dimA%) ' a modal backdrop

UI_place w!, h!, x!, y!
UI_surface x!, y!, w!, h!, "WINDOW", "NORMAL"

inset! = 0: IF lk$ = "BEVEL" THEN inset! = 3
tx! = x! + inset!: ty! = y! + inset!: tw! = w! - 2 * inset!
cy! = ty! + 12
IF titleBar% THEN ' a title bar with a close X
    th! = UI_texth! + 6
    IF inset! = 0 THEN UI.corners = 3
    UI_surface tx!, ty!, tw!, th!, "TITLE", "NORMAL"
    UI.corners = 15
    UI_label tx! + 6, ty!, tw! - th! - 10, th!, title$, "TITLE", "NORMAL", "L"
    IF lk$ = "BEVEL" THEN
        UI_surface tx! + tw! - th! + 1, ty! + 2, th! - 2, th! - 4, "BUTTON", "NORMAL"
        UI_icon "CLOSE", tx! + tw! - th! / 2, ty! + th! / 2, th! * 0.5, UI_ink~&("BUTTON", "NORMAL")
    ELSE
        UI_icon "CLOSE", tx! + tw! - th! / 2, ty! + th! / 2, th! * 0.45, UI_ink~&("TITLE", "NORMAL")
    END IF
    cy! = ty! + th! + 10
END IF

' the icon, its colour from what it says
x0! = tx! + 12: isz! = 32
IF UI_is_icon%(kind$) THEN
    SELECT CASE kind$
        CASE "WARN": ic~& = UI_tone~&("WARN")
        CASE "ERROR": ic~& = UI_tone~&("ERROR")
        CASE "INFO": ic~& = UI_tone~&("INFO")
        CASE ELSE: ic~& = UI.accent
    END SELECT
    UI_icon kind$, x0! + isz! / 2, cy! + isz! / 2, isz!, ic~&
    x0! = x0! + isz! + 12
END IF

ink~& = UI_ink~&("WINDOW", "NORMAL")
IF titleBar% = 0 THEN ' a card: the title in bold inside
    UI_bold x0!, cy!, tx! + tw! - x0! - 12, UI_texth!, title$, ink~&, "L"
    cy! = cy! + UI_texth! + 6
END IF
n% = UI_wrap%(msg$, tx! + tw! - x0! - 12, ln$())
bh! = UI_texth! + 10
by! = ty! + (y! + h! - inset! - ty!) - 10 - bh! ' the buttons' row
FOR i% = 1 TO n%
    IF cy! + UI_texth! > by! - 4 THEN EXIT FOR
    UI_labelc x0!, cy!, tx! + tw! - x0! - 12, UI_texth!, ln$(i%), ink~&, "NORMAL", "L"
    cy! = cy! + UI_texth! + 2
NEXT

' the buttons: | between them; the DEFAULT one is the accent one (and gets the STATE)
nb% = UI_split%(btns$, "|", b$())
IF nb% > 16 THEN nb% = 16
gap! = 6: tot! = 0
FOR i% = 1 TO nb%
    bw!(i%) = UI_textw!(b$(i%)) + 20: IF bw!(i%) < 64 THEN bw!(i%) = 64
    tot! = tot! + bw!(i%)
NEXT
tot! = tot! + (nb% - 1) * gap!
IF balign$ = "FILL" _ANDALSO nb% > 0 THEN
    FOR i% = 1 TO nb%: bw!(i%) = (tw! - 24 - (nb% - 1) * gap!) / nb%: NEXT
    tot! = tw! - 24
END IF
SELECT CASE balign$
    CASE "LEFT", "FILL": bx! = tx! + 12
    CASE "CENTER": bx! = tx! + (tw! - tot!) / 2
    CASE ELSE: bx! = tx! + tw! - 12 - tot!
END SELECT
FOR i% = 1 TO nb%
    kd$ = "BUTTON": bst$ = "NORMAL"
    IF i% = dflt% THEN kd$ = "PRIMARY": bst$ = st$
    UI_surface INT(bx!), by!, INT(bw!(i%)), bh!, kd$, bst$
    UI_label INT(bx!), by!, INT(bw!(i%)), bh!, b$(i%), kd$, bst$, "C"
    bx! = bx! + bw!(i%) + gap!
NEXT

' the check box over the buttons (on the left)
IF LEN(check$) THEN
    cb! = UI_texth! - 2: IF cb! < 10 THEN cb! = 10
    cy! = by! - cb! - 8
    rr! = UI.radius: IF UI.radius > cb! / 4 THEN UI.radius = cb! / 4 ' a box stays a box
    UI_surface tx! + 12, cy!, cb!, cb!, "FIELD", "NORMAL"
    UI.radius = rr!
    IF checked% THEN UI_icon "CHECK", tx! + 12 + cb! / 2, cy! + cb! / 2, cb! * 0.9, UI_ink~&("FIELD", "NORMAL")
    UI_labelc tx! + 18 + cb!, cy!, tw! - cb! - 30, cb!, check$, ink~&, "NORMAL", "L"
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
