---
name: qa-heat-gentle-runs
description: "[Linux] The dev laptop hit 193F (89C) on all cores from a full-suite QA run at -j 8; run QA in small pinned batches while the user is at the machine"
metadata:
  type: feedback
---

[Linux] 2026-12-23: `DEV/qa/cov-refresh.sh -j 8` (910 tests) put every core at 98% and 193 F (89 C), load 55, while Rick was using DRAW; Rick asked "what are you doing? :)". The machine had restarted by itself the day before while gaming.

**Why:** 8 workers, plus ImageMagick's own threads, fill all 16 cores; `nice` keeps the desktop usable but does not lower the heat.
**How to apply:** no full-suite or coverage-map run without asking first. In task loops keep the checklist's limit (at most 5 test files a run). `MAGICK_THREAD_LIMIT=1 nice -n 19 taskset -c 12-15 ./draw-qa.sh -j 2 ...` stays at 62-74 C and is about as reliable. Check with `sensors | grep Tctl`.
