''
' DRAW - GUI/TEXT-VIEW.BI
' =============================================================================
' A read-only text viewer: a modal window that can be moved (title bar),
' resized (its edges and bottom-right corner) and scrolled both ways (bars,
' wheel, Shift+wheel / tilt, arrow keys), in a monospace font. COPY puts the
' text on the clipboard, FIND lights every place a word is in and goes from one to
' the next (Enter, F3, Shift+F3; Ctrl+F goes to its box). The frame, the box and the
' buttons are a UX form (GUI/UX-WINDOW), the text is drawn in the element #BOX.
' The code layers' COMPILE LOG (Rick 2026-12-14: "the
' compile log dialog/window to be resizable and support scrolling vertically
' and horizontally"). TXV_show in TEXT-VIEW.BM.
' =============================================================================
$INCLUDEONCE

TYPE TXV_OBJ
    n       AS LONG    ' lines in TXV_LN (1..n)
    maxLen  AS LONG    ' the longest line, in characters
    top     AS LONG    ' the first line shown, 0-based
    lft     AS LONG    ' the first column shown, 0-based
    rows    AS INTEGER ' lines the text box shows (this frame's layout)
    cols    AS INTEGER ' columns the text box shows
    drag    AS INTEGER ' TXV_DRAG_*
    dragOff AS INTEGER ' pointer to thumb start, at a thumb grab
    dragX   AS INTEGER ' pointer (window, dialog px) at a resize grab
    dragY   AS INTEGER
    dragW   AS INTEGER ' dialog size at a resize grab
    dragH   AS INTEGER
    copiedT AS DOUBLE  ' TIMER of the last COPY (its "COPIED" note)
    find    AS STRING  ' what FIND lights, in capitals
    hits    AS LONG    ' how many places it is in, and the one gone to (0 = none)
    hit     AS LONG
    ovl     AS LONG    ' the text, drawn in window px (TXV_draw; DIALOG_blit_over)
END TYPE
DIM SHARED TXV AS TXV_OBJ
REDIM SHARED TXV_LN(0) AS STRING
REDIM SHARED TXV_HL(0) AS LONG, TXV_HC(0) AS LONG ' where: line, column (1-based)

CONST TXV_SB = 10        ' scrollbar thickness, dialog px
CONST TXV_EDGE = 5       ' resize grab band at the right / bottom edges
CONST TXV_MIN_W = 420    ' smallest size a resize leaves
CONST TXV_MIN_H = 150
CONST TXV_DRAG_NONE = 0
CONST TXV_DRAG_VTHUMB = 1
CONST TXV_DRAG_HTHUMB = 2
CONST TXV_DRAG_SIZE_XY = 3
CONST TXV_DRAG_SIZE_X = 4
CONST TXV_DRAG_SIZE_Y = 5
