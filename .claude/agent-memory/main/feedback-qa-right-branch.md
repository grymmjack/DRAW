---
name: feedback-qa-right-branch
description: Before any full or farm QA run, check that it tests the right branch and commit; farm-check.sh refuses otherwise
metadata:
  type: feedback
---

Before a full run (and any farm run), check that the branch AND commit are the ones meant, and say them in the message that announces the run.

**Why:** Rick, 2026-12-28: "make sure you TEST THE RIGHT BRANCH you have missed this a few times, before a full run". Runs of an older branch cost 11-12 h each and their failures were already fixed elsewhere. The same day DAW had only ever run `sharp-zoom`, so nobody saw that main no longer compiled on Windows (`FAR` in `native/ansi_play.h`).

**How to apply:** `DEV/farm-check.sh qa` prints the commit and stops unless REF is this checkout's HEAD, pushed, with all of origin/main in it and nothing uncommitted. `QA_OTHER_REF=1` only when another one is really meant. A local full run: `git status -sb` and the binary's `--version` first. After starting a farm run, look that it is running before saying so (`farm-check.sh status`: state, sha). Before a merge into main: one build on Windows (`farm-check.sh build daw`). See [[qa-farm-machine-traps]], [[feedback-overnight-qa-resources]].
