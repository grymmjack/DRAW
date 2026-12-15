'' UI-BADGE - badges drawn by code: badges, chips, tags, avatars, a counter on an icon.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-BADGE.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-BADGE OUT.PNG W H draws the form's defaults.

'$DRAW:LAYER
'$DRAW:SIZE 300 100
$CONSOLE:ONLY
'$INCLUDE:'UI-KIT.BI'
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 300
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 100
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
UI_begin OUTPUT_IMAGE& ' the STYLE + MORE values; draws on UI.img (the layer / ZOOM) from here

DIM kind$, text$, icon$, tone$, outline%, closeX%, count%, onIcon$, status$, h!, gap!, wrap%, st$, lk$
DIM t$(1 TO 64), n%, i%, iw!(1 TO 64), ix!(1 TO 64), iy!(1 TO 64), cx!, cy!, maxX!, totW!, totH!, x!, y!, w!
DIM tc~&, kd$, ink~&, isz!, bx!, by!, ac~&, fc~&, rr!, d!, c$, ini$, sp%, tagW!, k$

' the BADGE tab
kind$ = UCASE$(DRAW_IN$("KIND", "CHIP")) ' BADGE | CHIP | TAG | AVATAR | COUNTER
text$ = DRAW_TEXT$("TEXT", "PIXEL ART|RETRO|8-BIT|QB64")
icon$ = DRAW_IN$("ICON", "NONE")
tone$ = UCASE$(DRAW_IN$("TONE", "ACCENT"))
outline% = DRAW_NUM#("OUTLINE", 0) <> 0
closeX% = DRAW_NUM#("CLOSEX", -1) <> 0
count% = DRAW_NUM#("COUNT", 7)
onIcon$ = DRAW_IN$("ON", "BELL")
status$ = UCASE$(DRAW_IN$("STATUS", "ONLINE"))
h! = DRAW_NUM#("H", 20): gap! = DRAW_NUM#("GAP", 4)
wrap% = DRAW_NUM#("WRAP", -1) <> 0
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)
IF kind$ <> "CHIP" THEN closeX% = 0
tc~& = UI_tone~&(tone$)
n% = UI_split%(text$, "|", t$()): IF n% = 0 THEN n% = 1: t$(1) = ""
IF kind$ = "COUNTER" THEN n% = 1

' each one's width, then rows (wrapping at the layer's edge)
isz! = h! * 0.6
FOR i% = 1 TO n%
    SELECT CASE kind$
        CASE "AVATAR": iw!(i%) = h! * 2
        CASE "COUNTER": iw!(i%) = h! * 2
        CASE ELSE
            iw!(i%) = UI_textw!(t$(i%)) + h! * 0.8
            IF UI_is_icon%(icon$) THEN iw!(i%) = iw!(i%) + isz! + 3
            IF closeX% THEN iw!(i%) = iw!(i%) + isz! + 2
            IF kind$ = "TAG" THEN iw!(i%) = iw!(i%) + h! / 2
    END SELECT
NEXT
maxX! = UI.w - 2 * UI.margin
cx! = 0: cy! = 0: totW! = 0
FOR i% = 1 TO n%
    IF kind$ = "AVATAR" THEN ' a stack: each over the last
        IF i% > 1 THEN cx! = cx! - h! * 0.6
    ELSEIF wrap% _ANDALSO cx! > 0 _ANDALSO cx! + iw!(i%) > maxX! THEN
        cx! = 0: cy! = cy! + h! + gap!
    END IF
    ix!(i%) = cx!: iy!(i%) = cy!
    cx! = cx! + iw!(i%) + gap!
    IF cx! - gap! > totW! THEN totW! = cx! - gap!
NEXT
totH! = cy! + h!: IF kind$ = "AVATAR" _ORELSE kind$ = "COUNTER" THEN totH! = h! * 2
w! = totW!
UI_place w!, totH!, x!, y!

ac~& = UI.accent: fc~& = UI.face: rr! = UI.radius
FOR i% = 1 TO n%
    bx! = x! + ix!(i%): by! = y! + iy!(i%)
    SELECT CASE kind$
        CASE "AVATAR" ' a circle with initials, a ring of the face's colour, a status dot
            d! = h! * 2
            UI_disc bx! + d! / 2, by! + d! / 2, d! / 2, UI_face~&("PANEL", "NORMAL")
            UI_disc bx! + d! / 2, by! + d! / 2, d! / 2 - 2, UI_tone_n~&(tone$, i%)
            ini$ = "": c$ = LTRIM$(t$(i%))
            IF LEN(c$) THEN ini$ = LEFT$(c$, 1)
            sp% = INSTR(c$, " "): IF sp% _ANDALSO sp% < LEN(c$) THEN ini$ = ini$ + MID$(c$, sp% + 1, 1)
            IF UI_is_icon%(icon$) THEN
                UI_icon icon$, bx! + d! / 2, by! + d! / 2, d! * 0.55, UI_on~&(UI_tone_n~&(tone$, i%))
            ELSE
                UI_textin bx!, by!, d!, d!, UCASE$(ini$), UI_on~&(UI_tone_n~&(tone$, i%)), "C"
            END IF
            IF i% = n% _ANDALSO status$ <> "NONE" THEN
                UI_disc bx! + d! * 0.84, by! + d! * 0.84, d! * 0.16 + 1.5, UI_face~&("PANEL", "NORMAL")
                UI_disc bx! + d! * 0.84, by! + d! * 0.84, d! * 0.16, UI_tone~&(status$)
            END IF
        CASE "COUNTER" ' an icon with a count in a red bubble on its corner
            d! = h! * 2
            UI_icon onIcon$, bx! + d! * 0.45, by! + d! * 0.55, d! * 0.75, UI.text
            IF count% > 0 THEN
                k$ = LTRIM$(STR$(count%)): IF count% > 99 THEN k$ = "99+"
                tagW! = UI_textw!(k$) + 6: IF tagW! < UI_texth! + 2 THEN tagW! = UI_texth! + 2
                UI.radius = (UI_texth! + 2) / 2: UI.accent = tc~&: IF tone$ = "ACCENT" THEN UI.accent = UI_tone~&("DANGER")
                UI_surface bx! + d! - tagW! * 0.75, by!, tagW!, UI_texth! + 2, "PRIMARY", st$
                UI_label bx! + d! - tagW! * 0.75, by!, tagW!, UI_texth! + 2, k$, "PRIMARY", st$, "C"
                UI.radius = rr!: UI.accent = ac~&
            END IF
        CASE "TAG" ' a label with a point on the left and a hole
            UI_PX!(1) = bx! + h! / 2: UI_PY!(1) = by!: UI_PX!(2) = bx! + iw!(i%): UI_PY!(2) = by!
            UI_PX!(3) = bx! + iw!(i%): UI_PY!(3) = by! + h!: UI_PX!(4) = bx! + h! / 2: UI_PY!(4) = by! + h!: UI_PX!(5) = bx!: UI_PY!(5) = by! + h! / 2
            IF outline% THEN
                UI_poly 5, UI_alpha~&(tc~&, 40)
                TagOutline tc~&
                ink~& = tc~&
            ELSE
                UI_poly 5, tc~&
                ink~& = UI_on~&(tc~&)
            END IF
            UI_disc bx! + h! / 2, by! + h! / 2, h! * 0.12, UI_lit~&(tc~&, -0.5)
            ChipInside bx! + h! / 2 + 2, by!, iw!(i%) - h! / 2 - 2, h!, t$(i%), icon$, 0, ink~&, st$
        CASE ELSE ' BADGE (the tone), CHIP (soft: the face, tinted)
            UI.radius = rr!: IF UI.radius > h! / 2 THEN UI.radius = h! / 2
            IF kind$ = "BADGE" THEN
                UI.accent = tc~&
                IF outline% THEN kd$ = "GHOST" ELSE kd$ = "PRIMARY"
            ELSE
                UI.face = UI_mix~&(fc~&, tc~&, 0.3): UI.accent = tc~&
                IF outline% THEN kd$ = "GHOST" ELSE kd$ = "BUTTON"
            END IF
            UI_surface bx!, by!, iw!(i%), h!, kd$, st$
            ChipInside bx!, by!, iw!(i%), h!, t$(i%), icon$, closeX%, UI_ink~&(kd$, st$), st$
            UI.face = fc~&: UI.accent = ac~&: UI.radius = rr!
    END SELECT
NEXT

UI_end ' UI.img onto the layer, ZOOM times bigger
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

'' What goes inside a badge / chip / tag: an icon, the text, a close X.
SUB ChipInside (bx!, by!, bw!, bh!, t$, icon$, closeX%, ink~&, st$)
    DIM tx!, isz!, ox!
    isz! = bh! * 0.6: ox! = UI_push!(st$)
    tx! = bx! + bh! * 0.4
    IF UI_is_icon%(icon$) THEN UI_icon icon$, tx! + isz! / 2 + ox!, by! + bh! / 2 + ox!, isz!, ink~&: tx! = tx! + isz! + 3
    UI_labelc tx!, by!, UI_textw!(t$) + 1, bh!, t$, ink~&, st$, "L"
    IF closeX% THEN UI_icon "CLOSE", bx! + bw! - bh! * 0.4 - isz! / 2 + ox!, by! + bh! / 2 + ox!, isz! * 0.75, UI_alpha~&(ink~&, 190)
END SUB

'' The polygon UI_PX / UI_PY's edges, one pixel wide.
SUB TagOutline (c~&)
    DIM i%, j%
    FOR i% = 1 TO 5
        j% = i% + 1: IF j% > 5 THEN j% = 1
        UI_seg UI_PX!(i%), UI_PY!(i%), UI_PX!(j%), UI_PY!(j%), 1, c~&
    NEXT
END SUB

'' The n-th colour of a group: ACCENT turns around the colour wheel, a named tone stays.
FUNCTION UI_tone_n~& (tone$, n%)
    DIM r%, g%, b%, k!
    IF tone$ <> "ACCENT" _ORELSE n% <= 1 THEN UI_tone_n~& = UI_tone~&(tone$): EXIT FUNCTION
    k! = (n% - 1) * 1.1
    r% = 140 + 100 * SIN(k!): g% = 140 + 100 * SIN(k! + 2.1): b% = 140 + 100 * SIN(k! + 4.2)
    UI_tone_n~& = _RGB32(r%, g%, b%)
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
