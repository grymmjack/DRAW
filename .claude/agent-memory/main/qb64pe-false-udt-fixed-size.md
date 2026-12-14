---
name: qb64pe-false-udt-fixed-size
description: QB64-PE 80161e09 gave a false "UDT must have fixed size" at an unrelated PUT when a new TYPE's include went early in _ALL.BI; moving it later fixed it
metadata:
  type: project
---

[Linux, QB64-PE main 80161e09 (2026-12-08)] Adding `CORE/SYSRULES.BI` (TYPE SYSR_RULES, all fixed-size
fields) to the CORE group of `_ALL.BI` (after SEASONS-MUSIC.BI) made the build fail with
"UDT must have fixed size" at `GUI/DRAWER.BM` `PUT #fh%, , DRAWER.mode%` - code it never touches
(DRAWER_STATE is fixed-size too). Moving the SYSRULES / SYSRULES-DOC includes to the TOOLS group
(after CANVAS-REC) compiled clean. A standalone repro (big UDT + PUT of another UDT's field) does
not fail, so it looks like a type-index / order bug in the compiler's new _Dynamic-member UDT code
(`udtxvariable`, source/qb64pe.bas ~23440).

**Why:** cost a 10-minute build; the error names innocent code.
**How to apply:** if a new TYPE makes an unrelated PUT/GET fail "UDT must have fixed size", move the
new BI include later in `_ALL.BI` first; `qb64pe -w -x -z DRAW.BAS` checks it in ~40 s. Worth a
minimal repro for the QB64-PE devs later (see [[qb64pe-compile-output-capture]]).
