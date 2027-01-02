''
' DRAW - GUI/IGS-PROPS.BI
' =============================================================================
' The IGS panel (IGSP_): what the LAYER PROPERTIES panel (GUI/LAYER-PROPS) shows on an IGS layer
' (TOOLS/IGS-LAYER): its player, its size, and the commands around the one it is at, each with what it
' does (ASSETS/UI/igs.html). The lit row is always the middle one: what was done last.
' QA: igs-layer.sh (LPPV / LPPB lines).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST IGSP_ID = -6 ' LPP.layerId while the panel is this
CONST IGSP_FILE = "ASSETS/UI/igs.html"
CONST IGSP_ROWS = 9 ' (the form has as many)
DIM SHARED IGSP_LAST AS STRING, IGSP_T AS DOUBLE ' the values given last, and when: a playing one's ten times a second
CONST IGSP_PIC_W = 64 ' the PEN tab's picture of the pattern
CONST IGSP_PIC_H = 16
DIM SHARED IGSP_TAB AS STRING ' the tab that is open (the form is made anew when the file has more commands)
IGSP_TAB = "PLAY"
