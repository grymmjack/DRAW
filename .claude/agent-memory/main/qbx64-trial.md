---
name: qbx64-trial
description: State of building DRAW with a740g's QBX64 compiler (qbc) - where the trial lives, what it took, what still blocks it
metadata:
  type: project
---

[Linux] 2026-12-06: trial of QBX64 (github.com/QB64-Phoenix-Edition/qbx64, a740g's C++20 rewrite of the
QB64-PE compiler + runtime, multi-TU via `qbc main.bas mod.bas`) against DRAW.

- Checkouts: `~/git/qbx64` branch `draw-compat` (local compat patches on upstream 52483809), stock upstream
  in worktree `~/git/qbx64-main`. DRAW worktree `~/git/DRAW-qbx64` branch `qbx64-trial` (+ a local
  `qbx64-trial` branch in its QB64_GJ_LIB submodule). Nothing pushed.
- Result: with the patches + DRAW-side edits, `qbc -m DRAW.BAS -f:ExtraCppFlags=-fbracket-depth=2048`
  builds a working binary (~2 min); console flags work; GUI window opens and dock layout geometry matches
  stock, but nothing image/font-based renders (icons, text, menus, canvas) - next thing to debug.
- Stock qbx64 cannot build DRAW: keyword TYPE members (.name/.width), suffixed member/array/fixed-string
  access, _IIF to BYREF, TRUE/FALSE $LET guard, `< =`, and clang "translation unit too large"
  (QBC_ERROR_CHECK macro after every statement). Silent semantic diffs: `SubName: stmt` = label not call
  (36 DRAW sites), &H8008 = 32776 not -32760, undeclared bare SUB call compiles to a no-op,
  `COMMON SHARED x AS T` not visible in secondary-TU procedures (blocks multi-TU for DRAW).
- Real DRAW bugs it found (fix in DRAW itself): FUNCTION...END SUB in GUI/PREVIEW.BM PREVIEW_ts! and
  GUI/NEW-IMAGE.BM NEWIMG_fit$; merged one-line nested IF at INPUT/MOUSE.BM ~5665. FIXED 2026-12-06 in
  7fd10558 (export-layers, PR #168). Still open, Rick to decide: dead `EVERYCASE:` label in KEYBOARD_colors.

- 2026-12-06 reported upstream: tracking QB64-Phoenix-Edition/qbx64#2, findings #3-#19 (silent: #3 sub-colon,
  #4 hex, #5 undeclared call, #6 COMMON AS; runtime #7 `CLS , c` ignores colour, #8 alpha onto transparent
  goes opaque - likely why DRAW's UI is empty; build #9 TU too large, #10 _MEM(udt) nesting, #11 FOR i%).
  Repro kit + screenshots on fork grymmjack/qbx64 branch `draw-findings`; patches on `draw-compat`.

**Why:** a740g suggested it for incremental (make-driven) DRAW builds; Rick wanted to know if it works yet.
**How to apply:** re-run against new upstream by rebasing `draw-compat`; repro .bas files were in the
session scratchpad (gone) - the list above is enough to rewrite them.
