''
' DRAW - TOOLS/HISTORY.BI
' =============================================================================
' Unified chronological history scaffolding.
'
' This module is the replacement target for split pixel and workspace undo.
' It is intentionally introduced first as a compiled foundation before producers
' are rerouted to it.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST HISTORY_MAX_RECORDS = 1024

CONST HISTORY_KIND_NONE                = 0
CONST HISTORY_KIND_LAYER_ADD           = 1
CONST HISTORY_KIND_LAYER_DELETE        = 2
CONST HISTORY_KIND_LAYER_REORDER       = 3
CONST HISTORY_KIND_SELECTION_CHANGE    = 4
CONST HISTORY_KIND_LINE                = 5
CONST HISTORY_KIND_RECT                = 6
CONST HISTORY_KIND_ELLIPSE             = 7
CONST HISTORY_KIND_FILL                = 8
CONST HISTORY_KIND_BRUSH               = 9
CONST HISTORY_KIND_TRANSFORM           = 10
CONST HISTORY_KIND_LAYER_RENAME        = 11
CONST HISTORY_KIND_POLYLINE            = 12
CONST HISTORY_KIND_LAYER_MERGE         = 13
CONST HISTORY_KIND_LAYER_MERGE_VISIBLE = 14
CONST HISTORY_KIND_RASTERIZE           = 15
CONST HISTORY_KIND_GROUP_REPARENT      = 16
CONST HISTORY_KIND_MERGE_GROUP         = 17
CONST HISTORY_KIND_CANVAS_RESIZE       = 18 ' Canvas or image resize (stores all layer pixels in payload)
CONST HISTORY_KIND_BEZIER              = 19 ' Bezier curve path (reuses polyline record structure)
CONST HISTORY_KIND_PALETTE             = 20 ' Palette state (colors/count/FG-BG) snapshot; before+after in payload
CONST HISTORY_KIND_ANIM_FRAMES         = 21 ' Frame operation (TOOLS/ANIM-OPS): whole-sheet snapshots before+after in payload
CONST HISTORY_KIND_CLIP               = 22 ' Clip layer settings / bake (TOOLS/CLIP): CLIP_state$ before+after in payload
CONST HISTORY_KIND_LAYER_LANES        = 23 ' A pixel layer's / group's keyframe lanes (TOOLS/LAYER-LANES): LL_state$ before+after in payload
CONST HISTORY_KIND_TEXTMODE           = 24 ' A TEXTMODE layer's editing session (TOOLS/TEXTMODE-EDIT): its text data before+after in payload
CONST HISTORY_KIND_CODE               = 25 ' A code layer's type + data (TOOLS/CODE-LAYER-RUN: RASTERIZE, EMBED SOURCE...): CLAY_state$ before+after in payload
CONST HISTORY_KIND_FADE               = 27 ' A picture layer's transparency gradient (TOOLS/FADE): state before+after in payload
CONST HISTORY_KIND_LAYER_FX          = 28 ' A layer's live effects (TOOLS/LAYER-FX): LFX_state$ before+after in payload
CONST HISTORY_KIND_SLICES             = 26 ' The slices (TOOLS/SLICE): their list before+after in payload

CONST HISTORY_FLAG_FILLED       = 1
CONST HISTORY_FLAG_CUSTOM_BRUSH = 2
CONST HISTORY_FLAG_THICK_BRUSH  = 4
CONST HISTORY_FLAG_CLIPPED      = 8
CONST HISTORY_FLAG_SYMMETRY     = 16
CONST HISTORY_FLAG_PAINT_MODE   = 32        ' Drawer paint mode active (gradient/pattern) — forces raster export
CONST HISTORY_FLAG_FORCE_RASTER = 4096      ' Pixels the vector op can't reproduce (anti-aliasing, ellipse spokes/rings) — forces raster export (bits 6-11 are line caps)

' Line end-cap types packed into bits 6-8 (start) and 9-11 (end) of flags LONG
CONST HISTORY_FLAG_LINE_CAP_START_SHIFT = 6
CONST HISTORY_FLAG_LINE_CAP_END_SHIFT   = 9
CONST HISTORY_FLAG_LINE_CAP_MASK        = 7

CONST HISTORY_EXPORT_NONE     = 0
CONST HISTORY_EXPORT_DIRECT   = 1
CONST HISTORY_EXPORT_EXPANDED = 2
CONST HISTORY_EXPORT_RASTER   = 3

TYPE HISTORY_RECORD
    kind             AS INTEGER
    exportKind       AS INTEGER
    sequence         AS LONG
    primaryLayerId   AS LONG
    secondaryLayerId AS LONG
    slotIndex        AS INTEGER
    oldZIndex        AS INTEGER
    newZIndex        AS INTEGER
    img              AS LONG
    img2             AS LONG
    oldName          AS STRING * 64
    newName          AS STRING * 64
    oldOpacity       AS INTEGER
    oldVisible       AS INTEGER
    oldOpacityLock   AS INTEGER
    oldBlendMode     AS INTEGER
    layerType        AS INTEGER
    toolId           AS INTEGER
    flags            AS LONG
    x1               AS INTEGER
    y1               AS INTEGER
    x2               AS INTEGER
    y2               AS INTEGER
    w                AS INTEGER
    h                AS INTEGER
    colorFG          AS _UNSIGNED LONG
    colorBG          AS _UNSIGNED LONG
    ' Group membership stored as the PARENT GROUP's stable historyId&, never a
    ' raw slot index — slots are reused (LAYERS_new%), so a stored slot index
    ' goes stale and reattaches the layer to whatever now occupies that slot
    ' (BUG-20). 0 = top-level (no parent). Resolve to a live slot at restore
    ' time with HISTORY_parent_id_to_slot%. See symbolParentId for the same idiom.
    oldParentGroupId AS LONG ' LAYER_ADD/DELETE: the parent group. GROUP_REPARENT: old parent.
    newParentGroupId AS LONG ' GROUP_REPARENT only: new parent group.
    payloadOffset    AS LONG
    payloadLength    AS LONG
    label            AS STRING * 32
END TYPE

TYPE HISTORY_SYSTEM
    current      AS INTEGER
    count        AS INTEGER
    maxRecords   AS INTEGER
    nextSequence AS LONG
    recording    AS INTEGER
END TYPE

DIM SHARED HISTORY                  AS HISTORY_SYSTEM
DIM SHARED HISTORY_RECORDS(1 TO HISTORY_MAX_RECORDS) AS HISTORY_RECORD
DIM SHARED HISTORY_PAYLOADS(1 TO HISTORY_MAX_RECORDS) AS STRING
DIM SHARED HISTORY_IN_PROGRESS      AS INTEGER
DIM SHARED HISTORY_GROUP_ACTIVE     AS INTEGER
DIM SHARED HISTORY_GROUP_SEQUENCE   AS LONG
DIM SHARED HISTORY_GROUP_DEPTH      AS INTEGER ' begin_group calls inside an open group (each end_group takes one off first)
DIM SHARED HISTORY_saved_this_frame AS INTEGER ' Prevent double-saves in same frame
DIM SHARED UNDO_SEQ                 AS LONG    ' Monotonic sequence counter for history records

' Index of the record the LAST HISTORY_record_* call actually committed, or 0
' if it declined to record (undo/redo in progress, already recording, history
' capped). Cleared by HISTORY_begin_record%, set by HISTORY_commit_record.
'
' Callers that need to stamp extra fields onto the record they just created
' MUST test this instead of indexing HISTORY_RECORDS(HISTORY.current%): the
' record calls can bail out silently, and HISTORY.current% is then either 0 —
' HISTORY_RECORDS is 1-based, so that is a subscript error — or, worse, still
' pointing at some earlier unrelated record that would be quietly corrupted.
DIM SHARED HISTORY_LAST_RECORD AS INTEGER

' ---- Selection snapshot (for HISTORY_KIND_SELECTION_CHANGE records) ----
TYPE HISTORY_SEL_SNAP
    sel_active       AS INTEGER
    sel_initialized  AS INTEGER
    sel_user_created AS INTEGER
    sel_box_x        AS INTEGER
    sel_box_y        AS INTEGER
    sel_box_w        AS INTEGER
    sel_box_h        AS INTEGER
    sel_box_state    AS INTEGER
    sel_wand_has     AS INTEGER
    sel_wand_min_x   AS INTEGER
    sel_wand_min_y   AS INTEGER
    sel_wand_max_x   AS INTEGER
    sel_wand_max_y   AS INTEGER
    sel_variant      AS INTEGER
    sel_mode         AS INTEGER
    sel_cfg_init_x   AS INTEGER
    sel_cfg_init_y   AS INTEGER
    sel_cfg_init_w   AS INTEGER
    sel_cfg_init_h   AS INTEGER
    sel_mask         AS LONG
END TYPE

DIM SHARED HISTORY_SEL_DATA(1 TO HISTORY_MAX_RECORDS) AS HISTORY_SEL_SNAP

' ---- Merge-visible per-layer backup (for HISTORY_KIND_LAYER_MERGE_VISIBLE) ----
CONST HISTORY_MAX_MV_SLOTS = 64

TYPE HISTORY_MV_ENTRY
    slotIndex      AS INTEGER
    layerId        AS LONG
    zIndex         AS INTEGER
    opacity        AS INTEGER
    visible        AS INTEGER
    opacityLock    AS INTEGER
    blendMode      AS INTEGER
    img            AS LONG
    label          AS STRING * 64
    parentGroupIdx AS INTEGER ' DEPRECATED (raw slot, BUG-20) — kept for struct stability; restore reads parentGroupId&
    parentGroupId  AS LONG    ' Parent group's stable historyId& (0 = top-level). Source of truth on restore.
    layerType      AS INTEGER
    passThrough    AS INTEGER
    collapsed      AS INTEGER
END TYPE

' HISTORY_MV_DATA(mvSlot, layerEntry) — first dim is the MV slot (1..HISTORY_MAX_MV_SLOTS),
' second dim is the per-source-layer backup (1..64).
' HISTORY_MV_SLOT(recordIdx) maps a history record index to its MV slot.
' HISTORY_MV_COUNT(mvSlot) tracks how many layers are stored in that slot.
DIM SHARED HISTORY_MV_COUNT(1 TO HISTORY_MAX_MV_SLOTS) AS INTEGER
DIM SHARED HISTORY_MV_DATA(1 TO HISTORY_MAX_MV_SLOTS, 1 TO MAX_LAYERS) AS HISTORY_MV_ENTRY
DIM SHARED HISTORY_MV_SLOT(1 TO HISTORY_MAX_RECORDS) AS INTEGER

' ---- Staged selection pending commit ----
DIM SHARED HISTORY_SEL_PENDING     AS HISTORY_SEL_SNAP
DIM SHARED HISTORY_HAS_PENDING_SEL AS INTEGER

