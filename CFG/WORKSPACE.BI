''
' DRAW - CFG/WORKSPACE.BI
' =============================================================================
' Workspaces: named presets that decide which UI chrome exists (panels,
' toolbox buttons, menus, bars, keys, starting options). A workspace is an
' OVERLAY on the user's config - applying one snapshots what it touches and
' leaving restores it; nothing is written into DRAW.cfg.
'
' Files are INI-style, one per workspace (<id>.workspace):
'   built-in  ASSETS/WORKSPACES/<id>.workspace
'   user      <data dir>/WORKSPACES/<id>.workspace   (same id = user wins)
'
'   [WORKSPACE]  NAME / DESCRIPTION / BASED_ON (inherit, then override)
'                HOTKEY=ctrl+shift+f12: switches to it from anywhere, pressed
'                again goes back (its own, never inherited: WS_hotkeys_build)
'   [CHROME]     <PANEL>=SHOW|HIDE|KEEP, TOOLBOX_DOCK=LEFT|RIGHT ...
'   [TOOLBOX]    COLUMNS, BUTTONS (comma list), ICON.<button>
'   [MENUS]      ROOTS, HIDE_ITEMS
'   [EDIT_BAR]   BUTTONS
'   [KEYS]       <key>=<tool|action>   (key case is kept: r vs R)
'   [OPTIONS]    any DRAW.cfg key, session only
'   [START]      TOOL, FG, ZOOM
'
' "default" always exists (no overlay), even without a file.
' This module is the file layer only (scan, parse, BASED_ON, lookup);
' applying a workspace to the UI lives in WORKSPACE.BM's WS_apply/WS_restore.
' Plan: PLANS/_/WORKSPACES-AND-CAPTURE-PLAN.md
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST WS_MAX       = 32  ' workspaces listed (built-in + user)
CONST WS_MAX_KV    = 512 ' resolved SECTION.KEY=VALUE pairs for one workspace
CONST WS_MAX_DEPTH = 8   ' BASED_ON chain limit (a cycle stops here)
CONST WS_DEFAULT_ID$ = "default"
' The workspace DRAW starts in and goes home to (Leave Workspace, a deleted or missing active one).
' Rick 2026-11-20: "DEFAULT workspace should be replaced with DEFAULT 2". The plain Default stays
' the no-overlay base (BASED_ON, QA's WORKSPACE=default) but is left out of every list while this
' one is home - see WS_listed% / WS_home_ws$ (cfg WORKSPACE_HOME; QA pins it to "default").
CONST WS_HOME_ID$    = "default-2"
CONST WS_CURRENT_ID$ = "current" ' always listed under Default: where changes made in Default go (no file until the first one)
CONST WS_EXT$        = ".workspace"
CONST WS_SLOT_BASE   = 2409 ' action WS_SLOT_BASE + n switches to WS_LIST(n) (= WS_ACT_SLOT0, GUI/WORKSPACE-APPLY.BI)

TYPE WS_INFO
    id       AS STRING  ' lowercase file stem ("annotate")
    title    AS STRING  ' [WORKSPACE] NAME (falls back to the id)
    desc     AS STRING  ' [WORKSPACE] DESCRIPTION
    short    AS STRING  ' [WORKSPACE] SHORT: its workflow button label ("" = the title)
    basedOn  AS STRING  ' [WORKSPACE] BASED_ON id ("" = none)
    fpath    AS STRING  ' the file that wins ("" = virtual default)
    builtin  AS INTEGER ' a built-in with this id exists (Reset is possible)
    userFile AS INTEGER ' a user file with this id exists (it wins)
    hotkey   AS STRING  ' [WORKSPACE] HOTKEY as written ("ctrl+shift+f12"; "" = none)
    hkCode   AS LONG    ' its keycode (0 = none, or refused: WS_hotkeys_build logs why)
    hkMods   AS INTEGER ' its MOD_CTRL / MOD_SHIFT / MOD_ALT
END TYPE

DIM SHARED WS_LIST(1 TO WS_MAX) AS WS_INFO
DIM SHARED WS_COUNT   AS INTEGER
DIM SHARED WS_SCANNED AS INTEGER
' WORKSPACES_DIR=<path> (--option only; never saved): the user workspaces
' folder for this run - the QA tests save workspaces into a scratch folder
' instead of the real one (WS_user_dir$).
DIM SHARED WS_DIR_OVERRIDE AS STRING

' The resolved workspace: its BASED_ON chain flattened, child wins.
' Keys are "SECTION.KEY" - upper case, except [KEYS] keys which keep case.
DIM SHARED WS_RES_ID AS STRING
DIM SHARED WS_RES_N  AS INTEGER
DIM SHARED WS_RES_KEY(1 TO WS_MAX_KV) AS STRING
DIM SHARED WS_RES_VAL(1 TO WS_MAX_KV) AS STRING

' HOTKEY= keys (GUI/WORKSPACE-APPLY WS_detect_hotkeys / WS_hotkey_at%)
DIM SHARED WS_HK_N AS INTEGER                    ' workspaces with a working hotkey
DIM SHARED WS_HK_DOWN(1 TO WS_MAX) AS INTEGER    ' edge state per WS_LIST index
' A workspace's command (switch to it) is action WS_ACT_SLOT0 + its place in WS_LIST, so
' buttons save it by name (ws:<id>, WS_cmd_name$) and a rescan that moves the list
' raises WS_ORDER_MOVED: GUI/WORKSPACE-APPLY WS_tick re-applies the buttons.
DIM SHARED WS_ORDER_SIG AS STRING
DIM SHARED WS_ORDER_MOVED AS INTEGER

DIM SHARED WS_LAST_ERROR AS STRING ' why the last WS_resolve% failed ("" = ok)
