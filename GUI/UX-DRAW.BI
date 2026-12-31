''
' DRAW - GUI/UX-DRAW.BI
' =============================================================================
' DRAW's adapter for the UX form library (includes/QB64_GJ_LIB/UX, plan
' PLANS/DRAW GUI SDK.md section 2.3). The library knows nothing of DRAW (decision 21):
' it asks its host through UX_host_* functions, and this file is DRAW's answer:
'   fonts      "DRAW" (the --ux-font DRAW gives) = the panel font, "QB64 8|14|16" the
'              built-ins, a font file from the theme's FONTS / ASSETS/FONTS
'   images     theme:NAME = ASSETS/THEMES/<theme>/IMAGES/NAME (DEFAULT's when missing)
'   variables  --ux-* from the theme's PANEL_* keys (forms look like DRAW's panels),
'              --theme-<key> any theme key (THEME-PROPS), DO_* / DL_* the code-layer
'              vars of the current layer
'   colours    fg / bg (the paint colours), pal-N (the palette's colour N)
'   host-value FG / BG, both ways
'   status     the hovered status= text (UX_STATUS), shown in the status bar (STATUS_render)
'   sound      a DRAW sound category by name (MENU_SELECT, SLIDER ...; CLICK = SELECT)
'   action     cmd:N or cmd:NAME (a command palette name) -> CMD_execute_action
' and the surface helpers a panel uses: UXD_update% (size + draw), UXD_put, UXD_mouse /
' UXD_wheel / UXD_key (input in the surface's px), and UXD_theme_changed% - a theme
' change forgets the answers; the form's owner reloads it.
'
$INCLUDEONCE

TYPE UXD_OBJ
    themeSig AS STRING ' the theme as last answered (UXD_theme_sig$)
    themeGen AS LONG   ' counts theme changes: an owner whose form was made at another reloads it
    inModal  AS INTEGER ' a modal dialog (Settings, CODE EFFECT) is handling its form's events: UXD_modal_open / _close leave the screen alone
END TYPE
DIM SHARED UXD AS UXD_OBJ
' DRAW scales its whole window (UI_SCALE), forms with it: they stay at 1, whatever UX_SCALE
' the environment has. Their colours are DRAW's theme (UX_host_var$), never a UX_THEME one.
UX_set_scale 1
UX_THEME_SET = -1
DIM SHARED UXD_FPF(0 TO 255) AS LONG ' a form on a part of DRAW (UXD_load%) ...
DIM SHARED UXD_FPP(0 TO 255) AS INTEGER ' ... and the part (THC_P_*)
