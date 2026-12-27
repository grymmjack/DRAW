''
' DRAW - GUI/PALETTE-LOADER.BI
' =============================================================================
' Dynamic palette loading system for switching between palettes at runtime.
' 
' This module provides functions to:
' - List available palettes in the ASSETS/PALETTES folder
' - Load any .GPL palette file at runtime
' - Switch between palettes without recompiling
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' the nearest two palette colors (REMAP TO PALETTE)
DECLARE LIBRARY "../native/pal_near"
    FUNCTION gj_pal_look& (BYVAL r AS LONG, BYVAL g AS LONG, BYVAL b AS LONG, BYVAL pal AS _OFFSET, BYVAL n AS LONG)
    FUNCTION gj_pal_near& (BYVAL r AS SINGLE, BYVAL g AS SINGLE, BYVAL b AS SINGLE, BYVAL pal AS _OFFSET, BYVAL n AS LONG)
    FUNCTION gj_pal_second& ()
    FUNCTION gj_pal_dist& (BYVAL which AS LONG)
    FUNCTION gj_pal_count& (BYVAL img AS _OFFSET, BYVAL n AS LONG, BYVAL col AS _OFFSET, BYVAL cnt AS _OFFSET, BYVAL most AS LONG)
    FUNCTION gj_pal_seen& (BYVAL which AS LONG)
    SUB gj_pal_lit (BYVAL img AS _OFFSET, BYVAL src AS _OFFSET, BYVAL n AS LONG, BYVAL c AS LONG)
END DECLARE

' the colors that stand for a picture best (CREATE PALETTE FROM IMAGE; DEV/pal-pick/unit.cpp)
DECLARE LIBRARY "../native/pal_pick"
    FUNCTION gj_pp_sample& (BYVAL img AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL down AS LONG, BYVAL rect AS LONG)
    FUNCTION gj_pp_pick& (BYVAL n AS LONG, BYVAL colors AS _OFFSET)
END DECLARE

' What PALETTE_LOADER_remap_image% maps onto: the palette in use (PALETTE_LOADER_remap_current)
' or the one picked in REMAP TO PALETTE's window with its color pairs (GUI/FX-REMAP).
DIM SHARED REMAP_N AS INTEGER                       ' its colors
DIM SHARED REMAP_C(0 TO 255) AS _UNSIGNED LONG
DIM SHARED REMAP_NAME(0 TO 255) AS STRING           ' ... names
DIM SHARED REMAP_PAIRS AS INTEGER                   ' pairs: this color goes to that one, no dither
DIM SHARED REMAP_FROM(0 TO 255) AS LONG             ' ... RRGGBB of the picture
DIM SHARED REMAP_TO(0 TO 255) AS INTEGER            ' ... REMAP_C()'s index

' ... and POSTERIZE before it (REMAP TO PALETTE's row; pairs look at the picture's own colors)
DIM SHARED REMAP_POST AS INTEGER                    ' levels a channel, 0 = off
DIM SHARED REMAP_POST_DITHER AS INTEGER             ' its own dither (DITHER_NONE = none)
DIM SHARED REMAP_POST_AMOUNT AS SINGLE              ' ... 0..1

' Palette info structure
TYPE PALETTE_INFO
    pname    AS STRING * 64
    filename AS STRING * 260 ' full path for user/--palette entries (in-memory only, never serialized)
    count    AS INTEGER
END TYPE

DIM SHARED PALETTE_LIST(0 TO 255) AS PALETTE_INFO
DIM SHARED PALETTE_LOADER_COUNT%
DIM SHARED PALETTE_LOADER_CURRENT_IDX%
DIM SHARED PALETTE_READ_NAME$            ' The "Name:" of the file PALETTE_LOADER_read% read last
DIM SHARED PALETTE_EMBEDDED_NAME$        ' Name of embedded palette (when not found in GPL files)
DIM SHARED PALETTE_EMBEDDED_ACTIVE%      ' TRUE when using embedded palette from DRW file

' Tracks which palette entries are from user sources (for filtering)
' 0=builtin ASSETS, 1=Lospec user download, 2=Created from image,
' 3=external file given on the command line (--palette)
DIM SHARED PALETTE_LIST_SOURCE(0 TO 255) AS INTEGER

' --- Palette color-chip preview cache (used by the palette dropdown menu) ---
' Colors are parsed lazily, one palette at a time, the first time a menu row is
' drawn — scanning every .GPL up front would stall startup on large Lospec sets.
CONST PALETTE_PREVIEW_MAX_CHIPS     = 64 ' Hard cap on chips cached/drawn per palette
CONST PALETTE_PREVIEW_CHIPS_PER_ROW = 32 ' Chips drawn per chip row (2 rows max)

' State per palette index: 0 = not parsed yet, 1 = parsed OK, -1 = parse failed
DIM SHARED PALETTE_PREVIEW_STATE(0 TO 255) AS INTEGER
' Number of chips actually cached (0 .. PALETTE_PREVIEW_MAX_CHIPS)
DIM SHARED PALETTE_PREVIEW_SHOWN(0 TO 255) AS INTEGER
' Total colors found in the file (may exceed PALETTE_PREVIEW_MAX_CHIPS)
DIM SHARED PALETTE_PREVIEW_TOTAL(0 TO 255) AS INTEGER
DIM SHARED PALETTE_PREVIEW_COLORS(0 TO 255, 0 TO PALETTE_PREVIEW_MAX_CHIPS - 1) AS _UNSIGNED LONG

' Per-frame budget so opening the menu never parses dozens of files in one frame
DIM SHARED PALETTE_PREVIEW_BUDGET%       ' Remaining parses allowed this frame
DIM SHARED PALETTE_PREVIEW_PENDING%      ' TRUE when rows were skipped and need another frame

' Declarations
