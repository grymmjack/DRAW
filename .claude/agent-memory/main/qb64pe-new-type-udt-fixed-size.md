---
name: qb64pe-new-type-udt-fixed-size
description: Adding one more TYPE to DRAW made QB64-PE v4.6+ fail "UDT must have fixed size" on an unrelated PUT of an INTEGER member (GUI/DRAWER.BM) - use plain DIM SHARED vars
metadata:
  type: project
---

[Linux, 2026-12-16; compiler ~/git/qb64pe a0d628515 built 2026-12-13] Adding a small new
`TYPE QASYNC_OBJ` (5-6 INTEGER/LONG/STRING fields, CORE/QA-SYNC.BI) made the whole DRAW
build fail with `UDT must have fixed size` at GUI/DRAWER.BM `PUT #fh%, , DRAWER.mode%`
(an INTEGER member - nothing to do with the new type). Dropping the variable-length
STRING field did not help; replacing the TYPE with plain `DIM SHARED` variables built.
The check is qb64pe.bas `WholeMemberByteView$` (member resolved as a UDT) - probably the
member-id lookup, maybe tied to the UDT element tables growing (DRAW: ~312 TYPEs,
~6300 fields). Not yet reduced to a standalone repro (suggested as its own session).

**Why:** the next person to add a TYPE or field may hit the same wall and think their
code is wrong.
**How to apply:** if a build fails with that error at a line you did not touch, suspect
this; workaround = plain `DIM SHARED` vars (as CORE/QA-SYNC.BI does). Related:
[[qa-harness-toolkit]].
