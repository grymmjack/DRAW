---
name: picker-r-swallows-shift-r
description: While the Picker is active R and Shift+R both mean "sample the reference image", so Shift+R does not switch to the filled rect - Rick chose to keep it (2026-12-09)
metadata:
  type: project
---
While the Picker is active (the `I` tool, or the Alt picker), holding R while clicking
samples the reference image: left click = FG, right click = BG
(`PICKER_resolve_sample_color~&`, TOOLS/PICKER.BM, which checks `_KEYDOWN(82) OR _KEYDOWN(114)`).
So the R and Shift+R tool bindings exclude `CTX_PICKER_ACTIVE` (INPUT/INPUT.BM), and
Shift+R does NOT switch to the filled rectangle while the Picker is active.

**Why:** Rick (2026-12-09) never hit the edge case; his flow is Alt held, then r (no Shift),
then a left or right click. He chose to keep it as it is.

**How to apply:** don't "fix" Shift+R under the Picker. QA tests that pick a colour must
leave the Picker with another tool key (e.g. `b`) before pressing R / Shift+R (see
soft-fg-paint.sh). [[qb64-blend-onto-transparent-greys]]
