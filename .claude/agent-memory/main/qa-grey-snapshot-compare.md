---
name: qa-grey-snapshot-compare
description: QA pixel compare said "identical" for a grey vs a colored picture (magick compares in grey when the first PNG is grey only); fixed 2026-12-26 in qa-harness
metadata:
  type: reference
---

[macOS, any OS with grey-only PNGs] The harness's `qa_px_diff` gave 0 for 112,112,112 against 112,4,81: the macOS
capture writes a snapshot of greys only as a *Grayscale* PNG, and with that one first `magick a b -compose difference`
works in grey (the red channel). Fixed in qa-harness `core/assert.sh` (`-colorspace sRGB -type TrueColor` before the
composite). Mac runs before 2026-12-26 22:00 can have false "regions are identical" failures and false "same" passes.

**How to apply:** any own `magick` comparison in a test needs the same two options. Seen beside it: [macOS] deleted files
go to the user's real Trash whatever `HOME` says; the window's bottom right rounded corner takes a press as a resize
(the thin INSPECTOR button / REC there are partly under it).

Same evening, a real bug behind a "flaky" test: [[qa-flaky-is-often-real]].
