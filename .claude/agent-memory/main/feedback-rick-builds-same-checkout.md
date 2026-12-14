---
name: feedback-rick-builds-same-checkout
description: Rick runs make in the same DRAW checkout while Claude works - code left in the tree must always compile
metadata:
  type: feedback
---

Rick builds and runs DRAW from the same checkout (`~/git/DRAW`) while a long Claude run is going.
On 2026-12-06 [Linux] his `make` at 21:43 failed on Claude's half-written TEXTMODE export code
(`base` is a reserved word, see [[qb64pe-reserved-words]]). make deletes DRAW.run when a build
fails, so his `./DRAW.run` disappeared as well.

**Why:** a broken tree costs Rick his working binary right when he wants to try something.

**How to apply:** don't leave code in the tree that doesn't compile for long. Write a new routine
and build it in the same step. Check new identifiers against the reserved-word list before
writing them. If DRAW.run goes missing or Rick's instance disappears, read `.claude/last-build.log`
first. Then fix the build and rebuild straight away, and tell him what happened.

Before starting any compile, check for a running one (`pgrep -fa "qb64pe -w"`) and do not
launch if there is one - check in a separate step, not in the same command as the launch.
On 2026-12-13 [Linux] Claude's pgrep printed Rick's running `make` but its compile went off in
the same command anyway (stopped by PID 9 s later). When his make is running after your edit,
wait for it and test with a copy of his DRAW.run (`grep -a` the binary for a new string to
confirm it has the edit) instead of compiling again.

Finding his pictures: "replace X with my image" can mean a layer in
`~/Dropbox/DRAW-MOCKUP/DRAW Systems Icons.draw` rather than a PNG on disk. Export its layers
offscreen to get it (isolated XDG dirs, Xvfb, `./DRAW.run file.draw --export-layers DIR`). The
output is byte-identical to the icons he committed himself.
