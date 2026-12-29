# Text Tool Bug Workflow

When fixing text tool bugs, use the `fix-text-tool-bug` skill (`.claude/skills/fix-text-tool-bug/SKILL.md`).
Read that file first and execute its steps in order.

## Fonts and keys

`T` = the Text bar's font, `Shift+T` `TEXT_use_tiny5`, `Ctrl+T` and the Text button's middle-click `TEXT_use_own` (`GUI/TEXT-BAR.BM`). The user's own font files are in `DRAW_OWN_FONTS.txt` (data folder, the last one used at the end) and join the list in `FONT_LIST_load_own`: a document knows a font by its name only. Dump `TBFONT`, `TBBTN` (the bar's buttons). Test `text-font-keys.sh`.
