''
' DRAW - GUI/TOOLBAR-EDITOR.BI
' =============================================================================
' Customize Toolbars: a non-modal floating window that edits what the toolbox,
' the edit bar and the advanced bar show (plan: PLANS/_/TOOLBAR-EDITOR-PLAN.md).
'
'   [ TOOLBOX | EDIT BAR | ADVANCED BAR | PANELS | I/O ]
'   FIND ______                                ADD      ON THE TOOLBOX (35)
'   Available (tools + commands by category)   REMOVE   The panel's buttons,
'                                              UP DOWN  in order
'                                              + DIVIDER  + GAP
'   COLUMNS [1|2|3|4 ...]
'   DIVIDER [-] n [+]   [x] SHOW DIVIDERS   [x] SHOW GAPS
'   PICTURES [1X] .. [8X]   [ ] SIMULATED VIEW
'   SAVES TO <workspace>        [ UNDO ] [ RESET ] [ DONE ]
'
' Everything but the two lists is a UX form (TBED_html$, in the panel's image under its title
' bar); the lists are drawn here, in the form's boxes #AV and #LS, as they are dragged from.
'
' The tab is the panel. Its buttons are a button list (GUI/BUTTON-LIST): the
' bars draw straight from theirs; the toolbox's is copied from / written back
' to TOOLBAR_BUTTON_ORDER (TBED_tb_load / TBED_apply). Every change is saved
' into the active workspace at once; in Default the first change asks for a
' name and makes a workspace based on Default (TBED_save).
' Look and placement come from GUI/FLOAT-PANEL (Tiny5, title bar, snapping).
' Toggle: View > Customize Toolbars (action 2460), the command palette, or
' right-click a toolbox / bar grip -> Customize Buttons...
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

OPTION _EXPLICIT
OPTION _EXPLICITARRAY

CONST TBED_ACTION = 2460 ' View > Customize Toolbars
CONST TBED_ACT_OWN = 2462 ' View > Keep This Workspace's Own Buttons (on / off; [TOOLBOX] OWN_BUTTONS=TRUE)
CONST TBED_ACT_UNIVERSAL = 2461 ' View > Same Buttons in Every Workspace (on / off; GUI/WORKSPACE-APPLY WS_buttons_universal_toggle)

' What the pointer is on in the window (TBED_hit%): one of the two lists, else the form's
CONST TBED_CTL_NONE    = 0
CONST TBED_CTL_AVAIL   = 6  ' the Available list
CONST TBED_CTL_LIST    = 7  ' the panel's list

CONST TBED_MID_W  = 60  ' the buttons between the lists
CONST TBED_ZOOM_MAX = 8 ' PICTURES 1X .. 8X
CONST TBED_FORM_H = 200 ' the form's height without the lists' rows

' The Available list: rows of tools / commands under category headers
CONST TBED_AV_MAX    = 700
CONST TBED_AV_HEADER = 0 ' row kind for a header (id = category, -1 = TOOLS)

' Toolbox buttons by default slot (TOOLBAR_default_slot%): names + hotkeys
CONST TBED_TOOL_LABELS$ = "MOVE,PAN,ZOOM,CROP,RECTANGLE MARQUEE,FREEHAND MARQUEE,POLYGON MARQUEE,ELLIPSE MARQUEE,MAGIC WAND,COLOR PICKER,TEXT,ERASER,DOT,BRUSH,SPRAY,FILL,LINE,POLYGON,FILLED POLYGON,SAVE,BEZIER CURVE,RECTANGLE,FILLED RECTANGLE,EXPORT SELECTION,SMART SHAPES,ELLIPSE,FILLED ELLIPSE,OPEN BROWSER,DIRECT SELECT,SLICE,TRANSPARENCY,WARP"
' Tool commands that only pick a toolbox tool (the TOOLS group offers those)
CONST TBED_TOOL_ACTS$   = ",101,102,103,104,105,106,107,108,109,110,111,112,113,114,117,118,119,120,121,122,1701,1702,1706,3517,3615,3700,3720,"
CONST TBED_TOOL_KEYS$   = "M,SPACE,Z,,M,,,,W,I,T,E,D,B,K,F,L,P,SHIFT+P,CTRL+S,Q,R,SHIFT+R,,S,C,SHIFT+C,"

TYPE TBED_OBJ
    visible           AS INTEGER
    initialized       AS INTEGER
    positioned        AS INTEGER
    autoHidden        AS INTEGER ' hidden while drawing over it
    hiddenByToggleAll AS INTEGER ' F11 hid it

    dispX       AS INTEGER ' viewport coords
    dispY       AS INTEGER
    dispW       AS INTEGER
    dispH       AS INTEGER
    renderScale AS SINGLE  ' native -> viewport (ts / ds)
    panelImg    AS LONG
    panelW      AS INTEGER ' native size (TBED_layout)
    panelH      AS INTEGER

    tabNo       AS INTEGER ' BL_TOOLBOX / BL_EDITBAR / BL_ADVBAR / BL_PANELSBAR / BL_IOBAR
    hoverCtl    AS INTEGER
    hoverRow    AS INTEGER ' row under the pointer in the hovered list (-1 = none)
    closeHover  AS INTEGER
    focus       AS INTEGER ' the window was clicked last (Delete removes)
    searchFocus AS INTEGER ' typing goes to the search field

    ' title-bar drag
    dragging    AS INTEGER
    dragStartMX AS INTEGER
    dragStartMY AS INTEGER
    dragStartDX AS INTEGER
    dragStartDY AS INTEGER

    ' lists: selection + first visible row
    avSel       AS INTEGER ' Available row (-1 = none)
    avTop       AS INTEGER
    avN         AS INTEGER
    avDirty     AS INTEGER ' rebuild the Available rows (search / tab / list changed)
    lsSel       AS INTEGER ' panel list entry (-1 = none)
    lsTop       AS INTEGER

    ' an entry dragged out of a list (1 = Available, 2 = panel list)
    itemDrag    AS INTEGER ' 1 = an Available row, 2 = a panel's entry
    itemPanel   AS INTEGER ' (2) its panel
    itemIdx     AS INTEGER
    itemFromPanel AS INTEGER ' (2) picked up on the real panel (edit mode): dropped nowhere = removed
    itemPX      AS INTEGER ' press point (viewport)
    itemPY      AS INTEGER
    itemMoved   AS INTEGER ' left the press point: it is a drag, not a click
    dropList    AS INTEGER ' under the pointer while dragging: 0 nothing, 1 Available, 2 the editor's list, 3 a real panel
    dropPanel   AS INTEGER ' (3) which
    dropAt      AS INTEGER ' insertion index (2, 3)
    markX1      AS INTEGER ' (3) the insertion line on the panel (viewport px)
    markY1      AS INTEGER
    markX2      AS INTEGER
    markY2      AS INTEGER

    lastClickT  AS DOUBLE  ' double-click on the Available list
    lastClickR  AS INTEGER

    ' layout (native px, TBED_layout; the lists' from the form's boxes, TBED_boxes)
    zoom        AS INTEGER ' the pictures in the lists, times their size (TBED_zoom_apply)
    rowH        AS INTEGER ' list row height
    rows        AS INTEGER ' visible list rows
    yList       AS INTEGER ' top of both lists' rows
    listH       AS INTEGER
    listW       AS INTEGER
    avX         AS INTEGER
    lsX         AS INTEGER
    fitW        AS INTEGER ' the list width and rows the window was sized for (TBED_fit_dims)
    fitR        AS INTEGER

    ' the form
    frm         AS LONG
    gen         AS LONG    ' the theme it was made with
    colsMax     AS INTEGER ' the COLUMNS buttons it has
    held        AS INTEGER ' a mouse button went down in it
    over        AS INTEGER ' the pointer was over its form (TBED_left when it goes)
    wasIn       AS LONG    ' the form that was current before (TBED_in / TBED_out)
    canUndo     AS INTEGER ' the panels UNDO puts back (TBED_bit%), 0 = none
    undoWs      AS STRING  ' ... in this workspace

    sig         AS LONG    ' the tab's list when Available was built (rebuild when it changes)

    ' Default: the change waiting for a workspace name (TBED_save)
    saving      AS INTEGER
END TYPE

DIM SHARED TBED AS TBED_OBJ
DIM SHARED TBED_AV_KIND(0 TO TBED_AV_MAX - 1) AS INTEGER ' BL_TOOL / BL_CMD / TBED_AV_HEADER
DIM SHARED TBED_AV_ID(0 TO TBED_AV_MAX - 1) AS INTEGER
DIM SHARED TBED_SEARCH AS STRING
DIM SHARED TBED_UNDO_CSV(1 TO BL_PANELS) AS STRING ' each panel's list before the change being made (TBED_begin)
DIM SHARED TBED_UNDO_COLS(1 TO BL_PANELS) AS INTEGER
DIM SHARED TBED_UNDO_STYLE(1 TO BL_PANELS) AS STRING ' its dividers / gaps (BL_style_key$)
