''
' DRAW - GUI/SETTINGS.BI
' =============================================================================
' Settings dialog type definitions and declares.
' GIMP-style tabbed settings: left sidebar tabs, scrollable right content area,
' OK / Cancel / Apply button bar at bottom.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE
OPTION _EXPLICIT
OPTION _EXPLICITARRAY
'$DYNAMIC

' --- Tab Constants -----------------------------------------------------------

CONST SETTINGS_TAB_GENERAL    = 0
CONST SETTINGS_TAB_GRID       = 1
CONST SETTINGS_TAB_PALETTE    = 2
CONST SETTINGS_TAB_PANELS     = 3
CONST SETTINGS_TAB_AUDIO      = 4
CONST SETTINGS_ACT_AUDIO      = 2949 ' AUDIO > AUDIO SETTINGS... (Settings on its AUDIO tab)
CONST SETTINGS_TAB_FONTS      = 5
CONST SETTINGS_TAB_APPEARANCE = 6
CONST SETTINGS_TAB_DIRS       = 7
CONST SETTINGS_TAB_BROWSER    = 8
CONST SETTINGS_TAB_ANIMATION  = 9
CONST SETTINGS_TAB_PEN        = 10 ' Pen Tablet + Pen Control (moved out of General 2026-11-17)
CONST SETTINGS_TAB_TEXTMODE   = 11 ' TEXTMODE ART: SAUCE, external editors, defaults (2026-12-07)
CONST SETTINGS_TAB_CODE       = 12 ' code layers: refresh, embedding, compiler, editor, VARS (TOOLS/CODE-LAYER-RUN, 2026-12-14)
CONST SETTINGS_TAB_VECTOR     = 13 ' vector layers: anti-aliasing, drawing mode, snap, default style (TOOLS/VECTOR-MENU, 2026-12-22)
CONST SETTINGS_TAB_COLORS     = 14 ' the theme's colors, changed (CFG/THEME-COLORS, 2026-12-31)
CONST SETTINGS_TAB_COUNT      = 15

' --- Layout Constants --------------------------------------------------------

CONST SETTINGS_W         = 600 ' Dialog width (unscaled)
CONST SETTINGS_H         = 380 ' Dialog height (unscaled)
CONST SETTINGS_TAB_W     = 100 ' Tab sidebar width
CONST SETTINGS_TAB_H     = 22  ' Individual tab button height
CONST SETTINGS_TITLE_H   = 16  ' Title bar height
CONST SETTINGS_BTN_BAR_H = 28  ' OK/Cancel/Apply button bar height
CONST SETTINGS_PADDING   = 8   ' Generic inner padding
CONST SETTINGS_SCROLL_W  = 10  ' Scrollbar track width in content area

' --- Action ID ---------------------------------------------------------------

CONST ACTION_SETTINGS = 2100

' --- Settings Dialog Context -------------------------------------------------

TYPE SETTINGS_CTX
    ctx            AS DIALOG_CTX ' Wrapped DIALOG_CTX for infrastructure
    activeTab      AS INTEGER    ' Currently selected tab (0..7)
    scrollY        AS INTEGER    ' Current scroll offset for active tab
    contentH       AS INTEGER    ' Total content height for active tab
    viewportH      AS INTEGER    ' Visible content viewport height
    contentX       AS INTEGER    ' Content area left X in dialog coords
    contentY       AS INTEGER    ' Content area top Y in dialog coords
    contentW       AS INTEGER    ' Content area width
    pendingChanges AS INTEGER    ' TRUE if shadow differs from CFG
    needsRedraw    AS INTEGER    ' TRUE if dialog needs repaint
    scrollDrag     AS INTEGER    ' TRUE if content scrollbar is being dragged
    scrollDragY    AS INTEGER    ' Mouse Y at drag start
    scrollDragOfs  AS INTEGER    ' Scroll offset at drag start
    reopenNeeded   AS INTEGER    ' TRUE if Apply changed display scale; dialog must close & reopen
END TYPE

DIM SHARED SETTINGS AS SETTINGS_CTX

' Its frame: the tabs and the foot (RESET ALL, APPLY, OK, CANCEL), one UX form round the page
TYPE SETFR_OBJ
    frm   AS LONG
    shown AS INTEGER ' the tab it shows lit
    held  AS INTEGER ' a press that began on it goes on
    away  AS INTEGER ' a press that began on the page goes on
    gen   AS LONG    ' the theme it was made in (UXD_theme_changed%)
END TYPE
DIM SHARED SETFR AS SETFR_OBJ

' The COLORS tab shows its changes on DRAW behind the window at once; CANCEL puts these back
TYPE SETLIVE_OBJ
    theme  AS STRING ' CFG's when the window opened (or at APPLY)
    colors AS STRING
    due    AS INTEGER ' the window itself is still in the old colors
    t      AS DOUBLE  ' the last change
    undoN  AS INTEGER
    undoK  AS STRING  ' the control the last undo step was made for, and when
    undoT  AS DOUBLE
END TYPE
CONST SETLIVE_UNDO_MAX = 60
DIM SHARED SETLIVE AS SETLIVE_OBJ
DIM SHARED SETLIVE_UNDO(1 TO SETLIVE_UNDO_MAX) AS STRING ' theme CHR$(0) colors

' Shadow copy of config — edited in dialog, applied on OK/Apply
DIM SHARED SETTINGS_CFG AS DRAW_CONFIG

' Open the dialog at a tab + section (SETTINGS_open_at): the tab + 1 (0 = the
' default tab), the section's header text, then the scroll it resolved to.
DIM SHARED SETTINGS_JUMP_TAB     AS INTEGER
DIM SHARED SETTINGS_JUMP_SECTION AS STRING
DIM SHARED SETTINGS_JUMP_PENDING AS INTEGER
DIM SHARED SETTINGS_JUMP_Y       AS INTEGER
DIM SHARED SETTINGS_QA_SECTION   AS STRING  ' QA: the last section marked, and its y in the view
DIM SHARED SETTINGS_QA_SECTION_Y AS INTEGER
DIM SHARED SETTINGS_QA_ANIM      AS STRING  ' QA: the Animation tab's shadow values (SETANIM line)
DIM SHARED SETTINGS_QA_PSCALE    AS STRING  ' QA: Panel Scale's SET ALL box + every panel's Scale (SETPS line)
DIM SHARED SETTINGS_QA_CODE      AS STRING  ' QA: the CODE tab's values (SETCODE line)
DIM SHARED SETTINGS_SHOW_VARS    AS INTEGER ' the CODE tab's VARS reference is open
DIM SHARED SETTINGS_QA_TMB       AS STRING  ' QA: its clickable boxes, content px (SETTMB key x y w h lines, made window px in the dump)
' Settings > CODE > VARS: a box in the content (SETTINGS_code_vars) whose text is drawn in
' window px, QB64's 8x16 font at 1x, over the dialog (SETTINGS_vars_overlay, Rick 2026-12-14)
CONST SETTINGS_VARS_PADX = 6, SETTINGS_VARS_PADY = 5, SETTINGS_VARS_NW = 10, SETTINGS_VARS_TW = 9
DIM SHARED SETTINGS_VARS_N AS INTEGER, SETTINGS_VARS_DW AS INTEGER ' lines this frame (0 = none), the WHAT column's width
DIM SHARED SETTINGS_VARS_BX AS INTEGER, SETTINGS_VARS_BY AS INTEGER, SETTINGS_VARS_BW AS INTEGER, SETTINGS_VARS_BH AS INTEGER ' the box, content-clip px
DIM SHARED SETTINGS_VARS_LN(1 TO 80) AS STRING, SETTINGS_VARS_KIND(1 TO 80) AS INTEGER
DIM SHARED SETTINGS_VARS_OVL AS LONG, SETTINGS_VARS_OX AS INTEGER, SETTINGS_VARS_OY AS INTEGER ' the text image (window px) and where it goes (dialog px)
DIM SHARED SETTINGS_QA_CLIPX     AS INTEGER ' QA: the content clip's origin in the window (SETPS box -> window px)
DIM SHARED SETTINGS_QA_CLIPY     AS INTEGER
DIM SHARED SETTINGS_QA_CLIPH     AS INTEGER ' QA: the content clip's height (SETCLIP: what scrolling shows)
CONST SETTINGS_PSCALE_N = 30                ' Panel Scale's panels (SETTINGS_pscale! / SETTINGS_pscale_put)
CONST SETTINGS_DD_PSCALE_ALL = 65           ' Panel Scale > SET ALL's dropdown id

' --- Function Declarations ---------------------------------------------------

