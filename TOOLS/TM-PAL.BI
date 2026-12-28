''
' DRAW - TOOLS/TM-PAL.BI
' =============================================================================
' A TEXTMODE layer's own colors changed after it is drawn (TPL_; Rick 2026-12-27). A cell
' holds the NUMBER of its color, so a new color under a number changes every cell that uses it.
'   - a double-click on a color of the TEXTMODE panel: TPL_edit (the canvas follows live)
'   - REMAP TO PALETTE and a color changed in the palette strip: TPL_remap / TPL_replace
' =============================================================================
$INCLUDEONCE

' FG (0) / BG (1) as the number last picked in a layer: it stays that number when the color
' under it changes, or when two numbers have the same color (TPL_index%).
TYPE TPL_PICK
    s    AS INTEGER ' the layer's slot, 0 = nothing remembered
    kind AS INTEGER
    idx  AS INTEGER
    was  AS _UNSIGNED LONG ' DRAW's color then: another one now = the user picked another
END TYPE
DIM SHARED TPL_P(0 TO 1) AS TPL_PICK

DIM SHARED TPL_LIVE_S AS INTEGER ' the color window changes color TPL_LIVE_I of this slot as it is chosen (0 = none)
DIM SHARED TPL_LIVE_I AS INTEGER
DIM SHARED TPL_BEFORE AS STRING ' the layer before the step being made (TPL_step_begin)
DIM SHARED TPL_MASK_IMG AS LONG ' TPL_mask& while the REMAP window is open
