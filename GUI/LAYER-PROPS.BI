''
' DRAW - GUI/LAYER-PROPS.BI
' =============================================================================
' The LAYER PROPERTIES panel (plan PLANS/DRAW GUI SDK.md section 9, milestone M2): the
' current code layer's form, a dock panel (DP_LAYERPROPS, View > Panels > LAYER
' PROPERTIES, CFG.LAYER_PROPS_PANEL). The form is the program's own: its '$UX:INPUT lines
' (a label column and a control column), its '$UX:FORM block, or a NAME.html / .css
' beside it - read by the UX library (UX_from_source%), shown through DRAW's adapter
' (GUI/UX-DRAW). Inert: nothing runs to show it, so it shows before the trust question.
'   values     NAME=value lines per code layer (CLAY_VALS), handed to the program as
'              DRAW_<NAME> / @NAME@ like the built-in vars (CLAY_vars_from_form); an
'              input named like a built-in var is left out and the panel says so
'   re-render  a change queues the layer (CLAY_refresh): the program it has runs again,
'              no compile (the source did not change). While a job runs the newest
'              values wait; only the latest runs next.
'   input      the mouse while over the form or holding one of its controls (LPP_frame,
'              each frame), the wheel, keys while one of its text fields is edited
'              (LPP_key% from the main loop; DRAW's hotkeys stay off meanwhile)
' QA: the dock dump's LPP / LPPV / LPPB lines (LPP_dump$).
'
$INCLUDEONCE

CONST LPP_MIN_W = 120 ' narrowest (its units)
CONST LPP_COL_W = 200 ' the width it asks of a column
CONST LPP_ACT_PANEL = 2946 ' View > Panels > LAYER PROPERTIES (next to the code layers' 2940-2945; checked free 2026-12-14)

TYPE LPP_OBJ
    x        AS INTEGER ' the rect it was given (its units)
    y        AS INTEGER
    w        AS INTEGER
    h        AS INTEGER
    visible  AS INTEGER
    form     AS LONG    ' the UX form shown (0 = none)
    layerId  AS LONG    ' the code layer it is for (historyId)
    fkey     AS STRING  ' what the form was made from (LPP_form_key$): a change makes it again
    themeGen AS LONG    ' the theme it was made in (UXD_theme_changed%)
    msg      AS STRING  ' shown instead of a form: no inputs / why it did not load
    note     AS STRING  ' shown under the form: inputs left out (a built-in var's name)
    fx       AS INTEGER ' the form's rect (its units)
    fy       AS INTEGER
    fw       AS INTEGER
    fh       AS INTEGER
    held     AS INTEGER ' mouse buttons pressed on the form: it has the mouse until they are up
END TYPE
DIM SHARED LPP AS LPP_OBJ
