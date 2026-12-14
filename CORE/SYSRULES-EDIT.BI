''
' DRAW - CORE/SYSRULES-EDIT.BI
' =============================================================================
' SYSTEM RULES at work (PLANS/SYSTEM-RULES.md 5.1-5.3, build step 3): a document
' whose system has its rules on (CORE/SYSRULES-DOC) keeps each layer legal as
' you draw, and SHOW CLASHES outlines the cells of what you see that break them.
'
' - The stroke's commit (the pixel record subs in TOOLS/HISTORY, after the
'   TEXTMODE half-block hook): SYSE_commit diffs the layer against the tool's
'   before-image, finds the cells the stroke touched and runs SYSR_cell_fix% on
'   each - the stroke's colours win, the colour it painted over is replaced
'   across the cell (Multipaint / GrafX2's rule), the rest goes to least error.
'   Every pixel of a touched cell snaps to the system's palette: anti-aliasing,
'   opacity and soft edges cannot add colours the machine does not have (D4).
'   One undo step: the history record that follows stores the fixed-up image.
' - Live (SYSE_live_tick, from MOUSE beside TM_hb_live_tick): while a freehand
'   tool's button is held the touched cells are fixed each frame, so the stroke
'   shows as it will land. Pixels the fix-up wrote (not the stroke) are kept in
'   SYSE_FIXF / SYSE_FIXV so the next frame does not count them as the stroke.
' - A PALETTE system (COLORS / LEVELS: CPC, Atari ST, Amiga, Game Boy) has no
'   cells: the whole screen counts. A stroke's colour the picture does not show
'   yet is taken while there is room (COLORS), else it becomes the nearest one it
'   shows (SYSE_pal_fix%). SHOW CLASHES outlines 8 x 8 blocks holding a colour
'   the palette lacks, a palette colour off the hardware's levels, or one of the
'   colours past COLORS (the least used, by SYSR_keep_colors$).
' - Per layer (D3): each layer is kept legal on its own; SHOW CLASHES checks the
'   composite (LAYERS_flatten&), recomputed after the scene changes and drawn
'   after the scene cache (OUTPUT/SCREEN.BM, after SkipToPointer:).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SYSD_ACT_CLASHES = 3044  ' View > SYSTEM CLASHES: outline the cells that break the rules
CONST SYSE_CLASH_MAX = 8192    ' clash cells kept for the overlay (more: the first ones)
CONST SYSE_LIVE_MAX_PX = 1048576 ' live fix-up only on canvases up to this many pixels (the commit always)

' the live stroke: its layer, its before-image, the pixels the fix-up wrote
DIM SHARED SYSE_LIVE_LI AS INTEGER, SYSE_LIVE_IMG AS LONG
DIM SHARED SYSE_FIX_W AS LONG, SYSE_FIX_H AS LONG
REDIM SHARED SYSE_FIXF(0) AS _BYTE
REDIM SHARED SYSE_FIXV(0) AS _UNSIGNED LONG

' the layers under the stroke's layer as they look, kept for the stroke (SYSE_behind&)
DIM SHARED SYSE_BEH_IMG AS LONG, SYSE_BEH_KEY AS LONG, SYSE_BEH_LI AS INTEGER, SYSE_BEH_OK AS INTEGER

' a PALETTE system (COLORS / LEVELS, build step 5): the palette entries the picture
' shows - before the stroke, plus what the stroke added - as a mask, kept for the
' stroke (SYSE_pal_used); SYSE_PU_N = how many
DIM SHARED SYSE_PU_MASK AS STRING, SYSE_PU_N AS INTEGER, SYSE_PU_LI AS INTEGER, SYSE_PU_KEY AS LONG, SYSE_PU_OK AS INTEGER
' MAKE LEGAL's palette while it works (SYSE_palette% reads it in place of the
' strip): the colours chosen for the picture; SYSE_PAL_OVR_N 0 = the strip
DIM SHARED SYSE_PAL_OVR_N AS INTEGER
DIM SHARED SYSE_PAL_OVR(255) AS _UNSIGNED LONG

' SHOW CLASHES: the cells (index = row * cols + col) of the composite that break
' the rules; stale after the scene was redrawn
DIM SHARED SYSE_CLASH_N AS LONG, SYSE_CLASH_COLS AS LONG
DIM SHARED SYSE_CLASH_STALE AS INTEGER, SYSE_CLASH_T AS DOUBLE
DIM SHARED SYSE_CLASH_C(0 TO SYSE_CLASH_MAX - 1) AS LONG
SYSE_CLASH_STALE = -1
