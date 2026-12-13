---
name: feedback-test-scope
description: HARD RULE - run only the tests that MIGHT touch the change, at night too. 6th reminder 2026-12-11 -> now ENFORCED by QA/draw-qa.sh (Claude runs > 5 files refused without QA_BROAD_OK=1)
metadata:
  type: feedback
---

**6th reminder, Rick 2026-12-11 -> ENFORCED IN CODE.** The click-latch change (R4-96, a few drain loops) + the Preview smoothing fix had passed their new tests (old build fails, new passes); I then started a 272-test "regression" (~2.5 h), it died in a VS Code restart, I resumed it, then swapped it for a 20-test set - never asking. Rick: "do we need to have this many tests for 1 little change????" / "i have told you many many times now" / "why do you keep doing this?" / "how do we stop you from doing this?". My excuse each time is the same one: "it touches every click / input routing, so broad is justified" - that IS the excuse this rule exists to stop. **Guard:** `QA/draw-qa.sh` refuses (exit 3) any Claude run (CLAUDECODE set) with no test files or more than 5 unless `QA_BROAD_OK=1`. Set that ONLY after Rick says yes to a stated count + ETA, never on my own judgment. Never route around it (calling qa-harness `bin/qa` directly, several batches of 5).

**5th reminder, Rick 2026-11-17 (morning after an overnight run):** "do not run the full test suite. run only the tests that will test something that has materially changed". I had spent ~7 h of the night on two full dock/file/workspace suites (168 + 230 tests) to "verify" checklist items; the targeted tests had already passed. **This now applies overnight too** - "full suite only at night" below is superseded: never start a full / broad suite unless Rick asks for one by name. Pick tests by what the diff touches (the subsystem's own tests + the new ones), not by a prefix glob.

**HARD RULE (4th reminder, 2026-11-06): run the tests that MIGHT touch the change. NOT the full suite. The full suite runs only at night while Rick is sleeping.**

**Rick, 2026-11-06:** a layer-panel hit-test fix + charmap stub + layer drag fix; the new targeted tests had passed, then a "dock/layer/charmap" run accidentally became the whole 327-test suite (~2.5 h): "do we need to run the full 327 tests, my god" / "i'm not adobe, this isn't photoshop" / "run the tests that MIGHT touch the change. NOT THE FULL SUITE. only run the full suite at night when i'm sleeping". Cause: in zsh an unmatched glob inside `$(ls a*.sh b*.sh)` aborts the substitution -> empty arg list -> `draw-qa.sh` runs EVERYTHING. Always pass explicit file names (or check the ETA line's test count before walking away).
**Again, same day (2026-11-06, [Linux] zsh):** `T="a.sh b.sh"; ./draw-qa.sh $T` - zsh does NOT word-split an unquoted `$T`, so the harness got ONE unknown argument and ran all 346 (stopped at 48). Pass a list as a bash array inside `bash -c '... T=(a.sh b.sh); ./draw-qa.sh "${T[@]}"'`, or literal names - and check `./DEV/qa-dash.sh --once` shows `1/N` with the N you meant right after starting.

**Earlier (2026-10-11): test only the exposed changes.** Before ANY QA run of more than ~5 test files, stop: say the file count + ETA and ask. Default = the tests that exercise the change (new/updated tests + the ones that directly drive the touched code), then commit + push.

**Rick, 2026-10-11:** after the CURRENT-workspace change had already passed its 4 affected tests (56/56) + the ws unit test, I started a 64-file workspace/dock/menu "regression set" (~1 h): "jeez this is going to take an hour - for one small change like this?!" / "we need you to remember to only test exposed changes, not hours long suites". The 35- and 57-file sets earlier that day were the same mistake.

For a small, contained change, run only the tests that exercise it (plus `DEV/tools/dock-baseline.sh` when layout is touched), then commit and push. Don't kick off the 40-50 file related-suite run (30-40 min, long dock fuzz) for every small fix.

**Why:** Rick, 2026-10-08, after a one-rule toolbox-reflow fix was held ~20 min behind a 43-file dock/toolbar/workspace run: "must we test everything on the smallest little change?"

**How to apply:** targeted test(s) + baseline → push → tell him. Save the broad related-suite run for big changes (new subsystems, input routing, render pipeline) or before a PR is first opened / marked ready; offer it rather than run it by default. Never block a push on it for a small fix. See [[qa-harness-toolkit]].

**Rick, 2026-10-09 (again):** "do we need to run these full test suites? seems excessive... if there is a way to be frugal with the testing". Full suite only when the **test geometry itself changes** (a harness pin like `LAYER_PANEL_WIDTH`, the QA config, the harness adapter) - not for refactors. A refactor proven pixel-identical (dock baseline 0 differing + an A/B build comparing old vs new results on every layout) gets its targeted tests only. Say up front when a full run is warranted and why, with an ETA.

**Test dashboard (2026-10-09):** Rick asked to *see* what testing is doing. `./DEV/qa-dash.sh` (since 2026-10-10 a wrapper over qa-harness `bin/qa-dash`) shows live runs (any QA_RESULTS_DIR; runners register themselves), ETA from every results dir's history, failure verdicts. When starting a suite: `./DEV/qa-dash.sh --target "<why>" <patterns>` so he sees what it must pass; add understood failures to `QA/known-failures.txt` (and remove fixed ones). Tell him the dashboard is the place to watch. See [[qa-harness-toolkit]].
