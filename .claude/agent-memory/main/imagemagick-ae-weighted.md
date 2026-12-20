---
name: imagemagick-ae-weighted
description: ImageMagick 7.1.2's compare -metric AE is a weighted sum, not a count of changed pixels - use the harness's qa_px_diff for QA thresholds
metadata:
  type: reference
---

[Linux + macOS, ImageMagick 7.1.2-36/37, observed 2026-12-17] `magick compare -metric AE a b null:`
no longer counts differing pixels: it sums each pixel's distance. 10 pixels changed black -> 50% grey
report `5.01961`; black -> white report `10`. `-fuzz 2%` does not change that. A faint DRAW stroke of
1404 changed pixels (max channel diff 34/255) reported 40.9, so mypaint-settings' `D1 > 40` failed on
the Mac.

- AE == 0 still means identical, so equality checks are fine.
- Any threshold on a pixel count goes through qa-harness `qa_px_diff A B [FUZZ%]` (core/assert.sh,
  harness 53ab858): difference composite -> max channel -> threshold -> count; 99999 when sizes differ;
  alpha ignored (screen snaps). `assert_regions_differ/_same` use it at 2%.

Related: [[qa-harness-toolkit]]
