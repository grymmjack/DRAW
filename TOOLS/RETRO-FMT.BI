''
' DRAW - TOOLS/RETRO-FMT.BI
' =============================================================================
' The machine formats (RFMT_), PLANS/EXPORT-DIALOG.md: pictures as the Apple ][, IIGS, Macintosh and
' C=64 load them. native/retro_fmt.h converts, writes and reads them; this names them, gives them the
' document's picture and opens their files. File > EXPORT (GUI/EXPORT-DIALOG) and --export use it:
'   --export NAME.koa (.hgr .dhgr .lgr .shr .mac .art .dd .spr ...), --export-set FORMAT=C64-KOALA when
'   an extension is several formats' or none's (.prg .d64 .dsk), and a format's options:
'   MATCH=OKLAB|RGB DITHER=NONE|BAYER2|BAYER4|BAYER8|FS|ATKINSON DITHER_STRENGTH=0..100 SIZE=CROP|FIT SHRINK=0|1 (a bigger one made to fit)
'   PAD_COLOR=RRGGBB CLASH=FIX|STOP SOURCE=DOCUMENT|LAYER|SELECTION INTO=FILE|DISK BG= BORDER= ...
' QA: retro-formats.sh; DEV/retro/unit.cpp.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/retro_fmt"
    FUNCTION rfm_count& ()
    FUNCTION rfm_info$ (BYVAL i AS LONG, k AS STRING)
    FUNCTION rfm_convert& (BYVAL px AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, id AS STRING, o AS STRING)
    FUNCTION rfm_w& ()
    FUNCTION rfm_h& ()
    SUB rfm_preview (BYVAL px AS _OFFSET)
    FUNCTION rfm_size# ()
    SUB rfm_data (p AS STRING)
    FUNCTION rfm_clashes& ()
    FUNCTION rfm_lost& ()
    FUNCTION rfm_said$ ()
    FUNCTION rfm_error$ ()
    SUB rfm_clash_box (BYVAL i AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    FUNCTION rfm_decode& (b AS STRING, BYVAL n AS LONG, ext AS STRING)
    FUNCTION rfm_decoded$ ()
END DECLARE

' The machine formats a file dialog lists; .prg and .pic are often something else, so only under their own row.
CONST RFMT_FILTER = "|*.hgr|*.dhgr|*.a2fc|*.lgr|*.dlgr|*.shr|*.3200|*.mac|*.pntg|*.macp|*.koa|*.kla|*.gg|*.ocp|*.ami|*.art|*.dd|*.hbm|*.hpi"
CONST RFMT_FILTER_ROW = "|Apple + C=64" + RFMT_FILTER + "|*.pic|*.prg"

DIM SHARED RFMT_INFO AS STRING, RFMT_ERR AS STRING
DIM SHARED RFMT_BYTES AS LONG, RFMT_CLASHES AS LONG ' the last conversion's
