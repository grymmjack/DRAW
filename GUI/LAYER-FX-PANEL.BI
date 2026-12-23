''
' DRAW - GUI/LAYER-FX-PANEL.BI
' =============================================================================
' The live effects panel (LFXP_): what LAYER PROPERTIES (GUI/LAYER-PROPS) shows for a layer's stack of
' effects (TOOLS/LAYER-FX): the list (the top one first), ADD, the selected one's mix, blend mode and
' inputs, APPLY, styles. The form is made from the stack. A plain layer with a stack shows it by itself;
' on a layer with a panel of its own (vector, shader, 3D ...) it is opened with the row's fx badge or
' LAYER > LIVE EFFECTS, and THE LAYER goes back.
' QA: layer-effects.sh (LPPV / LPPB lines).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST LFXP_ID = -5 ' LPP.layerId while the panel is this
DIM SHARED LFXP_OPEN AS LONG  ' the layer (historyId) it was opened for
DIM SHARED LFXP_SHUT AS LONG  ' ... closed for
DIM SHARED LFXP_BEFORE AS STRING, LFXP_FOR AS LONG ' the stack before the gesture that goes on, its layer
