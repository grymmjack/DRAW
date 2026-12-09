$INCLUDEONCE
''
' DRAW - TOOLS/TEXTMODE-HB.BI
' =============================================================================
' The drawing tools on a TEXTMODE layer (R4-32, Rick 2026-12-07: "when i am on
' a textmode layer i would like all the drawing tools to work in text mode ...
' with all their features ... use halfblock mode for the tools like rect,
' circle, etc. like in moebius"). Every tool draws pixels on the layer's grid
' image as it does on any layer (so symmetry, selections, brushes, fills,
' gradients, opacity, MyPaint all work), then the stroke becomes half-blocks:
' each half of a cell the stroke crossed takes the stroke's colour (the
' layer's nearest palette colour; erased = clear) and the cells are written
' with the model's TM_hb_put (TOOLS/TEXTMODE). The pixel record subs hand the
' stroke here (TM_hb_commit%), which records a TEXTMODE undo step instead.
' Other layers draw pixels as always.
' =============================================================================

' a half counts as painted when a changed pixel lies on its middle row or
' column, or when at least this share (1 / n) of its pixels changed
CONST TM_HB_AREA_DIV = 2

' the live look (TM_hb_live, R4-32d): the layer being drawn on and its cells as
' the stroke began (TM_hb_commit%'s undo "before")
DIM SHARED TM_HB_LIVE_LI AS INTEGER
DIM SHARED TM_HB_LIVE_ID AS LONG
DIM SHARED TM_HB_LIVE_IMG AS LONG ' (the tool's snapshot: the same stroke)
DIM SHARED TM_HB_LIVE_BEFORE AS STRING
