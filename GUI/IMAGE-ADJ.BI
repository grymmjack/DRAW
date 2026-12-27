''
' DRAW - GUI/IMAGE-ADJ.BI
' =============================================================================
' IMAGE menu adjustments - declarations for modal dialogs and direct ops.
' All operations are permanently applied to the active layer with undo support.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' ---- Lifecycle ---------------------------------------------------------------

' ---- Internal helpers --------------------------------------------------------

' ---- Direct ops (no dialog) --------------------------------------------------

' ---- Internal function -------------------------------------------------------

' ---- Live loupe preview helpers ---------------------------------------------

' Shared layer-alpha mask for preview: captures the current layer's rendered
' region at the same screen coordinates as origThumb. Used by mask_preview
' to restore original pixels where the layer is transparent.
DIM SHARED IMGADJ_LAYER_MASK AS LONG

' ---- Effect / selection interaction -----------------------------------------
' When a marquee/lasso selection is active, effects can either CLIP to it (only
' pixels inside the selection change) or use it as the SHAPE (edge effects like
' glow/shadow/outline radiate from the selection edge, drawing inside AND outside
' it). CLIP is on by default; SEL_AS_SHAPE flips edge effects to selection-as-base.
DIM SHARED EFFECT_CLIP_TO_SEL  AS INTEGER
DIM SHARED EFFECT_SEL_AS_SHAPE AS INTEGER
EFFECT_CLIP_TO_SEL  = -1     ' TRUE
EFFECT_SEL_AS_SHAPE = 0      ' FALSE

' Native canvas-space top-left of the loupe preview crop, published by
' IMAGE_ADJ_update_loupe so the shared preview/clip code can map loupe pixels
' back to canvas (and thus selection) coordinates.
DIM SHARED IMGADJ_LOUPE_CROPX AS LONG
DIM SHARED IMGADJ_LOUPE_CROPY AS LONG

' Padding (native px) added around the visible loupe window when capturing the
' crop, so edge effects (glow/shadow/outline/bevel) see real neighbouring canvas
' pixels instead of treating the crop's rectangular border as the shape edge.
' The engine runs on the padded thumb; only the central window is displayed.
DIM SHARED IMGADJ_PROGRESS_OFF AS INTEGER ' a preview is being made: no progress bar (IMGADJ_progress_tick)
CONST IMGADJ_LOUPE_PAD = 40

' MOSAIC's cell shapes (the SHAPE list of ASSETS/UI/effects/mosaic.html, 0 = SQUARE: the
' classic behaviour); RECT/TRIANGLE use direct formulas; HEX/VORONOI/RANDOM use nearest-seed
' assignment (a seed lattice, odd rows offset for hex, hashed jitter for the others).
CONST MOSAIC_SHAPE_RECT     = 1
CONST MOSAIC_SHAPE_TRIANGLE = 2
CONST MOSAIC_SHAPE_HEX      = 3
CONST MOSAIC_SHAPE_VORONOI  = 4
CONST MOSAIC_SHAPE_RANDOM   = 5

' Texture-pattern anchor (Wood / Marble / Terrain / Clouds / Brick). BUG-71: these
' procedural generators used to compute the pattern in their OWN buffer's coordinate
' space — noise sampled from pixel (0,0) and the ring/rotation centre scaled by the
' buffer size — so the small loupe CROP and the full-layer APPLY each anchored a
' DIFFERENT patch (and a different feature density) of the pattern, and the preview
' never matched the result. Now the pattern is defined once in CANVAS coordinate
' space: the generator maps its own pixel (ax,ay) -> canvas coord (ORIGX+ax, ORIGY+ay)
' and uses SPANW/SPANH (the canvas size) for every size-relative anchor. Both paths
' then sample the identical global pattern, so the crop shows exactly the patch under
' it. Set per call via IMGADJ_tex_anchor_preview / IMGADJ_tex_anchor_apply:
'   preview -> ORIG = IMGADJ_LOUPE_CROPX/Y (crop's canvas top-left)
'   apply   -> ORIG = -(layer apron)       (buffer(apron,apron) = canvas(0,0))
' SPANW/SPANH = SCRN.canvasW/H in both. If SPANW/H are 0 the generator falls back to
' its buffer size + zero origin (legacy behaviour) so it is never divide-by-zero.
DIM SHARED IMGADJ_TEX_ORIGX AS LONG
DIM SHARED IMGADJ_TEX_ORIGY AS LONG
DIM SHARED IMGADJ_TEX_SPANW AS LONG
DIM SHARED IMGADJ_TEX_SPANH AS LONG

' Silhouette version of the loupe crop (same padded size as ctx.origThumb; alpha =
' selection coverage, RGB = layer) built by IMAGE_ADJ_update_loupe when a selection
' is active AND framed on the selection. Edge-effect dialogs run the engine on THIS
' instead of origThumb so the preview radiates from the selection edge, matching the
' sel-as-shape apply. 0 when no selection.
DIM SHARED IMGADJ_SHAPE_THUMB AS LONG

' ---- Last-effect memory: Redo / Recall / Blend (Photoshop-style) -------------
' FX_PENDING_ACTION is set at the top of the effect dispatch in CMD_execute_action
' so the shared apply funcs know WHICH effect is committing. On commit they snapshot
' the layer BEFORE/AFTER (for Blend/Fade) and remember the action id + undo label.
DIM SHARED FX_PENDING_ACTION  AS INTEGER
DIM SHARED LAST_FX_ACTION     AS INTEGER
DIM SHARED LAST_FX_LABEL      AS STRING
DIM SHARED LAST_FX_BEFORE     AS LONG
DIM SHARED LAST_FX_AFTER      AS LONG
DIM SHARED LAST_FX_LAYER      AS INTEGER
' TRUE while IMAGE_ADJ_blend_last is recompositing, so the apply hook doesn't treat
' the blend itself as a new "last effect".
DIM SHARED FX_IN_BLEND        AS INTEGER

' Noise for the effects (native/noise_hash.h): 0..1 / 0..1023 at a place, smooth between places
DECLARE LIBRARY "../native/noise_hash"
    FUNCTION gj_noise! (BYVAL x AS LONG, BYVAL y AS LONG, BYVAL seed AS LONG)
    FUNCTION gj_noise_bits& (BYVAL x AS LONG, BYVAL y AS LONG, BYVAL seed AS LONG)
    FUNCTION gj_noise_value! (BYVAL fx AS SINGLE, BYVAL fy AS SINGLE, BYVAL seed AS LONG)
END DECLARE
