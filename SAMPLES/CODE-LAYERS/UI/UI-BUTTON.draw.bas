'' UI-BUTTON - a button drawn by code: text, icon, kind, size, in any LOOK and STATE.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-BUTTON.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-BUTTON OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 240 96
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 240
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 96
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM label$, kind$, icon$, ipos$, isz!, w!, h!, x!, y!, st$, tw!, gap!, tot!, sx!, sy!, ox!, ink~&

' the BUTTON tab
label$ = DRAW_TEXT$("LABEL", "OK")
kind$ = UCASE$(DRAW_IN$("KIND", "PRIMARY")) ' BUTTON | PRIMARY | DANGER | GHOST
icon$ = DRAW_IN$("ICON", "CHECK")
ipos$ = UCASE$(DRAW_IN$("ICONPOS", "LEFT"))
isz! = DRAW_NUM#("ICONSIZE", 16)
w! = DRAW_NUM#("W", 120): h! = DRAW_NUM#("H", 32)
st$ = RTRIM$(UI.state)

UI_place w!, h!, x!, y! ' ANCHOR + MARGIN -> where it goes
UI_surface x!, y!, w!, h!, kind$, st$ ' the body: LOOK, kind, state (shadow, focus ring too)

ink~& = UI_ink~&(kind$, st$) ' the text colour on this kind in this state
ox! = UI_push!(st$) '          BEVEL / PIXEL: a pressed button's contents move a pixel
gap! = 6
IF LEN(label$) = 0 THEN ipos$ = "ONLY"
IF UI_is_icon%(icon$) = 0 THEN
    UI_label x!, y!, w!, h!, label$, kind$, st$, "C"
ELSE
    tw! = UI_textw!(label$)
    IF tw! > w! - isz! - gap! - 8 THEN tw! = w! - isz! - gap! - 8 ' too long: UI_label cuts it with ..
    SELECT CASE ipos$
        CASE "ONLY"
            UI_icon icon$, x! + w! / 2 + ox!, y! + h! / 2 + ox!, isz!, ink~&
        CASE "TOP"
            tot! = isz! + 2 + UI_texth!
            sy! = y! + (h! - tot!) / 2
            UI_icon icon$, x! + w! / 2 + ox!, sy! + isz! / 2 + ox!, isz!, ink~&
            UI_label x!, sy! + isz! + 2, w!, UI_texth!, label$, kind$, st$, "C"
        CASE "RIGHT"
            tot! = tw! + gap! + isz!: sx! = x! + (w! - tot!) / 2
            UI_label sx!, y!, tw!, h!, label$, kind$, st$, "C"
            UI_icon icon$, sx! + tw! + gap! + isz! / 2 + ox!, y! + h! / 2 + ox!, isz!, ink~&
        CASE ELSE ' LEFT
            tot! = isz! + gap! + tw!: sx! = x! + (w! - tot!) / 2
            UI_icon icon$, sx! + isz! / 2 + ox!, y! + h! / 2 + ox!, isz!, ink~&
            UI_label sx! + isz! + gap!, y!, tw!, h!, label$, kind$, st$, "C"
    END SELECT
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
