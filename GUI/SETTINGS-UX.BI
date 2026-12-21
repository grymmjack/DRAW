$INCLUDEONCE
' =============================================================================
' SETTINGS-UX.BI - a Settings tab drawn from markup (the DRAW GUI SDK's first
' DRAW port, M7): ASSETS/UI/settings-<page>.html, each input named for the
' DRAW.cfg key it edits. GUI/SETTINGS-UX.BM binds the names to the Settings
' copy of the config (SETTINGS_CFG); OK / CANCEL / Enter / Esc work as on every
' tab. A page that does not load leaves the tab to its BASIC renderer.
' =============================================================================

TYPE SETUX_OBJ
    frm    AS LONG    ' the form (0 = none)
    page   AS STRING  ' its page: settings-<page>.html
    ready  AS STRING  ' the page laid out until it stopped changing (SETUX_page%: shown only then)
    failed AS STRING  ' a page that did not load this time Settings is open (not tried again)
    tab    AS INTEGER ' the Settings tab it draws
    names  AS STRING  ' its inputs the config binds, a line feed after each
    sig    AS STRING  ' those keys' values when last pulled / pushed (another change pulls them again)
    last   AS STRING  ' the form's values then, CHR$(0) after each (a push sends only what the user changed since)
    h      AS INTEGER ' its height as laid out (the tab's content height)
    moveT  AS DOUBLE  ' the last mouse move over it (frames for a tooltip's wait)
    omx    AS INTEGER
    omy    AS INTEGER
    ob     AS INTEGER ' the buttons UX_mouse had last (a press's edge: off the form it blurs a field)
    addPlace AS STRING ' BROWSER's ADD FOLDER field (PLACE_ADD): its ADD button adds it to the places
END TYPE
DIM SHARED SETUX AS SETUX_OBJ
CONST SETUX_ED_ROWS = 8 ' TEXTMODE's editor rows on its page (ED1 .. ED8: an editor past them shows on the BASIC tab only)
