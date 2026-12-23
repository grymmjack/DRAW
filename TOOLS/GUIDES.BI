$INCLUDEONCE
' =============================================================================
' TOOLS/GUIDES.BI - guides, rulers, and snapping to guides and slices (GDL_)
' A guide is a line across the canvas on an edge between two pixels: at = 16 lies between pixel 15
' and 16. They belong to the document: kept, saved ("drSl") and undone with the slices (SLC_text$).
' RULERS (View > GUIDES) lie on the canvas area's top and left: drag from one = a new guide,
' right-click = the menu. With the Move, Slice or Direct Select tool a guide drags too (not while
' locked); dropped on a ruler or off the canvas it is gone.
' SNAPPING (Edit > SNAP TO GUIDES / SNAP TO SLICES, Ctrl+Shift goes past it): the tools that place
' things (GDL_tool%, not the free-hand ones), the Move tool's box, slices, the transform handles,
' vector objects. A guide in reach (GDL_REACH screen pixels) goes before the grid.
' QA: GUIDES / GUIDEL dump lines, guides.sh.
' =============================================================================

CONST GDL_MAX = 200
CONST GDL_REACH = 6
CONST GDL_RULER = 12 ' how thick a ruler is
CONST GDL_ACT_FIRST = 3740
CONST GDL_ACT_RULERS = 3740
CONST GDL_ACT_SHOW = 3741
CONST GDL_ACT_LOCK = 3742
CONST GDL_ACT_NEW = 3743
CONST GDL_ACT_PARTS = 3744 '   at equal parts
CONST GDL_ACT_FROM_SEL = 3745 'round the selection
CONST GDL_ACT_FROM_SLC = 3746 'round the picked slices
CONST GDL_ACT_SLICES = 3747 '  the canvas cut along them
CONST GDL_ACT_CLEAR = 3748
CONST GDL_ACT_SNAP = 3749
CONST GDL_ACT_SNAP_SLC = 3750
CONST GDL_ACT_LAST = 3759

TYPE GDL_ITEM
    up AS INTEGER ' TRUE: upright, at = x
    at AS LONG
END TYPE

TYPE GDL_OBJ
    k      AS LONG    ' the one dragged
    fresh  AS INTEGER ' ... from a ruler: new
    hov    AS LONG
    rbtn   AS INTEGER
    menuOn AS INTEGER
    x0     AS INTEGER ' the pixel a drag with a drawing tool began at
    y0     AS INTEGER
END TYPE

DIM SHARED GDL AS GDL_OBJ
DIM SHARED GDL_N AS LONG
DIM SHARED GDL_I(1 TO GDL_MAX) AS GDL_ITEM
DIM SHARED GDL_MENU_NEXT AS INTEGER
