''
' DRAW - GUI/RIP-PROPS.BI
' =============================================================================
' The RIP panel (RIPP_): what the LAYER PROPERTIES panel (GUI/LAYER-PROPS) shows on a RIP layer
' (TOOLS/RIP-LAYER) - its size, and the pen: fill pattern, line style, write mode, ONE UNDO
' (ASSETS/UI/rip.html). The pen is DRAW's (CFG.RIP_*), so a change is no undo step.
' QA: rip-layer.sh (LPPV / LPPB lines).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST RIPP_ID = -2 ' LPP.layerId while the panel is this
CONST RIPP_FILLS = "EMPTY SOLID LINES LIGHT_SLASHES SLASHES BACKSLASHES LIGHT_BACKSLASHES HATCH CROSS_HATCH INTERLEAVED WIDE_DOTS CLOSE_DOTS"
CONST RIPP_LINES = "SOLID DOTTED CENTER DASHED"
CONST RIPP_FONTS = "8X8 TRIPLEX SMALL SANS_SERIF GOTHIC SCRIPT SIMPLEX TRIPLEX_SCRIPT COMPLEX EUROPEAN BOLD"
