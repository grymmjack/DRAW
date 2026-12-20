' form-values - a code layer's form values in document order, as DRAW keeps them:
'   form-values LAYER.draw.bas   "# FORM <id>" (its presets folder name), then the
'                                NAME=value lines a preset file holds, in the order
'                                LAYER PROPERTIES compares them
' Used by DEV/code-layers/presets.py. Build: qb64pe -x -o form-values form-values.bas
' (after includes/QB64_GJ_LIB/UX/native/build.sh - make runs it).
'$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX.BI'
$CONSOLE:ONLY
DIM f AS STRING, img AS LONG, fm AS LONG
f = COMMAND$(1)
IF LEN(f) = 0 _ORELSE _FILEEXISTS(f) = 0 THEN PRINT "usage: form-values LAYER.draw.bas": SYSTEM 2
img = _NEWIMAGE(320, 400, 32)
_DEST img
fm = UX_from_source%(f)
IF fm = 0 THEN _DEST _CONSOLE: PRINT "can not load "; f; ": "; UX_LAST_ERROR: SYSTEM 1
UX_use fm
UX_size 320, 400
IF UX_draw% THEN fm = fm ' (a layout pass)
_DEST _CONSOLE
PRINT "# FORM "; UX_form_id$
PRINT UX_values$;
UX_free
SYSTEM 0
'$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX.BM'
'$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX-HOST-DEFAULT.BM'
