---
name: qa-auto-test-run
description: "Execute automated QA tests for DRAW via the xdotool-based test harness. Runs test scripts, reports pass/fail results, analyzes screenshots on failure, and suggests fixes."
---

# QA Auto Test — Run Automated Tests

When the user invokes this skill (e.g. "run automated tests", "qa-auto-test-run", "run QA harness"), execute automated test scripts via the `./QA/draw-qa.sh` harness. Follow these steps **in order**. Do not skip steps.

---

## Step 0 — Select tests to run

Ask the user what to run. Present three options:

> **What would you like to run?**
>
> 1. **What the change touches**: `./draw-qa.sh --changed` (`--changed-plan` lists it and runs nothing)
> 2. **Named tests**: `./draw-qa.sh tests/{name}.sh`
> 3. **All tests** (more than 1000): `./draw-qa.sh -j 6`

**More than five test files, or all of them, need the user's yes first**, with the count and an estimate
(`./draw-qa.sh --eta [tests]`). `draw-qa.sh` refuses such a run from Claude's shell; only after the yes:
`QA_BROAD_OK=1 ./draw-qa.sh ...`.

`./draw-qa.sh --list` lists the tests. Each says in its header what it checks.

---

## Step 1 — Pre-flight checks

```bash
ls -l DRAW.run            # what is tested: is it newer than the change? If not: make
./DEV/qa/qa-doctor.sh     # stale binary, leftover processes, map age, flaky tests
./DEV/qa-dash.sh --once   # is another run going on in this checkout? One at a time
```

The user's own DRAW does not get in the way on Linux: tests run offscreen, with settings of their own.
**[macOS] [Windows]** a run takes over the screen and mouse of that machine: `DEV/farm-check.sh qa mac|thinkpad`.

---

## Step 2 — Execute tests

From `QA/`, in the background when it takes more than a minute:

```bash
cd /home/grymmjack/git/DRAW/QA && ./draw-qa.sh tests/smoke.sh
```

| Option | |
|---|---|
| `--rerun-passed` | also what has passed before (else it is skipped) |
| `-j N` | N tests at once |
| `--fail-fast` | stop at the first failure |
| `--developer` | DRAW writes every action it runs to `inputs.log` |
| `--dump-snaps` | keep every compared picture, with an outline of where it was taken |
| `--onscreen`, `--keep-open` | on the user's screen: only when asked |

Capture the **full output**. The harness produces structured output:

| Prefix | Meaning |
|--------|---------|
| `✓ PASS` | Assertion passed |
| `✗ FAIL` | Assertion failed |
| `! WARN` | Non-fatal warning |
| `~ SKIP` | Test skipped |
| `»` | Informational message |
| `━━━ name ━━━` | Test file boundary |
| `► name: done` | Test file completed |

Logs are in `~/git/qa-harness/results/run-YYYYMMDD-HHMMSS.log`, pictures in `screenshots/` beside them.

The final summary line is:

```
Results: N passed  M failed  K skipped
```

The harness exit code is `0` if all tests passed, non-zero if any failed.

---

## Step 3 — Analyze results

Parse the captured output systematically:

### 3a. Count results

Extract pass/fail/skip totals from the summary line:

```
Results: N passed  M failed  K skipped
```

### 3b. Identify failures

For each `✗ FAIL` line, extract:
- **Test file** — from the nearest preceding `━━━ name ━━━` header
- **Assertion message** — the text after `✗ FAIL —`
- **Context** — surrounding `»` info lines that show what action preceded the failure

### 3c. Analyze screenshots on failure

Read the PNGs the failed assertion names (`~/git/qa-harness/results/screenshots/`).

This reveals whether the failure was caused by:
- DRAW not rendering correctly
- Wrong tool being active
- Dialog or popup blocking the canvas
- A click that missed: compare the place with the dump or with `--dump-snaps`

### 3d. Is it new?

`./DEV/qa-stats.sh new` and `./DEV/qa-stats.sh test NAME` say whether it failed before; `QA/known-failures.txt`
has the ones known to fail. Many unrelated tests with "regions are identical" = the harness, not DRAW: run
`tests/harness-calibration.sh`.

---

## Step 4 — Report results

Present results in a clear summary table:

```
## QA Run Results — {date}

| Test | Result | What failed |
|------|--------|-------------|
| smoke | PASS | |
| brush-draw | FAIL, new | canvas unchanged after stroke |

Total: 1 passed, 1 failed (new)
```

### For each failure, provide a detailed analysis:

Say which assertion failed, what the picture or `inputs.log` shows, whether DRAW or the test is wrong, and the fix.

### Common failure categories and fixes:

| Symptom | Likely Cause | Fix |
|---------|-------------|-----|
| "regions are identical" | The click missed, or the picture frames the wrong place | Look in `inputs.log` whether DRAW got the action, then correct the place |
| "window has closed unexpectedly", "process has died" | DRAW crashed | The crash report and `DRAW.log`; fix DRAW |
| Title or state not as expected | Looked too early, or a state that runs on a clock | `wait_for` with a clock word, or `wait_real` |
| Fails with `-j`, passes alone | Flaky under load (the runner says so) | Wait for the state, not for a time |

---

## Step 5 — Fix and re-run (optional)

If the user asks to fix failing tests:

### 5a. Edit the test script

First decide whether DRAW or the test is wrong. **Never loosen a test to make it pass**: an assertion is
changed only when what it asks for is no longer what DRAW should do. How tests are written: `QA/README.md`
and the `qa-auto-test` skill.

### 5b. Re-run only the fixed test

```bash
cd /home/grymmjack/git/DRAW/QA && ./draw-qa.sh tests/{name}.sh
```

### 5c. Report updated results

Present the same summary table from Step 4 with the updated results. If all tests now pass, confirm success. If failures persist, loop back to analysis.

---

## Reference

Helpers, header lines and options: `QA/README.md`. How the runner, the frame sync and the platforms work: the QA
section of `CLAUDE.md`. Every test gets a freshly started DRAW, with the settings of `QA/DRAW.qa.cfg`.
