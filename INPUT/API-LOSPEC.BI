''
' DRAW - INPUT/API-LOSPEC.BI
' =============================================================================
' UDT and declarations for the Lospec palette download dialog.
'
' LOAD FROM LOSPEC (Palette menu, action 1514; the Swatches panel): a UX window that
' searches the Lospec palette list and downloads the ticked palettes, or the clicked
' one, as .GPL files into the user's PALETTES folder.  A downloads.json index is kept in that folder.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Maximum number of search results to keep in memory
CONST LOSPEC_MAX_RESULTS = 64

' A single palette entry returned by the Lospec API
TYPE LOSPEC_PALETTE_INFO
    palName   AS STRING * 64   ' Display name
    palSlug   AS STRING * 64   ' URL slug (used to download .GPL)
    numColors AS INTEGER       ' Color count
    author    AS STRING * 64   ' Author display name (from API "author.name")
    colors    AS STRING * 2048 ' Comma-delimited hex color values, no # prefix (up to 256)
END TYPE

DIM SHARED LOSPEC_RESULTS(0 TO LOSPEC_MAX_RESULTS - 1) AS LOSPEC_PALETTE_INFO
DIM SHARED LOSPEC_RESULT_COUNT%
