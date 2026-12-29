---
name: qa-new-vga-is-stretched
description: "QA tests that start with --new vga see a canvas whose pixels are 1.2 times taller than wide: turns and squares must be worked out in canvas pixels"
metadata:
  type: feedback
---
`--new vga` (320 x 200) turns TRUE PIXEL SHAPE on (the preset, since 2026-12-28), so on the screen a canvas
pixel is taller than wide. A test that turned a handle a quarter turn *on the screen* got 75 degrees, on
every OS (2026-12-29: vector-origin, vector-arrow), and looked "flaky" because earlier runs were before it.
**Why:** a failure that began on one machine only looked like lost mouse input; the screenshot showed it.
**How to apply:** take the size of 100 canvas pixels each way (`vn_at` / `at`) and scale the drag by it;
look at the failure's screenshot before suspecting the harness.
