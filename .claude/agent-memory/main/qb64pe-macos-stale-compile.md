---
name: qb64pe-macos-stale-compile
description: "[macOS] a QB64-PE compile in the same second the last one ended gives back the PREVIOUS program (make 3.81 + temp/qbx.o)"
metadata:
  type: project
---

**[macOS]** (seen 2026-12-18, arm64, QB64-PE 4.8-dev; Linux make 4.4.1 is fine, Windows not checked)
Stock `/usr/bin/make` is 3.81 and compares whole seconds. QB64-PE since b35490541 (incremental
builds) keeps `internal/temp/qbx.o`; when the next program's C++ is written in the second that
object was made, make calls it up to date and links the **program before it**. No error, exit 0.
Measured: 17 of 60 back-to-back compiles of small programs wrong, 0 of 60 with a wait.

**Why:** DRAW keeps a code layer's binary by its source hash, so one wrong build stays wrong.

**How to apply:** `CLAY_job_compile` waits for the next second when `qbx*.o` is that new
(`$IF MAC`). A QA test or script that compiles twice in a row on the Mac: `sleep 1.1` first.
8 compiles showed nothing once - sample 30. Reported 2026-12-18: QB64-PE #848 (https://github.com/QB64-Phoenix-Edition/QB64pe/issues/848); when it is fixed the wait can go.
Related: [[mouse-late-drain-dropped-notches]]

Seen again 2026-12-29: `code-effects-shipped` compiled four effects at once on the Mac - STONE WALL was BRUSHED METAL (the same count of changed pixels gave it away). One at a time there now, 1.1 s apart.
