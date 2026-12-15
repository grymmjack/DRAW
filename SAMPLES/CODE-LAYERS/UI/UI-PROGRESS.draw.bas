'' UI-PROGRESS - progress drawn by code: a bar, stripes, blocks, a ring, a spinner or steps; it moves on an animated sheet.
''
'' One of the UI samples (SAMPLES/CODE-LAYERS/UI): widgets drawn by code, for mock-ups,
'' game menus, title screens, tutorials. All of them share UI-KIT (UI-KIT.BI / .BM: the
'' shapes, six LOOKs, five STATEs, 49 icons, fonts, ZOOM) and the STYLE + MORE tabs of the
'' form (UI-PROGRESS.html, written by DEV/code-layers/ui-forms.py). The first tab is this
'' widget's own. Presets: right-click LAYER PROPERTIES (each LOOK, themes).
''
'' Run by hand: UI-PROGRESS OUT.PNG W H draws the form's defaults.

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

DIM kind$, v!, label$, pct%, steps$, stp%, move%, w!, h!, sz!, x!, y!, st$, lk$, ph!
DIM lh!, bx!, by!, fw!, i%, nb%, bw!, s$(1 TO 32), n%, cx!, cy!, r!, a!, ink~&, c~&, px&, py&, d!, cov!, per!
DIM rr!, dx!

' the PROGRESS tab
kind$ = UCASE$(DRAW_IN$("KIND", "BAR")) ' BAR | STRIPES | BLOCKS | RING | SPIN | STEPS
v! = UI_clamp!(DRAW_NUM#("VALUE", 65), 0, 100)
label$ = DRAW_TEXT$("LABEL", "DOWNLOADING...")
pct% = DRAW_NUM#("PCT", -1) <> 0
steps$ = DRAW_TEXT$("STEPS", "CART|ADDRESS|PAYMENT|DONE")
stp% = DRAW_NUM#("STEP", 3)
move% = DRAW_NUM#("MOVE", -1) <> 0
w! = DRAW_NUM#("W", 240): h! = DRAW_NUM#("H", 14): sz! = DRAW_NUM#("SIZE", 64)
st$ = RTRIM$(UI.state): lk$ = RTRIM$(UI.look)
ph! = 0: IF move% THEN ph! = UI.frame / UI.frames ' 0..1 over the animation: what moves, moves once around
ink~& = UI_ink~&("PANEL", st$)
lh! = 0: IF LEN(label$) _ORELSE (pct% _ANDALSO kind$ <> "RING") THEN lh! = UI_texth! + 4

SELECT CASE kind$
    CASE "RING", "SPIN"
        UI_place sz!, sz! + lh!, x!, y!
        cx! = x! + sz! / 2: cy! = y! + sz! / 2: r! = sz! / 2 - h! / 2 - 1
        IF kind$ = "RING" THEN ' a track circle, the done part an arc from the top
            UI_circ cx!, cy!, r!, h!, UI_face~&("TRACK", st$)
            IF v! > 0 THEN UI_arc cx!, cy!, r!, -90, -90 + 360 * v! / 100, h! * 0.85, UI_face~&("FILL", st$)
            IF pct% THEN UI_labelc x!, y!, sz!, sz!, LTRIM$(STR$(INT(v!))) + "%", ink~&, st$, "C"
        ELSE ' twelve spokes, the brightest one turning
            FOR i% = 0 TO 11
                a! = _D2R(i% * 30 - 90 + ph! * 360)
                c~& = UI_alpha~&(UI_face~&("FILL", st$), 40 + 215 * (i% / 11))
                UI_seg cx! + COS(a!) * r! * 0.5, cy! + SIN(a!) * r! * 0.5, cx! + COS(a!) * r!, cy! + SIN(a!) * r!, h! * 0.5, c~&
            NEXT
        END IF
        IF LEN(label$) THEN UI_labelc x! - 60, y! + sz! + 3, sz! + 120, UI_texth!, label$, ink~&, st$, "C"
    CASE "STEPS" ' circles joined by a line: done ones ticked, the current one ringed
        n% = UI_split%(steps$, "|", s$()): IF n% < 1 THEN n% = 1: s$(1) = ""
        r! = h! / 2: IF r! < UI_texth! / 2 + 3 THEN r! = UI_texth! / 2 + 3
        UI_place w!, r! * 2 + UI_texth! + 6, x!, y!
        cy! = y! + r!
        dx! = 0: IF n% > 1 THEN dx! = (w! - 2 * r! - 40) / (n% - 1)
        FOR i% = 1 TO n% - 1 ' the line between them, the done part in the accent
            bx! = x! + 20 + r! + (i% - 1) * dx!
            IF i% < stp% THEN c~& = UI_face~&("FILL", st$) ELSE c~& = UI_face~&("TRACK", st$)
            UI_box bx! + r!, cy! - 1.5, dx! - 2 * r!, 3, 1.5, c~&, c~&
        NEXT
        FOR i% = 1 TO n%
            cx! = x! + 20 + r! + (i% - 1) * dx!
            rr! = UI.radius: UI.radius = r!
            IF i% < stp% THEN
                UI_surface cx! - r!, cy! - r!, 2 * r!, 2 * r!, "FILL", st$
                UI_icon "CHECK", cx!, cy!, r! * 1.3, UI_ink~&("FILL", st$)
            ELSEIF i% = stp% THEN
                UI_surface cx! - r!, cy! - r!, 2 * r!, 2 * r!, "FIELD", st$
                UI_circ cx!, cy!, r! - 1, 2, UI.accent
                UI_labelc cx! - r!, cy! - r!, 2 * r!, 2 * r!, LTRIM$(STR$(i%)), UI.accent, st$, "C"
            ELSE
                UI_surface cx! - r!, cy! - r!, 2 * r!, 2 * r!, "FIELD", st$
                UI_labelc cx! - r!, cy! - r!, 2 * r!, 2 * r!, LTRIM$(STR$(i%)), UI_mix~&(UI_ink~&("FIELD", st$), UI_field~&, 0.4), st$, "C"
            END IF
            UI.radius = rr!
            c~& = ink~&: IF i% > stp% THEN c~& = UI_mix~&(ink~&, UI.face, 0.45)
            UI_labelc cx! - dx! / 2 - 10, cy! + r! + 3, dx! + 20, UI_texth!, s$(i%), c~&, st$, "C"
        NEXT
    CASE ELSE ' BAR, STRIPES, BLOCKS: the label and percent over the bar
        UI_place w!, h! + lh!, x!, y!
        IF LEN(label$) THEN UI_labelc x!, y!, w! - 40, UI_texth!, label$, ink~&, st$, "L"
        IF pct% THEN UI_labelc x! + w! - 60, y!, 60, UI_texth!, LTRIM$(STR$(INT(v!))) + "%", ink~&, st$, "R"
        by! = y! + lh!
        IF kind$ = "BLOCKS" THEN ' a sunken well of separate blocks, as installers had
            UI_surface x!, by!, w!, h!, "FIELD", st$
            bw! = INT((h! - 4) * 0.7): IF bw! < 2 THEN bw! = 2
            nb% = INT((w! - 4 + 2) / (bw! + 2))
            FOR i% = 0 TO INT(nb% * v! / 100) - 1
                UI_box x! + 3 + i% * (bw! + 2), by! + 2, bw!, h! - 4, 0, UI_face~&("FILL", st$), UI_face~&("FILL", st$)
            NEXT
        ELSE
            rr! = UI.radius: IF rr! > h! / 2 THEN UI.radius = h! / 2
            UI_surface x!, by!, w!, h!, "TRACK", st$
            fw! = w! * v! / 100
            IF fw! > 0 THEN UI_surface x!, by!, fw!, h!, "FILL", st$
            IF kind$ = "STRIPES" _ANDALSO fw! > 0 THEN ' light slanted stripes over the fill, sliding with the frames
                per! = h! * 1.4
                FOR py& = INT(by!) TO INT(by! + h!) - 1
                    FOR px& = INT(x!) TO INT(x! + fw!) - 1
                        d! = UI_sdbox!(px& + 0.5, py& + 0.5, x! + fw! / 2, by! + h! / 2, fw! / 2, h! / 2, UI_rad!(fw!, h!))
                        cov! = UI_cov!(d!)
                        IF cov! > 0 THEN
                            a! = (px& - py& - ph! * per! * 4) / per!
                            IF a! - INT(a!) < 0.5 THEN UI_plot px&, py&, _RGBA32(255, 255, 255, 60), cov!
                        END IF
                    NEXT
                NEXT
            END IF
            UI.radius = rr!
        END IF
END SELECT

UI_end ' UI.img onto the layer, ZOOM times bigger
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
