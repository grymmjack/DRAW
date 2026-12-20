'' UI-TOOLTIP - tool tips drawn by code: a tip, a toast, a speech bubble or a notice, with a pointer on any side.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-TOOLTIP.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-TOOLTIP OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 300 140
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 300
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 140
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM kind$, text$, title$, icon$, tone$, closeX%, arrow$, at!, asz!, maxW!, pad!, st$, lk$
DIM tc~&, ln$(1 TO 64), nl%, i%, cw!, isz!, bw!, bh!, w!, h!, x!, y!, bx!, by!, ink~&, tx!, ty!, f~&, e~&
DIM ax!, ay!, rr!, stripe!, titleH!, textW!

' the TIP tab
kind$ = UCASE$(DRAW_IN$("KIND", "TIP")) ' TIP | TOAST | BUBBLE | NOTICE
text$ = DRAW_TEXT$("TEXT", "SAVE THE PICTURE (CTRL+S)")
title$ = DRAW_TEXT$("TITLE", "SAVED")
icon$ = DRAW_IN$("ICON", "SAVE")
tone$ = UCASE$(DRAW_IN$("TONE", "ACCENT"))
closeX% = DRAW_NUM#("CLOSEX", 0) <> 0
arrow$ = UCASE$(DRAW_IN$("ARROW", "DOWN")) ' NONE | UP | DOWN | LEFT | RIGHT
at! = UI_clamp!(DRAW_NUM#("ARROWAT", 30), 0, 100)
asz! = DRAW_NUM#("ARROWS", 7)
maxW! = DRAW_NUM#("W", 220): pad! = DRAW_NUM#("PAD", 6)
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)
tc~& = UI_tone~&(tone$)
IF kind$ = "TIP" _ORELSE kind$ = "BUBBLE" THEN title$ = ""
IF arrow$ = "NONE" THEN asz! = 0

' the parts across: a stripe (toast), an icon, the text, a close X
stripe! = 0: IF kind$ = "TOAST" THEN stripe! = 4
isz! = 0
IF UI_is_icon%(icon$) THEN
    isz! = UI_texth!: IF kind$ = "TOAST" _ORELSE kind$ = "NOTICE" THEN isz! = UI_texth! * 1.4
END IF
cw! = maxW! - 2 * pad! - stripe! - closeX% * -(UI_texth! + 4): IF isz! > 0 THEN cw! = cw! - isz! - 6
IF cw! < 20 THEN cw! = 20
nl% = UI_wrap%(text$, cw!, ln$())
textW! = UI_textw!(title$) + 2
FOR i% = 1 TO nl%
    IF UI_textw!(ln$(i%)) > textW! THEN textW! = UI_textw!(ln$(i%))
NEXT
titleH! = 0: IF LEN(title$) THEN titleH! = UI_texth! + 3
bw! = stripe! + pad! + textW! + pad!: IF isz! > 0 THEN bw! = bw! + isz! + 6
IF closeX% THEN bw! = bw! + UI_texth! + 4
bh! = pad! + titleH! + nl% * (UI_texth! + 1) - 1 + pad!: IF bh! < isz! + 2 * pad! THEN bh! = isz! + 2 * pad!
IF kind$ = "NOTICE" THEN bh! = bh! + 3

' the whole: the box and its pointer
w! = bw!: h! = bh!
IF arrow$ = "LEFT" _ORELSE arrow$ = "RIGHT" THEN w! = w! + asz! ELSE h! = h! + asz!
UI_place w!, h!, x!, y!
bx! = x!: by! = y!
IF arrow$ = "LEFT" THEN bx! = x! + asz!
IF arrow$ = "UP" THEN by! = y! + asz!

' the box: a bubble is rounder
rr! = UI.radius
IF kind$ = "BUBBLE" _ANDALSO UI.radius < 10 THEN UI.radius = 10
UI_surface bx!, by!, bw!, bh!, "TIP", st$
' the pointer: a triangle the colour of the box, its two outer sides outlined
IF asz! > 0 THEN
    f~& = UI_face~&("TIP", st$): e~& = UI.edge
    IF lk$ = "ROUNDED" THEN f~& = UI_lit~&(f~&, 0.01)
    IF lk$ = "NEON" THEN f~& = UI_alpha~&(UI_mix~&(f~&, _RGB32(0, 0, 0), 0.78), 235): e~& = UI.accent
    IF lk$ = "GLASS" THEN f~& = UI_lit~&(f~&, 0.15 - 0.2 * (arrow$ = "UP"))
    SELECT CASE arrow$
        CASE "DOWN", "UP"
            ax! = bx! + UI.radius + asz! + (bw! - 2 * (UI.radius + asz!)) * at! / 100
            IF arrow$ = "DOWN" THEN ay! = by! + bh! - 1 ELSE ay! = by! + 1
            ty! = ay! + asz! * (1 - 2 * (arrow$ = "UP") * -1): IF arrow$ = "UP" THEN ty! = ay! - asz!
            UI_tri ax! - asz!, ay!, ax! + asz!, ay!, ax!, ty!, f~&
            IF UI.borderW > 0 THEN UI_seg ax! - asz!, ay!, ax!, ty!, 1, e~&: UI_seg ax! + asz!, ay!, ax!, ty!, 1, e~&
        CASE "LEFT", "RIGHT"
            ay! = by! + UI.radius + asz! + (bh! - 2 * (UI.radius + asz!)) * at! / 100
            IF ay! > by! + bh! - asz! - 2 THEN ay! = by! + bh! / 2
            IF arrow$ = "RIGHT" THEN ax! = bx! + bw! - 1: tx! = ax! + asz! ELSE ax! = bx! + 1: tx! = ax! - asz!
            UI_tri ax!, ay! - asz!, ax!, ay! + asz!, tx!, ay!, f~&
            IF UI.borderW > 0 THEN UI_seg ax!, ay! - asz!, tx!, ay!, 1, e~&: UI_seg ax!, ay! + asz!, tx!, ay!, 1, e~&
    END SELECT
END IF
UI.radius = rr!

' a toast's coloured stripe down its left; a notice's across its top
IF kind$ = "TOAST" THEN UI.corners = 9: UI_box bx!, by!, stripe!, bh!, UI_rad!(bw!, bh!), tc~&, tc~&: UI.corners = 15
IF kind$ = "NOTICE" THEN UI.corners = 3: UI_box bx!, by!, bw!, 3, UI_rad!(bw!, bh!), tc~&, tc~&: UI.corners = 15

' the icon, the title, the text, the close X
tx! = bx! + stripe! + pad!: ty! = by! + pad! - (kind$ = "NOTICE") * 3
ink~& = UI_ink~&("TIP", st$)
IF isz! > 0 THEN
    IF kind$ = "TIP" _ORELSE kind$ = "BUBBLE" THEN UI_icon icon$, tx! + isz! / 2, ty! + UI_texth! / 2, isz!, ink~& ELSE UI_icon icon$, tx! + isz! / 2, ty! + isz! / 2, isz!, tc~&
    tx! = tx! + isz! + 6
END IF
IF LEN(title$) THEN UI_bold tx!, ty!, textW!, UI_texth!, title$, ink~&, "L": ty! = ty! + titleH!
FOR i% = 1 TO nl%
    UI_labelc tx!, ty!, textW! + 1, UI_texth!, ln$(i%), UI_mix~&(ink~&, UI_face~&("TIP", st$), -0.25 * (LEN(title$) > 0)), st$, "L"
    ty! = ty! + UI_texth! + 1
NEXT
IF closeX% THEN UI_icon "CLOSE", bx! + bw! - pad! - UI_texth! / 2, by! + pad! + UI_texth! / 2 - (kind$ = "NOTICE") * 3, UI_texth! * 0.7, UI_mix~&(ink~&, UI_face~&("TIP", st$), 0.3)

UI_end ' UI.img onto the layer, ZOOM times bigger
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
