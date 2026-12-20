'' UI-KIT.BI - the shared state of the UI samples (UI-*.draw.bas): widgets drawn by code.
'' Include it near the top, after the code-layer frame; UI-KIT.BM at the end, after
'' DRAW-LAYER.BM.
''
''     '$INCLUDE:'UI-KIT.BI'
''     UI_begin OUTPUT_IMAGE&           ' the STYLE values: LOOK, COLORS, SHADOW, FONT, PLACE
''     UI_place 120, 32, x!, y!         ' where a 120 x 32 widget goes (ANCHOR, MARGIN)
''     UI_surface x!, y!, 120, 32, "BUTTON", UI.state
''     UI_label x!, y!, 120, 32, "OK", "BUTTON", UI.state, "C"
''     UI_end                           ' ZOOM: the picture scaled up, whole pixels
''
'' Everything is drawn at 1/ZOOM of the layer's size, then scaled up by ZOOM with
'' whole pixels: ZOOM 3 + LOOK PIXEL = chunky 8-bit widgets.
''
'' Shapes are signed distance fields (the distance from a pixel's middle to the shape's
'' edge, minus inside): a pixel half in, half out gets half the colour, so edges are
'' smooth. LOOK PIXEL turns that off (UI.aa = 0): a pixel is in or out.

TYPE UI_STYLE
    look AS STRING * 8 '      FLAT | ROUNDED | BEVEL | PIXEL | GLASS | NEON
    state AS STRING * 8 '     NORMAL | HOVER | PRESSED | DISABLED | FOCUSED
    zoom AS INTEGER
    aa AS INTEGER '           smooth edges (not for PIXEL)
    radius AS SINGLE
    corners AS INTEGER '      which corners UI_box / UI_ring round: 1 top left, 2 top right,
    '                         4 bottom right, 8 bottom left (15 = all; set it back after)
    borderW AS SINGLE
    face AS _UNSIGNED LONG '  the surface
    text AS _UNSIGNED LONG '  letters on it
    accent AS _UNSIGNED LONG ' selection, focus, a filled track, the default button
    edge AS _UNSIGNED LONG '  outlines
    back AS _UNSIGNED LONG '  behind the widget (alpha 0 = see-through)
    shadow AS INTEGER '       on / off
    shX AS SINGLE
    shY AS SINGLE
    shSoft AS SINGLE
    shA AS INTEGER
    fontH AS LONG '           the font handle (_FONT)
    fontFree AS INTEGER '     a loaded font, freed by UI_end
    lower AS INTEGER '        the font draws letters on the lower-case keys (PICO-8)
    anchor AS STRING * 16
    margin AS SINGLE
    w AS LONG '               the work picture's size (the layer / ZOOM)
    h AS LONG
    img AS LONG '             the work picture
    outImg AS LONG '          the layer's picture
    frame AS LONG '           DRAW_FRAME / DRAW_FRAMES: for the moving ones
    frames AS LONG
END TYPE
DIM SHARED UI AS UI_STYLE

' the icons UI_icon draws (also the list in every form's ICON menu)
CONST UI_ICONS = "NONE|CLOSE|CHECK|PLUS|MINUS|UP|DOWN|LEFT|RIGHT|MENU|SEARCH|HOME|GEAR|HEART|STAR|PLAY|PAUSE|STOP|FOLDER|OPEN|FILE|NEW|SAVE|TRASH|INFO|WARN|ERROR|QUESTION|USER|BELL|PENCIL|LOCK|EYE|CUT|COPY|PASTE|UNDO|REDO|BRUSH|ZOOM|GRID|LAYERS|MAIL|DOWNLOAD|UPLOAD|LINK|CLOCK|MIN|MAX|RESTORE"

' an icon's frame, for the UI_i* helpers: the middle, the size, the stroke, the colour
DIM SHARED UI_ICX!, UI_ICY!, UI_ICS!, UI_ICT!, UI_ICC~&
' a polygon for UI_poly / UI_iP (unit coordinates for UI_iP)
DIM SHARED UI_PX!(1 TO 64), UI_PY!(1 TO 64)
