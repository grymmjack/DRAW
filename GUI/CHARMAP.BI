''
' DRAW - GUI/CHARMAP.BI
' =============================================================================
' Character Map — declarations, TYPE, and shared state.
' A dockable panel showing a config-driven grid of font glyphs (256 cells, 0-255).
' Tracks the active text font, owns a glyph cache, and feeds selected glyphs
' to the text tool (editable placement) or custom brush pipeline (stamping).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

OPTION _EXPLICIT
OPTION _EXPLICITARRAY

' --- Constants ---
CONST CHARMAP_MIN_CELLS_PER_ROW = 4
CONST CHARMAP_MAX_CELLS_PER_ROW = 16
CONST CHARMAP_CELL_COUNT        = 256   ' Total cells (0..255) per page
CONST CHARMAP_DOCK_LEFT         = 0
CONST CHARMAP_DOCK_RIGHT        = 1
CONST CHARMAP_NO_SELECTION      = -1    ' No glyph selected
CONST CHARMAP_MAX_UNICODE_CPS   = 16384 ' Max discoverable Unicode codepoints per font
CONST CHARMAP_PAGE_INDICATOR_H  = 14    ' Height of page nav bar in pixels
' SHOW PAGES (CFG.CHARMAP_SHOW_PAGES): the map is a list of cells - the CP437 page
' (unless the map is in Unicode mode) then every Unicode page the font has, up to 16.
CONST CHARMAP_MAX_PAGES         = 16
CONST CHARMAP_MAX_CELLS         = 4352  ' 256 + CHARMAP_MAX_PAGES * 256
CONST CHARMAP_PAGES_BOX_W       = 54    ' the bottom bar's [x] PAGES box (from its right end)

' Largest glyph metrics the character map will accept from a font. The map lays
' out 16 columns, so anything beyond this builds a panel wider than the screen.
' A TheDraw face reports 152x176 for a single letter — see the backstop in
' CHARMAP_build_bitmap_cache.
CONST CHARMAP_MAX_CELL_W = 64
CONST CHARMAP_MAX_CELL_H = 64
' The docked panel never takes more than this share of the screen width (and
' never less than CHARMAP_MIN_PANEL_W px). Fonts whose glyphs are too big —
' e.g. a 160px Amiga ColorFont — are drawn scaled down to fit (CHARMAP_fit_scale!).
CONST CHARMAP_MAX_PANEL_FRAC = 0.25
CONST CHARMAP_MIN_PANEL_W    = 120
CONST CHARMAP_MIN_FLOAT_W    = 80    ' a floating map's narrowest (the bottom bar's A + PAGES); smaller than its grid it scrolls (R4-28)
CONST CHARMAP_MAX_CBF_CELL   = 512      ' colour fonts: sanity cap on reported glyph size (mono bitmap fonts keep the 64px backstop)

TYPE CHARMAP_OBJ
    visible          AS INTEGER ' TRUE when panel should render
    dockSide         AS INTEGER ' CHARMAP_DOCK_LEFT or CHARMAP_DOCK_RIGHT
    panelX1          AS INTEGER ' Left edge (screen coords, set by layout)
    panelX2          AS INTEGER ' Right edge
    panelY1          AS INTEGER ' Top (below menubar/text bar)
    panelY2          AS INTEGER ' Bottom
    panelW           AS INTEGER ' Total panel width (computed)
    cellsPerRow      AS INTEGER ' Grid columns per row (config-backed, 4..16)
    cellW            AS INTEGER ' Glyph cell width in pixels (config-backed)
    cellH            AS INTEGER ' Glyph cell height in pixels (config-backed)
    cellPadding      AS INTEGER ' Padding between cells in pixels
    selectedIdx      AS INTEGER ' Currently selected glyph index (0-255, -1 = none)
    hoverIdx         AS INTEGER ' Currently hovered glyph index (-1 = none)
    scrollY          AS INTEGER ' Vertical scroll offset (its units)
    scrollX          AS INTEGER ' Horizontal scroll offset: a window narrower than the grid (R4-28)
    sbDrag           AS INTEGER ' a scrollbar thumb held: 1 vertical, 2 horizontal, 0 none
    sbGrab           AS INTEGER ' where on the thumb it was taken (units from its start)
    ' Glyph cache state
    cacheValid       AS INTEGER ' TRUE when cache matches current font settings
    cacheFontIdx     AS INTEGER ' Font index used to build cache
    cacheFontSize    AS INTEGER ' Font size used to build cache
    cacheMono        AS INTEGER ' Mono flag used to build cache
    ' Flash state for typed character highlight
    flashIdx         AS INTEGER ' Character index being flashed (-1 = none)
    flashTimer       AS SINGLE  ' Timer value when flash started
    ' Use Chars mode
    useChars         AS INTEGER ' TRUE when Character Mode is active
    ' Computed grid origin (inside panel, after padding)
    gridX            AS INTEGER ' Left edge of grid area
    gridY            AS INTEGER ' Top edge of grid area
    ' On-canvas character grid overlay
    charGridShow     AS INTEGER ' TRUE when character grid is visible on canvas
    charGridSnap     AS INTEGER ' TRUE when snap-to-char-grid is active
    charGridW        AS INTEGER ' Character grid cell width (pixels)
    charGridH        AS INTEGER ' Character grid cell height (pixels)
    charGridImg      AS LONG    ' Pre-rendered character grid image handle
    ' Unicode mode
    unicodeMode      AS INTEGER ' TRUE when showing Unicode codepoints (not CP437)
    unicodePage      AS INTEGER ' Current page index (0-based)
    unicodePageCount AS INTEGER ' Total number of discovered pages
    unicodeScanDone  AS INTEGER ' TRUE when font has been scanned for glyphs
END TYPE

DIM SHARED CHARMAP AS CHARMAP_OBJ

' Glyph cache — one image handle per cell (0..255)
' Each handle is a pre-rendered glyph at current font/size.
' Valid handles are < -1. 0 = not yet rendered.
DIM SHARED CHARMAP_GLYPH(0 TO CHARMAP_MAX_CELLS - 1) AS LONG
DIM SHARED CHARMAP_GLYPH_W(0 TO CHARMAP_MAX_CELLS - 1) AS INTEGER    ' Actual glyph width
DIM SHARED CHARMAP_GLYPH_H(0 TO CHARMAP_MAX_CELLS - 1) AS INTEGER    ' Actual glyph height
DIM SHARED CHARMAP_GLYPH_YOFF(0 TO CHARMAP_MAX_CELLS - 1) AS INTEGER ' Y offset from font top (inkMinY)

' Smooth zoomed glyphs (R4-27): with the Text bar's AA on and a TrueType font,
' a cell's glyph drawn from the font rendered at the zoomed size with AA (not
' the 1x glyph blown up), tinted CHARMAP_FG; built when the cell is first drawn
' (CHARMAP_smooth_build). 0 = not built yet, 1 = none (the 1x glyph is drawn).
DIM SHARED CHARMAP_SGLYPH(0 TO CHARMAP_MAX_CELLS - 1) AS LONG
DIM SHARED CHARMAP_SGLYPH_W(0 TO CHARMAP_MAX_CELLS - 1) AS INTEGER
DIM SHARED CHARMAP_SGLYPH_H(0 TO CHARMAP_MAX_CELLS - 1) AS INTEGER
DIM SHARED CHARMAP_SGLYPH_YOFF(0 TO CHARMAP_MAX_CELLS - 1) AS INTEGER
DIM SHARED CHARMAP_SMOOTH_KEY AS STRING ' the render size + FG the cache was built for

' Unicode codepoint mapping — maps cell index (0..255) to actual codepoint.
' In CP437 mode: CHARMAP_CODEPOINT(i) = i.  In Unicode mode: actual Unicode CP.
DIM SHARED CHARMAP_CODEPOINT(0 TO CHARMAP_MAX_CELLS - 1) AS LONG
' The cells in the map now (256, or more with SHOW PAGES) and the first one that
' is a Unicode codepoint (0 in Unicode mode, 256 = the CP437 page comes first).
DIM SHARED CHARMAP_N AS INTEGER
DIM SHARED CHARMAP_UNI_BASE AS INTEGER
CHARMAP_N = CHARMAP_CELL_COUNT: CHARMAP_UNI_BASE = CHARMAP_CELL_COUNT

' Discovered Unicode codepoints for the current font (flat list, all pages).
DIM SHARED CHARMAP_FOUND_CP(0 TO CHARMAP_MAX_UNICODE_CPS - 1) AS LONG
DIM SHARED CHARMAP_FOUND_CP_COUNT AS LONG

' TRUE: show the next font in Unicode mode, page 0 (TEXTMODE PETSCII's C64 Pro, whose
' screen codes sit at U+EE00) - CHARMAP_rebuild_cache takes it after its font-change reset.
DIM SHARED CHARMAP_UNI_PENDING AS INTEGER

' The status bar's readout for the hovered cell (CHARMAP_hover_info$, set when the hover changes)
DIM SHARED CHARMAP_HOVER_TEXT AS STRING

' Per-widget dirty flag
DIM SHARED CHARMAP_NEEDS_REDRAW AS INTEGER
CHARMAP_NEEDS_REDRAW% = TRUE


' The PETSCII view (Rick 2026-12-13, Petmate's character palette): while a PETSCII
' TEXTMODE layer is edited the map is the layer's colours (rows of 8 swatches) over
' its 256 screen codes 16 x 16, drawn in the FG on the BG with a 1 px gutter, and a
' footer C:$xx/nnn + CHARSET (CHARMAP_pet_*). CMP_SHEET = the 256 glyphs drawn for
' key CMP_KEY (font + FG + BG); CMP_SEL the code picked, CMP_HOV what the pointer is
' on (0-255 a code, CMP_HIT_SW + i swatch i, CMP_HIT_CHARSET); the rest the layout.
CONST CMP_HIT_SW = 256
CONST CMP_HIT_CHARSET = 1000
CONST CMP_HIT_BRUSH = 1001 ' the footer's BRUSH row: the character brush on / off (TOOLS/TEXTMODE-HB)
DIM SHARED CMP_SHEET AS LONG, CMP_KEY AS STRING, CMP_GW AS INTEGER, CMP_GH AS INTEGER
DIM SHARED CMP_SEL AS INTEGER, CMP_HOV AS INTEGER
DIM SHARED CMP_GX AS INTEGER, CMP_GY AS INTEGER, CMP_CW AS INTEGER, CMP_CH AS INTEGER
DIM SHARED CMP_SX AS INTEGER, CMP_SY AS INTEGER, CMP_SW AS INTEGER, CMP_SH AS INTEGER, CMP_SN AS INTEGER
DIM SHARED CMP_FY AS INTEGER, CMP_CSX1 AS INTEGER, CMP_CSX2 AS INTEGER, CMP_BRX2 AS INTEGER
' On a TEXTMODE layer, the character hovered (else picked) drawn big under the
' map (Rick 2026-12-13: "a bigger zoomed in version of the character under
' here ... for all textmodes"): the ANSI / ASCII view gives it a strip above the
' page bar at most CHARMAP_ZOOM_MAX_H tall (CHARMAP_zoom_h%), the PETSCII view
' the room under its footer. The last drawn: code (-1 none), top left, scale (0 = none).
CONST CHARMAP_ZOOM_MAX_H = 128
DIM SHARED CMZ_CODE AS INTEGER, CMZ_X AS INTEGER, CMZ_Y AS INTEGER, CMZ_K AS INTEGER
DIM SHARED CMP_CSY AS INTEGER, CMP_BRY AS INTEGER, CMP_FROWS AS INTEGER ' the footer: CHARSET's row, BRUSH's, its rows (2, 3 when C: and CHARSET do not fit one)
CMP_SEL = -1: CMP_HOV = -1
