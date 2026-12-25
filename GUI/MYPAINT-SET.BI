''
' DRAW - GUI/MYPAINT-SET.BI
' =============================================================================
' The MyPaint Brush Settings panel (Rick 2026-11-18: MyPaint's Freehand options -
' "make it a panel similar to pen control, ok? so it can be docked"): a dock panel
' (DP_MYPSET, View > MyPaint Brush Settings, CFG.MYPAINT_SETTINGS) of sliders for the
' brush in use, as MyPaint's own:
'   SIZE     DRAW's brush size (CFG.MYPAINT_SIZE_FROM_BRUSH, the default: a BRUSH_PIXEL_SIZES index)
'            or the radius over the file's (CFG.MYPAINT_SIZE: tenths of a log step, -40..40)
'   OPAQUE   opaque            0..2
'   SHARP    hardness          0..1
'   GAIN     pressure_gain_log -1.8..1.8
'   PIGMENT  paint_mode        0..1 (spectral pigment mixing)
'   SMOOTH   slow_tracking     0..10
'   PRESSURE the pressure the mouse paints with (CFG.MYPAINT_MOUSE_PRESSURE %; a pen its own)
'   TWIST    the pen barrel rotation every event gets (CFG.MYPAINT_TWIST degrees, mp_set_twist)
' OPAQUE .. SMOOTH change the loaded brush (mp_set_base) and go back to the file's at the
' next load; RESET puts every one back (the file's, SIZE 0, PRESSURE 50, TWIST 0); SAVE
' writes the brush with them as a .myb in MY BRUSHES (MYPAINT_ACT_SAVE).
' One UX form (MPS_html$, 2026-12-25): the brush's name + RESET + SAVE, a sample stroke the brush
' itself paints with these settings (MPS_stroke), a slider and a number box a setting (its name
' yellow when it is not the brush's own value; a double-click on the name = its own again, the
' wheel +/-1, Shift 10), SHOW IT ALONG THE BOTTOM / IN A COLUMN (MPS_place). MPS_frame gives it
' the mouse, MPS_key% the keys while a number is typed.
'
$INCLUDEONCE

CONST MPS_MIN_W = 120 ' narrowest (its units): stacked sliders
CONST MPS_COL_W = 200 ' the width it asks of a column
CONST MPS_SLIDER_W = 190 ' a setting's width with several side by side (a wide dock)
CONST MPS_HEAD_H = 20 ' heights of its parts: the first and the last row, the sample stroke, a setting, the hint
CONST MPS_STROKE_H = 40
CONST MPS_ROW_H = 20
CONST MPS_SAY_H = 28
CONST MPS_N = 8

' the settings, 1 .. MPS_N
CONST MPS_SIZE = 1
CONST MPS_OPAQUE = 2
CONST MPS_SHARP = 3
CONST MPS_GAIN = 4
CONST MPS_PIGMENT = 5
CONST MPS_SMOOTH = 6
CONST MPS_PRESSURE = 7
CONST MPS_TWIST = 8

' actions (GUI/COMMAND.BM; free range checked 2026-11-18)
CONST MPS_ACT_PANEL = 2687 ' View > MyPaint Brush Settings
CONST MPS_ACT_RESET = 2688 ' every setting back to the brush file's

TYPE MPS_OBJ
    x       AS INTEGER ' the rect it was given (its units)
    y       AS INTEGER
    w       AS INTEGER
    h       AS INTEGER
    visible AS INTEGER
    form    AS LONG    ' its UX form, 0 = none yet
    gen     AS LONG    ' the theme it was made for (UXD_theme_changed%)
    key     AS STRING  ' what else it was made for (MPS_make)
    sig     AS STRING  ' what the sample stroke shows
    nm      AS STRING  ' the brush's name as shown
    held    AS INTEGER ' the buttons it holds since a press on it
    gotPress AS INTEGER ' the mouse pipeline gave it this frame's press
    over    AS INTEGER ' the pointer is on it
    inRow   AS INTEGER ' docked along the top / the bottom
    unsaved AS INTEGER ' a value for DRAW.cfg changed: saved when the slider is let go
    idsOK   AS INTEGER ' MPS_ID filled
END TYPE
DIM SHARED MPS AS MPS_OBJ
DIM SHARED MPS_WAS(1 TO MPS_N) AS STRING ' each value as the form had it last
DIM SHARED MPS_CHG(1 TO MPS_N) AS INTEGER ' its name is yellow: not the brush's own value
DIM SHARED MPS_ID(1 TO MPS_N) AS LONG    ' libmypaint setting ids (OPAQUE .. SMOOTH)
DIM SHARED MPS_FILEV(1 TO MPS_N) AS INTEGER ' the brush file's values in slider units (MPS_capture)
