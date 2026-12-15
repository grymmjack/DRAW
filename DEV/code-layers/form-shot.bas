' form-shot - a code layer's form drawn to a PNG, with no display (for the manual's
' pictures and for looking at a form while writing it):
'   form-shot LAYER.draw.bas OUT.png [WIDTH [HEIGHT [NAME=VALUE ...]]]
' WIDTH x HEIGHT is the panel's size (default 300 x 420); NAME=VALUE sets a value first
' (a named <tabs name="PAGE"> opens a tab: PAGE=COLOR). The form is drawn in UX's own
' colours (DRAW's theme is DRAW's: this has no DRAW in it).
' Build: qb64pe -x -o form-shot form-shot.bas (after includes/QB64_GJ_LIB/UX/native/build.sh).
'$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX.BI'
$CONSOLE:ONLY
DIM f AS STRING, o AS STRING, img AS LONG, fm AS LONG, w AS LONG, h AS LONG, i AS INTEGER, a AS STRING, q AS INTEGER
f = COMMAND$(1): o = COMMAND$(2)
IF LEN(f) = 0 _ORELSE LEN(o) = 0 _ORELSE _FILEEXISTS(f) = 0 THEN PRINT "usage: form-shot LAYER.draw.bas OUT.png [WIDTH [HEIGHT [NAME=VALUE ...]]]": SYSTEM 2
w = VAL(COMMAND$(3)): IF w < 50 THEN w = 300
h = VAL(COMMAND$(4)): IF h < 50 THEN h = 420
img = _NEWIMAGE(w, h, 32)
_DEST img
fm = UX_from_source%(f)
IF fm = 0 THEN _DEST _CONSOLE: PRINT "can not load "; f; ": "; UX_LAST_ERROR: SYSTEM 1
UX_use fm
UX_size w, h
FOR i = 5 TO _COMMANDCOUNT
    a = COMMAND$(i): q = INSTR(a, "=")
    IF q > 1 THEN UX_set LEFT$(a, q - 1), MID$(a, q + 1)
NEXT i
FOR i = 1 TO 3 ' (a few passes: layout, then the values' bindings)
    IF UX_draw% THEN fm = fm
NEXT i
_SAVEIMAGE o, UX_image&, "PNG"
_DEST _CONSOLE
IF LEN(UX_report$) THEN PRINT "NOTES: "; UX_report$
UX_free
SYSTEM 0
'$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX.BM'
'$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX-HOST-DEFAULT.BM'
