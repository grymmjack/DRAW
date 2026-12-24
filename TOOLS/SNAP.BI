$INCLUDEONCE
' =============================================================================
' TOOLS/SNAP.BI - the snapping section of the edit bar (SNP_) and SNAP TO OBJECTS
' ALL SNAPPING (cfg SNAP_ALL) is over every snap; each keeps its own switch: the grid (GRID.SNAP),
' guides, slices (TOOLS/GUIDES), smart guides, character grid, SNAP_OBJECTS, SNAP_ANGLES, vector
' layers' SNAP TO PIXELS. Code that snaps asks SNP_grid% / SNP_px% / SNP_smart% / SNP_char% (the
' switch and ALL), not the switch; menus, files and dumps read the switch itself.
' OBJECTS: vector layers' nodes, edges, boxes and middles, the box round what is drawn on the
' others. Only a mark shows on the one in reach (SNAP_REACH screen pixels); the button let go there
' takes it, moving on leaves it, Ctrl+Shift goes past it. A drawing tool's press on it takes it too.
' How: SNP_build lists them while no button is down. The drawing tools (GDL_tool%) are pulled in
' SNP_mouse; the Move tool, vector objects, nodes and the transform ask SNP_pull_point% /
' SNP_pull_box% in every frame of a drag. When the button goes up SNP_mouse keeps it down for one
' more frame with SNP.take = TRUE: the tool lands on it, then the button is up at that place.
' The search itself: TOOLS/SNAP-FIND. QA: SNAP / SNAPHIT dump lines, snap-bar.sh, snap-objects.sh.
' =============================================================================

CONST SNP_ACT_FIRST = 4000
CONST SNP_ACT_ALL = 4000
CONST SNP_ACT_OBJECTS = 4001
CONST SNP_ACT_ANGLES = 4002
CONST SNP_ACT_LAST = 4009
CONST SNP_MAX = 60000 ' entries: no more objects are read after it

CONST SNP_FOR_LAYERS = 1, SNP_FOR_OBJECTS = 2, SNP_FOR_NODES = 3, SNP_FOR_LAYER = 4, SNP_FOR_SIDE = 5 ' what is dragged (SIDE: a side of the objects' box)

TYPE SNP_OBJ
    hit   AS INTEGER ' something is in reach
    x     AS DOUBLE  ' ... here (canvas)
    y     AS DOUBLE
    what  AS INTEGER ' ... SNP_NODE ...
    live  AS INTEGER ' a drag that asks
    dup   AS INTEGER ' ... an Alt copy of the objects (what is left out changes with it)
    take  AS INTEGER ' the button was let go: the hit counts
    got   AS INTEGER ' a tool stands on it (so no angle, no grid)
    phase AS INTEGER ' 1: the frame after the button went up
    kx    AS INTEGER ' the place kept for the frame after that
    ky    AS INTEGER
    kux   AS INTEGER
    kuy   AS INTEGER
    kfx   AS DOUBLE
    kfy   AS DOUBLE
    krx   AS INTEGER
    kry   AS INTEGER
    nown  AS INTEGER ' the dragged objects' nodes: SNP_RX / SNP_RY, as they were
    bx    AS DOUBLE  ' ... and their box's corner then
    by    AS DOUBLE
END TYPE

DIM SHARED SNP AS SNP_OBJ
DIM SHARED SNP_SIG AS STRING ' what the list was made from
DIM SHARED SNP_RX(1 TO SNP_MOV_MAX) AS DOUBLE, SNP_RY(1 TO SNP_MOV_MAX) AS DOUBLE

DECLARE LIBRARY "../native/snap_box"
    FUNCTION snb_box& (BYVAL px AS _OFFSET, BYVAL stride AS LONG, BYVAL x AS LONG, BYVAL y AS LONG, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION snb_at& (BYVAL k AS LONG)
END DECLARE
