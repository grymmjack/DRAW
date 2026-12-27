''
' DRAW - GUI/GUI.BI
' =============================================================================
' UDT for GUI controls
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

TYPE GUI_CONTROL
    iHnd    AS LONG
    iHndAlt AS LONG   ' Alternate icon handle (for buttons with multiple states)
    iSrc    AS STRING
    iSrcAlt AS STRING ' Alternate icon source (for buttons with multiple states)
    tip     AS STRING
    w       AS INTEGER
    h       AS INTEGER
    x       AS INTEGER
    y       AS INTEGER
    evt     AS STRING
END TYPE

DIM SHARED GUI_TB(33) AS GUI_CONTROL



' GUI CONTEXTS ----------------------------------------------------------------

' WIDGET (1 - 10)
CONST WIDGET_CANVAS   = 1
CONST WIDGET_PALETTE  = 2
CONST WIDGET_PATTERN  = 3
CONST WIDGET_WIDTH    = 4
CONST WIDGET_MENUBAR  = 5
CONST WIDGET_LAYERS   = 6
CONST WIDGET_BRUSHES  = 7
CONST WIDGET_STATUBAR = 8
CONST WIDGET_TOOLBOX  = 9

' DRAW (10 - 29)
CONST DRAW_PAINT        = 10
CONST DRAW_PAINT_FILL   = 11
CONST DRAW_ERASE        = 12
CONST DRAW_BRUSH        = 13
CONST DRAW_LINE         = 14
CONST DRAW_POLY         = 15
CONST DRAW_POLY_FILL    = 16
CONST DRAW_RAY          = 17
CONST DRAW_ELLIPSE      = 18
CONST DRAW_ELLIPSE_FILL = 19
CONST DRAW_RECT         = 20
CONST DRAW_RECT_FILL    = 21
CONST DRAW_FLOOD_FILL   = 22

' TOOL (30 - 49)
CONST TOOL_SELECT_RECT    = 30
CONST TOOL_SELECT_POLY    = 31
CONST TOOL_SELECT_ELLIPSE = 32
CONST TOOL_SELECT_FREE    = 33
CONST TOOL_MOVE           = 34
CONST TOOL_TEXT           = 35
CONST TOOL_SAVE           = 36
CONST TOOL_OPEN           = 37
CONST TOOL_CODE           = 38
CONST TOOL_HELP           = 39
CONST TOOL_SELECT_WAND    = 40
CONST TOOL_ERASER         = 41
CONST TOOL_EXPORT_SEL     = 42
CONST TOOL_BEZIER         = 43
CONST TOOL_SMART_SHAPES   = 44
CONST TOOL_DIRECT         = 46 ' Direct Select, the white arrow on a vector layer (key A - TOOLS/VECTOR-DIRECT)
CONST TOOL_TRANSPARENCY   = 49 ' Transparency, on vector and picture layers (Alt+T - TOOLS/VECTOR-GRAD, TOOLS/FADE)
CONST TOOL_SLICE          = 48 ' Slice, on any layer (Alt+K - TOOLS/SLICE)
CONST TOOL_WARP           = 29 ' Warp, on vector and picture layers (Alt+W - TOOLS/WARP)
CONST TOOL_RETOUCH        = 23 ' Clone, Heal, Dodge, Burn, Sharpen, Blur, Pixelate, Scramble (TOOLS/RETOUCH; command buttons)
CONST TOOL_RIP_BUTTON     = 27 ' a BBS button on a RIP layer (TOOLS/RIP-LAYER; command buttons, as TOOL_MYPAINT)
CONST TOOL_RIP_SELECT     = 24 ' picks and moves what is on a RIP layer (TOOLS/RIP-SELECT)
CONST TOOL_TTX_PENCIL     = 25 ' the Sixel Pencil on a teletext layer (TOOLS/TELETEXT-LAYER)
CONST TOOL_TTX_CODE       = 26 ' ... its Place Code tool
CONST TOOL_RIP_REGION     = 28 ' ... a place that can be clicked
CONST TOOL_GRADIENT       = 47 ' Gradient, on vector and TEXTMODE layers (Alt+G - TOOLS/VECTOR-GRAD)
CONST TOOL_MYPAINT        = 45 ' MyPaint brushes (Tools > MyPaint Brush - TOOLS/MYPAINT; in the toolbox as a command button: CMD_tool_on%)

' ASSISTANT (50 - 59)
CONST ASSISTANT_CROSSHAIR = 50
CONST ASSISTANT_GRID      = 51
CONST ASSISTANT_PICKER    = 52
CONST ASSISTANT_PAN       = 53
CONST ASSISTANT_ZOOM      = 54

' EDITOR (60 - 69)
CONST EDITOR_PALETTE = 60
CONST EDITOR_COLOR   = 61
CONST EDITOR_PATTERN = 62
CONST EDITOR_BRUSH   = 63
CONST EDITOR_TEXT    = 64
CONST EDITOR_CODE    = 65

' GUI ACTIONS (70 - 79) -------------------------------------------------------
CONST ACTION_IDLE      = 70
CONST ACTION_IN_MENU   = 71
CONST ACTION_IN_EDITOR = 72
CONST ACTION_DRAWING   = 73
CONST ACTION_TYPING    = 74

' GUI PHASES (80 - 89) --------------------------------------------------------
CONST PHASE_READY  = 80
CONST PHASE_START  = 81
CONST PHASE_ACTIVE = 82
CONST PHASE_STOP   = 83
CONST PHASE_WAIT   = 84
CONST PHASE_BUSY   = 85

' CONTROL STATES (90 - 99) ----------------------------------------------------
CONST CONTROL_DISABLED = 90
CONST CONTROL_ENABLED  = 91
CONST CONTROL_VISIBLE  = 92
CONST CONTROL_HIDDEN   = 93

' SMART SHAPES SUB-TOOLS (100 - 119) -----------------------------------------
' Children of the TOOL_SMART_SHAPES toolbar group, opened via flyout.
CONST TOOL_SS_POLYGON      = 100
CONST TOOL_SS_PIE_DONUT    = 101
CONST TOOL_SS_ROUNDED_RECT = 102
CONST TOOL_SS_TAB          = 103
CONST TOOL_SS_PILL         = 104
CONST TOOL_SS_PACMAN       = 105
CONST TOOL_SS_3D_CUBE      = 106
CONST TOOL_SS_BEVEL_RECT   = 107
CONST TOOL_SS_ARROW        = 108
CONST TOOL_SS_3D_TEXT      = 109
