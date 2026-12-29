---
name: qa-auto-test
description: "Create an automated QA test script for a DRAW feature or tool. Generates a bash test script in QA/tests/ using the QA harness helpers, derived from state diagrams, keyboard/mouse bindings, source code, and project instructions."
---

# QA Auto Test — Create Automated Test Script

Generate an automated bash test script for a DRAW feature or tool. The script uses the QA harness helpers (`click`, `drag`, `snap_region`, `assert_*`, etc.) to exercise the feature and verify behavior through viewport-pixel screenshot comparisons.

---

## Step 0 — Accept Test Subject

Ask the user what feature or tool to test. The file name is lowercase with hyphens.

Look at `git ls-files QA/tests` first: with more than a thousand tests, the feature often has one to add to.
The name starts with the area (`dock-`, `anim-`, `textmode-`, `vector-`, `layer-`, `tool-`, `file-` ...),
e.g. `QA/tests/tool-fill.sh`, `QA/tests/gui-statusbar.sh`.

---

## Step 1 — Gather Knowledge

Read these sources to understand the feature's states, transitions, guards, and edge cases.

### 1a. Instructions and skills

- `QA/README.md`: every helper, the header lines, how a test is built. **This is the reference; the steps here
  only add to it.**
- `.claude/instructions/draw-project.md`, and the instruction file of the area (table in `CLAUDE.md`)
- A recent test of the same area, and the `QA/*-lib.sh` it uses

### 1b. State machine diagrams

Read the matching diagram in `PLANS/diagrams/` (index: `.claude/skills/fix-using-state-diagram/SKILL.md`,
Step 0). Its states, transitions and guards map to test cases. Most date from August 2026: where one
differs from the source, the source is right.

### 1c. Source code

Read the relevant source files to understand implementation details:

| Feature area | Key source files |
|-------------|-----------------|
| Drawing tools | `TOOLS/{TOOL}.BI`, `TOOLS/{TOOL}.BM` |
| GUI panels | `GUI/{PANEL}.BI`, `GUI/{PANEL}.BM` |
| Mouse dispatch | `INPUT/MOUSE.BM` (tool hold/release handlers) |
| Keyboard | `INPUT/KEYBOARD.BM` (hotkey handlers) |
| Commands | `GUI/COMMAND.BM` (`CMD_execute_action`) |
| Rendering | `OUTPUT/SCREEN.BM` (`SCREEN_render` pipeline) |
| History | `TOOLS/HISTORY.BI`, `TOOLS/HISTORY.BM` |
| Layers | `GUI/LAYERS.BI`, `GUI/LAYERS.BM` |

### 1d. Keyboard and mouse bindings

Read `SHORTCUTS.md` for the keyboard shortcuts and mouse bindings relevant to the test subject.

### 1e. QB64PE MCP (optional)

Use `mcp__qb64pe__keyword_lookup` or `mcp__qb64pe__wiki_search` if you need to verify QB64PE API behavior that affects test expectations.

---

## Step 2 — Design Test Cases

For each testable behavior identified from the state diagrams, source code, and bindings, design a test case following this pattern:

### Test case structure

1. **Setup** — Select the correct tool, ensure canvas focus, establish known state
2. **Capture before** — `snap_region` of the area that will change
3. **Action** — Perform the action being tested (click, drag, key press, etc.)
4. **Assert** — Verify the result (screenshot comparison, crash check, window title)
5. **Cleanup** — Undo destructive changes, restore default tool/state

### Test dimensions to cover

For each feature, generate tests across these dimensions:

1. **Mouse interactions** — Click, drag, release, right-click, double-click, wheel
2. **Keyboard interactions** — Hotkeys, modifiers (Ctrl/Shift/Alt), tool switching
3. **Visual verification** — Before/after screenshot comparison of affected regions
4. **Edge cases from state diagrams** — Guards, error transitions, cancellation, re-entry
5. **Integration points** — Undo/redo after action, tool switch during action, panel interaction during tool use

### Coordinates

**Viewport pixels**, not screen pixels. Never measure a screenshot. In this order:

1. What DRAW says itself: `# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt` makes it write where every panel, button
   and row is and much of its state. `QA/dock-lib.sh` and the other `QA/*-lib.sh` read it. Compare state from
   the dump where you can; it says more than a picture.
2. The harness variables: `$CANVAS_CX`, `$CANVAS_CY`, `$WORK_LEFT` / `_RIGHT` / `_TOP` / `_BOTTOM`,
   `$VIEWPORT_W`, `$VIEWPORT_H`, `$TOOLBAR_W`, `$LAYER_PANEL_W`, `$MENU_BAR_H`, `$STATUS_H`.
3. The constants of the code that draws the thing.

---

## Step 3 — Generate the Test Script

Output a bash script at `QA/tests/{name}.sh`.

The helpers and header lines are listed in `QA/README.md`.

### Script template

Every generated test script MUST follow this structure:

```bash
#!/bin/bash
# =============================================================================
# {name}.sh - QA test: {feature}
#   1. {what the first part checks}
#   2. ...
# QA-TIMEOUT: 120
# QA-OPTIONS: TOOLTIPS_DISABLED=TRUE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== {feature} ==="

canvas_focus b                          # a click with the Move tool, then the Brush

info "1. {what it checks}"
snap_region $((CANVAS_CX - 40)) $((CANVAS_CY - 40)) 80 80 "before"; BEFORE="$SNAP_RESULT"
drag $((CANVAS_CX - 20)) $CANVAS_CY $((CANVAS_CX + 20)) $CANVAS_CY
wait_for 0.5 "stroke drawn"
snap_region $((CANVAS_CX - 40)) $((CANVAS_CY - 40)) 80 80 "after"; AFTER="$SNAP_RESULT"
assert_regions_differ "$BEFORE" "$AFTER" "the brush drew a stroke"

key ctrl+z
wait_for 0.5 "undone"
snap_region $((CANVAS_CX - 40)) $((CANVAS_CY - 40)) 80 80 "undo"; UNDO="$SNAP_RESULT"
assert_regions_same "$BEFORE" "$UNDO" "Ctrl+Z takes it back"

assert_no_crash
```

### Script conventions

1. **`snap_region` puts its file name in `$SNAP_RESULT`** and prints nothing: `X=$(snap_region ...)` is empty.
2. A `drag` that starts on the canvas draws. The pointer is in the picture too: `park_mouse` before a snap when it matters.
3. Assert what the feature is for, with a message that says what should be so. "It did not crash" is not a test of a feature.
4. Prove that the test can fail: run it against a build without the fix, or break the line.
5. A state that a config key switches off in `QA/DRAW.qa.cfg` needs `# QA-OPTIONS:` to switch it on.
6. **Launching**: the runner starts a fresh DRAW before every test. A test that needs its own arguments (`DRAW_EXTRA_ARGS`, a file it makes first) puts `# QA-LAUNCH: self` in its header and calls `draw_launch` itself - otherwise it quits the runner's DRAW straight away. **Never relaunch DRAW at the end "for the next test"** (the next test gets its own); clean up, reset `DRAW_EXTRA_ARGS=""`, and if the test quit DRAW, do any `assert_no_crash` *before* the quit.
7. **Waits** end when DRAW has settled (frame sync); a state DRAW reaches on the clock (a tooltip, playback, a polled file) needs a clock word in the `wait_for` message (`QA_SYNC_CLOCK_RE`) or `wait_real`, or DRAW must report it as not settled (`QASYNC_note` in DRAW.BAS).

---

## Step 4 — Validate

Before delivering the script, verify:

1. No raw `xdotool`, `import` or `sleep`: the helpers also work on macOS and Windows
2. No coordinates copied from a screenshot
3. Does not depend on another test or on the user's settings
4. `bash -n QA/tests/{name}.sh`
5. It passes: `cd QA && ./draw-qa.sh tests/{name}.sh`

If any check fails, fix the script and re-validate.

---

## Step 5 — Report

After generating the script, print a summary:

```
Generated: QA/tests/{name}.sh

Tests: {what each part checks}
Run with:
  cd QA && ./draw-qa.sh tests/{name}.sh
```
