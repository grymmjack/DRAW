---
name: qb64-argument-evaluation-order
description: QB64-PE does not evaluate an expression's parts left to right - a function that sets globals and a read of those globals in the same expression / argument list can see the OLD values; call the function into a variable first
metadata:
  type: feedback
---

Seen in QA/unit/draw-str-unit.bas, 2026-12-22 (untagged: QB64-PE / C++ rule, any OS - QB64
compiles to C++, whose argument and operand order is unspecified):

- `check "...", STR$(DSTR_parse%(t)) + STR$(DSTR_compile%(...)), ...` ran the compile BEFORE
  the parse: the compile saw the previous string's state and failed.
- `qbcmp$(t, a, b) + STR$(DSTR_STEPS) + STR$(DSTR_STEP_FLAT(DSTR_STEPS))` read `DSTR_STEPS`
  (0) before `qbcmp$` compiled: subscript 0 -> ERROR 9.
- It bit 4 times in one session (also the trace and SVG unit checks earlier).

**Why:** the result is silently wrong, not a compile error, and it looks like a bug in the
code under test.

**How to apply:** when a FUNCTION changes shared state (`DSTR_*`, `SLX_*`, `DSTRX_EXP_*`),
call it in its own statement (`r = f%(...)`), then build the message from `r` and the
globals. The unit's `cls$` comment already says so for the lexer. Same family as
[[qb64-lib-names-share-host-namespace]] - QB64 rules that fail quietly.
