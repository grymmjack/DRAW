'' UI-TEXTFIELD - a text field drawn by code: text, search, password, number, dropdown or a text area, with label, hint, caret, selection, error.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-TEXTFIELD.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-TEXTFIELD OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 280 130
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 280
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 130
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM kind$, value$, area$, holder$, label$, lpos$, hint$, isErr%, caret%, sel%, icon$, listOpen%, options$, w!, h!
DIM st$, lk$, lw!, lh!, hh!, fx!, fy!, fw!, fh!, x!, y!, tw!, th!, pad!, tx!, rx!, isz!, ink~&, soft~&, red~&, c~&
DIM o$(1 TO 32), no%, i%, ln$(1 TO 64), nl%, ly!, t$, cw!, rowh!, ly0!, ac~&, ed~&, bsz!, k%

' the FIELD tab
kind$ = UCASE$(DRAW_IN$("KIND", "TEXT")) ' TEXT | SEARCH | PASSWORD | NUMBER | DROPDOWN | AREA
value$ = DRAW_TEXT$("VALUE", "GRYMMJACK")
area$ = DRAW_TEXT$("AREA", "DEAR DIARY,\nTODAY I DREW A PICTURE WITH CODE.")
holder$ = DRAW_TEXT$("PLACEHOLDER", "TYPE HERE...")
label$ = DRAW_TEXT$("LABEL", "USER NAME")
lpos$ = UCASE$(DRAW_IN$("LABELPOS", "ABOVE")) ' ABOVE | LEFT | NONE
hint$ = DRAW_TEXT$("HINT", "LETTERS AND NUMBERS")
isErr% = DRAW_NUM#("ERR", 0) <> 0
caret% = DRAW_NUM#("CARET", -1) <> 0
sel% = DRAW_NUM#("SEL", 0) <> 0
icon$ = DRAW_IN$("ICON", "USER")
listOpen% = DRAW_NUM#("OPEN", -1) <> 0
options$ = DRAW_TEXT$("OPTIONS", "GRYMMJACK|RICK|GUEST")
w! = DRAW_NUM#("W", 200): h! = DRAW_NUM#("H", 26)
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)
IF kind$ = "AREA" THEN value$ = area$: IF h! < UI_texth! * 3 + 10 THEN h! = UI_texth! * 3 + 10
IF lpos$ = "NONE" THEN label$ = ""

' an error: the outline, the focus ring and the hint in red
red~& = UI_tone~&("ERROR")
ac~& = UI.accent: ed~& = UI.edge
IF isErr% THEN UI.edge = red~&: UI.accent = red~&

' the room: a label above or to the left, a hint under, an open list under that
lw! = 0: lh! = 0
IF LEN(label$) THEN
    IF lpos$ = "LEFT" THEN lw! = UI_textw!(label$) + 10 ELSE lh! = UI_texth! + 4
END IF
hh! = 0: IF LEN(hint$) THEN hh! = UI_texth! + 4
no% = 0: rowh! = UI_texth! + 6
IF kind$ = "DROPDOWN" THEN no% = UI_split%(options$, "|", o$())
th! = lh! + h! + hh!
IF kind$ = "DROPDOWN" _ANDALSO listOpen% THEN th! = lh! + h! + 2 + no% * rowh! + 6
tw! = lw! + w!
UI_place tw!, th!, x!, y! ' (it may shrink tw to fit the layer)
fx! = x! + lw!: fy! = y! + lh!: fw! = tw! - lw!: fh! = h!
IF LEN(label$) THEN
    IF lpos$ = "LEFT" THEN UI_label x!, fy!, lw! - 10, fh!, label$, "PANEL", st$, "L" ELSE UI_label fx!, y!, fw!, UI_texth!, label$, "PANEL", st$, "L"
END IF

' the field
IF kind$ = "DROPDOWN" _ANDALSO lk$ = "BEVEL" THEN UI_surface fx!, fy!, fw!, fh!, "FIELD", st$ ELSE UI_surface fx!, fy!, fw!, fh!, "FIELD", st$
ink~& = UI_ink~&("FIELD", st$)
soft~& = UI_mix~&(ink~&, UI_field~&, 0.5) ' the placeholder: half way to the field
pad! = 6: tx! = fx! + pad!: rx! = fx! + fw! - pad! ' text from tx to rx
isz! = UI_texth! * 0.9

' things at the ends: an icon before, buttons / icons after
SELECT CASE kind$
    CASE "SEARCH"
        UI_icon "SEARCH", tx! + isz! / 2, fy! + fh! / 2, isz!, soft~&: tx! = tx! + isz! + 5
        IF LEN(value$) THEN UI_icon "CLOSE", rx! - isz! / 2, fy! + fh! / 2, isz! * 0.7, soft~&: rx! = rx! - isz! - 4
    CASE "PASSWORD"
        UI_icon "EYE", rx! - isz! / 2, fy! + fh! / 2, isz!, soft~&: rx! = rx! - isz! - 4
    CASE "NUMBER" ' two small buttons, up over down
        bsz! = fh! / 2 - 1
        UI_surface fx! + fw! - bsz! * 1.4 - 2, fy! + 1, bsz! * 1.4, bsz!, "BUTTON", "NORMAL"
        UI_surface fx! + fw! - bsz! * 1.4 - 2, fy! + fh! / 2, bsz! * 1.4, bsz!, "BUTTON", "NORMAL"
        UI_icon "UP", fx! + fw! - bsz! * 0.7 - 2, fy! + 1 + bsz! / 2, bsz! * 0.9, UI_ink~&("BUTTON", "NORMAL")
        UI_icon "DOWN", fx! + fw! - bsz! * 0.7 - 2, fy! + fh! / 2 + bsz! / 2, bsz! * 0.9, UI_ink~&("BUTTON", "NORMAL")
        rx! = fx! + fw! - bsz! * 1.4 - 6
    CASE "DROPDOWN" ' a chevron (a button in BEVEL)
        IF lk$ = "BEVEL" THEN
            UI_surface fx! + fw! - fh! + 2, fy! + 2, fh! - 4, fh! - 4, "BUTTON", "NORMAL"
            UI_icon "DOWN", fx! + fw! - fh! / 2, fy! + fh! / 2, fh! * 0.45, UI_ink~&("BUTTON", "NORMAL")
        ELSE
            UI_icon "DOWN", fx! + fw! - fh! / 2, fy! + fh! / 2, fh! * 0.45, ink~&
        END IF
        rx! = fx! + fw! - fh!
    CASE "TEXT"
        IF UI_is_icon%(icon$) THEN UI_icon icon$, tx! + isz! / 2, fy! + fh! / 2, isz!, soft~&: tx! = tx! + isz! + 5
END SELECT
cw! = rx! - tx!

' the text: dots for a password, lines for an area, the placeholder when empty
IF kind$ = "AREA" THEN
    nl% = UI_wrap%(value$, cw!, ln$())
    ly! = fy! + 4
    FOR i% = 1 TO nl%
        IF ly! + UI_texth! > fy! + fh! - 2 THEN EXIT FOR
        IF sel% THEN UI_box tx! - 1, ly!, UI_textw!(ln$(i%)) + 2, UI_texth!, 0, UI_alpha~&(UI.accent, 150), UI_alpha~&(UI.accent, 150)
        UI_text tx!, ly!, ln$(i%), ink~&
        ly0! = ly!: t$ = ln$(i%)
        ly! = ly! + UI_texth! + 1
    NEXT
    IF LEN(value$) = 0 THEN UI_text tx!, fy! + 4, holder$, soft~&
    IF caret% _ORELSE st$ = "FOCUSED" THEN UI_rect tx! + UI_textw!(t$) + 1, ly0!, 1, UI_texth!, ink~&
ELSE
    IF kind$ = "DROPDOWN" _ANDALSO listOpen% = 0 THEN caret% = 0
    ly! = fy! + (fh! - UI_texth!) / 2
    IF LEN(value$) = 0 THEN
        UI_textin tx!, fy!, cw!, fh!, holder$, soft~&, "L"
        tw! = 0
    ELSEIF kind$ = "PASSWORD" THEN
        tw! = 0
        FOR i% = 1 TO LEN(value$)
            IF tw! + UI_texth! * 0.6 > cw! THEN EXIT FOR
            UI_disc tx! + tw! + UI_texth! * 0.3, fy! + fh! / 2, UI_texth! * 0.2, ink~&
            tw! = tw! + UI_texth! * 0.6
        NEXT
    ELSE
        t$ = UI_fit$(value$, cw!): tw! = UI_textw!(t$)
        IF sel% THEN UI_box tx! - 1, ly!, tw! + 2, UI_texth!, 0, UI_alpha~&(UI.accent, 150), UI_alpha~&(UI.accent, 150): c~& = UI_on~&(UI.accent) ELSE c~& = ink~&
        IF kind$ = "NUMBER" THEN UI_textin tx!, fy!, cw!, fh!, t$, c~&, "R": tw! = cw! ELSE UI_textin tx!, fy!, cw!, fh!, t$, c~&, "L"
    END IF
    IF (caret% _ORELSE st$ = "FOCUSED") _ANDALSO kind$ <> "DROPDOWN" THEN UI_rect tx! + tw! + 1, ly!, 1, UI_texth!, ink~&
END IF

' the hint under the field (red with an error)
IF LEN(hint$) _ANDALSO (kind$ <> "DROPDOWN" _ORELSE listOpen% = 0) THEN
    c~& = UI_mix~&(UI.text, UI.face, 0.35): IF isErr% THEN c~& = red~&
    UI_labelc fx!, fy! + fh! + 3, fw!, UI_texth!, hint$, c~&, st$, "L"
END IF

' a dropdown's open list: the chosen one highlighted
IF kind$ = "DROPDOWN" _ANDALSO listOpen% THEN
    ly! = fy! + fh! + 2
    UI_surface fx!, ly!, fw!, no% * rowh! + 6, "MENU", "NORMAL"
    FOR i% = 1 TO no%
        k% = (UCASE$(o$(i%)) = UCASE$(value$))
        IF k% THEN UI_surface fx! + 3, ly! + 3 + (i% - 1) * rowh!, fw! - 6, rowh!, "ITEM", "HOVER"
        IF k% THEN c~& = UI_ink~&("ITEM", "HOVER") ELSE c~& = UI_ink~&("ITEM", "NORMAL")
        UI_labelc fx! + 10, ly! + 3 + (i% - 1) * rowh!, fw! - 20, rowh!, o$(i%), c~&, "NORMAL", "L"
    NEXT
END IF
UI.accent = ac~&: UI.edge = ed~&

UI_end ' UI.img onto the layer, ZOOM times bigger
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
