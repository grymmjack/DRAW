''
' DRAW - TOOLS/QB-FORM.BI
' =============================================================================
' QUICKBASIC HERITAGE, stage 5 (PLANS/QB-ARCHIVE.md): Visual Basic for MS-DOS
' forms saved as text (.FRM: "Version 1.00", BEGIN Form ... END) drawn as a text
' screen - the form's frame and caption, labels, buttons, text boxes, frames,
' check boxes, option buttons, lists, combo boxes, scroll bars, picture boxes.
' Pure - text in, a text page (character + attribute pairs, 80 a row) out -, so
' QA/unit/qb-gfx-unit.bas tests it headless. TOOLS/QB-GFX-IO opens it as a
' TEXTMODE layer.
'
' Drawn the way VB for DOS shows them as far as known - no VBDOS was at hand to
' compare: a button of one row is < CAPTION >, of three a box; a frame is a box
' with its caption in the top line; the access key (&) is bright white.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST QBF_MAX = 512 ' controls in a form

DIM SHARED QBF_ERR AS STRING  ' why the last QBF_page$ gave nothing
DIM SHARED QBF_ROWS AS INTEGER ' rows of the page QBF_page$ gave (25 or the form's bottom)
DIM SHARED QBF_N AS INTEGER   ' controls read, the form included
DIM SHARED QBF_KIND(1 TO QBF_MAX) AS STRING, QBF_NAME(1 TO QBF_MAX) AS STRING, QBF_PROPS(1 TO QBF_MAX) AS STRING
DIM SHARED QBF_UP(1 TO QBF_MAX) AS INTEGER ' the control a control is in (0 = the form itself)
