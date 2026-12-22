''
' DRAW - TOOLS/DRAW-STR-RUN.BI
' =============================================================================
' DRAW STRING layers, DRAW's side (DSTRX_; PLANS/DRAW-STRING.md): a code layer of the
' kind CLAY_KIND_DRAW drawn in DRAW's own process by QB64-PE's DRAW. The string and
' its inputs are its LAYER PROPERTIES form's values (form DRAWSTRING, made here);
' TOOLS/DRAW-STR (pure) checks the string and makes what DRAW gets.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST DSTRX_ACT_NEW = 2951 ' Layer > NEW DRAW STRING LAYER
CONST DSTRX_ACT_COPY = 2954 ' Layer > COPY DRAW STRING AS QB64 (checked free 2026-12-22)
CONST DSTRX_REV_OFF = 0, DSTRX_REV_EVEN = 1, DSTRX_REV_PER = 2 ' REVEAL (a DRAW STRING over the frames, DSTRX_reveal%)
DIM SHARED DSTRX_SHEET_SIG AS STRING ' the frames' count + cell size last seen (CLAY_tick: a change draws the per-frame layers again)
CONST DSTRX_ACT_SVG = 2958 ' Layer > NEW DRAW STRING FROM SVG: an .svg's shapes as moves (DSTR_svg$)
CONST DSTRX_SVG_TOL = 0.5 ' how far (pixels) a flattened curve may be from the true one
CONST DSTRX_ACT_LINK = 2961 ' Layer > LINK DRAW STRING TO A FILE...: its string from a .bas / .txt, read again when the file changes
CONST DSTRX_LINK_POLL = 0.5 ' seconds between looks at the linked files' stamps
' The link each DRAW STRING layer's string was last read by (its LINK + CHR$(0) + LINK_DRAW; "" = none):
' a new link (LAYER PROPERTIES > SOURCE) is read at once, the same one when its file changes (CLAY(k).stamp)
DIM SHARED DSTRX_LINK_KEY(1 TO CLAY_MAX) AS STRING
CONST DSTRX_ACT_TEXTMODE = 2960 ' Layer > DRAW STRING INTO TEXTMODE: the picture as half-blocks on the TEXTMODE layer below
CONST DSTRX_ACT_TRACE = 2957 ' Layer > CONVERT TO DRAW STRING: a pixel layer traced (DSTR_trace$)
CONST DSTRX_ACT_IMPORT = 2956 ' File > QUICKBASIC > IMPORT DRAW STRINGS FROM A PROGRAM (checked free 2026-12-22)
CONST DSTRX_IMP_ONE = -1, DSTRX_IMP_EACH = -2 ' DSTRX_import%'s which: all as one layer / each its own (n > 0: only DRAW n)
CONST DSTRX_ACT_EXPORT = 2955 ' File > QUICKBASIC > EXPORT DRAW STRINGS AS A PROGRAM (checked free 2026-12-22)
CONST DSTRX_FORM = "DRAWSTRING"
CONST DSTRX_STAR = "TA72 R40 TA288 R40 TA144 R40 TA0 R40 TA216 R40" ' a new layer's string: an upright star (one point at the top), from its bottom-left point

' The variables the string's VARPTR$ marks point at (TOOLS/DRAW-STR's slots): VARPTR$
' takes a plain variable, so one of each
DIM SHARED DSTRX_N1 AS DOUBLE, DSTRX_N2 AS DOUBLE, DSTRX_N3 AS DOUBLE, DSTRX_N4 AS DOUBLE, DSTRX_N5 AS DOUBLE, DSTRX_N6 AS DOUBLE, DSTRX_N7 AS DOUBLE, DSTRX_N8 AS DOUBLE, DSTRX_N9 AS DOUBLE, DSTRX_N10 AS DOUBLE, DSTRX_N11 AS DOUBLE, DSTRX_N12 AS DOUBLE, DSTRX_N13 AS DOUBLE, DSTRX_N14 AS DOUBLE, DSTRX_N15 AS DOUBLE, DSTRX_N16 AS DOUBLE, DSTRX_N17 AS DOUBLE, DSTRX_N18 AS DOUBLE, DSTRX_N19 AS DOUBLE, DSTRX_N20 AS DOUBLE, DSTRX_N21 AS DOUBLE, DSTRX_N22 AS DOUBLE, DSTRX_N23 AS DOUBLE, DSTRX_N24 AS DOUBLE
DIM SHARED DSTRX_S1 AS STRING, DSTRX_S2 AS STRING, DSTRX_S3 AS STRING, DSTRX_S4 AS STRING, DSTRX_S5 AS STRING, DSTRX_S6 AS STRING, DSTRX_S7 AS STRING, DSTRX_S8 AS STRING

DIM SHARED DSTRX_CLI_SRC AS STRING ' --draw-string: each a layer (CHR$(0) after each)
DIM SHARED DSTRX_CLI_SET AS STRING ' --draw-string-set KEY=VALUE: their values (LF after each)
' The Move tool dragging a DRAW STRING layer (DSTRX_move_hold / DSTRX_move_end)
DIM SHARED DSTRX_MV_ON AS INTEGER, DSTRX_MV_ID AS LONG, DSTRX_MV_MX AS LONG, DSTRX_MV_MY AS LONG
DIM SHARED DSTRX_MV_X0 AS DOUBLE, DSTRX_MV_Y0 AS DOUBLE, DSTRX_MV_BEFORE AS STRING
' The step-through (GUI/DRAW-STR-PANEL): layer DSTRX_STEP_ID (historyId, 0 = none) draws its
' first DSTRX_STEP_H steps solid over the whole drawing ghosted; DSTRX_render leaves the pen
' there (the turtle) and the step count.
CONST DSTRX_GHOST = 56 ' alpha of what is not drawn yet
DIM SHARED DSTRX_STEP_ID AS LONG, DSTRX_STEP_H AS LONG, DSTRX_STEP_N AS LONG
DIM SHARED DSTRX_STEP_PAUSED AS LONG ' a command runs: the stepped layer (its historyId) drawn whole meanwhile (DSTRX_step_pause)
DIM SHARED DSTRX_STEP_OX AS LONG, DSTRX_STEP_OY AS LONG ' where the stepped layer's steps sit on the canvas (a layer drawn frame by frame: the current frame's cell; else 0, 0)
DIM SHARED DSTRX_PEN_X AS SINGLE, DSTRX_PEN_Y AS SINGLE ' canvas px (POINT(2) / (3) after those steps)
DIM SHARED DSTRX_PEN_TA AS DOUBLE, DSTRX_PEN_S AS DOUBLE, DSTRX_PEN_C AS DOUBLE ' angle, scale, colour (as drawn)
DIM SHARED DSTRX_EXP_INFO AS STRING, DSTRX_EXP_ERR AS STRING ' the last EXPORT DRAW STRINGS: what it wrote / why not
DIM SHARED DSTRX_CLI_TM AS INTEGER ' --draw-string-textmode: the last --draw-string layer into the TEXTMODE layer under it
DIM SHARED DSTRX_CLI_TRACE AS INTEGER ' --draw-string-trace: the current layer traced, after the document loads
DIM SHARED DSTRX_CLI_SVG AS STRING ' --draw-string-svg FILE (repeatable): each + CHR$(0)
DIM SHARED DSTRX_CLI_IMP AS STRING ' --draw-string-import FILE / --draw-string-import-one FILE: "E"|"1" + the path + CHR$(0) each
DIM SHARED DSTRX_LAST_COPY AS STRING ' what COPY AS QB64 put on the clipboard last (the QA dump's DSQB)
DIM SHARED DSTRX_PAL_SEEN AS STRING ' the palette PALETTE-mode layers last drew with (CLAY_schedule)
