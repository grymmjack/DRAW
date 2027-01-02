''
' DRAW - GUI/TEXTMODE-BAR.BI
' =============================================================================
' The Text bar's TEXTMODE controls (TEXTMODE ART, PLANS/TEXTMODE-ART.md):
'   [TEXTMODE] [ANSI v]  CANVAS: [80X25 v] [CANVAS...]  FONT: [_FONT 16 v]
'   [IMPORT] [EXPORT] [EDITOR...] [ICE COLOR] [BLINK] [9PX] [EDIT SAUCE]
'   PETSCII: BG: [ONE v] [SCREEN...] in place of ICE COLOR / 9PX
' The toggle and the kind always show; the rest only while TEXTMODE is on.
' Drawn inside TEXT_BAR_render (wrapping with the bar), hit tested from
' TEXT_BAR_click_u%, one dropdown list of their own (TMB.dd).
' =============================================================================
$INCLUDEONCE

CONST TMB_TOGGLE = 1
CONST TMB_KIND = 2
CONST TMB_CANVAS = 3
CONST TMB_FONT = 4
CONST TMB_IMPORT = 5
CONST TMB_EXPORT = 6
CONST TMB_ICE = 7
CONST TMB_NINE = 8
CONST TMB_SAUCE = 9
CONST TMB_EDITOR = 10
CONST TMB_CSIZE = 11 ' [CANVAS...]: any COLUMNS X ROWS
CONST TMB_BGMODE = 12 ' PETSCII BG: [FREE / ONE / ECM v]
CONST TMB_SCREEN = 13 ' PETSCII [SCREEN...]: the screen colours (ONE / ECM)
CONST TMB_FKEYS = 14 ' [FKEYS...]: the F-key character sets (GUI/TEXTMODE-FKEYS)
CONST TMB_REC = 15 ' [REC TAKE]: RECORD TAKE on / off (TOOLS/TAKE)
CONST TMB_NEWLAYER = 16 ' [+ LAYER]: NEW TEXTMODE LAYER - an empty one on the same grid (TM_add_layer%)
CONST TMB_BLINK = 17 ' ANSI, UNICODE: what is typed and painted blinks
CONST TMB_N = 17
CONST TMB_ROW_H = 12      ' a list row
CONST TMB_TIP_BASE = 6000 ' tooltip ids (GUI/TOOLTIP.BM; a QB64 INTEGER - 39000 wrapped negative, so no tip ever showed; History 3000-4124, Actions 20000+, PANELS / I/O bars 30000-31999)

TYPE TMB_OBJ
    dd      AS INTEGER ' the control whose list is open (TMB_KIND / _CANVAS / _FONT), 0 = none
    ddHover AS INTEGER ' the list row under the pointer (-1 none)
END TYPE
DIM SHARED TMB AS TMB_OBJ
DIM SHARED TMB_X(1 TO TMB_N) AS INTEGER ' each control's box this frame (bar units; W 0 = not shown)
DIM SHARED TMB_Y(1 TO TMB_N) AS INTEGER
DIM SHARED TMB_W(1 TO TMB_N) AS INTEGER
TMB.ddHover = -1
