''
' DRAW - OUTPUT/ANTS.BI
' =============================================================================
' The selection's outline, thin and outside the selected pixels (OUTPUT/ANTS.BM, native/ants.h).
'
$INCLUDEONCE

DIM SHARED ANTS_LIST AS INTEGER ' where outlines go now: 0 the selection's (every frame), 1 the scene's (a drag)
DIM SHARED ANTS_NOW AS INTEGER ' ANTS_open's: that list, or 2 = straight onto SCRN.CANVAS&
DIM SHARED ANTS_SC AS INTEGER ' ... px a viewport px there
DIM SHARED ANTS_OX AS DOUBLE, ANTS_OY AS DOUBLE, ANTS_Z AS DOUBLE, ANTS_ZY AS DOUBLE ' ... canvas (0, 0) and a canvas px's sides there
DIM SHARED ANTS_PHASE AS LONG ' how far they have marched, viewport px
