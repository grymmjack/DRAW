''
' DRAW - OUTPUT/SCREEN.BI
' =============================================================================
' UDT for screen output.
'
' @todo
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

TYPE SCREEN_OBJ
    w                             AS LONG    ' Screen buffer / viewport width (GUI resolution)
    h                             AS LONG    ' Screen buffer / viewport height (GUI resolution)
    canvasW                       AS LONG    ' Actual artwork/canvas width (may be smaller than w)
    canvasH                       AS LONG    ' Actual artwork/canvas height (may be smaller than h)
    bpp                           AS INTEGER
    CANVAS                        AS LONG
    PAINTING                      AS LONG
    GUI                           AS LONG
    displayScale                  AS INTEGER ' Current display scale multiplier (1-8)
    zoom                          AS SINGLE  ' Current zoom level
    zoomMin                       AS SINGLE  ' Minimum zoom
    zoomMax                       AS SINGLE  ' Maximum zoom
    offsetX                       AS INTEGER ' Pan offset X
    offsetY                       AS INTEGER ' Pan offset Y
    panning                       AS INTEGER ' Whether in pan mode
    panStartX                     AS INTEGER ' Pan drag start X
    panStartY                     AS INTEGER ' Pan drag start Y
    panOrigOffsetX                AS INTEGER ' Original offset when pan started
    panOrigOffsetY                AS INTEGER ' Original offset when pan started
    showToolbar                   AS INTEGER ' Show/hide toolbar
    showStatus                    AS INTEGER ' Show/hide status bar
    showMenubar                   AS INTEGER ' Show/hide menu bar
    toolbarManuallyHidden         AS INTEGER ' Toolbar manually hidden by user
    statusManuallyHidden          AS INTEGER ' Status manually hidden by user
    menubarManuallyHidden         AS INTEGER ' Menu bar manually hidden by user
    layerPanelManuallyHidden      AS INTEGER
    showPreviewWindow             AS INTEGER ' TRUE when preview window is visible
    previewManuallyHidden         AS INTEGER ' TRUE when user explicitly hid preview window
    previewHiddenByToggleAll      AS INTEGER ' TRUE only when toggle-all (F11) hid the preview
    showEditBar                   AS INTEGER ' TRUE when edit bar is visible
    editBarManuallyHidden         AS INTEGER ' TRUE when user explicitly hid edit bar
    editBarHiddenByToggleAll      AS INTEGER ' TRUE only when toggle-all (F11) hid the edit bar
    textBarHiddenByToggleAll      AS INTEGER ' TRUE only when toggle-all (F11) hid the text bar
    ' Computed layout geometry — set by SCREEN_compute_layout() each render pass
    uiLeftEdge                    AS INTEGER ' Canvas work area left X (after all left panels)
    uiRightEdge                   AS INTEGER ' Canvas work area right X (before all right panels)
    panelShiftX                   AS INTEGER ' Horizontal pixel offset to center canvas between panels
    shiftHold                     AS INTEGER ' TRUE while a stroke hid a panel it runs over: panelShiftX / Y stay (MOUSE_handle_ui_autohide_restore)
    panelShiftY                   AS INTEGER ' Vertical pixel offset to center canvas beside the Browser's top / bottom band (GUI/DOCK)
    layerPanelX                   AS INTEGER ' Left edge of layer panel (position varies by dock side)
    toolboxX                      AS INTEGER ' Left edge of toolbox stack background
    editBarX                      AS INTEGER ' Left edge of edit bar (position varies by dock side)
    menuBarLeftEdge               AS INTEGER ' Menubar left X (after layers+toolbox, but NOT editbar)
    menuBarRightEdge              AS INTEGER ' Menubar right X (before layers+toolbox, but NOT editbar)
    ' Side-toggle bookkeeping — restore only what each side command itself hid
    toolbarHiddenByToggleLeft     AS INTEGER
    toolbarHiddenByToggleRight    AS INTEGER
    editBarHiddenByToggleRight    AS INTEGER
    editBarHiddenByToggleLeft     AS INTEGER
    showAdvBar                    AS INTEGER ' TRUE when advanced bar is visible
    advBarManuallyHidden          AS INTEGER ' TRUE when user explicitly hid advanced bar
    advBarHiddenByToggleAll       AS INTEGER ' TRUE only when toggle-all (F11) hid adv bar
    advBarX                       AS INTEGER ' Left edge of advanced bar (varies by dock side)
    advBarHiddenByToggleRight     AS INTEGER
    advBarHiddenByToggleLeft      AS INTEGER
    layerPanelHiddenByToggleLeft  AS INTEGER
    layerPanelHiddenByToggleRight AS INTEGER
    menubarHiddenByToggleTop      AS INTEGER
    statusHiddenByToggleBottom    AS INTEGER
    patternTileMode               AS INTEGER ' TRUE when 3x3 pattern tile view is active (doc-scoped)
    showCanvasBorder              AS INTEGER ' TRUE when canvas border outline is drawn
    canvasBorderOpacity           AS INTEGER ' Border opacity (5-100, percentage)
    showCharMap                   AS INTEGER ' TRUE when character map panel is visible
    charMapManuallyHidden         AS INTEGER ' TRUE when user explicitly hid character map
    charMapHiddenByToggleAll      AS INTEGER ' TRUE only when toggle-all (F11) hid charmap
    charMapX                      AS INTEGER ' Left edge of charmap panel (position varies by dock side)
    showColorMixer                AS INTEGER ' TRUE when color mixer panel is visible
    colorMixerManuallyHidden      AS INTEGER ' TRUE when user explicitly hid color mixer
    colorMixerHiddenByToggleAll   AS INTEGER ' TRUE only when toggle-all (F11) hid color mixer
    showBrowser                   AS INTEGER ' TRUE when browser panel is visible
    browserManuallyHidden         AS INTEGER ' TRUE when user explicitly hid browser
    browserHiddenByToggleAll      AS INTEGER ' TRUE only when toggle-all (F11) hid browser
END TYPE

DIM SHARED SCRN AS SCREEN_OBJ

' Preset toolbar scale hint — set by SCREEN_detect_display_scale% when a
' resolution preset provides a recommended TOOLBAR_SCALE.  SCREEN_init
' applies it when CFG.TOOLBAR_SCALE% = 0 (auto).  0 = no preset.
DIM SHARED SCREEN_preset_toolbar_scale AS INTEGER

' TRUE when toolbar scale was auto-detected (CFG.TOOLBAR_SCALE was 0).
' When TRUE, resize/scale-change events recalculate TB automatically.
DIM SHARED SCREEN_toolbar_scale_is_auto AS INTEGER

' GUI dirty flag - when FALSE, skip toolbar/status redraw for performance
' Set to TRUE when: tool switch, palette change, window resize, toolbar/status toggle
DIM SHARED GUI_NEEDS_REDRAW AS INTEGER
GUI_NEEDS_REDRAW% = TRUE                       ' Start with redraw needed

' Status-only dirty flag - when TRUE, only re-render the status bar + palette strip
' strip in SCRN.GUI& (skips expensive toolbar/organizer/drawer/layerpanel/menubar).
' Set to TRUE by DRAW.BAS when the mouse moves over the canvas (coords changed).
DIM SHARED STATUS_NEEDS_REDRAW AS INTEGER
STATUS_NEEDS_REDRAW% = FALSE

' Cached pixel grid image — avoid _NEWIMAGE/_FREEIMAGE every frame at 400%+ zoom
DIM SHARED PG_CACHE_IMG     AS LONG
DIM SHARED PG_CACHE_ZW      AS LONG
DIM SHARED PG_CACHE_ZH      AS LONG
DIM SHARED PG_CACHE_ZOOM    AS INTEGER
DIM SHARED PG_CACHE_COLOR   AS _UNSIGNED LONG
DIM SHARED PG_CACHE_OPACITY AS INTEGER

' Scene cache — fully rendered canvas (layers+grid+GUI) before cursor
' When only cursor position changes, copy from cache instead of full repaint
DIM SHARED SCENE_CACHE AS LONG                 ' Cached pre-cursor canvas image
' Where the canvas sat when SCENE_CACHE was last rendered (panelShiftX / Y, the side edges):
' a dock layout change (a docked column shown / hidden: F4, F5...) that moves the canvas
' makes the cached scene stale - the GUI-only path re-renders the scene then (2026-11-20)
DIM SHARED SCENE_LAY_SX AS INTEGER, SCENE_LAY_SY AS INTEGER, SCENE_LAY_L AS INTEGER, SCENE_LAY_R AS INTEGER
DIM SHARED SCENE_DIRTY AS INTEGER              ' TRUE = must do full repaint
SCENE_DIRTY% = TRUE                            ' Start dirty

' When TRUE, SCREEN_render skips its trailing _DISPLAY so a caller can
' composite an overlay (e.g. modal dialog) onto screen 0 before flipping.
DIM SHARED SCREEN_SUPPRESS_DISPLAY AS INTEGER
SCREEN_SUPPRESS_DISPLAY% = FALSE

' Canonical "current canvas content" image handle.  Set by RENDER_layers to:
'  - COMPOSITE_BUFFER& when the composite path is used (multiple layers,
'    blend modes, opacity < 100%, etc.)
'  - the visible layer's imgHandle& directly in the trivial single-layer case,
'    avoiding the 8MB canvas-resolution memcpy each frame
' PREVIEW reads from this instead of COMPOSITE_BUFFER& so it works in both
' modes.  0 = not yet set (preview falls back to old behavior).
DIM SHARED CANVAS_CONTENT_SRC AS LONG
CANVAS_CONTENT_SRC& = 0

DIM SHARED GRAYSCALE_PREVIEW_ACTIVE AS INTEGER ' TRUE = apply grayscale filter to final output

' Menu-open partial present (SCREEN_present_canvas): the final full-window
' upscale of SCRN.CANVAS& costs ~25ms at 4x display scale, so while a menu
' stays open only the canvas rect that changed since the last present is
' upscaled. PRESENT_PREV& is a native-size copy of the last presented canvas.
DIM SHARED SCREEN_RENDER_SEQ    AS LONG ' SCREEN_render calls (wraps harmlessly)
DIM SHARED SCREEN_PRESENT_SEQ   AS LONG ' SCREEN_RENDER_SEQ of the render that filled PRESENT_PREV&
DIM SHARED SCREEN_PRESENT_PREV  AS LONG ' last presented canvas copy (0 = none)
GRAYSCALE_PREVIEW_ACTIVE% = FALSE

' Extra breathing-room padding (viewport px, so it scales with display scale) added to the
' calculated chrome minimum in SCREEN_apply_window_size_limits — clears incidentals like
' z-index overlaps of chrome elements right at the minimum window size.
CONST WIN_MIN_PADDING = 100

' Min-canvas floor (viewport px) used ONLY for an EXPLICIT user scale request (Settings
' UI Scale, scale hotkeys). Auto-detect keeps the comfortable ~320px canvas in
' SCREEN_chrome_min_w&/h&; when the user deliberately picks a larger scale on a small
' desktop we honour it with a smaller canvas rather than silently reverting the scale
' to 1x. The docked-chrome floor (toolbox/layers/edit-bar width; toolbar-column height)
' and the configured WIN_MIN_* still apply, so the chrome always physically renders.
CONST CHROME_MIN_CANVAS_RELAXED = 64

' Programmatic resize echo suppression.
' Before a programmatic SCREEN _NEWIMAGE we record the target size in
' SCREEN_DEFERRED_W/H and set SCREEN_DEFERRED_RESIZE to a small frame budget. The
' main loop then absorbs a _RESIZE ONLY when its dimensions match that target — so a
' genuine user resize is never mistaken for our echo. The frame budget also expires a
' self-resize whose echo never arrives (e.g. [Windows] SCREEN _NEWIMAGE on a maximized
' window does not actually resize it, so no echo fires) — otherwise a stuck counter
' would swallow the next real event, e.g. restore-from-maximized failing to redraw.
DIM SHARED SCREEN_DEFERRED_RESIZE AS INTEGER   ' frames left to watch for our echo
DIM SHARED SCREEN_DEFERRED_W      AS LONG      ' expected echo window width
DIM SHARED SCREEN_DEFERRED_H      AS LONG      ' expected echo window height
SCREEN_DEFERRED_RESIZE% = 0
SCREEN_DEFERRED_W&      = 0
SCREEN_DEFERRED_H&      = 0

' Divides _DESKTOPWIDTH/_HEIGHT for SCREEN_desktop_w&/h& - 1.0 unless the opt-in
' Linux LINUX_HIDPI_SCALE detection sets it (SCREEN_init). The Windows DPI factor it
' used to hold is gone: QB64-PE #786 reports the desktop in true pixels.
DIM SHARED SCREEN_NO_DISPLAY AS INTEGER ' TRUE: no X / Wayland display answers (or DRAW_HEADLESS): a window must never be asked for
DIM SHARED SCREEN_DPI_DIVISOR AS SINGLE
SCREEN_DPI_DIVISOR! = 1.0

' [Linux, KDE Wayland] KWin's Xwayland scale the Auto display scale includes (1 = none;
' SCREEN_detect_display_scale% sets it, SCALE_resolve_all puts it back to 1 for an
' explicit scale). The window is that many times bigger, so what is drawn into the
' viewport (toolbox, organizer, drawer, flyout, tooltip) is resolved from the display
' scale divided by it: it is magnified by the display scale already (SCALE_resolve_widgets).
DIM SHARED SCREEN_XW_SCALE AS SINGLE
SCREEN_XW_SCALE! = 1.0


SCREEN_init
