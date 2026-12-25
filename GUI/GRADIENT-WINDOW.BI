$INCLUDEONCE
' =============================================================================
' GUI/GRADIENT-WINDOW.BI - the GRADIENT EDITOR (GEDW_): the drawer's selected gradient bin.
' On GUI/ART-WINDOW: the whole gradient at the left; at the right its colors on a bar (a click
' adds one, the marks drag), the picked color (its own / FG / BG, place, alpha), shape, dither.
' Works on the bin itself (GRAD_DEFS, GRAD_COLOR_STOPS, GRAD_STOP_TYPES); CANCEL puts it back.
' =============================================================================

CONST GEDW_M = 6     ' px beside the bar, for the marks at its ends
CONST GEDW_BARH = 20 ' the bar; the marks are under it
CONST GEDW_SHAPES$ = "HORIZONTAL|VERTICAL|DIAGONAL|ANTI-DIAGONAL|RADIAL|MIRROR H|MIRROR V|DIAMOND"

TYPE GEDW_OBJ
    slot AS INTEGER ' the bin
    sel  AS INTEGER ' the picked color, 1-based
    drag AS INTEGER ' TRUE: its mark is being dragged
    from AS SINGLE  ' ... from here (0-1)
    pic  AS LONG    ' the whole gradient, over the checks
    bar  AS LONG
    df   AS GRADIENT_DEF ' the bin as it was
END TYPE
DIM SHARED GEDW AS GEDW_OBJ
DIM SHARED GEDW_S0(1 TO GRADIENT_MAX_STOPS) AS GRADIENT_COLOR_STOP
DIM SHARED GEDW_T0(1 TO GRADIENT_MAX_STOPS) AS INTEGER
