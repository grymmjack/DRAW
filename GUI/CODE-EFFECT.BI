$INCLUDEONCE
' =============================================================================
' GUI/CODE-EFFECT.BI - the Effect dialog (CFX_): Effects > CODE EFFECT...
' (CLAY_ACT_EFFECT 2947). The Effects SDK (PLANS/DRAW GUI SDK.md section 10): an
' effect is a .DRAW.BAS with '$DRAW:EFFECT that reads DRAW_INPUT (a PNG of the layer,
' or of the selection's box of it) and writes OUTPUT$ the same size. Its '$UX:INPUT
' lines (or its HTML form) are its settings, as a code layer's.
'
' The dialog is two UX forms in a DIALOG_CTX: the frame (the effects list, a <canvas>
' preview, presets, OK / CANCEL - CFX_frame_html$) and the effect's own form placed
' over the frame's #FXBOX. A changed value runs a preview (debounced) through the code
' layers' job runner (CLAY_fx_start%, TOOLS/CODE-LAYER-RUN); OK applies the effect to
' the current layer as one undo step (IMAGE_ADJ_apply_spatial). EFFECTS > REDO LAST
' EFFECT (Ctrl+F) runs it again with the same values, no dialog (CFX_repeat).
'
' Effects: ASSETS/EFFECTS (shipped) and <data>/EFFECTS (the user's: NEW makes one
' there from ASSETS/CODE/NEW-EFFECT.draw.bas), plus any opened with OPEN this session.
' A sub-folder is a group (CFX_GROUP): a header in the list, a flyout in the EFFECTS
' menu whose rows (CFX_ACT_ITEM0 + n) open the dialog on that one effect (CFX.alone:
' no list). The user's own effects outside a folder are the group MY EFFECTS.
' Presets: <data>/EFFECTS/PRESETS/<form id>/*.uxp; each effect's last values:
' <data>/EFFECTS/PRESETS/<form id>/.last (read when it opens again).
' =============================================================================

CONST CFX_MAX = 160         ' effects listed
CONST CFX_PR_MAX = 40       ' presets listed
CONST CFX_PR_EXT = ".uxp"
CONST CFX_FACTORY_DIR = "ASSETS/PRESETS/EFFECTS/" ' + <effect id>/*.uxp: shipped presets, copied in once per name (CFX_pr_seed)
CONST CFX_W = 680           ' the dialog's first size (dialog px); dragged bigger or smaller: CODE_EFFECT_W / _H
CONST CFX_H = 412
CONST CFX_MIN_H = 260
CONST CFX_SIDE_W = 138      ' the effects list's column (132 + its margin): a one-effect dialog is this much narrower
CONST CFX_PV_MAX = 307200   ' a picture up to this many pixels (640 x 480) previews whole; a bigger one a crop:
CONST CFX_PV_W = 480        ' ... this big, from its middle (PREVIEW = 1)
CONST CFX_PV_H = 360
CONST CFX_DEBOUNCE = 0.15   ' seconds a value must rest before its preview runs

CONST CFX_ACT_ITEM0 = 3200  ' + n - 1: the EFFECTS menu's row for effect n of CFX_MENU_PATH (3200 - 3319; CFX_MENU_MAX in GUI/MENUBAR.BI)
CONST CFX_MINE = "MY EFFECTS" ' the group of the user's effects outside a folder
CONST CFX_OPENED_GRP = "OPENED" ' ... of those opened from elsewhere this session

CONST CFX_JOB_NONE = 0
CONST CFX_JOB_PREVIEW = 1
CONST CFX_JOB_FULL = 2      ' OK: the whole INPUT (when the preview was not it)

TYPE CFX_OBJ
    frm      AS LONG    ' the frame form
    fx       AS LONG    ' the effect's form (0 = none: no inputs, or it failed - msg says)
    cur      AS INTEGER ' the effect shown (1..CFX_N)
    alone    AS INTEGER ' TRUE: opened from its menu row - this effect only, no list
    fxId     AS STRING  ' its presets' folder name (its form id, cleaned)
    msg      AS STRING  ' why it has no form
    inImg    AS LONG    ' the INPUT: the current layer's pixels (the canvas), or the selection's box of them
    x0       AS LONG    ' ... where it came from (canvas px)
    y0       AS LONG
    pvIn     AS LONG    ' the preview's INPUT: inImg itself, or a crop of it
    pvFull   AS INTEGER ' pvIn is inImg (a preview's picture is the result)
    pvX      AS LONG    ' ... its corner on the canvas
    pvY      AS LONG
    pvOut    AS LONG    ' the last preview's picture (0 = none yet)
    pvVals   AS STRING  ' ... made with these values
    pvPath   AS STRING  ' ... by this effect
    shown    AS LONG    ' the picture the canvas has (pvIn or pvOut): put again only when it changes
    pvShow   AS LONG    ' that picture over the transparency checks (what the canvas holds)
    dirty    AS INTEGER ' the values (or the effect) changed since the last preview started
    changeT  AS DOUBLE  ' TIMER of that change
    job      AS INTEGER ' CFX_JOB_*: the effect job this dialog started, running
    jobVals  AS STRING  ' ... with these values
    jobT     AS DOUBLE  ' ... since
    okWait   AS INTEGER ' OK was pressed: apply when the run ends
    status   AS STRING  ' the line in the bar
    log      AS STRING  ' the last run's compile + run output (LOG)
    held     AS INTEGER ' a press on a form: it has the mouse until the buttons are up
    heldOn   AS INTEGER ' 1 the frame, 2 the effect's form
    oldB     AS INTEGER
    bx       AS INTEGER ' #FXBOX in the frame form's px
    by       AS INTEGER
    bw       AS INTEGER
    bh       AS INTEGER
    prKey    AS STRING  ' the presets as the frame lists them (made again when they change)
    prCur    AS STRING  ' the preset the values are ("" = none)
    applied  AS INTEGER ' TRUE: OK applied it
    qaWas    AS STRING  ' the QA dump as last written
END TYPE
DIM SHARED CFX AS CFX_OBJ
DIM SHARED CFX_N AS INTEGER
DIM SHARED CFX_PATH(1 TO CFX_MAX) AS STRING
DIM SHARED CFX_NAME(1 TO CFX_MAX) AS STRING
DIM SHARED CFX_GROUP(1 TO CFX_MAX) AS STRING ' its folder's name ("" = the shipped top folder), CFX_MINE, CFX_OPENED_GRP
DIM SHARED CFX_PR_N AS INTEGER
DIM SHARED CFX_PR(1 TO CFX_PR_MAX) AS STRING
DIM SHARED CFX_LAST AS STRING      ' the effect last applied (path) - the dialog opens on it, Ctrl+F runs it
DIM SHARED CFX_LAST_VALS AS STRING ' ... with these values
DIM SHARED CFX_OPENED AS STRING    ' effects opened from elsewhere this session (LF + path + LF ...)
