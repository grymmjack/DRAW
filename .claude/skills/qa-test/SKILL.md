---
name: qa-test
description: "Create a manual QA test checklist for a DRAW feature or tool. Generates a hierarchical checklist in PLANS/TESTS/ with test cases derived from state diagrams, keyboard/mouse bindings, source code, and project instructions."
---

# QA Test — Create Test Checklist

When the user invokes this skill (e.g. "create tests for X", "qa-test for FILL", "test the menubar"), generate a comprehensive manual test checklist for the specified DRAW feature. Follow these steps **in order**. Do not skip steps.

---

**First ask whether a machine can check it.** Most of DRAW has automatic tests (`QA/tests/`, skill `qa-auto-test`).
A checklist for a person is for what those cannot judge: how something looks, sounds or feels, a real pen, a real
Mac or Windows desktop.

## Step 0 — Accept test subject

Ask the user:

> "What feature or area of DRAW should I create tests for?"

The answer becomes `{NAME}` — used as the filename and title throughout. Normalize to UPPERCASE for filenames (e.g. "fill tool" → `FILL`, "menubar" → `MENUBAR`, "layers panel" → `LAYERS-PANEL`).

If the user already named the feature in their request, skip the question and proceed.

---

## Step 1 — Gather knowledge

Collect context in this priority order (per `PLANS/_/TESTING.md`):

### 1a — Instructions and skills

Read `.claude/instructions/draw-project.md` (always). Then read any instruction file whose topic matches the feature's source files:

| Feature Area | Instruction File |
|-------------|-----------------|
| Mouse/input tools | `draw-mouse.md` |
| Screen/rendering | `draw-rendering.md`, `draw-chrome-geometry.md` |
| UI panels/toolbar/menubar | `draw-ui.md`, `draw-chrome-geometry.md` |
| Undo/history | `draw-undo.md` |
| Text tool | `draw-text-tool.md` |
| File formats/DRW | `draw-fileformat.md` |
| Sound/music | `draw-sound.md` |

### 1b — State machine diagram

Read the matching diagram in `PLANS/diagrams/` (index: `.claude/skills/fix-using-state-diagram/SKILL.md`,
Step 0). Its states, transitions and guards map to test cases. Most date from August 2026: where one
differs from the source, the source is right.

Read the matching `.DOT` file and parse:
- **States**: All labeled nodes
- **Transitions**: All edges with triggers, guards, and actions
- **Sub-state clusters**: `subgraph cluster_*` blocks
- **Error/edge transitions**: Timeouts, cancellation, invalid input paths

### 1c — Source code

Read the relevant `.BI` and `.BM` files for the feature. Use this mapping:

| Feature Area | Source Files |
|-------------|-------------|
| Tool states | `TOOLS/{TOOLNAME}.BI`, `TOOLS/{TOOLNAME}.BM` |
| GUI panels | `GUI/{PANEL}.BI`, `GUI/{PANEL}.BM` |
| Mouse handling | `INPUT/MOUSE.BM` |
| Keyboard handling | `INPUT/KEYBOARD.BM` |
| Commands | `GUI/COMMAND.BM` |
| Rendering | `OUTPUT/SCREEN.BM` |
| Layer operations | `GUI/LAYERS.BM` |
| History | `TOOLS/HISTORY.BI`, `TOOLS/HISTORY.BM` |
| Configuration | `CFG/CONFIG.BI`, `CFG/CONFIG.BM` |
| Image operations | `GUI/IMAGE-ADJ.BI`, `GUI/IMAGE-ADJ.BM` |
| Transform | `TOOLS/TRANSFORM.BI`, `TOOLS/TRANSFORM.BM` |
| File I/O | `INPUT/FILE-*.BM`, `OUTPUT/FILE-*.BM`, `TOOLS/DRW.BM` |

### 1d — Keyboard/mouse bindings

Read `SHORTCUTS.md` and extract all bindings relevant to the feature being tested.

### 1e — MCP tools (optional)

If the `qb64pe` MCP server is active, use `mcp__qb64pe__keyword_lookup` or `mcp__qb64pe__wiki_search` for any QB64-PE API behaviour that affects the feature's test cases.

---

## Step 2 — Create test file

Create the file `PLANS/TESTS/{NAME}.md` using this exact template structure:

```markdown
# [ ] {NAME} TESTING

## [ ] CATEGORY OF TEST

### [ ] SUB-CATEGORY NAME OF TEST
What is being tested. How to test. How to setup for the test.

#### [ ] TEST NAME
1. [ ] Step description
2. [ ] Step description
```

**Rules**:
- Every heading level gets a `[ ]` checkbox
- Categories group related test areas (e.g. "MOUSE INTERACTIONS", "KEYBOARD SHORTCUTS", "RENDERING", "UNDO/REDO", "STATE TRANSITIONS")
- Sub-categories are more specific groups within a category
- Test names are individual test cases with numbered steps
- Steps are concrete, actionable instructions a human can follow
- Include setup/precondition info in the sub-category description

---

## Step 3 — Populate tests

Generate test cases covering **all four interaction dimensions** from `PLANS/_/TESTING.md`:

### Mouse interactions
- Click, drag, release for every mouse button the feature uses
- Right-click context menus if applicable
- Mouse wheel behaviour
- Hover states and tooltips
- Drag boundaries (what happens at canvas edges, panel edges)
- Double-click behaviour if applicable

### Keyboard interactions
- All hotkeys from `SHORTCUTS.md` that relate to this feature
- Modifier combinations (Ctrl, Alt, Shift, Ctrl+Alt, Ctrl+Shift)
- Key repeat / held key behaviour
- Escape to cancel
- Enter to confirm

### Design considerations
- Multiple zoom levels (1x, 2x, 8x, 16x)
- Different canvas sizes (small 16×16, medium 128×128, large 320×200)
- Multiple layers (1 layer, many layers, hidden layers)
- Grid snap on/off
- Symmetry modes active
- Different brush sizes and shapes
- Different paint modes (normal, custom brush, pattern)
- Edge cases from state diagram guard conditions

### Tool-specific GUI / chrome
- Panel visibility toggling
- Panel resizing/docking (if applicable)
- Interaction with other active panels
- Status bar updates
- Toolbar active indicator

### State machine edge cases
For each state transition in the diagram that has:
- **Guards/conditions**: Test both the true and false paths
- **Error transitions**: Trigger the error condition and verify recovery
- **Cancellation paths**: Verify clean state reset
- **Re-entry**: Enter a state, leave, and re-enter — verify no stale state
- **Rapid transitions**: Quick successive inputs (double-click, fast key repeat)

### Undo/redo
- Perform the action, Ctrl+Z to undo, verify canvas state
- Undo then Ctrl+Y to redo, verify canvas state
- Multiple operations then multiple undos
- Undo across tool switches

---

## Step 4 — Announce completion

When the test file is complete, output:

> **Ready for tests.** Created `PLANS/TESTS/{NAME}.md` with N categories, M sub-categories, and P individual test cases.

The human will then use the `qa-test-run` skill in separate chat sessions to execute the tests.
