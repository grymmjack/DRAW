''
' DRAW - GUI/COLOR-MIXER.BI
' =============================================================================
' Color Mixer - the color window's parts (GUI/COLOR-WINDOW) as a panel, floating or docked:
' what is picked in it is the foreground color at once, and it follows that color.
' Toggle via organizer button or View > Color Mixer.
' State persists to DRAW.cfg.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

OPTION _EXPLICIT
OPTION _EXPLICITARRAY

TYPE COLOR_MIXER_OBJ
    visible       AS INTEGER        ' TRUE = panel is shown
    positioned    AS INTEGER        ' TRUE once auto-positioned
    initialized   AS INTEGER        ' TRUE once laid out
    autoHidden    AS INTEGER        ' Auto-hidden while drawing over panel
    lastSyncColor AS _UNSIGNED LONG ' Last color synced to/from mixer
    renderScale   AS SINGLE         ' Scale factor for display (<= 1.0)
    dispW         AS INTEGER        ' Displayed width on SCRN.CANVAS
    dispH         AS INTEGER        ' Displayed height on SCRN.CANVAS
    fitW AS INTEGER ' docked: native size its slot gives it (0 = natural) - FPANEL_fit
    fitH AS INTEGER
    natW AS INTEGER ' its natural (floating) native size, from its layout
    natH AS INTEGER
    docked      AS INTEGER ' in a dock slot (GUI/DOCK): the slot places it; no clamp
    dispX         AS INTEGER        ' Displayed X (viewport coords)
    dispY         AS INTEGER        ' Displayed Y (viewport coords)
    dragging      AS INTEGER        ' TRUE while title-bar drag is active
    dragStartMX   AS INTEGER        ' Raw mouse X at drag start
    dragStartMY   AS INTEGER        ' Raw mouse Y at drag start
    dragStartDX   AS INTEGER        ' dispX at drag start
    dragStartDY   AS INTEGER        ' dispY at drag start
    moreHover     AS INTEGER        ' the pointer is on MORE
    side     AS INTEGER ' TRUE: in a top / bottom dock row: the field as tall as the row, the rest in columns beside it
    fitRow   AS INTEGER ' (FPANEL_fit saw it in a row)
    pw       AS INTEGER ' the panel's size, with its title bar (native px)
    ph       AS INTEGER
    mainH    AS INTEGER ' the field and what is around it (form px)
    ' ----- the form -----
    frm      AS LONG
    gen      AS LONG    ' the theme it was made with
    img      AS LONG    ' the panel as drawn
    dirty    AS INTEGER ' TRUE: draw it again
    busy     AS INTEGER ' frames the form is still kept going after the last event
    over     AS INTEGER ' TRUE: the pointer is on it
    typing   AS INTEGER ' TRUE: one of its boxes had the keyboard last frame
    before   AS _UNSIGNED LONG ' the color when the typing began: Esc brings it back
    boxWas   AS STRING  ' the box typed in before the press
    closeHv  AS INTEGER ' TRUE: the pointer is on the close cross
    keepCur  AS LONG
END TYPE

DIM SHARED COLORMIXER AS COLOR_MIXER_OBJ
CONST COLORMIXER_W = 160 ' its natural width, the other color panels' too (native px)
CONST COLORMIXER_P = 5   ' the margin round everything
CONST COLORMIXER_FIELD_H = 92     ' the field's natural height
CONST COLORMIXER_ROW_FIELD_MIN = 20 ' its least height in a row
CONST COLORMIXER_HUE_W = 12
CONST COLORMIXER_PARTS = 8 ' 1 WAS / NOW, then those under MORE: 2 R G B, 3 HSL / HSV, 4 LEVELS, 5 HEX, 6 MY COLORS, 7 LAST USED, 8 FG TO BG
DIM SHARED CMX_X(1 TO COLORMIXER_PARTS) AS INTEGER ' where part i is (form px), CMX_Y = -1: not shown
DIM SHARED CMX_Y(1 TO COLORMIXER_PARTS) AS INTEGER
CONST COLORMIXER_MORE_PAD = 3 ' px above and below the MORE disclosure row
' COLORMIXER_in puts these in the place of the current form, window and color, COLORMIXER_out
' takes them back: every CLW_* call for the panel stands between the two.
DIM SHARED CMX_W AS UXW_OBJ, CMX_KEEP_W AS UXW_OBJ
DIM SHARED CMX_EV AS UX_EVENT_OBJ
DIM SHARED CMX_C AS CLW_OBJ, CMX_KEEP_C AS CLW_OBJ
DIM SHARED CMX_T(0 TO 6) AS STRING, CMX_KEEP_T(0 TO 6) AS STRING
