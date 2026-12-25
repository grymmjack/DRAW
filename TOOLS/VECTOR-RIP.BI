''
' DRAW - TOOLS/VECTOR-RIP.BI
' =============================================================================
' RIPscrip 1.54, the vector graphics of bulletin boards (VRP_): .rip files in and out of vector
' layers (File > Open makes a RIP layer of one: TOOLS/RIP-LAYER). native/rip_script.h reads one - as a terminal shows it and as SVG shapes, which come
' in as any .svg does (TOOLS/VECTOR-SVG VSV_file_svg$) -, this module writes one.
'   out     the visible vector layers, bottom to top (VRP_export%): boxes B / R, ellipses o / C /
'           O, wedges i, straight-sided shapes p / P / l, curves Z; what has holes, a gradient,
'           transparency or a stroke wider than 4 as filled polygons of its pixels.
'   colours 16 of the EGA's 64: the standard ones, the picture's own in the places of those it
'           does not use (Q). A gradient: bands, each the nearest colour or a pattern of it over
'           colour 0 - all a RIPscrip pattern can mix with.
'   preview VECT > RIPSCRIP PREVIEW: every vector layer is drawn as its export would show.
' QA: vector-rip.sh; DEV/vector/unit.cpp.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/rip_script"
    SUB rip_font (g AS STRING)
    FUNCTION rip_run& (t AS STRING, BYVAL n AS LONG, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB rip_image (BYVAL dst AS _OFFSET, BYVAL see AS LONG)
    FUNCTION rip_ega~& (BYVAL v AS LONG)
    SUB rip_setpal (BYVAL i AS LONG, BYVAL v AS LONG)
    FUNCTION rip_near& (BYVAL c AS _UNSIGNED LONG, BYVAL mix AS LONG)
    FUNCTION rip_unmix& (BYVAL c AS _UNSIGNED LONG, BYVAL back AS LONG)
    FUNCTION rip_areas& (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL tol AS DOUBLE)
    FUNCTION rip_compile& (BYVAL src AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION rip_compile_wrong& (t AS STRING, BYVAL l AS LONG, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION rip_text_len& (BYVAL which AS LONG, BYVAL bk AS LONG)
    SUB rip_text (BYVAL which AS LONG, t AS STRING)
    FUNCTION rip_chr& (BYVAL n AS LONG, t AS STRING, BYVAL l AS LONG)
    SUB rip_live (t AS STRING, BYVAL l AS LONG, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL keep AS LONG)
    FUNCTION rip_measure& (t AS STRING, BYVAL n AS LONG, BYVAL which AS LONG)
    FUNCTION rip_strip& (t AS STRING, BYVAL l AS LONG)
    FUNCTION rip_border& (BYVAL x AS LONG, BYVAL y AS LONG)
    FUNCTION rip_ispal& (BYVAL i AS LONG)
    FUNCTION rip_used& (BYVAL i AS LONG)
END DECLARE

CONST VRP_ACT_EXPORT = 3603  ' File > EXPORT RIPSCRIP...
CONST VRP_ACT_PREVIEW = 3604 ' VECT > RIPSCRIP PREVIEW (toggle; this session)
CONST VRP_W = 640, VRP_H = 350

DIM SHARED VRP_SHOW AS INTEGER   ' the preview is on
DIM SHARED VRP_NOTE AS STRING    ' what RIPscrip could not say / what a read file had that was left out
DIM SHARED VRP_FONTED AS INTEGER ' the 8x8 font and the stroke fonts are handed over
DIM SHARED VRP_ZERO AS INTEGER  ' the EGA colour that colour 0 will be (VRP_backdrop&)
DIM SHARED VRP_T AS STRING, VRP_LN AS STRING ' the file so far, its line being written
DIM SHARED VRP_C AS STRING, VRP_S AS STRING, VRP_L AS STRING ' the colour, fill and line style in force (their commands)
DIM SHARED VRP_RAW AS INTEGER    ' commands go to VRP_T one after another, not in a file's lines (TOOLS/RIP-LAYER)
DIM SHARED VRP_FILLP AS INTEGER, VRP_LINEP AS INTEGER ' the fill pattern (1 = solid) and line style (0 = whole) of what asks for none
VRP_FILLP = 1
CONST VRP_FONTS = "TRIP LITT SANS GOTH SCRI SIMP TSCR LCOM EURO BOLD" ' stroke fonts 1 - 10 (ASSETS/FONTS/BGI)
DIM SHARED VRP_USE(0 TO 63) AS LONG, VRP_PAL(0 TO 15) AS INTEGER ' how often an EGA colour is used; the 16
