''
' DRAW - GUI/TTX-PROPS.BI
' =============================================================================
' The TELETEXT panel (TTXP_): what the LAYER PROPERTIES panel (GUI/LAYER-PROPS) shows on a teletext
' layer (TOOLS/TELETEXT-LAYER): the codes, the pen's attributes, the clashes, the page's number,
' header and links (ASSETS/UI/teletext.html).
' QA: teletext-layer.sh (LPPV / LPPB lines).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST TTXP_ID = -3 ' LPP.layerId while the panel is this
CONST TTXP_FILE = "ASSETS/UI/teletext.html"
