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
'   kept       in the .draw (the drCd chunk, CLAY_chunk$), in undo (CLAY_state$: one step
'              per gesture - a slider drag, a text field edited until it lets go -
'              LPP_commit) and as presets: right-click the panel (LPP_menu_*), NAME=value
'              files (.uxp, UX_preset_*) in <data>/CODE-LAYERS/PRESETS/<form id>/, the
'              form id = <form id> or the source's name. A preset named DEFAULT gives a
'              layer its first values.
'   the bar    (UX-31, Rick 2026-12-14) on top of every form, DRAW's own (a small UX form):
'              PRESET dropdown + SAVE / REN / DEL, RANDOM [AMOUNT %] GO - GO moves every
'              value toward a random one by AMOUNT (UX_random_values$: min / max / step /
'              choices kept, text and random="off" left alone), one undo step.
'              CFG.LAYER_PROPS_RANDOM keeps the AMOUNT.
' QA: the dock dump's LPP / LPPV / LPPB / LPPO / LPPP / LPPX / LPPC lines (LPP_dump$).
'
$INCLUDEONCE

CONST LPP_MIN_W = 120 ' narrowest (its units)
CONST LPP_COL_W = 200 ' the width it asks of a column
CONST LPP_ACT_PANEL = 2946 ' View > Panels > LAYER PROPERTIES (next to the code layers' 2940-2945; checked free 2026-12-14)
' ...and its pages, a row each under it (Rick 2026-12-25: "i cannot find the 3D panel"): LPP_ACT_PAGE + LPP_PG_* - 1
CONST LPP_PG_3D = 1, LPP_PG_VECTOR = 2, LPP_PG_RIP = 3, LPP_PG_TELETEXT = 4, LPP_PG_SHADER = 5, LPP_PG_CODE = 6, LPP_PG_FX = 7, LPP_PG_SLICES = 8, LPP_PG_IGS = 9, LPP_PAGES = 9
CONST LPP_ACT_PAGE = 2970, LPP_ACT_PAGE_LAST = 2978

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
    vals     AS STRING  ' the values the form shows: CLAY_VALS changed elsewhere (undo, a load) -> shown
    before   AS STRING  ' CLAY_state$ before the edit in progress ("" = none): LPP_commit records it
    beforeId AS LONG    ' ... of the layer with this historyId
    pkey     AS STRING  ' the presets folder's name (the form id)
    bar      AS LONG    ' the standard bar's form (UX-31): presets row + RANDOM [AMOUNT] GO - every form gets it (DRAW chrome, made of markup)
    drop     AS INTEGER ' its PRESET list is open: the bar's form reaches down to the panel's end, the list drawn over the form (a list cannot draw past its form)
    bx       AS INTEGER ' its rect (its units)
    by       AS INTEGER
    bw       AS INTEGER
    bh       AS INTEGER
    barKey   AS STRING  ' the preset names it lists: a change makes it again
    barCur   AS STRING  ' the preset its dropdown shows
    heldOn   AS INTEGER ' what LPP.held belongs to: 1 the form, 2 the bar
    gotPress AS INTEGER ' the mouse pipeline gave it this frame's left press (LPP_click%): a press a menu took is not its
    cfgDirty AS INTEGER ' the AMOUNT changed: saved when the mouse lets go
    nk       AS INTEGER ' keyable values (UX-35: LPP_KN...): sliders, number boxes, checkboxes
    gut      AS INTEGER ' the keyframe gutter's width left of the form (0 = no frames: none)
    src      AS STRING  ' animated: the values (CLAY_vals_at$) the form was last set to - a new frame / key sets it again
END TYPE
DIM SHARED LPP AS LPP_OBJ

' Keyframes (UX-35, PLANS/CODE-LAYER-KEYS.md): while the document has frames, a diamond
' left of each keyable value - dim = one value for every frame, an outline = animated, filled
' = a key on this frame. Click: key the value here / take this frame's key away.
CONST LPP_KMAX = 255 ' (as many as a code layer can have values, CLAY_VAR_MAX)
CONST LPP_GUT = 12 ' the gutter's width (its units)
DIM SHARED LPP_KN(1 TO LPP_KMAX) AS STRING  ' the value's name
DIM SHARED LPP_KK(1 TO LPP_KMAX) AS INTEGER ' CLAY_LK_*
DIM SHARED LPP_KS(1 TO LPP_KMAX) AS SINGLE  ' its control's step (0 = none)
DIM SHARED LPP_KLO(1 TO LPP_KMAX) AS SINGLE ' its min / max (lo >= hi: none)
DIM SHARED LPP_KHI(1 TO LPP_KMAX) AS SINGLE
DIM SHARED LPP_KOPT(1 TO LPP_KMAX) AS STRING ' a dropdown's / radio group's choices (UX_choices$), one a line

' presets (right-click the panel; the menu borrows the dock's: DOCK_UI.menuLpp)
CONST LPPR_MAX = 40
CONST LPPR_EXT = ".uxp"
CONST LPPR_FACTORY_DIR = "ASSETS/PRESETS/CODE-LAYERS/" ' + <form id>/*.uxp: shipped presets, copied in once per name (LPPR_seed)
CONST LPPR_SEEDED = ".factory-copied" ' (in a form's presets folder: the factory names already copied - a deleted one stays deleted)
CONST LPPR_ACT_RESET = 1   ' the form's own values
CONST LPPR_ACT_SAVE = 2
CONST LPPR_ACT_DELETE = 3
CONST LPPR_ACT_OPEN = 4
CONST LPPR_ACT_RENAME = 5
CONST LPPR_ACT_RANDOM = 6
CONST LPPR_ACT_INSPECT = 7 ' Inspect Form: the UX INSPECTOR on this form (GUI/UX-INSPECTOR)
CONST LPPR_ACT_PRESET = 100 ' + 1..LPPR_MAX: apply that preset
DIM SHARED LPPR_NAMES(1 TO LPPR_MAX) AS STRING ' DEFAULT first, then A-Z (LPPR_scan)
DIM SHARED LPPR_N AS INTEGER
DIM SHARED LPPR_CUR AS INTEGER ' the preset the values are now (0 = none)
DIM SHARED LPP_MENU_NEXT AS INTEGER ' set before DOCK_menu_open: the next menu is the presets menu
