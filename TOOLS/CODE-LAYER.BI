$INCLUDEONCE
' =============================================================================
' TOOLS/CODE-LAYER.BI - code layers, the PURE part (CODEL_): no DRAW globals.
'
' A code layer's pixels come from a QB64-PE program (a .DRAW.BAS file) that DRAW
' compiles and runs; the program writes a PNG that becomes the layer
' (PLANS/CODE-LAYER.md). This module only reads and rewrites source text:
'   - the .DRAW.BAS name rule
'   - the magic comment directives ('$DRAW:LAYER / EFFECT / SIZE / REFRESH / EMBED /
'     OVERRIDES), one-line comments starting in column 1
'   - validation (the LAYER directive, an OUTPUT$ assignment) and ADD TO SOURCE
'   - the source hash (the compiled binary's cache key) and the compiler log's
'     first error
'   - the embed decision from the rules
' Unit test: QA/unit/code-layer-unit.bas. DRAW's side is TOOLS/CODE-LAYER-RUN.
' =============================================================================

' '$DRAW:REFRESH - a mask (ANY of): 0 = MANUAL
CONST CODEL_RF_AUTO  = 1 ' when the file is modified
CONST CODEL_RF_EVERY = 2 ' every n seconds

' '$DRAW:EMBED - a mask (ANY of)
CONST CODEL_EM_MANUAL  = 1 ' only when the layer's EMBED SOURCE is ticked
CONST CODEL_EM_AUTO    = 2 ' always (but see SIZE)
CONST CODEL_EM_SIZE    = 4 ' AUTO only below embedKB
CONST CODEL_EM_NETWORK = 8 ' always when the source lives on a network file system

' '$DRAW:OVERRIDES - may the layer's own menu (EMBED SOURCE) override the file
CONST CODEL_OVR_ALLOW = 0 ' default
CONST CODEL_OVR_DENY  = 1

' Validation problems (a mask)
CONST CODEL_BAD_NAME   = 1 ' not *.draw.bas
CONST CODEL_BAD_LAYER  = 2 ' no '$DRAW:LAYER
CONST CODEL_BAD_OUTPUT = 4 ' no OUTPUT$ assignment (nor DRAW_OUTPUT)
CONST CODEL_BAD_EFFECT = 8 ' no '$DRAW:EFFECT (CODEL_fx_problems%)

TYPE CODEL_DIRECTIVES
    isLayer     AS INTEGER ' '$DRAW:LAYER seen
    isEffect    AS INTEGER ' '$DRAW:EFFECT seen (an effect: it reads INPUT, writes OUTPUT - GUI/CODE-EFFECT)
    hasOutput   AS INTEGER ' OUTPUT$ = ... (or DRAW_OUTPUT used) in code
    overrides   AS INTEGER ' CODEL_OVR_*
    refreshSet  AS INTEGER ' TRUE = '$DRAW:REFRESH given (else inherit Settings)
    refresh     AS INTEGER ' CODEL_RF_* mask (0 = MANUAL)
    refreshSecs AS LONG    ' EVERY n
    embedSet    AS INTEGER ' TRUE = '$DRAW:EMBED given
    embed       AS INTEGER ' CODEL_EM_* mask
    embedKB     AS LONG    ' SIZE < n KB
    sizeW       AS LONG    ' '$DRAW:SIZE W H (0 = not given)
    sizeH       AS LONG
END TYPE
