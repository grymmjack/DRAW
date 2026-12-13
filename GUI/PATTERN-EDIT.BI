$INCLUDEONCE
''
' DRAW - GUI/PATTERN-EDIT.BI
' =============================================================================
' EDIT PATTERN (PLANS/PATTERN-EDITOR.md, Rick 2026-12-13): a drawer pattern is
' edited as a page of its own with every DRAW tool. The picture you were on is
' put aside (saved to the cache, like Capture does) and comes back on DONE /
' CANCEL. The page opens zoomed in with Tile Preview Mode on.
'
' The inks: FG INK and BG INK are two colours fixed for the session (the FG and
' BG when it started, made opaque and kept apart from the pattern's own colours).
' A pixel of exactly an ink's colour IS that ink, so any tool paints ink by
' painting with the ink's colour, and undo needs nothing special. On DONE the
' page's pixels become the pattern and the ink colours its role map
' (DRAWER_pattern_roles_set): FG ink paints as the FG of the day, BG ink as the BG.
'
' Opening / making another document while a session is on ends it (PATED_leave,
' beside NIO_ovl_leave); those paths ask about unsaved changes first, and the
' page keeps the put-aside picture's changed flag so they ask when it had changes.
' =============================================================================

CONST PATED_ACT_DONE   = 3050 ' DONE: the page becomes the pattern, the picture comes back
CONST PATED_ACT_CANCEL = 3051 ' CANCEL: the picture comes back, the bin is untouched
CONST PATED_ACT_INKS   = 3052 ' TWO COLOURS -> INKS: a two-colour page's colours become the inks
CONST PATED_ACT_TILE   = 3053 ' Tile Preview on / off (action 440)
CONST PATED_NEW_W      = 8    ' NEW PATTERN's size
CONST PATED_NEW_H      = 8

DIM SHARED PATED_ON       AS INTEGER ' a session is on
DIM SHARED PATED_BUSY     AS INTEGER ' its own document calls (no PATED_leave)
DIM SHARED PATED_SLOT     AS INTEGER ' the bin being edited
DIM SHARED PATED_INK_FG   AS _UNSIGNED LONG
DIM SHARED PATED_INK_BG   AS _UNSIGNED LONG
DIM SHARED PATED_STASH    AS STRING  ' the put-aside picture (.draw in the cache)
DIM SHARED PATED_ST_NAME  AS STRING
DIM SHARED PATED_ST_DRW   AS STRING
DIM SHARED PATED_ST_DIRTY AS INTEGER
DIM SHARED PATED_ST_ZOOM  AS SINGLE
DIM SHARED PATED_ST_OX    AS INTEGER
DIM SHARED PATED_ST_OY    AS INTEGER
DIM SHARED PATED_ST_TILE  AS INTEGER ' Tile Preview Mode before
DIM SHARED PATED_ST_FGT   AS INTEGER ' PAL_FG_IS_TRANSPARENT% before
DIM SHARED PATED_ST_BGT   AS INTEGER ' PAL_BG_IS_TRANSPARENT% before
' The menu bar chips while a pattern is edited (beside the SYSTEM chip):
' PATTERN WxH | [inks] INKS | AUTO INKS | TILE | DONE | CANCEL
CONST PATED_SEGS = 6
DIM SHARED PATED_CHIP_X   AS INTEGER ' 0 = not shown
DIM SHARED PATED_CHIP_W   AS INTEGER
DIM SHARED PATED_SEG_X(1 TO PATED_SEGS) AS INTEGER ' each chip's x and width (screen px)
DIM SHARED PATED_SEG_W(1 TO PATED_SEGS) AS INTEGER
