'' DEBUG-VARS - every DRAW_<NAME> this run was given, on the layer: DRAW's own values
'' (S_ the source, D_ DRAW, DO_ the document, DL_ the layer, FRAME / OUTPUT ...) and
'' the form's (any other DRAW_ name - another layer's form values show here when you
'' paste its '$UX:INPUT lines in, or copy this program's PROBE lines into yours).
''
'' It reads the whole environment (ENVIRON$(n) for n = 1, 2 ... until empty), so it
'' needs no list: whatever DRAW sends shows up, new values included. Colours (the
'' DO_C_ values, #RRGGBB form values) get a swatch beside them.
''
'' Use it to see exactly what your program receives. Put it on a layer of its own
'' in your document; to see YOUR form's values, copy your '$UX:INPUT lines in here.
'' (The same list is in Settings > CODE > VARS.)

'$UX:INPUT SECTION "SHOW"
'$UX:INPUT GROUP   SELECT ALL|FORM|S_ + D_|DO_|DL_|FRAME + OUTPUT ALL "WHICH"
'$UX:INPUT MATCH   TEXT "" "NAME HAS"
'$UX:INPUT COLUMNS NUMBER 1 4 2 1 "COLUMNS"
'$UX:INPUT BIG     CHECK FALSE "8X16 LETTERS"
'$UX:INPUT SWATCH  CHECK TRUE "COLOR SWATCHES"
'$UX:INPUT PANEL   COLOR #101828 "BACKGROUND"
'$UX:INPUT SECTION "PROBES (CHANGE THEM, WATCH THEM ARRIVE)"
'$UX:INPUT PROBE_NUM   RANGE 0 100 42 1 "A NUMBER"
'$UX:INPUT PROBE_CHECK CHECK TRUE "A CHECKBOX"
'$UX:INPUT PROBE_COLOR COLOR #FF8800 "A COLOR"
'$UX:INPUT PROBE_TEXT  TEXT "HELLO" "SOME TEXT"

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 640 400
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 640
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 400
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

CONST MAXV = 400
DIM nm$(1 TO MAXV), v$(1 TO MAXV), n%, i%, j%, e$, k%, group$, match$, cols%, fh%
DIM colW&, rows%, x&, y&, cw%, nameW%, c~&, tag$, shown%

group$ = UCASE$(DRAW_IN$("GROUP", "ALL"))
match$ = UCASE$(DRAW_IN$("MATCH", ""))
cols% = DRAW_NUM#("COLUMNS", 2): IF cols% < 1 THEN cols% = 1
fh% = _IIF(DRAW_NUM#("BIG", 0), 16, 8)

' every DRAW_ variable: ENVIRON$(i) is "NAME=value", the i-th one
i% = 1
DO
    e$ = ENVIRON$(i%)
    IF LEN(e$) = 0 THEN EXIT DO
    k% = INSTR(e$, "=")
    IF LEFT$(e$, 5) = "DRAW_" _ANDALSO k% > 6 _ANDALSO n% < MAXV THEN
        tag$ = MID$(e$, 6, k% - 6)
        IF Wanted%(tag$, group$) _ANDALSO (LEN(match$) = 0 _ORELSE INSTR(tag$, match$) > 0) THEN
            n% = n% + 1: nm$(n%) = tag$: v$(n%) = MID$(e$, k% + 1)
        END IF
    END IF
    i% = i% + 1
LOOP

' sorted by name (insertion sort: a few dozen names)
FOR i% = 2 TO n%
    e$ = nm$(i%): tag$ = v$(i%): j% = i% - 1
    DO WHILE j% >= 1
        IF nm$(j%) <= e$ THEN EXIT DO
        nm$(j% + 1) = nm$(j%): v$(j% + 1) = v$(j%): j% = j% - 1
    LOOP
    nm$(j% + 1) = e$: v$(j% + 1) = tag$
NEXT i%

LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), HexColor~&(DRAW_IN$("PANEL", "#101828")), BF
_FONT fh%
COLOR _RGB32(255, 220, 90), _RGBA32(0, 0, 0, 0)
_PRINTSTRING (4, 3), LTRIM$(STR$(n%)) + " DRAW_ VALUES (" + group$ + _IIF(LEN(match$), ", NAME HAS " + match$, "") + ")"
LINE (0, fh% + 5)-(DO_CW& - 1, fh% + 5), _RGBA32(255, 220, 90, 120)

colW& = DO_CW& \ cols%
rows% = (DO_CH& - fh% - 10) \ (fh% + 2)
cw% = colW& \ 8 ' characters across a column
nameW% = 0
FOR i% = 1 TO n%
    IF LEN(nm$(i%)) > nameW% THEN nameW% = LEN(nm$(i%))
NEXT i%
IF nameW% > cw% \ 2 THEN nameW% = cw% \ 2
FOR i% = 1 TO n%
    IF rows% < 1 THEN EXIT FOR
    x& = ((i% - 1) \ rows%) * colW& + 4
    IF x& >= DO_CW& THEN EXIT FOR ' (more than fit: the rest is counted below)
    y& = fh% + 9 + ((i% - 1) MOD rows%) * (fh% + 2)
    COLOR GroupColor~&(nm$(i%)): _PRINTSTRING (x&, y&), LEFT$(nm$(i%), nameW%)
    COLOR _RGB32(235, 235, 235)
    IF IsColor%(v$(i%), c~&) _ANDALSO DRAW_NUM#("SWATCH", -1) THEN
        LINE (x& + (nameW% + 1) * 8, y&)-STEP(fh% - 2, fh% - 2), c~&, BF
        LINE (x& + (nameW% + 1) * 8, y&)-STEP(fh% - 2, fh% - 2), _RGB32(255, 255, 255), B
        _PRINTSTRING (x& + (nameW% + 1) * 8 + fh% + 2, y&), LEFT$(Flat$(v$(i%)), cw% - nameW% - 2 - fh% \ 8 - 1)
    ELSE
        _PRINTSTRING (x& + (nameW% + 1) * 8, y&), LEFT$(Flat$(v$(i%)), cw% - nameW% - 2)
    END IF
    shown% = i%
NEXT i%
IF shown% < n% THEN
    COLOR _RGB32(255, 120, 120): _PRINTSTRING (DO_CW& - 8 * 14 - 4, 3), "+" + LTRIM$(STR$(n% - shown%)) + " NOT SHOWN"
END IF

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' Is the name in the group asked for? FORM = not one of DRAW's own.
FUNCTION Wanted% (t$, g$)
    DIM own%
    own% = (LEFT$(t$, 2) = "S_" _ORELSE LEFT$(t$, 2) = "D_" _ORELSE LEFT$(t$, 3) = "DO_" _ORELSE LEFT$(t$, 3) = "DL_")
    own% = own% _ORELSE t$ = "FRAME" _ORELSE t$ = "FRAMES" _ORELSE t$ = "OUTPUT" _ORELSE t$ = "INPUT" _ORELSE t$ = "PREVIEW"
    SELECT CASE g$
        CASE "FORM": Wanted% = (own% = 0)
        CASE "S_ + D_": Wanted% = (LEFT$(t$, 2) = "S_" _ORELSE LEFT$(t$, 2) = "D_")
        CASE "DO_": Wanted% = (LEFT$(t$, 3) = "DO_")
        CASE "DL_": Wanted% = (LEFT$(t$, 3) = "DL_")
        CASE "FRAME + OUTPUT": Wanted% = (t$ = "FRAME" _ORELSE t$ = "FRAMES" _ORELSE t$ = "OUTPUT" _ORELSE t$ = "INPUT" _ORELSE t$ = "PREVIEW")
        CASE ELSE: Wanted% = -1
    END SELECT
END FUNCTION

' A colour per group, so the list reads at a glance.
FUNCTION GroupColor~& (t$)
    IF LEFT$(t$, 3) = "DO_" THEN
        GroupColor~& = _RGB32(120, 200, 255)
    ELSEIF LEFT$(t$, 3) = "DL_" THEN
        GroupColor~& = _RGB32(140, 255, 160)
    ELSEIF LEFT$(t$, 2) = "S_" _ORELSE LEFT$(t$, 2) = "D_" THEN
        GroupColor~& = _RGB32(255, 170, 120)
    ELSEIF t$ = "FRAME" _ORELSE t$ = "FRAMES" _ORELSE t$ = "OUTPUT" _ORELSE t$ = "INPUT" _ORELSE t$ = "PREVIEW" THEN
        GroupColor~& = _RGB32(255, 220, 90)
    ELSE
        GroupColor~& = _RGB32(230, 140, 255) ' the form's own
    END IF
END FUNCTION

' A value that is a colour: #RRGGBB, or a DO_C_ number (32-bit RGBA). c~& = it.
FUNCTION IsColor% (v$, c~&)
    DIM t$
    t$ = _TRIM$(v$)
    IF LEN(t$) = 7 _ANDALSO LEFT$(t$, 1) = "#" THEN
        c~& = HexColor~&(t$): IsColor% = -1
    ELSEIF LEN(t$) >= 9 _ANDALSO LEN(t$) <= 10 _ANDALSO VAL(t$) > 16777215 _ANDALSO STR$(VAL(t$)) = " " + t$ THEN
        c~& = VAL(t$): IsColor% = -1 ' (a big whole number: DRAW's colours come as RGBA numbers)
    END IF
END FUNCTION

' Line breaks (a textarea) shown as \n, so one value stays one line.
FUNCTION Flat$ (v$)
    DIM i%, o$
    FOR i% = 1 TO LEN(v$)
        IF MID$(v$, i%, 1) = CHR$(10) THEN
            o$ = o$ + "\n"
        ELSEIF MID$(v$, i%, 1) <> CHR$(13) THEN
            o$ = o$ + MID$(v$, i%, 1)
        END IF
    NEXT i%
    IF LEN(o$) = 0 THEN o$ = "(EMPTY)"
    Flat$ = o$
END FUNCTION

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
