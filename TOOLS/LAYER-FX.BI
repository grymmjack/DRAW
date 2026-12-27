''
' DRAW - TOOLS/LAYER-FX.BI
' =============================================================================
' Live effects (LFX_), PLANS/SHADER-LAYERS.md: an ordered stack of effects on any layer or group. The
' layer keeps its own pixels (text stays text); it is shown and exported through a picture the stack
' makes from them.
'   entry     a shader (TOOLS/SHADER, ASSETS/SHADERS/FILTER, STYLE and the user's) or a code effect (an
'             effect program that is installed here: GUI/CODE-EFFECT); on / off, mix, blend mode, its
'             values. In one list for the document, in order, by the layer's historyId
'   picture   LFX_IMG(slot), as big as the layer's own (apron too): the canvas part of it goes through the
'             stack, frame by frame when the document has frames. Made again when its signature changes
'             (LFX_tick: the pixels, the stack, what is under it, time), read by LL_src& / LL_flat_src&,
'             so by the canvas and every export. After the keyframe lanes (TOOLS/LAYER-LANES)
'   group     the stack runs on the group's flattened picture (LFX_on_group, the renderer's and the
'             flattener's); a group with a stack is composited on its own
'   code      runs in the background; its last picture shows until the new one is there (LFX_POOL_*)
'   no card   the picture saved in the .draw shows, marked stale
'   style     a stack kept as a file: <data>/EFFECTS/STYLES/*.lfx, shipped ones in ASSETS/EFFECTS/STYLES
' Merging bakes the stacks (LFX_merge_*). APPLY makes it the layer's pixels, APPLY AND KEEP a new layer.
' The panel is GUI/LAYER-FX-PANEL. QA: layer-effects.sh. Dump: LFX / LFXE lines.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST LFX_ACT_FIRST = 3940, LFX_ACT_LAST = 3979
CONST LFX_ACT_PANEL = 3940      ' the stack in LAYER PROPERTIES
CONST LFX_ACT_TOGGLE = 3941     ' the layer's effects on / off
CONST LFX_ACT_APPLY = 3942
CONST LFX_ACT_APPLY_KEEP = 3943
CONST LFX_ACT_COPY = 3944
CONST LFX_ACT_PASTE = 3945
CONST LFX_ACT_CLEAR = 3946
CONST LFX_ACT_SAVE = 3947

CONST LFX_MAX = 256, LFX_POOL = 16
CONST LFX_SHADER = 1, LFX_CODE = 2
CONST LFX_CHUNK_VERSION = 1

' Keys: a setting of an effect can change over the frames, on the X-sheet under its layer. Entry e's lanes are
' row CLAY_MAX + e of the code layers' value lanes (CLAY_LN_*, TOOLS/CODE-LAYER-RUN.BI) with the setting's name
' (@MIX = how much of the effect); a clip's count from its In. What is kept (undo, the .draw, a style, a copy) is
' a line ~KEYS= in LFX_VALS(e): LFX_keys_sync reads it into the row, LFX_keys_store writes it after an edit.
CONST LFX_KEYED_MAX = CLAY_ROWS - CLAY_MAX
CONST LFX_KEYABLE_MAX = 68
DIM SHARED LFX_KSEEN(1 TO LFX_KEYED_MAX) AS STRING ' the ~KEYS the row was read from / written to
TYPE LFX_KEYABLE_TYPE
    kind AS INTEGER ' CLAY_LK_*
    stp AS SINGLE
    lo AS SINGLE
    hi AS SINGLE
END TYPE
DIM SHARED LFX_KA(1 TO LFX_KEYABLE_MAX) AS LFX_KEYABLE_TYPE, LFX_KA_NM(1 TO LFX_KEYABLE_MAX) AS STRING, LFX_KA_OPT(1 TO LFX_KEYABLE_MAX) AS STRING, LFX_KA_N AS INTEGER
DIM SHARED LFX_MENU_E(1 TO 250) AS INTEGER, LFX_MENU_NM(1 TO 250) AS STRING, LFX_MENU_N AS INTEGER ' the X-sheet's + LANE menu

DIM SHARED LFX_N AS INTEGER, LFX_GEN AS LONG
DIM SHARED LFX_ID(1 TO LFX_MAX) AS LONG ' the layer's historyId
DIM SHARED LFX_KIND(1 TO LFX_MAX) AS INTEGER, LFX_ON(1 TO LFX_MAX) AS INTEGER, LFX_MIX(1 TO LFX_MAX) AS INTEGER, LFX_BLEND(1 TO LFX_MAX) AS INTEGER
DIM SHARED LFX_PATH(1 TO LFX_MAX) AS STRING, LFX_SRC(1 TO LFX_MAX) AS STRING, LFX_VALS(1 TO LFX_MAX) AS STRING
DIM SHARED LFX_ERR(1 TO LFX_MAX) AS STRING

DIM SHARED LFX_IMG(1 TO MAX_LAYERS) AS LONG, LFX_SIG(1 TO MAX_LAYERS) AS STRING
DIM SHARED LFX_STALE(1 TO MAX_LAYERS) AS INTEGER ' the picture is the file's: nothing here could make it again
DIM SHARED LFX_BUILDS AS LONG

' code effects' pictures, by what they were made from
DIM SHARED LFX_POOL_SIG(1 TO LFX_POOL) AS STRING, LFX_POOL_TAG(1 TO LFX_POOL) AS STRING, LFX_POOL_IMG(1 TO LFX_POOL) AS LONG, LFX_POOL_USED(1 TO LFX_POOL) AS LONG
TYPE LFX_JOB_TYPE
    state AS INTEGER ' 0 none, 1 waits for the code layers' job, 2 runs
    img AS LONG      ' its input
    slot AS INTEGER
END TYPE
DIM SHARED LFX_JOB AS LFX_JOB_TYPE, LFX_JOB_SIG AS STRING, LFX_JOB_TAG AS STRING, LFX_JOB_PATH AS STRING, LFX_JOB_VALS AS STRING
DIM SHARED LFX_FAILED_SIG AS STRING, LFX_FAILED_MSG AS STRING ' the run that failed last: not again

DIM SHARED LFX_SEL AS INTEGER     ' the entry selected in the panel (1 ... of the current layer)
DIM SHARED LFX_COPIED AS STRING   ' COPY EFFECTS
DIM SHARED LFX_EDIT AS INTEGER    ' the entry the CODE EFFECT dialog edits (0: it is the dialog's own)
