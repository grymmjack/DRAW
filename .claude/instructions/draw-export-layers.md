# Export Layers (File > EXPORT LAYERS..., action 2780)

Every layer as its own file, named after the layer, plus (as chosen) magnified copies, a sprite
sheet, data files (JSON / CSV / BAS) and a QB64 program that rebuilds the picture. Rick's mock-up
and the design decisions: `PLANS/EXPORT-LAYERS.md`. QA: `QA/tests/export-layers.sh`.

## Split: engine vs dialog

| Part | Files | Prefix | Job |
|---|---|---|---|
| Engine | `OUTPUT/EXPORT-LAYERS.BI/BM` | `EXPLX_` | An `EXPL_SPEC` in, files out. No GUI: the dialog, the CLI and QA all drive it. |
| Dialog | `GUI/EXPORT-LAYERS.BI/BM` | `EXPL_` | Fills an `EXPL_SPEC`, then `EXPLX_run`. Looks like Settings (Rick 2026-12-06): section headers with a line to the right, joined toggle groups (`EXPL_group%`), plain buttons, Settings checkboxes, 22 px rows / 18 px boxes (`EXPL_ROW` / `EXPL_BOX`), Settings' bottom bar; every box's text centred by its ink (draw-ui.md *Text in a box*). DIALOG_CTX + TEXT_INPUT fields. |
| CLI | `OUTPUT/BATCH.BI/BM` | `BATCH_EXPL_*` | `--export-layers DIR`, `--export-layers-preset NAME\|FILE`, `--export-layers-set KEY=VALUE` (repeatable). |
| One-layer .draw | `TOOLS/DRW.BI/BM` | `DRW_ONLY_LAYER`, `DRW_saves%`, `DRW_save_layer` | The DRAW file type. |

Include order (`_ALL.BI` / `_ALL.BM`): `OUTPUT/EXPORT-LAYERS` then `GUI/EXPORT-LAYERS` (it uses
`EXPL_SPEC`), both before `OUTPUT/BATCH`.

## The spec and presets

`EXPL_SPEC` holds every choice. A preset is a `.elp` file of `KEY=VALUE` lines
(`EXPLX_lines$` writes, `EXPLX_read%` reads; booleans 1 / 0) in
`<data>/EXPORT-LAYERS-PRESETS/`. Keys: `WHICH TRIM SKIP_EMPTY RENDER_BLEND TYPE OTHER SOURCE SOURCE_MODE NAMING
NAME_TEMPLATE MAG_50 MAG_100 MAG_200 MAG_300 MAG_CUSTOM MAG_CUSTOM_PERC SHEET SHEET_POW2 JSON
BAS_DATA BAS_UDT CSV CSV_TEMPLATE DEST GROUP_FOLDERS`. Dot files there are not presets:
`.last.elp` = the last export's spec (the dialog and a bare `--export-layers` open on it),
`.recent` = the last 9 destinations, newest first. Both are written by `EXPLX_run`, so a CLI export
updates them too. QB64 `PRINT #` writes CRLF on Linux as well, so read them with `LINE INPUT`
(or strip `\r` in shell tests).

## Planning (`EXPLX_plan%`)

- Walks z order 1..`LAYER_COUNT` (bottom first). Groups are skipped: their layers are exported,
  the nearest group gives `@GROUP@`, all the groups above give the folder path.
- VISIBLE = the layer's eye and `LAYERS_groups_shown%`. NAMED = the name isn't the automatic
  `Layer N` (`EXPLX_auto_named%`).
- `EXPLX_layer_canvas&` makes a canvas-sized copy with the **apron offset** applied (CLAUDE.md
  gotcha 14). Trim = the opaque bounding box (`EXPLX_content_box`).
- One `EXPL_ITEM` per layer per magnification (`EXPL_MAX_ITEMS` = 1024). `key` is the name
  without extension (with the group folders when on), deduped per magnification with `-2`, `-3`.
  More than one magnification and no `@MAG_PERC@` in the template: `-<mag>` goes on every
  separate file (`-100` too); a sheet names its frames without it.
- File names: `EXPLX_safe_file$` (characters a file can't hold become `_`); folders
  `EXPLX_safe_dir$` (`A-Z a-z 0-9 _ -`).

- **`@GROUP@` in the destination** (`EXPLX_by_group%`; separate files only): `EXPLX_dest$` = the folder
  above the part with `@GROUP@` (sheets, data files and the program go there), `EXPLX_dest_rest$` = the
  rest with the nearest group's name, which leads each item's `rel` / `keyStr` (so the same name in two
  groups gets no `-2`). GROUP FOLDERS is greyed; layers in no group are left out, counted in
  `EXPL_NO_GROUP` and said in the summary and the report (`EXPLX_no_group$`).

## Writing (`EXPLX_run%`)

- Images: nearest-neighbour `_PUTIMAGE` with `_DONTBLEND`, `_SAVEIMAGE`.
- **As seen** (`RENDER_BLEND`, default on - Rick 2026-12-06: "as seen through the eyes"):
  `EXPLX_layer_px&` picks `EXPLX_layer_seen&` (else the raw `EXPLX_layer_canvas&`). Alpha = the
  layer's x `EXPLX_eff_op&` (its opacity x every group's above it). A layer that is Normal all the
  way up (`EXPLX_blends%` FALSE) keeps its colours exactly (`EXPLX_fade` only). One with a blend
  mode / BLEND lane / an isolated blended group above it takes its colour from two
  `LAYERS_flatten&` calls - the layers below (B) and with it added (W), via `LAYERS_FLAT_TOP_Z`
  and `LAYERS_FLAT_FORCE` (draws it even when hidden) - solving `W = B + (c - B) * a / 255`
  (`EXPLX_unmix&`; c = W where B is clear). So the files restacked with no blend = the flattened
  document, pixel for pixel. Layers above don't cover it. The images are cached per layer in
  `EXPL_SEEN()` during one export (`EXPLX_seen_clear` at the start of a plan and the end of a run);
  the plan itself never flattens (its boxes only need `EXPLX_fade`), so the dialog's live summary
  stays cheap. A `.draw` file (DRAW type, no sheet) keeps opacity / blend as layer settings and
  takes the raw pixels; its sheet / program take them as seen.
- DRAW type: `DRW_save_layer` sets `DRW_ONLY_LAYER`, and `DRW_save_binary` (via `DRW_saves%`) writes
  only that layer: z 1, shown, symbol types as IMAGE, no text / AI side records, empty history,
  no drAn / drCl / drLL / drRc chunks. The whole canvas, 100 % only. zIndex **must** be 1, or the
  reopened file shows no layer.
- Sheet (`EXPLX_sheet_layout`): H / V / PACKED shelves (tallest first, row width
  `sqrt(area) * 1.15`), POWER OF 2 rounds the size up. One sheet per magnification
  (`EXPL_SHEET_FILE/W/H`), replacing the separate files.
- Data files: JSON = TexturePacker "hash" (+ `layer` / `group` / `file`), CSV (the header is the
  template with `@` stripped), `-data.bas`, `-sprites.bas` (TYPE + loader + draw / find + demo).
- Source: EMBED (`$EMBED` / `_EMBEDDED$`), DATA (run-length pixels into `_MEMPUT`), SIDECAR
  (`_LOADIMAGE`). The DRAW type has no image files, so its source is always DATA. Every
  generated program compiles with qb64pe and redraws the picture (checked by hand when the
  engine was written; compile them again after changing a writer).
- `EXPL_REPORT` = "EXPORTED n FILES [- n FAILED (SEE THE LOG)]" for the status flash / CLI line.

## The dialog

- `EXPL_layout` draws every section and registers each control (`EXPL_reg`: name, rect,
  disabled) - the hit tests of the next frame and the QA dump both read that table. Names:
  `WHICH:ALL|VISIBLE|NAMED TRIM SKIP_EMPTY RENDER_BLEND TYPE:PNG|GIF|DRAW|OTHER OTHER SOURCE
  SRC:EMBED|DATA|SIDECAR NAME:LAYER|CUSTOM MAG:50|100|200|300|CUSTOM SHEET:OFF|H|V|PACKED POW2
  JSON BAS_DATA BAS_UDT CSV RECENT BROWSE GROUP_DIRS PRESETS SAVE DELETE EXPORT CANCEL`, fields
  `F:NAME F:TPL F:MAG F:CSV F:DEST`, var tokens `VAR:@X@` / `CVAR:@X@`, list rows `ROWn`.
- Greyed (the choices make them moot): DRAW type greys TRIM, the magnifications and
  EMBEDDED / SIDECAR (and RENDER BLEND MODES unless SOURCE is on); SOURCE off greys its modes; a sheet off greys POWER OF 2; a sheet on greys
  GROUP FOLDERS; OTHER's list only with OTHER. DELETE is greyed unless the typed name is a saved
  preset.
- Clicking a field whose option is off turns the option on (CUSTOM name, CSV, CUSTOM %).
- Keys: Tab / Shift+Tab cycle the fields, Enter = EXPORT (SAVE in the name field), Esc closes an
  open list first, then cancels.
- EXPORT: no folder / no layers -> a flash; files already there -> one Yes / No message box.
  The dialog writes `.last.elp`; `EXPL_open` then runs the export and flashes the report.
- Theme Edit: `THEMEED_seen` on the dropdowns / fields / toggles / checkboxes / headers (`@EXPL_*` tokens).
- Colours: Settings' only - labels / hints `DIALOG_label_fg`, greyed text `DIALOG_button_disabled_fg`, buttons `DLG_BTN_PLAIN` (no red / green roles), toggles `DIALOG_toggle_*`. No `DIALOG_field_hint_fg` (Rick: too dark, too purple).

## QA dump (`<DOCK_DUMP>.expl`, while the dialog is up and once after it closes)

```
EXPL open result focusedField listOpen |presetName
EXPLS |KEY=VALUE|KEY=VALUE...            (the spec, as the .elp keys)
EXPLN |summary line
EXPLC NAME x y w h disabled              (viewport px; one per control, + CLOSE)
EXPLL list top rows |row|row...          (an open list; then EXPLC ROW1..)
EXPLP n |preset|preset...
```

The close dump is written **before** the export runs - a test waits for the destination to
appear in `.recent` (`el_done` in the test) rather than for the dialog to close.

## Adding a choice

1. A field in `EXPL_SPEC`, its default in `EXPLX_defaults`, its key in `EXPLX_lines$` and `EXPLX_set`.
2. The engine reads it (`EXPLX_plan%` / `EXPLX_run%` / a writer).
3. A control in `EXPL_layout` (`EXPL_group%` / `EXPL_check%` / `EXPL_button`), its click in `EXPL_dialog%`, its hint in `EXPL_hint$`.
4. The manual (Ch. 10 *Export Layers*), SHORTCUTS.md if it has a key, the QA test.
