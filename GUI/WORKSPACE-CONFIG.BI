''
' DRAW - GUI/WORKSPACE-CONFIG.BI
' =============================================================================
' CONFIGURE WORKSPACES (View > Workspace > Configure Workspaces..., action 2401): a UX form
' (WSCW_, on GUI/ART-WINDOW's rows) - the workspaces at the left, the picked one's tabs PANELS /
' TOOLBOX / MENUS / BARS / KEYS / OPTIONS / DOCK, SAVE / SWITCH TO IT / CLOSE. And the question on
' leaving, SAVE YOUR WORKSPACE (WS_exit_prompt%).
'
' The selected workspace is edited as a flat SECTION.KEY store (its BASED_ON
' chain resolved) and SAVE writes it as a complete file into the user
' workspaces folder - so editing a built-in makes your own copy, which RESET
' removes again. Closing, or picking another one, with changes asks SAVE / DON'T SAVE / STAY HERE.
' Default is the no-overlay workspace and is not editable (DUPLICATE it).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST WSC_W = 640
CONST WSC_H = 400
CONST WS_NAME_MAX = 32 ' workspace names: the menu, switcher and status badge show them

CONST WSC_TAB_PANELS  = 0
CONST WSC_TAB_TOOLBOX = 1
CONST WSC_TAB_MENUS   = 2
CONST WSC_TAB_BARS    = 3
CONST WSC_TAB_KEYS    = 4
CONST WSC_TAB_OPTIONS = 5
CONST WSC_TAB_DOCK    = 6 ' the [DOCK] / [FLOAT] arrangement (GUI/DOCK)

TYPE WSC_STATE
    sel        AS INTEGER ' WS_LIST index being edited (isNew: not in the list yet)
    isNew      AS INTEGER
    tabIdx     AS INTEGER
    dirty      AS INTEGER ' unsaved edits
    ask        AS INTEGER ' the question in the foot: 0 none, 1 changes would be lost, 2 delete
    pend       AS STRING  ' what goes on after it (WSCW_go)
    note       AS STRING  ' what just happened, in the hint line
    lst        AS STRING  ' the list's markup as shown
    scrollTo   AS LONG    ' a form just loaded: scrolled there once it is laid out
    listTo     AS LONG
    keepAt     AS INTEGER ' the next WSCW_again keeps the tab scrolled where it is
    applyId    AS STRING  ' switch to this workspace after closing ("" = none)
    reapply    AS INTEGER ' the active workspace was saved: re-apply it after closing
    openEditor AS INTEGER ' open Customize Toolbars on this panel (BL_*) after closing
END TYPE
DIM SHARED WSC AS WSC_STATE

' The workspace being edited: SECTION.KEY -> value ("" = unset)
CONST WSC_MAX_KV = 512
DIM SHARED WSC_N AS INTEGER
DIM SHARED WSC_K(1 TO WSC_MAX_KV) AS STRING
DIM SHARED WSC_V(1 TO WSC_MAX_KV) AS STRING
DIM SHARED WSC_ID AS STRING ' file id being edited
DIM SHARED WSC_NEW_TITLE AS STRING ' the name WSC_from_default_begin% was given

' The controls of the tab that shows (WSCW_add): what each writes into the store
CONST WSCF_SEG  = 1 ' joined buttons, KEEP = no key
CONST WSCF_TICK = 2 ' one name of a comma list
CONST WSCF_TEXT = 3
CONST WSCF_NUM  = 4 ' the layers width
CONST WSCF_RK   = 5 ' a line's first box, its second
CONST WSCF_RV   = 6
CONST WSCF_MAX  = 256
TYPE WSCF_OBJ
    kind AS INTEGER
    nm   AS STRING ' its name in the form
    k    AS STRING ' SECTION.KEY, for a line its section
    it   AS STRING ' a tick: its name in the list, and all the names there are
    allN AS STRING
    was  AS STRING ' the value last taken
    rowN AS INTEGER ' a line: its index in WSCR_*
END TYPE
DIM SHARED WSCF(1 TO WSCF_MAX) AS WSCF_OBJ, WSCF_N AS INTEGER
' The lines typed into (KEYS, OPTIONS, DOCK, FLOAT, MENUS.HIDE_ITEMS)
CONST WSCR_MAX = 200
DIM SHARED WSCR_N AS INTEGER, WSCR_S(1 TO WSCR_MAX) AS STRING, WSCR_K(1 TO WSCR_MAX) AS STRING, WSCR_V(1 TO WSCR_MAX) AS STRING

' Every toolbox button name, in the default grid order
CONST WSC_TB_NAMES$ = "move,hand,zoom,crop,marquee,marquee-free,marquee-poly,marquee-ellipse,wand,picker,text,eraser,dot,brush,spray,fill,line,polygon,polygon-filled,save,bezier,rect,rect-filled,export-sel,smart-shapes,ellipse,ellipse-filled,open,direct-select,slice,transparency,warp"
CONST WSC_ROOT_NAMES$ = "FILE,EDIT,VIEW,SELECT,TOOLS,BRUSH,LAYER,PALETTE,IMAGE,EFFECTS,AI,ANIM,HELP,AUDIO"
