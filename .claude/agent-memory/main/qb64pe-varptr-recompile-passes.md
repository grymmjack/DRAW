---
name: qb64pe-varptr-recompile-passes
description: Each statement that first needs a variable in conventional memory (VARPTR$, SADD) makes QB64-PE re-translate the whole program - put all VARPTR$ in one statement
metadata:
  type: project
---

[Linux, QB64-PE v4.8.1; the translator, so OS-agnostic] `VARPTR$(v)` / `SADD(v)` on a variable not yet in conventional memory sets `cmemlist` + `recompile = 1`, and the translator starts over (`GOTO recompile`) - once per *statement* that does it, not once per program. 32 separate `VARPTR$` statements (one per CASE) made DRAW's `make` sit at "90%" for ~an hour (each DRAW pass ~50-100 s; the progress bar just restarts at 0%). Measured on a 10-line probe: N statements = N extra passes, all N in one expression = 1.

**Why:** found 2026-12-21 building DRAW STRING layers (TOOLS/DRAW-STR-RUN). A build stuck at ~90% with qb64pe at 100% CPU and no g++ = suspect this.

**How to apply:** keep every `VARPTR$` in DRAW in the single statement of `DSTRX_vp$` and slice its 3-byte pieces with `MID$`. Logged as `varptr-passes` in DEV/UPSTREAM.md. See [[draw-string-layers]].
