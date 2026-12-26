''
' DRAW - GUI/COMMAND.BI
' =============================================================================
' Command palette declarations - provides searchable command list with hotkey
' reference, inspired by VS Code's CTRL+SHIFT+P command palette.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE
OPTION _EXPLICIT
OPTION _EXPLICITARRAY
'$DYNAMIC

' Maximum number of commands and search results
CONST CMD_MAX_COMMANDS = 2048 ' headroom: CMD_init registers 530+ commands (2026-11-12). Past the cap
                              ' CMD_register drops the rest (logged) - 256, 512, then 1024 all did that
                              ' (QA: cli-unreadable-file.sh fails when one is dropped)
CONST CMD_MAX_VISIBLE = 15
CONST CMD_MAX_SEARCH  = 64
' how well a palette query matched a name (CMD_match_tier%): results list best first
CONST CMD_TIER_EXACT    = 0
CONST CMD_TIER_PREFIX   = 1
CONST CMD_TIER_WORD     = 2
CONST CMD_TIER_INSIDE   = 3
CONST CMD_TIER_INITIALS = 4
CONST CMD_TIER_LOOSE    = 5
CONST CMD_TIER_HOTKEY   = 6

' Command categories
CONST CMD_CAT_TOOL   = 1
CONST CMD_CAT_FILE   = 2
CONST CMD_CAT_EDIT   = 3
CONST CMD_CAT_VIEW   = 4
CONST CMD_CAT_COLOR  = 5
CONST CMD_CAT_BRUSH  = 6
CONST CMD_CAT_LAYER  = 7
CONST CMD_CAT_CANVAS = 8
CONST CMD_CAT_ASSIST = 9
CONST CMD_CAT_CUSTOM = 10
CONST CMD_CAT_GRID   = 11
CONST CMD_CAT_SYMM   = 12
CONST CMD_CAT_SELECT = 13
CONST CMD_CAT_HELP   = 14
CONST CMD_CAT_IMAGE  = 15

' Command structure
TYPE CMD_OBJ
    label     AS STRING * 136 ' Display name
    hotkey    AS STRING * 24 ' Hotkey display (e.g., "Ctrl+S")
    category  AS INTEGER     ' Category constant
    action_id AS INTEGER     ' Unique action ID for execution
    enabled   AS INTEGER     ' Whether command is currently available
END TYPE

' Command palette state
TYPE CMD_PALETTE_OBJ
    visible        AS INTEGER     ' Is palette visible?
    search         AS STRING * 64 ' Current search string
    search_len     AS INTEGER     ' Length of search string
    hover          AS INTEGER     ' Currently hovered item
    scroll         AS INTEGER     ' Scroll offset
    result_count   AS INTEGER     ' Number of filtered results
    mode           AS INTEGER     ' 0 = command palette, 1 = quick reference (no search)
    suppress_click AS INTEGER     ' TRUE while the mouse button that OPENED the palette (e.g. a Help>Cheat Sheet menu click) is still held — ignore that click so it doesn't immediately close the palette
END TYPE

DIM SHARED CMD_PALETTE     AS CMD_PALETTE_OBJ
DIM SHARED CMD_LIST(CMD_MAX_COMMANDS) AS CMD_OBJ
DIM SHARED CMD_RESULTS(CMD_MAX_COMMANDS) AS INTEGER ' Indices into CMD_LIST
DIM SHARED CMD_COUNT       AS INTEGER               ' Total registered commands
DIM SHARED CMD_FONT_HANDLE AS LONG                  ' Tiny5 font handle

' Palette positioning
DIM SHARED CMD_PALETTE_X AS INTEGER
DIM SHARED CMD_PALETTE_Y AS INTEGER
DIM SHARED CMD_PALETTE_W AS INTEGER
DIM SHARED CMD_PALETTE_H AS INTEGER

' Function declarations
' Multi-layer edit helpers (apply a single operation to one extra-selected layer)
