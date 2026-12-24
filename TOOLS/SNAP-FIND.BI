$INCLUDEONCE
' =============================================================================
' TOOLS/SNAP-FIND.BI - what is in reach (SNP_), the pure part of SNAP TO OBJECTS: a list of points
' and lines, and the nearest of them to a point or to a box that is dragged. No DRAW globals.
' Unit test: QA/unit/snap-unit.bas.
' =============================================================================

CONST SNP_NODE = 1, SNP_EDGE = 2, SNP_CENTER = 3, SNP_CORNER = 4, SNP_SIDE = 5 ' what an entry is
CONST SNP_LINE_MORE = 1.5 ' a point goes before a line that is this much nearer (screen pixels)

TYPE SNP_ITEM ' a point (x1 = x2, y1 = y2) or a line
    x1   AS DOUBLE
    y1   AS DOUBLE
    x2   AS DOUBLE
    y2   AS DOUBLE
    what AS INTEGER ' SNP_*
    lay  AS INTEGER ' the layer it is from
    own  AS LONG    ' the vector object's id (0: a pixel layer)
    nd   AS LONG    ' which node of it
    skip AS INTEGER ' TRUE: not now (it is what is being dragged)
END TYPE

REDIM SHARED SNP_I(1 TO 256) AS SNP_ITEM
DIM SHARED SNP_N AS LONG
REDIM SHARED SNP_H(1 TO 256) AS LONG ' the entries near what is looked for
DIM SHARED SNP_HN AS LONG
' the points of a box that is dragged (its corners and middle, an object's nodes)
CONST SNP_MOV_MAX = 64
DIM SHARED SNP_MX(1 TO SNP_MOV_MAX) AS DOUBLE, SNP_MY(1 TO SNP_MOV_MAX) AS DOUBLE, SNP_MN AS INTEGER
' what was found: where, which entry
DIM SHARED SNP_FX AS DOUBLE, SNP_FY AS DOUBLE, SNP_FK AS LONG
