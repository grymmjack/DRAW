---
name: feedback-dialogs-look-like-settings
description: Rick wants every DRAW dialog drawn like Settings (headers, joined toggles, plain buttons, readable grey text) and every box's text exactly centred - same empty rows above as below, same columns left as right
metadata:
  type: feedback
---

A new dialog is drawn the way Settings is (`GUI/SETTINGS-WIDGETS.BM`), not in its own style:
section headers = the title plus a line to the right through the letters' middle (no underlines,
no divider lines between sections), choices = joined toggle groups (`DIALOG_toggle_*`), buttons =
the plain role (`DLG_BTN_PLAIN` - no red CANCEL / green EXPORT), Settings checkboxes, 22 px rows
with 18 px boxes, Settings' bottom bar. Labels and hints in `DIALOG_label_fg`; greyed text in
`DIALOG_button_disabled_fg`. Never `DIALOG_field_hint_fg` for text people must read - Rick: "too low
contrast", "why are you using dark purple like this?".

Text inside any box is centred by its ink, symmetric: "if there is 2px padding on the top it should
have 2px padding on the bottom, same for left and right ... it can be unique in different control
types but it must be symmetrically consistent." Use `DIALOG_ink_y%` / `DIALOG_ink_x%` /
`DIALOG_ink_left%` (GUI/DIALOG.BM; `.claude/instructions/draw-ui.md` *Text in a box*), never
`y + (h - fontH) \ 2` or a hard-coded `+3`. Check with a pixel measurement of a screenshot, not by eye.

**Why:** Rick rejected the first Export Layers dialog (2026-12-06, 7 numbered points) for looking
unlike the dialogs DRAW already has, purple everywhere, and text touching the top of its boxes.

**How to apply:** before drawing a new dialog, open Settings in a QA screenshot and copy its parts;
reuse `SW_*` / `EXPL_group%`-style helpers; measure padding in the screenshot (rows above = below).

Related: [[feedback_never_leave_unused_variables]].
