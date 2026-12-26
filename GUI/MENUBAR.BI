''
' DRAW - GUI/MENUBAR.BI
' =============================================================================
' Menu bar declarations - provides a traditional top-of-screen menu bar with
' dropdown submenus, checkboxes, dividers, hotkey display, and full keyboard
' navigation.
'
' True story: my first learnings with QB64 was with a menu bar, trying to grok
' how things worked, how to manage and store it elegantly, etc. This happened
' in the old QB64 discord (not the PE one, I didn't know about PE until later).
'
' I have a fondness for old-school GUI controls, and menu bars are a classic!
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE
OPTION _EXPLICIT
OPTION _EXPLICITARRAY
'$DYNAMIC

' Menu bar constants
' Max menu items across all menus. MENUBAR_register_item drops anything past
' this (and logs a _LOGERROR), so an overflow shows up as menu entries that just
' aren't there — the LAST menu (Help) loses items first. Raised 300 -> 400 for the
' Help > crash-log items, then 400 -> 600 when the color cycling items (File +
' Palette flyouts) truncated Help to "ABOUT DRAW" only; then it overflowed again
' (2026-11-15: Help lost SHOW TOOLTIPS + crash logs, AUDIO lost everything, leaving
' a dangling divider under EXAMPLES). Now it is only the INITIAL size:
' MENUBAR_register_item grows MENU_ITEMS by MENU_GROW_ITEMS whenever it fills.
CONST MENU_MAX_ITEMS = 800
CONST MENU_GROW_ITEMS = 200
CONST MENU_MAX_ROOT  = 16      ' Max root-level menu entries. Must exceed the actual root
                               ' count: FILE..EFFECTS (10) + AI (optional) + HELP + AUDIO
                               ' = 13 with AI on. At 12 the register bounds-check dropped
                               ' the 13th root (AUDIO) silently once AI was enabled.
CONST MENU_BAR_HEIGHT     = 12 ' 8px Tiny5 font + 4px padding
CONST MENU_ITEM_HEIGHT    = 12 ' Height of each submenu item row
CONST MENU_DIVIDER_HEIGHT = 5  ' Height of a divider row
CONST MENU_PAD_LEFT       = 4  ' Left padding for root labels
CONST MENU_PAD_RIGHT      = 4  ' Right padding for root labels
CONST MENU_ROOT_GAP       = 8  ' Gap between root menu labels
CONST MENU_SUB_PAD_LEFT   = 16 ' Left padding in submenu (room for checkbox)
CONST MENU_SUB_PAD_RIGHT  = 8  ' Right padding after hotkey text
CONST MENU_SUB_HOTKEY_GAP = 16 ' Gap between label and hotkey column
CONST MENU_ARROW_W        = 8  ' A row with a second menu: its arrow and the gap before it
CONST MENU_CHECK_WIDTH    = 12 ' Width reserved for checkbox area

' Menu item structure
TYPE MENU_ITEM_OBJ
    label       AS STRING * 64 ' Display name ("---" = divider); was 32, which cut long flyout labels
    hotkey      AS STRING * 24 ' Hotkey display string
    statusText  AS STRING * 48 ' Status bar text (optional)
    parentIdx   AS INTEGER     ' -1 = root item, else index of parent root
    actionId    AS INTEGER     ' Links to CMD_execute_action
    hasCheckbox AS INTEGER     ' Show checkbox
    checked     AS INTEGER     ' Checkbox state
    enabled     AS INTEGER     ' Greyed out if FALSE
    isDivider   AS INTEGER     ' Is a divider line
    hasSubmenu  AS INTEGER     ' TRUE = this row opens a generic category flyout
    subParent   AS INTEGER     ' index of the category-parent row (belongs to a flyout, hidden from the main list), or -1
END TYPE

' Menu bar state
TYPE MENU_BAR_OBJ
    visible          AS INTEGER ' Show/hide the entire menu bar
    openMenu         AS INTEGER ' Index of currently open root menu (-1 = none)
    hoverRoot        AS INTEGER ' Currently hovered root item (-1 = none)
    hoverSub         AS INTEGER ' Currently hovered submenu item idx (-1 = none)
    subScroll        AS INTEGER ' Submenu scroll offset
    subScrollMax     AS INTEGER ' Maximum scroll offset (0 = no scroll arrows)
    fontHandle       AS LONG    ' Tiny5 font handle
    ' Bar geometry (recalculated each render)
    barX             AS INTEGER
    barY             AS INTEGER
    barW             AS INTEGER
    barH             AS INTEGER
    ' Current submenu geometry
    subX             AS INTEGER
    subY             AS INTEGER
    subW             AS INTEGER
    subH             AS INTEGER
    subItemCount     AS INTEGER ' Number of items in current open submenu
    ' State
    stayOpen         AS INTEGER ' Keep menu open after click (click-to-open mode)
    altWasDown       AS INTEGER ' Track ALT key for tap detection
    altTapped        AS INTEGER ' ALT was tapped (no other key pressed while held)
    kbActive         AS INTEGER ' Keyboard navigation active (ignore mouse until it moves)
    lastMouseX       AS INTEGER ' Last mouse X for detecting actual movement
    lastMouseY       AS INTEGER ' Last mouse Y for detecting actual movement
END TYPE

' A row of an open menu, as GUI/MENUBAR.BM MENUBAR_rows lists it
CONST MENU_KIND_ROW = 0, MENU_KIND_RULE = 1, MENU_KIND_CAPTION = 2
CONST MENU_CAPTION_ACT = -2 ' a caption's action id: small words over the rows below it
CONST MENU_LV_MORE = 3      ' the level of the >> list (0 the dropdown, 1 and 2 the second menus)
TYPE MENU_ROW_OBJ
    label  AS STRING
    hotkey AS STRING
    act    AS INTEGER
    kind   AS INTEGER ' MENU_ROW_*
    usable AS INTEGER
    mark   AS INTEGER ' MENU_MARK_BOX / _ROUND, 0 = none
    isOn   AS INTEGER
    fly    AS INTEGER ' the second menu it opens (MENU_FLY_*), 0 = none
    item   AS INTEGER ' its MENU_ITEMS row, -1 = none
    isFile AS INTEGER ' a file's name: kept as it is written
    top    AS INTEGER ' from the menu's top edge
END TYPE

' The second menus: 1 beside the dropdown, 2 beside that one
CONST MENU_FLY_RECENT = 1, MENU_FLY_RANDOM = 2, MENU_FLY_TRANSFORM = 3, MENU_FLY_PVW = 4
CONST MENU_FLY_PVWREC = 5, MENU_FLY_EXPORT = 6, MENU_FLY_GEN = 7 ' (GEN: rows of the menu table)
TYPE MENU_FLY_OBJ
    kind  AS INTEGER ' 0 = closed
    row   AS INTEGER ' the row that opened it
    item  AS INTEGER ' ... its MENU_ITEMS row
    rowY  AS INTEGER ' ... where that row is
    hover AS INTEGER ' its lit row, -1 = none
    scroll    AS INTEGER ' one taller than the window: px gone at the top, the most there can be
    scrollMax AS INTEGER
    x     AS INTEGER
    y     AS INTEGER
    w     AS INTEGER
    h     AS INTEGER
END TYPE

DIM SHARED MENU_BAR        AS MENU_BAR_OBJ
DIM SHARED MENU_FLY(1 TO 2) AS MENU_FLY_OBJ
MENU_FLY(1).hover = -1: MENU_FLY(2).hover = -1
DIM SHARED MENU_ROW(0 TO 199) AS MENU_ROW_OBJ
DIM SHARED MENU_ROW_N AS INTEGER, MENU_ROW_H AS INTEGER
REDIM SHARED MENU_ITEMS(MENU_MAX_ITEMS) AS MENU_ITEM_OBJ ' grows (REDIM _PRESERVE) as items register
DIM SHARED MENU_ITEM_COUNT AS INTEGER
' ANIM > AnimBrush / Move Brush flyout parents (MENU_ITEMS index; < 0 = not
' registered): greyed until the picture has 2+ frames (MENUBAR_update_states)
DIM SHARED MENU_IDX_ANIMBRUSH AS INTEGER, MENU_IDX_MOVEBRUSH AS INTEGER, MENU_IDX_CLIP AS INTEGER
DIM SHARED MENU_IDX_CLIPLANES AS INTEGER, MENU_IDX_CLIPSOUNDS AS INTEGER

' Precomputed root label positions
DIM SHARED MENU_ROOT_X(MENU_MAX_ROOT) AS INTEGER         ' X position of each root label
DIM SHARED MENU_ROOT_W(MENU_MAX_ROOT) AS INTEGER         ' Width of each root label area
DIM SHARED MENU_ROOT_LABEL(MENU_MAX_ROOT) AS STRING * 16 ' Cached trimmed root labels
DIM SHARED MENU_ROOT_COUNT AS INTEGER                    ' Number of root items
DIM SHARED MENU_ROOT_SOUNDS AS LONG                      ' QA: open sounds played by hovering roots (MBAR dump line)
' Workspace menu filter ([MENUS] ROOTS= / HIDE_ITEMS=, GUI/WORKSPACE-APPLY):
' registration code names roots by their ORIGINAL ordinal (0=FILE, 1=EDIT ...);
' MENU_ROOT_REMAP maps that to the registered ordinal, or -2 when a workspace
' hides the root (its items are not registered). Post-registration code uses
' MENU_ROOT_REMAP(n) / MENU_RT_AUDIO instead of literal root numbers.
DIM SHARED MENU_ROOT_ORIG_N AS INTEGER                   ' roots offered so far (hidden ones too)
DIM SHARED MENU_ROOT_REMAP(0 TO 31) AS INTEGER           ' original ordinal -> registered ordinal / -2
DIM SHARED MENU_ROOT_LASTDIV(0 TO 31) AS INTEGER         ' last registered child was a divider (or none)
DIM SHARED MENU_RT_AUDIO AS INTEGER                      ' registered ordinal of AUDIO (-2 hidden)
DIM SHARED MENU_RT_VECT AS INTEGER                       ' ... of VECT
DIM SHARED MENU_FILTER_ROOTS AS STRING                   ' workspace: shown root labels ("" = all)
DIM SHARED MENU_FILTER_ITEMS AS STRING                   ' workspace: hidden item action ids / labels
DIM SHARED MENU_ROOT_IDX(MENU_MAX_ROOT) AS INTEGER       ' Index into MENU_ITEMS for each root
DIM SHARED MENU_ROOT_ENABLED(MENU_MAX_ROOT) AS INTEGER   ' Whether each root menu is enabled

' Overflow chevron state: when bar is too narrow, excess root menus go behind >>
DIM SHARED MENU_VISIBLE_COUNT  AS INTEGER                ' How many root items (excl HELP) fit before chevron
DIM SHARED MENU_CHEVRON_ACTIVE AS INTEGER                ' TRUE when overflow exists
DIM SHARED MENU_CHEVRON_X      AS INTEGER                ' X position of >> label
DIM SHARED MENU_CHEVRON_W      AS INTEGER                ' Width of >> hitbox
DIM SHARED MENU_OVERFLOW_OPEN  AS INTEGER                ' TRUE when overflow popup is showing
DIM SHARED MENU_OVERFLOW_HOVER AS INTEGER                ' Hovered index in overflow popup (-1 = none)
DIM SHARED MENU_OVERFLOW_X     AS INTEGER                ' Overflow popup position
DIM SHARED MENU_OVERFLOW_Y     AS INTEGER
DIM SHARED MENU_OVERFLOW_W     AS INTEGER
DIM SHARED MENU_OVERFLOW_H     AS INTEGER
MENU_CHEVRON_ACTIVE% = FALSE
MENU_OVERFLOW_OPEN%  = FALSE
MENU_OVERFLOW_HOVER% = -1

' Sub declarations

' The EFFECTS menu's code-effect rows (GUI/CODE-EFFECT, CFX_menu_register): here, not in
' CODE-EFFECT.BI, because SCREEN_init builds the menu at include time, before that file.
CONST CFX_MENU_MAX = 120
DIM SHARED CFX_MENU_N AS INTEGER
DIM SHARED CFX_MENU_PATH(1 TO CFX_MENU_MAX) AS STRING ' the effect each row opens
