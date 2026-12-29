''
' DRAW - GUI/TDF-BROWSER.BI
' =============================================================================
' THEDRAW FONTS - the picker for TDF faces, a UX window (TDFB_, on GUI/UX-WINDOW and
' GUI/ART-WINDOW's rows and foot).
'
' TDF faces get their own window rather than entries in the font dropdown for one blunt
' reason: the shipped corpus holds 3757 faces and FONT_LIST_MAX was 512 (8192 now). It finds by name,
' filters by kind, shows the face live, and registers just the one picked in the font list
' (FONT_LIST_add_tdf_font%). Presets = a face with its settings, in DRAW_TDF_PRESETS.txt.
'
' QA (DOCK_DUMP): <dump>.artw (QA/art-window-lib.sh); ARTWX = the face, the row, the rows, the
' first one shown, how it is shown (2 = twice as big, -3 = a third), the presets, the preset picked.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE
OPTION _EXPLICIT
OPTION _EXPLICITARRAY
'$DYNAMIC

' Widest text the preview composes before trimming the sample. Bounded so a wide face cannot
' allocate tens of megabytes on every keystroke.
CONST TDFB_PREV_MAX_W = 2048

TYPE TDFB_OBJ
    face AS INTEGER ' the face the preview shows, -1 = none
    img  AS LONG    ' its words, as big as they are shown
    zoom AS INTEGER ' 1 = 1:1, 2 .. = that many times as big, -2 .. = 1/2 ..
END TYPE
DIM SHARED TDFB AS TDFB_OBJ
DIM SHARED TDFB_L AS UXW_LIST_OBJ, TDFB_P AS UXW_LIST_OBJ ' the faces, the presets
DIM SHARED TDFB_LAST_FACE AS INTEGER ' the face last chosen + 1 (0 none): the window opens on it

' Filtered face indices. Sized for the whole corpus so "no filter" is valid.
DIM SHARED TDFB_MATCH(0 TO TDF_FACE_MAX - 1) AS INTEGER
