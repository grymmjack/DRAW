''
' DRAW - CORE/SYSRULES.BI
' =============================================================================
' SYSTEM RULES (PLANS/SYSTEM-RULES.md, branch system-rules, Rick 2026-12-13):
' a SYSTEMS preset's colour rules, so a ZX SPECTRUM picture keeps to what the
' Spectrum can show. Pure - palette indices and arrays in, answers out, no DRAW
' globals - so QA/unit/sysrules-unit.bas tests it headless. The document state,
' the [SYSTEM] chip and the enforcement at the stroke's commit are the glue
' (later steps of the plan's build order).
'
' A rule set comes from the preset's keys (SYSR_rules_key%):
'   CELL=8X8          the attribute cell, in canvas pixels
'   CELL_COLORS=2     colours a cell may hold of its own
'   CELL_PENS=0-7     palette entries a cell's own colours may be (a list:
'                     "0-7", "1-15", "0,2,4-6"); unset = all
'   BRIGHT=8          entries n and n+8 are one colour at two brightnesses: a
'                     cell's own colours share one; entry 8 (bright black) is
'                     black (ZX Spectrum)
'   SHARED=BG,AUX     screen-wide colours every cell may use on top of its own
'                     (their values belong to the document; the pure calls take
'                     them as a "free" mask)
'   COLORS=16         (a PALETTE system: CPC, Atari ST, Amiga, Game Boy) at
'                     most this many colours on screen at once
'   LEVELS=8          the hardware's levels a gun (ST 8 = 512 colours, Amiga 16
'                     = 4096): the palette's colours are at these levels;
'                     unset = the palette is fixed (CPC: its 27, Game Boy: 4)
'
' Cells are arrays of palette indices, -1 = transparent (no colour: it shows
' what is below). A "mask" is a 256-character string, "1" = in the set.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SYSR_KIND_NONE = 0
CONST SYSR_KIND_CELL = 1
CONST SYSR_KIND_PALETTE = 2 ' COLORS / LEVELS without CELL: the whole screen counts
CONST SYSR_LEGAL_CAND = 32 ' at most this many candidate colours for a cell (SYSR_cell_legal_fx: a photo's cell keeps its most used)

TYPE SYSR_RULES
    kind AS INTEGER
    cellW AS INTEGER
    cellH AS INTEGER
    own AS INTEGER ' colours a cell may hold of its own
    pens AS STRING * 256 ' "1" = may be a cell's own colour
    bright AS INTEGER ' 8 = the Spectrum's BRIGHT pairing, 0 = none
    sharedList AS STRING * 40 ' "BG,BORDER,AUX" - which screen-wide colours exist (SHARED is a keyword)
    colors AS INTEGER ' COLORS: colours on screen at once (0 = no cap)
    levels AS INTEGER ' LEVELS: the hardware's levels a gun (0 = a fixed palette)
END TYPE
