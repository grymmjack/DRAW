---
name: balldrop-code-layer
description: BALLDROP (New Year's ball drop) code layer - where its parts and checks are, and the two DRAW bugs it uncovered
metadata:
  type: project
---

`SAMPLES/CODE-LAYERS/BALLDROP.draw.bas` + `BALLDROP.md` (branch `ball-drop-2027`, 2026-12-29): Rick's showcase of code
layers, the UX form and X-sheet keys for the QB64PE community; Rick makes a video tutorial from it.

- Generated: control tables of BALLDROP.md (`DEV/code-layers/balldrop-doc.py`), presets (`preset-spec/BALLDROP.txt`),
  `BALLDROP-DEMO.draw/.ogg` (`DEV/code-layers/balldrop-demo.sh`, rebuild after a change to the program). Test `balldrop-sample.sh`.
- `CLAY_VAR_MAX` was 128, ~45 of them DRAW's own: a form with more values silently lost the last ones. Now 255 (Rick) + a log line.
- `DRAW-LAYER-FORM.BM` (a form outside DRAW) must ask `UX_changed$` after polling: an on-click statement sends no CHANGE event.
- `sync-manual.py` rewrote manual ch. 23 / 24 with OLDER text (hand edits in docs/MANUAL are newer than the samples' README):
  add rows by hand until Rick decides which one leads.
- [Linux] Sound tests: Rick hears them. Run with `PULSE_SINK` set to a null sink.
