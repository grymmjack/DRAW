---
name: feedback-few-jobs-on-ricks-machine
description: At most 2 QA workers at once on Rick's own machine, at low priority; never -j 8 there
metadata:
  type: feedback
---

On Rick's own machine run at most **2 test workers at once** (`-j 2`), with `nice -n 15`, and no build, film or live session beside them.

**Why:** Rick, 2026-12-30: "well don't run so many at once? i'm doing other things too ya know :)". A full suite with `-j 8` had the load above 40 on 16 cores [Linux], and 53 tests failed in it, mostly with lost clicks.

**How to apply:** also for a full suite, even though it takes longer. Overrides the `-j 8` example in CLAUDE.md. For more speed ask Rick first (when they are away, or the farm).
