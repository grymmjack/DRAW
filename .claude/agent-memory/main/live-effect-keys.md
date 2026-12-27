---
name: live-effect-keys
description: How a live effect's settings get keys on the X-sheet (branch film-grain, 2026-12-27) and what to watch when touching it
metadata:
  type: project
---
Entry e of the effect stack is row `CLAY_MAX + e` of the code layers' lane arrays. The kept copy is the `~KEYS=` line in `LFX_VALS(e)`.
**Why:** undo, .draw, styles and copy all carry LFX_VALS already, so keys needed no new format.
**How to apply:** after changing the rows call `LFX_keys_store%`, after changing LFX_VALS call `LFX_changed` (it syncs). Rebuilding the values from a form: add `LFX_keys_line$(e)` or the keys are lost. Lane ids >= `CLAY_XL_BASE` are not the layer's own lanes: no modulator, no sub-lanes, not in the Animation panel. See [[mockup-before-building]].
