''
' DRAW - CORE/SEASONS.BI
' =============================================================================
' The holidays of seasonal music (Rick 2026-12-13): when each one is in season,
' its label and its emoji. Pure - dates in, answers out, no DRAW globals - so
' QA/unit/seasons-unit.bas tests it headless. The music, the AUDIO > SEASONS
' menu and the menu bar's emoji are CORE/SEASONS-MUSIC.
'
' A holiday is the name of a folder in the seasons music folder
' (ASSETS/MUSIC/SEASONS/<HOLIDAY>/<YEAR>/). These five have dates and emoji;
' any other folder plays too, from the menu, but is never "in season":
'   CHRISTMAS   1 - 31 December
'   EASTER      the two weeks before Easter Sunday, to Easter Monday
'   VALENTINES  1 - 14 February
'   JULY4TH     28 June - 5 July
'   HALLOWEEN   1 - 31 October
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SEAS_KNOWN = "CHRISTMAS EASTER VALENTINES JULY4TH HALLOWEEN" ' (their menu order)
