''
' DRAW - LAYERS.BI
' =============================================================================
' UDT for layers and layer panel.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE
CONST LAYER_DROP_ABOVE = 1, LAYER_DROP_BELOW = 2, LAYER_DROP_INTO = 3 ' (LAYER_PANEL.dropRel)
CONST LAYER_REC_DOT_W = 10 ' the record dot before the opacity bar (an animation's layers; LAYER_PANEL_rec_dot%)

' Maximum layer name length (hard compile-time max)
CONST LAYER_NAME_HARD_MAX = 64

' Layer row height in panel (pixels) without thumbnails; LAYER_ROW_H% is the
' height in use (taller with small / medium thumbnails, CFG.LAYER_THUMBNAILS)
CONST LAYER_ROW_HEIGHT_MIN = 20

' Layer panel button sizes
CONST LAYER_BTN_SIZE = 12

' Layer blend mode constants
CONST BLEND_PASS_THROUGH             = -1  ' Group-only: children composite AS if no group exists
CONST BLEND_PASS_THROUGH_POPUP_VALUE = 100 ' Popup menu sentinel (avoids -1 collision with POPUP_MENU_hit_value%)
CONST LAYER_BAR_POPUP_BASE = 220 ' Layer bar menu values: +0..+2 LAYER_PANEL_BAR (off / top / bottom)
CONST LAYER_BAR_H = 14 ' The layer bar's height (panel px)
CONST LAYER_THUMB_POPUP_BASE = 200 ' Thumbnail menu values: +0..+3 LAYER_THUMBNAILS (off / tiny / small / medium), +10..+11 LAYER_THUMB_FIT (content / canvas)
CONST BLEND_NORMAL                   = 0
CONST BLEND_MULTIPLY                 = 1
CONST BLEND_SCREEN                   = 2
CONST BLEND_OVERLAY                  = 3
CONST BLEND_ADD                      = 4
CONST BLEND_SUBTRACT                 = 5
CONST BLEND_DIFFERENCE               = 6
CONST BLEND_DARKEN                   = 7
CONST BLEND_LIGHTEN                  = 8
CONST BLEND_COLOR_DODGE              = 9
CONST BLEND_COLOR_BURN               = 10
CONST BLEND_HARD_LIGHT               = 11
CONST BLEND_SOFT_LIGHT               = 12
CONST BLEND_EXCLUSION                = 13
CONST BLEND_VIVID_LIGHT              = 14
CONST BLEND_LINEAR_LIGHT             = 15
CONST BLEND_PIN_LIGHT                = 16
CONST BLEND_COLOR                    = 17
CONST BLEND_LUMINOSITY               = 18
CONST BLEND_MODE_COUNT               = 19  ' Total number of blend modes

' Layer type constants
CONST LAYER_TYPE_IMAGE         = 0         ' Standard pixel/image layer (default)
CONST LAYER_TYPE_TEXT          = 1         ' Non-destructive text layer
CONST LAYER_TYPE_GROUP         = 2         ' Group container (no pixel data, organizational only)
CONST LAYER_TYPE_SYMBOL_PARENT = 3         ' Symbol parent : editable source layer for linked instances
CONST LAYER_TYPE_SYMBOL_CHILD  = 4         ' Symbol child  : non-editable linked instance of a parent
CONST LAYER_TYPE_AI            = 5         ' AI-generated layer (prompt/seed embedded, regenerable)
CONST LAYER_TYPE_CODE          = 7         ' Code layer: drawn by a QB64-PE program (.DRAW.BAS) DRAW compiles + runs (TOOLS/CODE-LAYER-RUN)
CONST LAYER_TYPE_CLIP          = 6         ' Clip layer: an AnimBrush played across the frames, rebuilt from its settings (TOOLS/CLIP)

' Export mode constants (QB64PE Code Export classification)
CONST EXPORT_MODE_VECTOR = 0               ' All ops are vector-exportable (SUB)
CONST EXPORT_MODE_TEXT   = 1               ' Text layer (SUB:TXT)
CONST EXPORT_MODE_IMG    = 2               ' Has non-vector ops — exports as PNG + _LOADIMAGE (SUB:IMG)
CONST EXPORT_MODE_NONE   = 3               ' Groups — not exported directly

TYPE DRAW_LAYER
    historyId         AS LONG        ' Stable runtime identity for unified history
    zIndex            AS INTEGER     ' Layer stacking order (1 = bottom)
    imgWidth          AS INTEGER     ' Layer dimensions
    imgHeight         AS INTEGER
    imgHandle         AS LONG        ' Image buffer handle
    visible           AS INTEGER     ' Visibility toggle
    isSelected        AS INTEGER     ' Currently selected layer
    lastSelected      AS INTEGER     ' Previous selection state
    label             AS STRING * 64 ' Layer name (max controlled by CFG.LAYER_NAME_MAX_LEN%)
    opacity           AS INTEGER     ' Layer opacity (0-255, 255 = opaque)
    opacityLock       AS INTEGER     ' Opacity lock (draw only on non-transparent pixels)
    blendMode         AS INTEGER     ' Blend mode (see BLEND_* constants, default BLEND_NORMAL)
    ' Opacity cache — avoid _COPYIMAGE + per-pixel loop every frame
    opacityCacheImg   AS LONG        ' Cached opacity-adjusted image (0 = not cached)
    opacityCacheVal   AS INTEGER     ' Opacity value when cache was built
    contentDirty      AS INTEGER     ' TRUE = layer content changed, invalidate opacity cache
    layerType         AS INTEGER     ' LAYER_TYPE_IMAGE (0), LAYER_TYPE_TEXT (1), or LAYER_TYPE_GROUP (2)
    textDataIdx       AS INTEGER     ' Index into TEXT_LAYER_DATA() pool (0 = not a text layer)
    aiDataIdx         AS INTEGER     ' Index into AI_LAYER_DATA() pool (0 = not an AI layer)
    ' Group support fields
    parentGroupIdx    AS INTEGER     ' Index into LAYERS() of parent group (0 = top-level / no group)
    collapsed         AS INTEGER     ' TRUE if group is collapsed in panel (LAYER_TYPE_GROUP only)
    passThrough       AS INTEGER     ' TRUE = pass-through blend (children composite directly); FALSE = isolated group blend
    ' Symbol layer fields
    symbolParentId    AS LONG        ' Child  : historyId& of parent; parent/other : 0
    symbolParentDirty AS INTEGER     ' Parent : TRUE when content edited since last sync
    symbolScaleX      AS SINGLE      ' Child  : X scale factor (default 1.0; negative = flip H)
    symbolScaleY      AS SINGLE      ' Child  : Y scale factor (default 1.0; negative = flip V)
    symbolOffsetX     AS INTEGER     ' Child  : canvas X for top-left of scaled content
    symbolOffsetY     AS INTEGER     ' Child  : canvas Y for top-left of scaled content
    symbolRotation    AS INTEGER     ' Child  : rotation steps (0=none, 1=90CW, 2=180, 3=270CW)
    ' QB64PE Code Export classification (computed from history, undo-aware)
    exportMode        AS INTEGER     ' EXPORT_MODE_VECTOR (0), _TEXT (1), _IMG (2), _NONE (3)
    ' Apron support — non-zero when layer has been lazily promoted to an
    ' apron-extended buffer. Buffer size is (canvasW + 2*apronW) x (canvasH + 2*apronH).
    ' Canvas-coord (cx,cy) maps to buffer-coord (cx + apronW, cy + apronH).
    apronW            AS INTEGER     ' Per-layer apron width in canvas pixels (0 = compact, no apron buffer)
    apronH            AS INTEGER     ' Per-layer apron height in canvas pixels (0 = compact)
    ' Apron render-extraction cache — when layer is promoted (apronW/H > 0),
    ' SCREEN_render must extract the canvas region from the extended buffer
    ' so downstream blit/blend code can use a canvas-sized source. This cache
    ' avoids re-extracting every frame for layers whose content hasn't changed.
    ' Invalidated by promote/demote, history snapshot apply, file load, and
    ' (implicitly) by contentDirty% TRUE which forces re-extraction.
    apronCacheImg     AS LONG        ' Canvas-sized scratch (0 = not allocated)
    apronCacheValid   AS INTEGER     ' TRUE = apronCacheImg holds current canvas region of layer
END TYPE

TYPE LAYER_PANEL_OBJ
    visible          AS INTEGER             ' Panel visibility toggle
    scrollOffset     AS INTEGER             ' Scroll offset for layer list
    fontHandle       AS LONG                ' Tiny5 font handle for panel text
    hoverRow         AS INTEGER             ' Currently hovered layer row (-1 = none)
    draggingRow      AS INTEGER             ' Row being dragged for reorder (-1 = none)
    dragStartY       AS INTEGER             ' Y position when drag started
    dragStartX       AS INTEGER             ' X position when drag started (for threshold)
    opacityDrag      AS INTEGER             ' TRUE if dragging opacity slider
    opacityDragLayer AS INTEGER             ' Layer index being opacity-adjusted
    opacityDragBar   AS INTEGER             ' TRUE: the drag is on the layer bar's (horizontal) opacity slider, not a row's
    ' Layer drag-and-drop reordering state
    dragPending      AS INTEGER             ' TRUE when mouse down but not yet moved threshold
    isDragging       AS INTEGER             ' TRUE while actively dragging layer for reorder
    dragLayerIdx     AS INTEGER             ' Layer index being dragged
    dragKeeps        AS INTEGER      ' TRUE when the press was on one of several selected layers
    dropDup          AS INTEGER             ' TRUE while Alt is held in a drag: copies land there, the layers stay
    altWait          AS INTEGER             ' TRUE: a row pressed with Alt held - a drag (copies) or the colour under it, once it moves / lifts
    altX             AS INTEGER             ' ... where (viewport px)
    altY             AS INTEGER
    dropIdx          AS INTEGER             ' Where the drag would land (LAYER_DROP_aim): beside this layer ...
    dropRel          AS INTEGER             ' ... LAYER_DROP_ABOVE / _BELOW it (and all in it) / _INTO it (a group), 0 = nowhere new
    dropPar          AS INTEGER             ' the group it is in then (0 = none)
    dropZ            AS INTEGER             ' its zIndex then
    dragOffsetY      AS INTEGER             ' Offset from row top where drag started
    autoScrollTimer  AS SINGLE              ' Timer for auto-scroll delay at edges
    clickLayer       AS INTEGER             ' The row of the last plain click: a double-click is two presses on ONE row
    dragPreviewY     AS INTEGER             ' Y position for drag preview cursor
    dropOnButton     AS INTEGER             ' 0 = none, 4 = over Delete btn, 5 = over New btn during drag
    ' Layer icon handles (loaded from theme PNGs, fallback to text if < -1 check fails)
    iconVisOn        AS LONG                ' Visibility on (eye open) image handle
    iconVisOff       AS LONG                ' Visibility off (eye closed) image handle
    iconLockOn       AS LONG                ' Lock on (locked) image handle
    iconLockOff      AS LONG                ' Lock off (unlocked) image handle
    iconNoPaint      AS LONG                ' "Not paintable" badge shown on group header rows
    iconBtnUp        AS LONG                ' Move up button icon
    iconBtnDown      AS LONG                ' Move down button icon
    iconBtnMerge     AS LONG                ' Merge down button icon
    iconBtnDelete    AS LONG                ' Delete layer button icon
    iconBtnAdd       AS LONG                ' New layer button icon
    iconBtnGroup     AS LONG                ' New group button icon
    ' Solo mode state (alt+click on eye icon)
    soloLayer        AS INTEGER             ' Layer index currently soloed (0 = none)
    savedVisibility  AS STRING * MAX_LAYERS ' Saved visibility states before solo (one char per layer slot)
    ' Visibility swipe state (click+drag on eye icons)
    visSwiping       AS INTEGER             ' TRUE while swiping visibility
    visSwipeAction   AS INTEGER             ' 1 = show, 0 = hide (action applied during swipe)
    visSwipedLayers  AS STRING * MAX_LAYERS ' Track which layers were already swiped (CHR$(1) = swiped)
    ' Scrollbar drag state
    scrollDragging   AS INTEGER             ' TRUE while dragging the scroll thumb
    scrollDragOffset AS INTEGER             ' Y offset from thumb top where drag started
    ' Blend mode popup state
    blendPopupOpen   AS INTEGER             ' TRUE while blend popup is showing
    blendPopupLayer  AS INTEGER             ' Layer index popup is for
    blendPopupX      AS INTEGER             ' Popup screen X (top-left)
    blendPopupY      AS INTEGER             ' Popup screen Y (top-left)
    blendPopupHover  AS INTEGER             ' Currently hovered item index (-1 = none, 0 = Normal, 2..19 = mode idx+1 for divider)
    ' Layer context menu state (right-click on row)
    ctxMenuOpen      AS INTEGER             ' TRUE while context menu is showing
    ctxMenuLayer     AS INTEGER             ' Layer index the context menu was invoked on
    ctxMenuX         AS INTEGER             ' Popup screen X (top-left)
    ctxMenuY         AS INTEGER             ' Popup screen Y (top-left)
    ctxMenuW         AS INTEGER             ' Popup width in pixels
    ctxMenuHover     AS INTEGER             ' Currently hovered row (-1 = none)
    ctxMenuItems     AS INTEGER             ' Number of items in current menu
    ctxMenuNew       AS INTEGER             ' TRUE: the menu is the + button's (right-click on it: what kind of layer)
    ctxMenuBar       AS INTEGER             ' TRUE: the menu is the layer bar's (right-click on it: top / bottom / hide)
    ctxMenuThumb     AS INTEGER             ' TRUE: the menu is the thumbnail menu (right-click on a layer's thumbnail: its size / what it shows)
    ' Opacity drag anchor
    opacityDragRowY  AS INTEGER             ' Rendered Y (drawY%) of row top when vertical opacity drag started
    ' Stored panel bounds (set each render, used for hit-testing next frame)
    panelX1          AS INTEGER             ' Left edge of rendered panel (screen coords)
    panelX2          AS INTEGER             ' Right edge of rendered panel (screen coords)
    panelY1          AS INTEGER             ' Top of the panel's rect (set by the layout, SCREEN_compute_layout)
    slotW            AS INTEGER             ' width of the rect the layout gave it (0 = not laid out: use width)
    panelY2          AS INTEGER             ' Bottom of the panel's rect, inclusive (0 = not laid out yet)
    wide             AS INTEGER             ' Panel width in pixels (mirrors CFG.LAYER_PANEL_WIDTH)
END TYPE

' Global layer state
DIM SHARED LAYERS(1 TO MAX_LAYERS) AS DRAW_LAYER                   ' Fixed array, actual count in LAYER_COUNT%
DIM SHARED LAYER_PANEL           AS LAYER_PANEL_OBJ
DIM SHARED CURRENT_LAYER         AS INTEGER                        ' Currently active layer index (1-based)
DIM SHARED LAYER_COUNT           AS INTEGER                        ' Number of layers currently in use
DIM SHARED NEXT_LAYER_HISTORY_ID AS LONG                           ' Monotonic stable layer id allocator

' Declare layer management functions

' Layer panel UI functions


' Blend mode popup

' Layer context menu (right-click on row)
CONST LAYER_CTX_ITEM_H = 12

' Blend mode functions

' Layer render order — pre-sorted array avoids O(n×64) lookup per frame
' RENDER_ORDER%(i) = layer index for z-level i, rebuilt when layer order changes
DIM SHARED RENDER_ORDER(1 TO MAX_LAYERS) AS INTEGER

' Layers panel thumbnails: each layer's picture is cropped to its content (the
' box round its non-transparent pixels). The box is cached per layer and kept
' while LAYER_THUMB_GEN, the layer and the region scanned are the same;
' history commits, undo / redo and a history clear bump LAYER_THUMB_GEN.
TYPE LAYER_THUMB_BOX
    gen AS LONG
    img AS LONG
    hid AS LONG
    sx  AS LONG
    sy  AS LONG
    sw  AS LONG
    sh  AS LONG
    bx  AS LONG
    by  AS LONG
    bw  AS LONG ' 0 = no content
    bh  AS LONG
END TYPE
DIM SHARED LAYER_THUMB_GEN AS LONG

' Selections from layer thumbnails (Ctrl+click one: the selection is its
' pixels; Ctrl+Shift+click: add a layer's pixels, or take them out again if it
' is already in). LAYER_SEL_FROM: CHR$(1) at each layer in it. It holds for
' the selection it was made for - the mask handle and box below; any other
' change to the selection forgets it.
DIM SHARED LAYER_SEL_FROM AS STRING

' The layer bar's eye: the layers it hid (CHR$(1) each), shown again by its
' next click.
DIM SHARED LAYER_BAR_HIDDEN AS STRING
DIM SHARED LAYER_SEL_MASK AS LONG
DIM SHARED LAYER_SEL_BOX AS STRING
DIM SHARED LAYER_THUMB_BOXES(1 TO MAX_LAYERS) AS LAYER_THUMB_BOX
DIM SHARED RENDER_ORDER_COUNT AS INTEGER
DIM SHARED RENDER_ORDER_DIRTY AS INTEGER                           ' TRUE = must rebuild
RENDER_ORDER_DIRTY% = TRUE                                         ' Start dirty

' Blend composite cache — avoid re-scanning 64 slots every frame
DIM SHARED BLEND_COMPOSITE_CACHED AS INTEGER                       ' Cached result of BLEND_needs_composite%
DIM SHARED BLEND_COMPOSITE_DIRTY  AS INTEGER                       ' TRUE = must rescan
BLEND_COMPOSITE_DIRTY% = TRUE                                      ' Start dirty

' Persist composite buffer — avoid _NEWIMAGE/_FREEIMAGE every frame
DIM SHARED COMPOSITE_BUFFER   AS LONG
DIM SHARED COMPOSITE_BUFFER_W AS LONG
DIM SHARED COMPOSITE_BUFFER_H AS LONG
' Antialias + zoomed out: the canvas is area-averaged down (RENDER_minify_put)
' into this zw x zh buffer instead of dropping whole pixels.
DIM SHARED MINIFY_IMG AS LONG

' Partial composite cache — skip re-compositing layers below current during painting
DIM SHARED COMPOSITE_BELOW_CACHE AS LONG                           ' Cached composite of layers below CURRENT_LAYER%
DIM SHARED COMPOSITE_BELOW_LAYER AS INTEGER                        ' Which CURRENT_LAYER% this cache was built for
DIM SHARED COMPOSITE_BELOW_VALID AS INTEGER                        ' Is the cache still valid?
COMPOSITE_BELOW_VALID% = FALSE

' Full composite result cache — skip re-compositing when only a small region changed.
' When COMP_DIRTY_VALID% is TRUE and COMPOSITE_RESULT_VALID% is TRUE, RENDER_layers
' restores from COMPOSITE_RESULT_CACHE& and only re-blends the dirty region.
DIM SHARED COMPOSITE_RESULT_CACHE AS LONG                          ' Previous frame's completed composite
DIM SHARED COMPOSITE_RESULT_VALID AS INTEGER                       ' Is the full composite cache usable?
COMPOSITE_RESULT_VALID% = FALSE

' Multi-layer selection — allows selecting multiple layers at once for bulk operations
' MULTI_SELECT_LAYERS(i): TRUE if layer i is selected (1-based, matches LAYERS array)
' MULTI_SELECT_COUNT: number of selected layers (invariant: always >= 1)
DIM SHARED MULTI_SELECT_LAYERS(1 TO MAX_LAYERS) AS INTEGER
' LAYERS_merge_visible: with MERGE_PICK_ON it merges the layers of MERGE_PICK, not the visible ones (MERGE SELECTED, a redo)
DIM SHARED MERGE_PICK(1 TO MAX_LAYERS) AS INTEGER, MERGE_PICK_ON AS INTEGER
' A change of opacity on one of several selected layers (LAYERS_user_opacity)
DIM SHARED LAYER_OP_BASE(1 TO MAX_LAYERS) AS INTEGER ' what each had when the slider was taken
DIM SHARED LAYER_OP_FOR  AS INTEGER                  ' the layer whose slider is held, 0 = none
DIM SHARED LAYER_OP_SAME AS INTEGER                  ' TRUE: they were all equal (they all take the value)
DIM SHARED MULTI_SELECT_COUNT AS INTEGER
MULTI_SELECT_COUNT% = 0


' Group layer management functions
DIM SHARED NEXT_GROUP_NUM AS INTEGER                               ' Auto-incrementing counter for group naming

' Group compositing — stack of buffers for nested isolated groups
' Each nesting level of isolated groups needs its own composite buffer.
CONST MAX_GROUP_NESTING = 8                                        ' Maximum supported group nesting depth
DIM SHARED GROUP_COMP_STACK(1 TO MAX_GROUP_NESTING) AS LONG        ' Image handles
DIM SHARED GROUP_COMP_STACK_IDX(1 TO MAX_GROUP_NESTING) AS INTEGER ' Group layer indices
DIM SHARED GROUP_COMP_STACK_TOP      AS INTEGER                    ' Current stack depth (0 = empty)
DIM SHARED GROUP_COMP_STACK_W        AS LONG                       ' Width of allocated buffers
DIM SHARED GROUP_COMP_STACK_H        AS LONG                       ' Height of allocated buffers
DIM SHARED BLEND_HAS_ISOLATED_GROUPS AS INTEGER                    ' TRUE when isolated groups exist (cached)

' Helper: get nesting depth of a layer (0 = top-level)

' Note: LAYERS_init is called from SCREEN_init after CONFIG_load
' LAYER_PANEL_load_icons is called from DRAW.BAS after CONFIG_apply_startup_defaults
DIM SHARED LAYER_OP_MID AS INTEGER ' LAYER_PANEL_middle%: the wheel routine looks for an opacity control and sets 100%
DIM SHARED LAYER_OP_HIT AS INTEGER ' ... and found one
' LAYERS_flatten& limits, for Export Layers' "as seen" pixels (0 = none; reset after use):
DIM SHARED LAYERS_FLAT_TOP_Z AS INTEGER ' composite only zIndex 1..this
DIM SHARED LAYERS_FLAT_FORCE AS INTEGER ' this layer slot is drawn even when it, or a group above it, is hidden
