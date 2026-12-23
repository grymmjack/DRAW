''
' DRAW - GUI/SLICE-PROPS.BI
' =============================================================================
' The SLICES panel (SLP_): what the LAYER PROPERTIES panel (GUI/LAYER-PROPS) shows while the
' Slice tool is on, on any layer - how many slices there are, a list of them (its choices are the
' selected ones, the same as on the canvas), and the selected ones' name, place, size, format and
' export scale as a form (ASSETS/UI/slices.html). The panel does the form's work (mouse, keys,
' one undo step a gesture); this gives it the values (SLP_vals$) and puts changed ones on every
' selected slice (SLP_take%). The values shown are the first selected one's.
' QA: slice-props.sh (LPPV / LPPB lines, SLICEB ... format scale name).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SLP_ID = -1 ' LPP.layerId while the panel is this
DIM SHARED SLP_LABEL AS STRING ' the undo step's name for what is being changed
