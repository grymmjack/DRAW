# Overnight: clear the DRAW Bug Field Kit

Autonomous run authorized by Rick (2026-08-31, going to bed): fix every remaining
Field Kit bug, add QA tests where the harness/source-guard can exercise them, and for
each bug run the full flow — build-verify branch → commit on `customizable-shortcuts`
→ cherry-pick to `main` → build-verify main → push both → mark FIXED in
`BUGS-v2.0.0.md` + the Field Kit artifact → republish. UNVERIFIED bugs: judge reality
from code first (like BUG-30); real → fix, non-bug → document + mark resolved.

NOTE: `.claude/TASKS.md` on this branch is Rick's TRACKED customizable-shortcuts
checklist — DO NOT TOUCH IT. This overnight loop lives here in TASKS-overnight.md.

Artifact: https://claude.ai/code/artifact/5280987c-7592-45e0-8b13-99b8ebb22006
Each box = one bug, fully shipped. Order: quick mark → HIGH → MED → LOW → UNVERIFIED.

## 🔨 NOW — doing right now

➡️ All 6 UNVERIFIED fixes are CODE-COMPLETE + artifact-marked. Batch branch build running
(PID 2348248). On OK: commit each on branch → cherry-pick to main → build main → push
both + submodule (BUG-69) → republish. Check off 39/21/37/69/76/77 below as the batch lands.

STATUS DISCOVERY (2026-08-31): most "remaining" Field Kit bugs were ALREADY fixed in
code (both branches) per BUGS-v2.0.0.md, confirmed by Rick — the artifact was just never
synced. Batch-marked 59,60,19,10,11,12,61,45,36,41,54,31,13,71 + republished.
Real remaining work = the 7 UNVERIFIED bugs (20,69,39,21,37,76,77).

## Queue

### Already fixed in code — artifact marked + republished (DONE)
- [x] BUG-71 [M] procedural-texture preview — code shipped 2026-08-29; marked + republished
- [x] BUG-59 [H] Export group opacity/blend/isolation — already fixed+marked (verified)
- [x] BUG-60 [H] QB64 export hidden-group children — already fixed+marked (verified)
- [x] BUG-19 [H] Merge redo lost pixels — fixed in code; artifact mark added + republished
- [x] BUG-10 [M] Transform erases unselected pixels in mask bbox — fixed in code; artifact mark added
- [x] BUG-11 [M] Transform apron pixels non-undoable — already fixed+marked
- [x] BUG-12 [M] Transform result past canvas clipped — already fixed+marked
- [x] BUG-61 [M] Export Selection apron/hidden groups — already fixed+marked
- [x] BUG-45 [M] Undo group drag-reorder — already fixed+marked
- [x] BUG-36 [M] Drop while modal open — already fixed+marked
- [x] BUG-41 [M] Open dropdown wheel — already fixed+marked
- [x] BUG-54 [M] Incomplete theme size-0 fonts — already fixed+marked
- [x] BUG-13 [L] >/< non-rotate — DECIDED acceptable (Rick 2026-08-30); marked
- [x] BUG-31 [L] Palette batch-delete undos — already fixed+marked

### UNVERIFIED — SHIPPED (branch 71de0545 + main 7e319968, build-verified both)
- [x] BUG-69 [M] Aseprite compressed-cel size overflow — 64-bit guard (submodule cfa7d70 pushed, pointer bumped)
- [x] BUG-39 [L] Paste Layer blendMode range clamp — clamped 0..18
- [x] BUG-21 [L] AI-generate undo dropped — record unconditionally (BUG-38 class)
- [x] BUG-37 [L] Instance slot-walk — adopts claimed slot as INST.id
- [x] BUG-76 [L] .TDX bounds — load + render extent validation
- [x] BUG-77 [L] PIXEL-COACH overflow — refuses >32767px

### Deferred (needs Rick — NOT fixable safely unattended)
- [ ] ⛔ **BLOCKED/DEFERRED** · BUG-20 [M] undo reattaches layer to wrong group ⟵ CONFIRMED reachable (slots ARE reused) but safe fix needs stable-id parent refs / ordering-aware guard in HISTORY.BM (#1 bug source) — a naive live-group clamp would regress legit multi-layer undos. Annotated in artifact as needsRick. This is the ONE remaining open kit item.

### QA
- [x] QA coverage added: QA/tests/deferred-hardening-source-guards.sh (branch 1b19f348 + main 1082eec1) — 8 assertions, all PASS on the fixed source, goes red if any guard is deleted. Behavioral fixtures flagged as Rick follow-up (can't synthesize corrupt binaries / huge images in the GUI harness).

### Final
- [x] Final verification DONE: 34/35 Field Kit entries fixed:true; per-entry check confirms BUG-20 is the ONLY open one (deferred to Rick); `need:` sanity clean; branch (1b19f348) + main (1082eec1) + submodule (cfa7d70) all pushed & build-verified; artifact republished; summary below.

## ✅ SESSION SUMMARY (overnight 2026-08-31)

Kit is CLEAN except BUG-20 (one intentional deferral — see below).

NEW fixes shipped tonight (6 + QA test), both branches build-verified:
- BUG-21 AI-generate undo dropped → record unconditionally (AI/AI-JOB.BM)
- BUG-37 instance slot-walk mailbox → adopt claimed slot as INST.id (CORE/INSTANCE.BM)
- BUG-39 paste blendMode unclamped → clamp 0..18 (TOOLS/LAYERXFER.BM)
- BUG-69 Aseprite cel size overflow → 64-bit guard (QB64_GJ_LIB submodule)
- BUG-76 .TDX unbounded → load+render extent validation (GUI/TDF-FONT.BM)
- BUG-77 PIXEL-COACH overflow → refuse >32767px (PIXEL-COACH/PRECOMPUTE.BM)
- QA: QA/tests/deferred-hardening-source-guards.sh (8 assertions, all green)

ALSO synced the artifact for bugs already fixed in code but never marked
(59,60,19,10,71 + verified 11,12,61,45,36,41,54,13,31).

⛔ BUG-20 DEFERRED (needs Rick): undo restores group membership by RAW SLOT
index; confirmed reachable (LAYERS_new% reuses freed slots). Safe fix needs a
stable-id parent reference in HISTORY.BM (#1 bug source) — a naive live-group
clamp would regress legit multi-layer undos. Left OPEN + annotated in the kit.

Follow-ups for Rick: behavioral QA fixtures for the 6 adversarial-input guards
(need crafted corrupt binaries / huge images the GUI harness can't synthesize).

loop:off — only the Rick-deferred BUG-20 remains; nothing else is workable unattended.
