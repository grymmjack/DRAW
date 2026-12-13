''
' DRAW - TOOLS/MOVE.BI
' =============================================================================
' Move and transform tool - moves and transforms selected pixels.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

TYPE MOVE_OBJ
    ACTIVE          AS INTEGER        ' Whether move tool is active
    TRANSFORMING    AS INTEGER        ' Whether actively transforming
    TRANSFORM_TYPE  AS INTEGER        ' 0 = move, 1 = scale, 2 = stretch
    SELECTION_IMAGE AS LONG           ' Image buffer holding selected pixels
    PREVIEW_BUFFER  AS LONG           ' Buffer for realtime preview of painting layer with move applied
    ORIGINAL_X      AS INTEGER        ' Original selection X (for ESC cancel)
    ORIGINAL_Y      AS INTEGER        ' Original selection Y (for ESC cancel)
    ORIGINAL_W      AS INTEGER        ' Original selection width (for ESC cancel)
    ORIGINAL_H      AS INTEGER        ' Original selection height (for ESC cancel)
    SELECTION_X     AS INTEGER        ' Current base selection X
    SELECTION_Y     AS INTEGER        ' Current base selection Y
    SELECTION_W     AS INTEGER        ' Current base selection width
    SELECTION_H     AS INTEGER        ' Current base selection height
    START_X         AS INTEGER        ' Transform start X
    START_Y         AS INTEGER        ' Transform start Y
    CURRENT_X       AS INTEGER        ' Current transform X
    CURRENT_Y       AS INTEGER        ' Current transform Y
    CURRENT_W       AS INTEGER        ' Current transform width
    CURRENT_H       AS INTEGER        ' Current transform height
    HANDLE          AS INTEGER        ' Which handle being dragged (0 = center, 1-8 = corners/sides)
    CLONING         AS INTEGER        ' Whether ALT is held (clone mode)
    IS_PASTE        AS INTEGER        ' TRUE when this move session is a paste — forces clone mode regardless of ALT so committing never clears the layer (paste must never erase existing pixels)
    CLONE_STAMPED   AS INTEGER        ' TRUE if any stamp was placed in this move session
    WHOLE_LAYER     AS INTEGER        ' TRUE when no selection: the whole layer was lifted (its marquee is the auto one)
    CONTENT_FLIPPED AS INTEGER        ' TRUE if the float was flipped in place (H/V) — content changed but X/Y/W/H did not, so MOVE_apply_transform must NOT no-op the commit
    CONSTRAIN       AS INTEGER        ' Whether SHIFT is held (constrain proportions)
    CAPTURED_LAYER  AS INTEGER        ' Layer index that was captured (ensures apply targets correct layer)
    ORIGINAL_IMAGE  AS LONG           ' Preserved original image for lossless re-scaling
    ORIGINAL_IMG_W  AS INTEGER        ' Width of original image
    ORIGINAL_IMG_H  AS INTEGER        ' Height of original image
    SCALE_FACTOR    AS SINGLE         ' Cumulative scale factor (1.0 = original)
    GROUP_ORIGIN    AS INTEGER        ' Group header index that triggered auto-select (0 = not a group move)
    SYMBOL_CHILD    AS INTEGER        ' TRUE when dragging a symbol child (offset-based, no pixel capture)
    SYMBOL_ORIG_OX  AS INTEGER        ' Original symbolOffsetX at capture time (for cancel)
    SYMBOL_ORIG_OY  AS INTEGER        ' Original symbolOffsetY at capture time (for cancel)
    SYMBOL_ORIG_SX  AS SINGLE         ' Original symbolScaleX at capture time (for cancel/scale)
    SYMBOL_ORIG_SY  AS SINGLE         ' Original symbolScaleY at capture time (for cancel/scale)
    ' Photoshop-style "leave BG behind" for keyboard Ctrl/Ctrl+Shift+Arrow nudges:
    ' when TRUE the original-region clear in MOVE_apply_transform fills with the
    ' captured BG color instead of transparent. Set by keyboard nudge handler at
    ' first lift; ignored when MOVE.CLONING is TRUE.
    BG_FILL_ON_LIFT AS INTEGER        ' TRUE if first nudge requested BG fill
    BG_FILL_COLOR   AS _UNSIGNED LONG ' Cached _RGBA32 fill color at lift time
END TYPE

DIM SHARED MOVE AS MOVE_OBJ

' Multi-layer move: snapshot of multi-selected layers at capture time.
' When multiple layers are selected, translation propagates to all of them.
REDIM SHARED MOVE_MULTI_LAYERS(1 TO MAX_LAYERS) AS INTEGER   ' Layer indices (0 = unused slot)
DIM SHARED MOVE_MULTI_COUNT AS INTEGER                       ' Count of snapshotted layers
MOVE_MULTI_COUNT% = 0
' Per-layer original snapshots (canvas-sized copies taken at capture time)
REDIM SHARED MOVE_MULTI_ORIGINALS(1 TO MAX_LAYERS) AS LONG
' Per-layer preview buffers (canvas-sized, shifted by current drag delta each frame)
REDIM SHARED MOVE_MULTI_PREVIEWS(1 TO MAX_LAYERS) AS LONG


' Shared state for layer-level lossless scaling
DIM SHARED SCALE_ORIGINAL_IMAGE AS LONG                      ' Backup of layer before first scale op
DIM SHARED SCALE_ORIGINAL_LAYER AS INTEGER                   ' Which layer the backup belongs to
DIM SHARED SCALE_FACTOR_LAYER   AS SINGLE                    ' Cumulative scale factor for layer scaling
' Per-layer non-destructive scale state for MULTI-SELECT instant scale (page up/down).
' The active layer uses the scalars above; every OTHER selected layer needs its own
' pristine original + cumulative factor so scaling down then up restores it losslessly.
DIM SHARED SCALE_ORIGINAL_IMAGE_L(1 TO MAX_LAYERS) AS LONG   ' per-layer original backup
DIM SHARED SCALE_FACTOR_LAYER_L(1 TO MAX_LAYERS)   AS SINGLE ' per-layer cumulative factor
' Whole-layer flip / scale / rotate turn about the centre of the content (Rick
' 2026-12-13: scaled art drifted off the canvas when it turned about the buffer's
' centre). CMD_xf_union finds the box of the non-transparent pixels of the
' layers the op takes (the current one + the multi-selected), canvas px;
' CMD_xf_apply does the op to that box of one layer and puts it back centred
' where it was. CMD_XF_ON: the CMD_ml_* helpers do the same (Flip Canvas does not).
CONST CMD_XF_FLIP_H = 1, CMD_XF_FLIP_V = 2, CMD_XF_SCALE = 3, CMD_XF_ROT_CW = 4, CMD_XF_ROT_CCW = 5
DIM SHARED CMD_XF_ON AS INTEGER
DIM SHARED CMD_XF_BX AS LONG, CMD_XF_BY AS LONG, CMD_XF_BW AS LONG, CMD_XF_BH AS LONG
DIM SHARED SCALE_XF_BX AS LONG, SCALE_XF_BY AS LONG, SCALE_XF_BW AS LONG, SCALE_XF_BH AS LONG ' a scale session's box (from the originals: it does not move between steps)
SCALE_ORIGINAL_IMAGE = 0
SCALE_ORIGINAL_LAYER = 0
SCALE_FACTOR_LAYER   = 1.0
