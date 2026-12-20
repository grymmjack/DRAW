''
' DRAW - GUI/WORKSPACE-APPLY.BI
' =============================================================================
' Applying a workspace (CFG/WORKSPACE) to the live UI as an OVERLAY:
'
'   WS_apply% id  snapshot every element the workspace names -> apply
'   WS_restore    put every touched element back exactly as it was
'
' Nothing a workspace sets reaches DRAW.cfg: CONFIG_save brackets its write
' with WS_cfg_guard_begin/_end, which swap the user's own values back in for
' the fields the overlay touched (panel *_VISIBLE, dock edges, [OPTIONS]
' keys) and re-apply the workspace's afterwards. So toggles made inside a
' workspace last for the session; only CFG.WORKSPACE (the last workspace) is
' remembered.
'
' Hidden elements get ManuallyHidden = TRUE, so the draw-over auto-hide
' restore (MOUSE_handle_ui_autohide_restore) never brings them back. F11 is
' the escape hatch: while a workspace hides something, F11 reveals what it
' hid and a second Shift+F11 hides it again (WS_f11%). Plain F11 hides / restores everything (UIALL_toggle).
'
' [START] (tool, FG, zoom) runs once after the next render, when the layout
' reflects the new chrome (WS_tick). Leaving puts back the tool and FG it
' replaced (WS_start_back; Rick 2026-12-18); the zoom stays.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Chrome elements with an on/off state ([CHROME] <NAME>=SHOW|HIDE|KEEP)
CONST WS_EL_MENUBAR          = 1
CONST WS_EL_TOOLBOX          = 2
CONST WS_EL_LAYER_PANEL      = 3
CONST WS_EL_EDIT_BAR         = 4
CONST WS_EL_ADVANCED_BAR     = 5
CONST WS_EL_STATUS_BAR       = 6
CONST WS_EL_PREVIEW          = 7
CONST WS_EL_COLOR_MIXER      = 8
CONST WS_EL_CHARMAP          = 9
CONST WS_EL_COLOR_SPACE_3D   = 10
CONST WS_EL_ADV_COLOR_PICKER = 11
CONST WS_EL_PEN_PANEL        = 12
CONST WS_EL_BROWSER          = 13
CONST WS_EL_ORGANIZER        = 14
CONST WS_EL_DRAWER           = 15
CONST WS_EL_PALETTE_STRIP    = 16
CONST WS_EL_ANIM_PANEL       = 17
CONST WS_EL_SWATCHES         = 18
CONST WS_EL_COUNT            = 18

' Dock edges ([CHROME] <NAME>_DOCK=LEFT|RIGHT)
CONST WS_DK_TOOLBOX      = 1
CONST WS_DK_LAYER_PANEL  = 2
CONST WS_DK_EDIT_BAR     = 3
CONST WS_DK_ADVANCED_BAR = 4
CONST WS_DK_CHARMAP      = 5
CONST WS_DK_COUNT        = 5

CONST WS_MAX_OPTS = 384 ' [OPTIONS] + [WINDOWS] + every panel / window key (WS_panel_keys$, WS_window_keys$)

DIM SHARED WS_EL_NAME(1 TO WS_EL_COUNT) AS STRING
DIM SHARED WS_DK_NAME(1 TO WS_DK_COUNT) AS STRING
WS_EL_NAME(WS_EL_MENUBAR) = "MENUBAR"
WS_EL_NAME(WS_EL_TOOLBOX) = "TOOLBOX"
WS_EL_NAME(WS_EL_LAYER_PANEL) = "LAYER_PANEL"
WS_EL_NAME(WS_EL_EDIT_BAR) = "EDIT_BAR"
WS_EL_NAME(WS_EL_ADVANCED_BAR) = "ADVANCED_BAR"
WS_EL_NAME(WS_EL_STATUS_BAR) = "STATUS_BAR"
WS_EL_NAME(WS_EL_PREVIEW) = "PREVIEW"
WS_EL_NAME(WS_EL_COLOR_MIXER) = "COLOR_MIXER"
WS_EL_NAME(WS_EL_CHARMAP) = "CHARMAP"
WS_EL_NAME(WS_EL_COLOR_SPACE_3D) = "COLOR_SPACE_3D"
WS_EL_NAME(WS_EL_ADV_COLOR_PICKER) = "ADV_COLOR_PICKER"
WS_EL_NAME(WS_EL_PEN_PANEL) = "PEN_PANEL"
WS_EL_NAME(WS_EL_BROWSER) = "BROWSER"
WS_EL_NAME(WS_EL_ORGANIZER) = "ORGANIZER"
WS_EL_NAME(WS_EL_DRAWER) = "DRAWER"
WS_EL_NAME(WS_EL_PALETTE_STRIP) = "PALETTE_STRIP"
WS_EL_NAME(WS_EL_ANIM_PANEL) = "ANIM_PANEL"
WS_EL_NAME(WS_EL_SWATCHES) = "SWATCHES"
WS_DK_NAME(WS_DK_TOOLBOX) = "TOOLBOX_DOCK"
WS_DK_NAME(WS_DK_LAYER_PANEL) = "LAYER_PANEL_DOCK"
WS_DK_NAME(WS_DK_EDIT_BAR) = "EDIT_BAR_DOCK"
WS_DK_NAME(WS_DK_ADVANCED_BAR) = "ADVANCED_BAR_DOCK"
WS_DK_NAME(WS_DK_CHARMAP) = "CHARMAP_DOCK"

' Overlay state
DIM SHARED WS_ACTIVE       AS INTEGER ' TRUE while a non-default workspace is applied
DIM SHARED WS_AT_STARTUP   AS INTEGER ' TRUE while WS_startup applies the workspace DRAW starts in
DIM SHARED WS_START_TM     AS STRING  ' the TEXTMODE workspace DRAW was left in and did not start in (WS_startup_doc: a text-art file opened at startup goes back to it)
DIM SHARED WS_DOC_OPENED   AS INTEGER ' a document was opened (DRW_load / TM_open_document%): LOOP_start's WS_after_open looks at its layer
DIM SHARED WS_LAST_TM      AS STRING  ' the TEXTMODE workspace used last (WS_tm_target$; "" = the built-in one)
DIM SHARED WS_ACTIVE_ID    AS STRING  ' its id ("annotate"); "default" when none
DIM SHARED WS_CURRENT_DIRTY AS INTEGER ' the CURRENT workspace was saved to this session (the exit prompt offers a name)
DIM SHARED WS_ACTIVE_TITLE AS STRING  ' its display name ("Annotate")
DIM SHARED WS_REVEALED     AS INTEGER ' TRUE after F11 showed what the workspace hid
' F11 (action 403, UIALL_toggle): hide every panel, then put back exactly what
' was showing. Never touches CFG (so a CONFIG_save while hidden saves the real
' state) and never a workspace's file.
DIM SHARED UIALL_HIDDEN  AS INTEGER ' TRUE while F11 has the UI hidden
DIM SHARED UIALL_VIS(1 TO WS_EL_COUNT) AS INTEGER ' what each element was before F11
DIM SHARED UIALL_MH(1 TO WS_EL_COUNT)  AS INTEGER ' and its ManuallyHidden flag
DIM SHARED UIALL_TBED    AS INTEGER ' the Customize Toolbars window was open
DIM SHARED WS_START_PENDING AS INTEGER ' [START] waits for the next render (WS_tick)
' What [START] replaced, put back on leaving (WS_start_back)
DIM SHARED WS_BACK_PENDING  AS INTEGER ' the workspace was left: put it back (WS_tick)
DIM SHARED WS_BACK_TOOL     AS STRING  ' the tool before it (a NIO_tool_name$); "" = [START] named none
DIM SHARED WS_BACK_FG_ON    AS INTEGER ' [START] named an FG: the three below hold the one before it
DIM SHARED WS_BACK_FG       AS _UNSIGNED LONG
DIM SHARED WS_BACK_FG_T     AS INTEGER ' (it was transparent)
DIM SHARED WS_BACK_FG_IDX   AS INTEGER ' (its palette chip)
DIM SHARED WS_GUARD_BYPASS AS INTEGER ' CONFIG_save writes raw (snapshot capture)
DIM SHARED WS_GUARD_ON     AS INTEGER ' inside a guarded CONFIG_save
DIM SHARED WS_CFG_LIVE     AS DRAW_CONFIG ' the live config while a guarded CONFIG_save writes the user's values
WS_ACTIVE_ID = "default"
WS_ACTIVE_TITLE = "Default"

' Per element: touched by the overlay, the workspace's value, and the
' user's own state captured before applying (live visibility,
' ManuallyHidden, and the persisted CFG *_VISIBLE field where one exists).
DIM SHARED WS_EL_TOUCHED(1 TO WS_EL_COUNT) AS INTEGER
DIM SHARED WS_EL_WANT(1 TO WS_EL_COUNT)    AS INTEGER
DIM SHARED WS_EL_NAMED(1 TO WS_EL_COUNT)     AS INTEGER ' the file names it: apply sets it (else it starts as it is)
DIM SHARED WS_EL_SNAP_VIS(1 TO WS_EL_COUNT) AS INTEGER
DIM SHARED WS_EL_SNAP_MH(1 TO WS_EL_COUNT)  AS INTEGER
DIM SHARED WS_EL_SNAP_CFG(1 TO WS_EL_COUNT) AS INTEGER
DIM SHARED WS_EL_HOLD_CFG(1 TO WS_EL_COUNT) AS INTEGER ' guard scratch

DIM SHARED WS_DK_TOUCHED(1 TO WS_DK_COUNT) AS INTEGER
DIM SHARED WS_DK_WANT(1 TO WS_DK_COUNT)    AS STRING
DIM SHARED WS_DK_NAMED(1 TO WS_DK_COUNT)     AS INTEGER ' the file names its side
DIM SHARED WS_DK_SNAP(1 TO WS_DK_COUNT)    AS STRING
DIM SHARED WS_DK_HOLD(1 TO WS_DK_COUNT)    AS STRING ' guard scratch

' [OPTIONS]: key, the workspace's value, the user's value before applying
DIM SHARED WS_OPT_N AS INTEGER
DIM SHARED WS_OPT_KEY(1 TO WS_MAX_OPTS)  AS STRING
DIM SHARED WS_OPT_VAL(1 TO WS_MAX_OPTS)  AS STRING
DIM SHARED WS_OPT_ORIG(1 TO WS_MAX_OPTS) AS STRING
DIM SHARED WS_OPT_HAD(1 TO WS_MAX_OPTS)  AS INTEGER ' the user's config had the key
' what kind of entry: an [OPTIONS] key, a [WINDOWS] key, a panel key ([PANELS]
' or followed - WS_panel_keys$), a floating window's place followed (WS_window_keys$)
CONST WS_OK_OPTION = 0
CONST WS_OK_WINDOW = 1
CONST WS_OK_PANEL  = 2
CONST WS_OK_WINLIVE = 3
DIM SHARED WS_OPT_KIND(1 TO WS_MAX_OPTS) AS INTEGER
DIM SHARED WS_OPT_SEEN(1 TO WS_MAX_OPTS) AS STRING ' panel / window keys: the value last seen (WS_panels_poll)
' Panel state in a workspace (2026-11-14, Rick: "workspaces need to remember
' their scales for the panels, the zooms of the panel states ... the size,
' height, width" / "when someone saves a workspace it should be 100%
' recallable, even the panel configurations themselves"): while a workspace
' is active every panel key is in the overlay - DRAW.cfg keeps the user's own
' values, and a change made in the workspace is saved into it (WS_panels_poll).
DIM SHARED WS_PANELS_ON   AS INTEGER ' the panel / window keys are in the overlay
DIM SHARED WS_POLL_WANT   AS INTEGER ' something may have changed: look (CONFIG_save, a click / wheel ended)
DIM SHARED WS_POLL_BASE   AS INTEGER ' the next look only records what is live (just applied)
DIM SHARED WS_POLL_FRAME  AS LONG    ' frames since the last look
DIM SHARED WS_POLL_SAVES  AS LONG    ' QA: how many saves the looks made
DIM SHARED WS_STATE_SEEN  AS STRING  ' the whole layout as the last look saw it (WS_layout_state$)

DIM SHARED WS_TB_TOUCHED AS INTEGER ' [TOOLBOX] rewrote the toolbar layout / icons
DIM SHARED WS_LW_TOUCHED AS INTEGER ' [CHROME] LAYER_PANEL_WIDTH set the layers panel width
DIM SHARED WS_WIN_TOUCHED AS INTEGER ' [WINDOWS] placed the floating windows (they go back on leaving)
DIM SHARED WS_DOCK_TOUCHED AS INTEGER ' the workspace replaced the dock arrangement ([DOCK], or classic sides over a custom tree)
DIM SHARED WS_DOCK_USER_SNAP AS STRING ' the user's arrangement from before (DOCK_snapshot$), put back by WS_restore
' [KEYS]: single-key overlay, checked by INPUT_dispatch_frame BEFORE the
' binding table (so it wins), only while this workspace is active.
CONST WS_MAX_KEYS = 64
DIM SHARED WS_KEY_N AS INTEGER
DIM SHARED WS_KEY_CH(1 TO WS_MAX_KEYS)  AS STRING  ' exact key ("r" vs "R" = Shift+R)
DIM SHARED WS_KEY_ACT(1 TO WS_MAX_KEYS) AS INTEGER ' CMD_execute_action id
DIM SHARED WS_KEY_MODS(1 TO WS_MAX_KEYS) AS INTEGER ' MOD_CTRL / MOD_ALT the key needs (ctrl+s, ctrl+enter)
DIM SHARED WS_KEY_DOWN_LAST(1 TO WS_MAX_KEYS) AS INTEGER ' edge state for keys the binding table does not watch
DIM SHARED WS_CMD_HK_SAVE(0 TO 1023) AS STRING     ' command palette hotkeys before relabeling
DIM SHARED WS_CMD_HK_N AS INTEGER
DIM SHARED WS_MENUS_TOUCHED AS INTEGER ' [MENUS] filtered the menu bar (rebuilt on apply/restore)
DIM SHARED WS_BARS_TOUCHED AS INTEGER ' [EDIT_BAR]/[ADVANCED_BAR]/[ORGANIZER] filtered buttons

' Actions 2400-2449 (CMD_execute_action -> WS_action)
CONST WS_ACT_SWITCHER  = 2400 ' Ctrl+Shift+W: command palette filtered to workspaces
CONST WS_ACT_CONFIGURE = 2401 ' Configure Workspaces... (configurator: W6)
CONST WS_ACT_FOLDER    = 2402 ' Open the user workspaces folder
CONST WS_ACT_RELOAD    = 2403 ' Rescan workspace files (menu + palette rebuilt)
CONST WS_ACT_LEAVE     = 2404 ' Back to Default
CONST WS_ACT_SAVE_AS   = 2405 ' Save Current Layout As... (new workspace from what is on screen)
CONST WS_ACT_UPDATE    = 2406 ' Update the active workspace from the current layout
CONST WS_ACT_REVEAL    = 2407 ' Shift+F11: show what the workspace hid / hide it again (WS_f11%)
CONST WS_ACT_SLOT0     = WS_SLOT_BASE ' (2409) + n = switch to WS_LIST(n), n = 1..WS_MAX (2410-2441)
CONST WS_CMD_PREFIX$   = "Workspace: "

DIM SHARED WS_PREV_ID AS STRING ' the workspace before the last switch (its HOTKEY pressed again goes back there: WS_hotkey_fire)
DIM SHARED WS_NO_REMEMBER AS INTEGER ' --workspace NAME: apply without changing CFG.WORKSPACE
DIM SHARED WS_CLI_NAME    AS STRING  ' --workspace NAME from the command line ("" = none)
