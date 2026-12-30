''
' DRAW - TOOLS/RETRO-FMT.BI
' =============================================================================
' The machine formats (RFMT_), PLANS/EXPORT-DIALOG.md: pictures as old computers and consoles load them (83
' formats, 45 machines). native/retro_fmt.h converts, writes and reads them; this names them, gives them the
' document's picture and opens their files. File > EXPORT (GUI/EXPORT-DIALOG) and --export use it:
'   --export NAME.koa (.hgr .dhgr .lgr .shr .mac .art .dd .spr ...), --export-set FORMAT=C64-KOALA when
'   an extension is several formats' or none's (.prg .d64 .dsk), and a format's options:
'   MATCH=OKLAB|RGB DITHER=NONE|BAYER2|BAYER4|BAYER8|FS|ATKINSON DITHER_STRENGTH=0..100 SIZE=CROP|FIT SHRINK=0|1 (a bigger one made to fit) SHAPE=0|1 (stretched for the machine's pixels)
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
    FUNCTION rfm_more& () ' files that belong beside it (a palette, a map)
    FUNCTION rfm_more_ext$ (BYVAL i AS LONG)
    FUNCTION rfm_more_size# (BYVAL i AS LONG)
    SUB rfm_more_data (BYVAL i AS LONG, p AS STRING)
    SUB rfm_beside (stem AS STRING) ' where the file to be decoded is, without its extension
    FUNCTION rfm_knows& (ext AS STRING)
    SUB rfm_clash_box (BYVAL i AS LONG, x AS LONG, y AS LONG, w AS LONG, h AS LONG)
    FUNCTION rfm_decode& (b AS STRING, BYVAL n AS LONG, ext AS STRING)
    FUNCTION rfm_decoded$ ()
    FUNCTION rfm_decoded_bg& () ' the file's background (C=64 multicolor, VIC-20), -1 = none
END DECLARE

' The machine formats a file dialog lists. RFMT_FILTER_MAYBE: endings other programs use too - listed all the same (a
' folder with only a .prg looked empty, 2026-12-28); one that is no picture of theirs keeps its icon.
CONST RFMT_FILTER = "|*.hgr|*.dhgr|*.a2fc|*.lgr|*.dlgr|*.shr|*.3200|*.mac|*.pntg|*.macp|*.koa|*.kla|*.gg|*.ocp|*.ami|*.art|*.dd|*.hbm|*.hpi|*.pi1|*.pi2|*.pi3|*.pi4|*.pi7|*.pc1|*.pc2|*.pc3|*.neo|*.mic|*.gr8|*.scr|*.ss4|*.sc2|*.bb0|*.bb1|*.bb2|*.ff9|*.hir|*.vdt|*.bmx|*.mag|*.p8|*.tic|*.2bpp|*.4bpp|*.chr|*.agp|*.p56"
CONST RFMT_FILTER_MAYBE = "|*.pic|*.prg|*.tap|*.p|*.pc|*.map|*.cmd|*.xex|*.a26|*.rom|*.col|*.gb|*.nes|*.sfc|*.sms|*.gen"
CONST RFMT_FILTER_ROW = "|Old Machines" + RFMT_FILTER + RFMT_FILTER_MAYBE

DIM SHARED RFMT_INFO AS STRING, RFMT_ERR AS STRING
DIM SHARED RFMT_OVER AS INTEGER ' TRUE: a file beside the new one may be written over
DIM SHARED RFMT_BYTES AS LONG, RFMT_CLASHES AS LONG ' the last conversion's
