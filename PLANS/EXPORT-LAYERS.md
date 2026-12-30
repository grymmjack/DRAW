# EXPORT LAYERS

Status: **built** (end of this file); the dialog has since become a UX window.

> Export each layer in your document as a separate image

PRESET: [____________v] [SAVE] [DELETE]

-------------------------------------------------------------------------------

LAYERS TO EXPORT
----------------
(o) All Layers     ( ) Visible Layers      ( ) Named Layers


FILE TYPE TO EXPORT AS
----------------------
(o) PNG       ( ) GIF       ( ) DRAW       ( ) OTHER: [_______v] (choose export)


[ ] EXPORT SOURCE CODE
----------------------
(o) .BAS EMBEDDED     ( ) BAS EMBEDDED    ( ) .BAS SIDECAR
    ($_EMBED)             (DATA)               (_PUTIMAGE)


FILE NAMING
-----------
(o) Layer Name as-is    ( ) CUSTOM: [__________________________________]
VARS: @DOC_NAME@, @GROUP@, @LAYER@, @WIDTH@, @HEIGHT@, @POS_X@, @POS_Y@, @MAG_PERC@


MAGNIFICATION 
-------------
Choose as needed:
[ ] 50%   [x] 100% as-is   [ ] 200%   [ ] 300%    [ ] Custom: [_____] (25-1000)


PACK AS SPRITE SHEET
--------------------
( ) Horizontal    ( ) Vertical    ( ) Packed    
[x] Multiple of 2

[x] JSON side car
[ ] BAS DATA 
[ ] BAS UDT SPRITESHEET

[ ] CSV DATA: [______________________________________________________________]
VARS: @DOC_NAME@, @GROUP@, @LAYER@, @WIDTH@, @HEIGHT@, @POS_X@, @POS_Y@, @MAG_PERC@


DESTINATION
-----------
[_________________________________________][v] [ BROWSE ]
(drop down to include previous 9 values for destination, automatically use last)
[ ] STORE LAYER GROUPS IN DIRECTORIES AS @GROUP@ (A-Za-z,_- character conversion)


[ CANCEL ]                                                          [ EXPORT ]

---

## Design (Claude, 2026-12-06): how the mock-up maps to DRAW

**Where:** File > EXPORT LAYERS... (beside EXPORT LAYER...), action `EXPL_ACT_OPEN` = 2780
(2780-2789 are free for this). Modal dialog `GUI/EXPORT-LAYERS.BI/BM` (`EXPL_`), built the way
NEW IMAGE is (DIALOG_CTX, TEXT_INPUT fields, Theme Edit parts, QA dump `<DOCK_DUMP>.expl`),
and drawn like Settings (Rick 2026-12-06): section headers, joined toggle groups for choices,
checkboxes, plain buttons, 22 px rows, every box's text centred by its ink. The engine is `OUTPUT/EXPORT-LAYERS.BI/BM`
(`EXPLX_`): a spec in, files out; no GUI, so the CLI and QA can drive it too.

**The spec (`EXPL_SPEC`)** - everything the dialog sets; a preset (`.elp`, KEY=VALUE like `.nip`)
saves it, in `<data>/EXPORT-LAYERS-PRESETS/`; the last export's spec is kept in
`<data>/EXPORT-LAYERS-PRESETS/.last.elp` and opens next time.

| Section | Choices | Notes |
|---|---|---|
| LAYERS TO EXPORT | ALL / VISIBLE / NAMED | NAMED = layers renamed from the automatic `Layer N`. Group rows have no pixels: their layers are exported, the group gives `@GROUP@`. VISIBLE = its eye and every group above it. |
| (added) | TRIM TO CONTENT (on), SKIP EMPTY (on), RENDER BLEND MODES (on, Rick 2026-12-06) | Trim = the layer's opaque bounding box, so `@POS_X@/@POS_Y@` mean something; off = the whole canvas at 0,0. RENDER BLEND MODES = each layer *as seen*: its opacity (and its groups') in the alpha, its blend mode worked out against the layers below it, so the files stacked in order with no blend give the document exactly; off = the layer's raw pixels. A `.draw` file keeps opacity / blend as layer settings instead. |
| FILE TYPE | PNG / GIF / DRAW / OTHER: BMP JPG TGA HDR ICO QOI | DRAW = a `.draw` holding only that layer (its name, opacity, blend; the palette), the whole canvas, 100 % only. |
| SOURCE CODE | off, or .BAS: EMBEDDED (`$EMBED` + `_EMBEDDED$`), DATA (pixels in DATA lines), SIDECAR (`_LOADIMAGE` the files) | One program `@DOC_NAME@.bas` (one per magnification) that rebuilds the picture: each layer `_PUTIMAGE`d at its place, bottom up. EMBEDDED / SIDECAR need an image type (not DRAW). |
| FILE NAMING | LAYER NAME AS-IS / CUSTOM template | Vars `@DOC_NAME@ @GROUP@ @LAYER@ @WIDTH@ @HEIGHT@ @POS_X@ @POS_Y@ @MAG_PERC@` (+ `@INDEX@`). Characters a file name can't hold become `_`; a name used twice gets `-2`, `-3`. Several magnifications and no `@MAG_PERC@` in the name: `-100`, `-200` etc. is added (to every copy). |
| MAGNIFICATION | 50 / 100 / 200 / 300 / CUSTOM 25-1000, any number of them | Nearest neighbour; each one = a full set of files. |
| SPRITE SHEET | OFF / HORIZONTAL / VERTICAL / PACKED, POWER OF 2 | A sheet `@DOC_NAME@-sheet` replaces the separate files. PACKED = shelves, tallest first. |
| DATA FILES | JSON (TexturePacker hash), BAS DATA, BAS UDT SPRITESHEET, CSV (template per line) | Describe what was written: per layer its file / sheet rect, size, place. Work with or without a sheet. CSV vars add `@FILE@ @SHEET_X@ @SHEET_Y@`. |
| DESTINATION | folder field + the last 9 (`<data>/EXPORT-LAYERS-PRESETS/.recent`, one a line) + BROWSE | STORE GROUPS IN FOLDERS: nested groups = nested folders, names cut to `A-Za-z0-9_-`. |

Existing files: one question before writing ("N files exist - replace them?"). After: a summary
flash and the log; the folder is remembered.

**Decisions for Rick** (the field kit): NAMED meaning; "MULTIPLE OF 2" read as power-of-two
sheet sizes; a sheet replaces the separate files; OFF added to the sheet choices; TRIM / SKIP
EMPTY added. **Decided (Rick, 2026-12-06):** opacity and blend modes ARE applied - "as seen
... through the eyes" - with a RENDER BLEND MODES checkbox, on by default (off = raw pixels).

## Status (2026-12-06)

Built on branch `export-layers`: the engine, the CLI (`--export-layers`), the dialog, QA
(`QA/tests/export-layers.sh`, 33 checks), the manual (Ch. 10 *Export Layers*), SHORTCUTS.md,
`.claude/instructions/draw-export-layers.md`. Beyond the mock-up: OFF in the sheet choices, TRIM
TO CONTENT and SKIP EMPTY, `@INDEX@` (and `@FILE@ @SHEET_X@ @SHEET_Y@` for CSV), click-to-add
var tokens, greyed controls the choices make moot, DELETE red only for a saved preset. RENDER BLEND
MODES added after Rick's call (the as-seen files restack to the flattened document pixel for
pixel, checked with a Multiply layer in a half-opacity isolated group). Waiting on Rick: the
other decisions above.
