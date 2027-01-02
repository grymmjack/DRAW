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
DIM SHARED TM_HB_LIVE_N AS INTEGER ' (a polygon's points then)
DIM SHARED TM_HB_LIVE_BEFORE AS STRING
DIM SHARED TM_HB_LIVE_CELLS AS STRING ' (the same as plain cells: a stroke that becomes a gradient starts from them)
' a byte a cell: TM_hb_convert% only marks here what the stroke covers and changes no cell ("" = it converts)
DIM SHARED TM_HB_MARK AS STRING

' A stroke is found by the pixels it changed, so paint the colour a cell already
' shows changed nothing there: white over a white block, a character brush
' never landed (Rick 2026-12-13: "this seems to not let me paint to overtop the
' skull with the checkers"). From a drawing tool's press on a TEXTMODE layer to
' the frame after its release (TM_stroke_key / TM_stroke_unkey) the layer's grid
' image draws every colour with its red's lowest bit flipped (TM_draw_cells) -
' nothing to see, but no paint colour matches it. TM_KEY_SLOT = that layer's
' text slot (0: none), TM_KEY_LI its layer.
DIM SHARED TM_KEY_SLOT AS INTEGER
DIM SHARED TM_KEY_LI AS INTEGER

' The character brush (Rick 2026-12-13: "when i pick a character from the
' character map, i should be able to paint with it if i drag around"): a code
' picked in the char map (TM_charmap_pick, the PETSCII view's right-click) is
' what the drawing tools paint - each cell a stroke crosses (a changed pixel on
' its middle row or column, or 1 / TM_CB_AREA_DIV of it) gets the code in the
' stroke's colour on the BG, as typing it there would; erased = an empty cell.
' -1 = half-blocks. TM_CHAR_BRUSH_LAST = the last one (action 2833 toggles).
CONST TM_CB_AREA_DIV = 4
CONST TM_ACT_CHAR_BRUSH = 2833
DIM SHARED TM_CHAR_BRUSH AS INTEGER
DIM SHARED TM_CHAR_BRUSH_LAST AS INTEGER
TM_CHAR_BRUSH = -1: TM_CHAR_BRUSH_LAST = -1
