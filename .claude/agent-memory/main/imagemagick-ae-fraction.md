---
name: imagemagick-ae-fraction
description: [Linux] ImageMagick 7.1.2-38's compare -metric AE prints a fraction for a few differing px (0.665 for one), so cut -d. or an integer test reads it as 0
metadata:
  type: reference
---
[Linux, ImageMagick 7.1.2-38 Q16-HDRI, 2026-12-27] `magick compare -metric AE a.png b.png null:` gave `0.665359 (4.1585e-05)` for exactly one differing pixel. A test that cut it at the dot said "nothing drawn" (and could as well hide a 1 px leak).
**How to apply:** comparing the text with `"0"` is safe; for a count use `ae()` in `QA/tests/marquee-keeps-paint-in.sh` (difference, max of the channels, threshold, mean * w * h; alpha flattened onto magenta first).
