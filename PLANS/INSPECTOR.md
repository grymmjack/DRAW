# INSPECTOR panel, and the UX library in more of DRAW

Status 2026-12-24: wave 1 (the Inspector, all layer types) built on branch `inspector`. UX waves 2-5 are built too, and more (2026-12-28). Mockup (private to Rick):
https://claude.ai/artifact/G1bccF8ZX4DJsnpj4UyzSk

One toolbox button shows / hides one panel; what is in it follows the current layer and selection.

## Decided (Rick, 2026-12-24)

1. It grows out of the QB64 SOURCE CODE panel (`GUI/CODE-VIEW`), renamed INSPECTOR. The undo history is its HISTORY tab.
2. TEXTMODE: two tabs, CELLS (what DRAW stores) and the codes of the file (ANSI ...). A block selection lights its codes. [INSPECT] in the TEXTMODE panel opens it.
3. LIVE EFFECTS: the real GLSL and its settings, functions fold. QB64-PE versions: decide later.
4. RIP: a click on the canvas lights the last command that drew there.
5. VECTOR: the whole SVG, the selection lit, plus an ONLY SELECTED switch.
6. AI: from now on the command and the date are saved, the home folder written as `~`. Older layers: NOT RECORDED.
7. Read-only: it explains, EDIT opens the user's editor.
8. Shader DOCUMENTATION: DRAW's own shader page, with a link to the GLSL reference.
9. All layer types in the first round.
10. UX waves: Inspector, effect windows, typing windows, big dialogs, panels.
11. Stop after each part so Rick can try it.

Also asked for: CLIP (brush size, cels, colors, frames), CODE (every file it uses, one level deep, an EDIT button each), TELETEXT (codes in words), 3D (objects, faces, file, size, view, camera), syntax colors everywhere. DRAW STRING stays as it is.

## UX waves (29 controls in the library, 17 used by DRAW today)

| Wave | What | First use of |
|---|---|---|
| 1 | Inspector | table, tree, menu, meter |
| 2 | One window for the ~60 windows of `GUI/IMAGE-ADJ` | dialog, fieldset, progress, radio |
| 3 | AI prompts, SAUCE, Customize Controls, kits | textarea, key, browser |
| 4 | EXPORT LAYERS, NEW IMAGE setup, CONVERT TO | long forms |
| 5 | TEXTMODE panel, Pen Control, History, Actions | panel |

Left alone: Layers, Drawer, toolbox, menus, docking, palette strip, color pickers.
Rules: a mockup agreed first; the old tests pass unchanged; a branch a wave; what the library lacks is fixed in the library.

## Before it

Built 2026-12-24 (`GUI/LAYER-MARKS`; the pictures to draw are in `DEV/new-image-icons/TO-DRAW.md`): layer row icons, layout **A** in `row-layout-mockup.png` (Rick, 2026-12-24): every icon on the right, so the names stay in line and the text does not look ragged. Blend modes use the `layer-blend-*.png` icons; types without a picture yet keep how they look today; nothing overlaps.
