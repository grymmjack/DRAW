$INCLUDEONCE
' =============================================================================
' UX INSPECTOR (GUI SDK M6): devtools for a UX form shown in DRAW - the LAYER
' PROPERTIES panel's form (action UXIN_ACT_OPEN, the panel's right-click menu) or a
' CODE EFFECT's form (Ctrl+Shift+I in its dialog). A modal dialog: the form on the
' left (a click picks the element under it; the hovered one is outlined), the
' library's inspector form (QB64_GJ_LIB/UX/UX-INSPECT) on the right - the elements,
' the picked one's box and styles, a style set live on the real form.
' QA: <DOCK_DUMP>.uxi while it is up (UXIN_qa).
' =============================================================================

CONST UXIN_ACT_OPEN = 2948 ' View > INSPECT FORM (the LAYER PROPERTIES form; 2946 is the panel, 2947 CODE EFFECT)
CONST UXIN_IW = 300        ' the inspector's width (dialog px)
CONST UXIN_IH = 440        ' ... its least height
CONST UXIN_TW_MAX = 640    ' the target form shown at most this big
CONST UXIN_TH_MAX = 520
CONST UXIN_PAD = 6

TYPE UXIN_OBJ
    tx AS INTEGER     ' the target's place in the dialog (dialog px, under the title)
    ty AS INTEGER
    tw AS INTEGER     ' ... its size while inspected
    th AS INTEGER
    ix AS INTEGER     ' the inspector's place
    ih AS INTEGER
    hover AS LONG     ' the element under the pointer (0 = none)
    held AS INTEGER   ' a press on the inspector form: it keeps the mouse until let go
    oldB AS INTEGER
    qaWas AS STRING
END TYPE
DIM SHARED UXIN AS UXIN_OBJ
