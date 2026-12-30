$INCLUDEONCE
' =============================================================================
' TOOLS/WALK-MARKS.BI - formatting in a walkthrough's bubbles (WLM_): marks as in Markdown, in the words.
'   `Ctrl+N` keys   **bold**   *light*   __underlined__   ==marked==   ~~struck~~   [words]{red}   [words]{#FF8800}
' One without its partner is an ordinary letter (a bubble that says "The * key"), so is one after a \.
' How each of them looks is part of the bubble's look (TOOLS/WALK-LOOK.BI). Unit: QA/unit/walk-edit-unit.bas.
' =============================================================================
CONST WLM_KEY = 1, WLM_BOLD = 2, WLM_LIGHT = 4, WLM_UNDER = 8, WLM_MARKED = 16, WLM_STRUCK = 32
CONST WLM_TURN = 64 ' (keys side by side: every second one has it, so they stay two)
CONST WLM_COLORS = "red|gold|green|blue|pink|gray|white"
DIM SHARED WLM_OWN(8 TO 200) AS _UNSIGNED LONG, WLM_OWN_N AS INTEGER ' colors given as #RRGGBB: 8 is the first
