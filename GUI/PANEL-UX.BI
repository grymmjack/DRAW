''
' DRAW - GUI/PANEL-UX.BI
' =============================================================================
' The UX form of a dock panel that draws its own list: its buttons, boxes and fields are HTML in
' the panel's units, the list stays where the panel draws it (HISTORY, ACTIONS, ...). One form a
' panel, by its dock id (DP_*):
'   PUX_form id, body$      the form's HTML (a <style> of its own may come first): changed = made again
'   PUX_put id, name$, v$   a hidden value (enable-if / show-if / {TEXT} read them)
'   PUX_fit_h% (id, w)      how high it is at that width
'   PUX_draw id, x, y, w, h onto _DEST, in the panel's units; then PUX_box says where a thing is
'   PUX_press id            from the panel's click: a press was on it
'   PUX_frame               once a frame (DRAW.BAS): the mouse in, the clicks out -> PUX_event
' A panel that lays its own rows out (its click code knows where each control is) places them one by one:
'   PUX_at_begin id, x, y (the form's place); then FPANEL_chip / ANIMP_chip / FPANEL_checkbox put a control into
'   it (they draw by hand while none is being made), PUX_at_field a number box, PUX_at_track a slider,
'   PUX_at_meter one with its value on it, PUX_at_menu a button that opens a menu; PUX_at_draw w, h
'   What goes on top of a control (a picture, a sign): PUX_ink_img / PUX_ink_text - kept, and put on
'   after the form by PUX_at_draw
' A new panel: its line in PUX_event and PUX_over%. A panel's second form (the INSPECTOR's tabs) has an
' id past the panels' (PUX_INSP_TABS), and its line in PUX_panel%.
'
$INCLUDEONCE

TYPE PUX_OBJ
    frm    AS LONG    ' its form (UX_), 0 = not made
    gen    AS LONG    ' the theme it was made with
    src    AS STRING  ' its body
    x      AS INTEGER ' last drawn at (the panel's units)
    y      AS INTEGER
    w      AS INTEGER
    h      AS INTEGER
    fitW   AS INTEGER ' PUX_fit_h%'s last answer
    fitH   AS INTEGER
    press  AS INTEGER ' a press was on the panel
    held   AS INTEGER ' the mouse is held on it
    over   AS INTEGER
END TYPE
CONST PUX_INSP_TABS = DP_COUNT + 1
CONST PUX_LAYER_BAR = DP_COUNT + 2 ' the Layers panel's blend / opacity bar (DP_LAYERS: its buttons at the bottom)
CONST PUX_CMDPAL = DP_COUNT + 3 ' the command palette (its rows light by CMD_hover)
CONST PUX_LBBAR = DP_COUNT + 4 ' the lightbox's transport bar
CONST PUX_XSTAGS = DP_COUNT + 5 ' the X-sheet's < > at TAGS
CONST PUX_MODEM = DP_COUNT + 6 ' MODEM PREVIEW's buttons (its own loop: it says what is hovered)
CONST PUX_COUNT = DP_COUNT + 6
DIM SHARED PUX(1 TO PUX_COUNT) AS PUX_OBJ
CONST PUX_AT_MAX = 80
DIM SHARED PUX_AT_ID AS INTEGER, PUX_AT_N AS INTEGER, PUX_AT_X AS INTEGER, PUX_AT_Y AS INTEGER, PUX_AT_BODY AS STRING ' the form being placed (0 = none), its boxes so far
DIM SHARED PUX_AT_BAR AS INTEGER ' set after PUX_at_begin: in the bars' colors (BAR_*), not the panels'; 2 = and the buttons without a border
DIM SHARED PUX_AT_V(1 TO PUX_AT_MAX) AS STRING ' what the boxes say, the sliders' places
TYPE PUX_INK_OBJ
    img AS LONG ' 0 = the text
    x   AS INTEGER
    y   AS INTEGER
    x2  AS INTEGER
    y2  AS INTEGER
    c   AS _UNSIGNED LONG
    t   AS STRING
END TYPE
CONST PUX_INK_MAX = 80
DIM SHARED PUX_INK(1 TO PUX_INK_MAX) AS PUX_INK_OBJ, PUX_INKS AS INTEGER
