# Code layers (TOOLS/CODE-LAYER, TOOLS/CODE-LAYER-RUN)

Rick, 2026-12-14: a layer whose pixels come from a QB64-PE program, a `.DRAW.BAS`
file. DRAW compiles it, runs it, and puts the PNG it writes on the layer. Spec,
Rick's decisions (trust, vars, read-only, open size, errors, busy icon, recompile)
and probe findings: `PLANS/CODE-LAYER.md`. Code layers are the start of the
**Effects SDK**: an effect (M5, 2026-12-15) is the same program with `'$DRAW:EFFECT`,
an INPUT image in and OUTPUT out, run by the same job (`CLAY_JK_EFFECT`) from the
dialog `GUI/CODE-EFFECT` - see "Effects" below. Keep the runner generic: source + vars
+ INPUT + arguments in, an OUTPUT image out.

## Pieces

| Piece | What |
|---|---|
| `TOOLS/CODE-LAYER.BI/BM` | `CODEL_` - pure, reads no DRAW global: the `'$DRAW:` directives (`CODEL_parse` into `CODEL_DIRECTIVES`), the validity check (`CODEL_problems%`: `'$DRAW:LAYER`, an `OUTPUT$` assignment), ADD TO SOURCE (`CODEL_add_to_source$`: the template's header after leading comments / `$` metas / `OPTION`s, its footer before the first SUB / FUNCTION or the closing `END` / `SYSTEM`), `CODEL_hash$` (MD5), `CODEL_first_error$` (qb64pe's log), `CODEL_should_embed%`. Unit test `QA/unit/code-layer-unit.bas` (64 checks) |
| `TOOLS/CODE-LAYER-RUN.BI/BM` | `CLAY_` - DRAW glue: the per-layer data (`CLAY()`, keyed by the layer's `historyId`, like CLIP's), undo (`HISTORY_KIND_CODE` 25, `CLAY_state$` blobs), the VARS (`CLAY_vars_build`, `CLAY_subst$` for `@VAR@`, `DRAW_<VAR>` env), the async job (`CLAY_tick` from the main loop), the layer button, actions 2940-2945, read-only guards, the `drCd` chunk, trust, scheduling, Settings' var descriptions |
| `ASSETS/CODE/NEW-CODE-LAYER.draw.bas` | The template (also what ADD TO SOURCE inserts, and NEW CODE LAYER... writes for a name that does not exist yet) |
| `ASSETS/CODE/DRAW-LAYER.BI` | An include a program can copy beside itself: every VAR as `DRAW_<NAME>`, with fallbacks outside DRAW |
| `ASSETS/CODE/DRAW-LAYER.BM` | `DRAW_IN$` / `DRAW_NUM#` (name, default): the program's own inputs (`'$UX:INPUT`, the LAYER PROPERTIES panel), included after `SYSTEM 0` |
| `GUI/LAYER-PROPS` + `CLAY_VALS(k)` | The inputs: a code layer's form in the LAYER PROPERTIES panel, its values as `DRAW_<NAME>` - see `.claude/instructions/draw-gui-sdk.md` |
| `ASSETS/THEMES/*/IMAGES/LAYERS/layer-code-{refresh,error,nocache}.png` | The row button's three states (8x9); turned in 90° steps while busy |
| `native/fs_remote.h` | `gj_fs_remote%` - is a path on a network file system (EMBED's NETWORK rule) |
| `SAMPLES/CODE-LAYERS/` | Fun samples: PLASMA (inputs SPEED / WAVES / BANDS / COLORS), STARFIELD, MANDELBROT, MAZE (DRAW's grid size), SUNSET (inputs SUN / SUNSIZE / GAPS / HILLS), RINGS (its own form `RINGS.html` + `.css`: segmented / show-if / enable-if / {expr} / status=; includes the copy `SAMPLES/CODE-LAYERS/DRAW-LAYER.BM` - keep it in step with `ASSETS/CODE/DRAW-LAYER.BM`), CLOCK (EVERY 5), DRAW-VARS |
| `GUI/SETTINGS-TABS.BM` `SETTINGS_render_code` | Settings > CODE (tab 12); `[CODE]` keys in `CFG/CONFIG` + `DRAW.cfg.default` |

## The job

- **One job at a time** (`CLAY_JOB`), a queue flag per layer (`CLAY(k).queued`, `.force`).
  `CLAY_job_start` reads the source (the file, else the copy from the .draw), hashes it,
  works in `<cache>/CODE/<md5>/`: compile (`qb64pe -w -x -m <args> src -o layer.run|.exe`)
  only when forced (the button / REFRESH CACHE) or the binary is missing, then run
  (`CFG.CODE_RUN_ARGS`, default `"@OUTPUT@" @DO_CW@ @DO_CH@`) with cwd = the source's folder.
- `CLAY_job_launch`: `SHELL _DONTWAIT _HIDE` `sh -c '...'` that writes `_pid`, the log and
  `_done` (exit code); the whole command is written beside its log (`_compile.cmd`,
  `_run.cmd`) - the QB64 log cuts long lines. `CLAY_tick` polls every 0.15 s, spins the
  icon, kills after `CFG.CODE_TIMEOUT` (`pgrep -P` tree).
  [Windows - written, not yet run there] `_compile.cmd` / `_run.cmd` ARE the job: a batch
  file run by `cmd /c ""file""`, because a `cmd /c` one-liner expands `%ERRORLEVEL%` when
  the line is read, before the program runs (AI/AI-JOB.BM still has that one-liner). No
  `_pid`: `CLAY_job_kill` asks PowerShell for every process whose command line names the
  job folder and `taskkill /T /F`s each.
- **Frame by frame** (UX-35): a layer with keyed values (`CLAY_animated%`) renders each frame as its own run of the compiled program - current frame first, then round (`CLAY_JOB.frame / frames / nDone`, `CLAY_vars_build_at` with `FRAME`, the cell as `DO_CW` x `DO_CH`, the values at that frame), each picture put in its cell by `CLAY_job_done`, which chains the next run - unless the layer is queued again (new values), which ends the job so the new run starts over at the current frame. `CLAY_schedule` re-renders keyed layers when the frame layout changes (`CLAY_anim_sig$` / `CLAY_FRAMES_SEEN`).
- **No error dialog, ever** (UX-30, 2026-12-14 - a sample's "Unhandled error ... Continue?" box opened on Rick's desktop): the job's command sets `QB64PE_NOPROMPT=Y` (POSIX `export` in the sh line, Windows `set` in the .cmd) - QB64-PE then prints an untrapped runtime error to stderr (the log) and ends (`libqb/src/error_handle.cpp`). Only the job's environment, never DRAW's. The template and every sample also trap errors (`ON ERROR GOTO LayerFailed` -> `_DEST _CONSOLE` (or the message lands in the picture) -> `PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE` -> `SYSTEM 1`). QA: code-layer.sh's crash.draw.bas.
- The compiler ENVIRONMENT setting goes on the command (`CLAY_env_prefix$`), never into
  DRAW's own environment; the `DRAW_<VAR>` values are `ENVIRON`ed (they only ever add names).
- `CLAY_job_done`: the PNG cleared-then-put at the layer's apron offset, cropped to the
  canvas; `contentDirty`, `BLEND_invalidate_cache`, scene invalidated. **A refresh is not
  an undo step** (it is the program's output, not an edit).
- `CLAY_finish_all` (before a command-line batch export) waits for every queued / running
  layer.

## Rules

- **The program's folder** [Linux, checked 2026-12-14]: the job `cd`s to the source's folder (`CLAY_JOB_CWD`), but a QB64-PE program changes to its own exe's folder (the cache, `<cache>/CODE/<hash>/`) as it starts - relative paths land there. `_STARTDIR$` is the source's folder; the guide says so.

- **Read-only.** Paint tools + Move (MOUSE guard, `MOVE_capture_selection`), pixel commands
  (`CLAY_cmd_filter` first in `CMD_execute_action`: cut / paste / clear / flip / scale /
  rotate / stroke / transform / Convert to Symbol / effects), Merge Down onto one; effects on
  a multi-selection skip it (`IMAGE_ADJ_collect_targets`), a linked move leaves it, frame ops
  leave it put (`ANIM_OPS_moves%`), no lanes (`LL_can%`) - a vector layer is the exception
  (`VANM_`: its objects follow the frames; `draw-vector-layers.md`). RASTERIZE CODE LAYER makes it an
  image layer (undoable). New pixel-changing commands: add them to `CLAY_cmd_filter`.
- **Saved as an image layer** (`DRW.BM` maps type 7 → IMAGE) + the `drCd` chunk
  (`CLAY_chunk$` / `CLAY_read_chunk`): state, embed toggle, ctime, hash, absolute path,
  path relative to the .draw, the source when `CLAY_embed_on%`, the last error; version 2
  adds each layer's input values after the entries (`CLAY_VALS`). An older
  DRAW keeps the pixels. Loading looks for the source at its path, then beside the moved
  .draw, then a recovered copy (`CLAY_recovered_for$`), then uses the embedded copy.
- **A source gone with its folder** (Rick 2026-12-14): EDIT SOURCE writes the embedded copy
  to its folder if it still exists, else beside the .draw (`CURRENT_DRW_FILENAME$`), else
  `<data>/CODE-LAYERS/RECOVERED/` - never the cache, never over a different file
  (`CLAY_free_name$`: NAME-2.DRAW.BAS ...; a file with the same text is reused) - and notes
  `<saved path> TAB <copy>` in `<data>/CODE-LAYERS/RECOVERED.txt` (`CLAY_recovered_add`).
  A second EDIT SOURCE, and `CLAY_read_chunk` on the next open (saved or not), use that copy,
  so the old embedded text never lands on the user's edits. It sets `CANVAS_DIRTY%` (the
  layer's path changed: closing asks to save). QA `code-layer-recover.sh`.
- **Trust** (`CLAY_DOC_TRUST`, `<data>/CODE-LAYERS/TRUSTED.txt` of source MD5s): a loaded
  .draw whose sources are not all trusted asks once, a few frames after the load
  (`CLAY_LOADED_PENDING`) so it shows over the document. RUN trusts them; NOT NOW keeps the
  saved pixels and nothing runs until a code button is clicked (asks again). Adding a layer
  and saving a trusted document trust their sources. Batch / headless never ask (= NOT NOW).
  Every automatic run goes through `CLAY_may_run%`.
- **Scheduling** (`CLAY_schedule`, ~1 Hz, cheap: a stat per layer): AUTO = the file's stamp
  changed and its hash differs; EVERY n = a visible layer, n s after its last run; MANUAL =
  clicks only; a file's `'$DRAW:REFRESH` beats Settings. A canvas size change re-renders all. With frames, Image > Resize
  Canvas / with Content ask FRAMES | SHEET ONLY (`ANIM_OPS_ask_frames%` -> `ANIM_OPS_resize_sheet%`),
  then `CLAY_render_wait` draws every frame behind a bar: the first alone, the rest up to 8 programs
  at once (folders `w1`...), Esc = the background queue; QA `resize-frames.sh`.
  Nothing wakes the render unless a layer is queued (idle CPU measured equal with and without).
- **Directives vs Settings**: a file's directive beats Settings > CODE;
  `'$DRAW:OVERRIDES DENY` also locks the layer's own EMBED SOURCE toggle (greyed).
- **Opening a `.DRAW.BAS` is not an undo step** (`CLAY_open_document%` clears the history
  after adding the layer, like a TEXTMODE preset's layer); Import / drop / NEW CODE LAYER are.
- **Document paths**: `CLAY_new_document` runs from `AB_new_document`, which every
  document-creation path calls (gotcha 15). Duplicate (single + group) copies the entry.
- **UI text**: status `RENDERING CODE LAYER: name (file)...` / `CODE LAYER RENDERED: name` /
  `CODE LAYER FAILED: name - first error`; tooltip on the button (`TOOLTIP_SRC_LAYER_CODE`);
  SHOW COMPILE LOG = `TXV_show` (GUI/TEXT-VIEW: a movable, resizable, two-way scrolling
  read-only viewer on DIALOG_CTX, COPY / Ctrl+C; the text is `_FONT 16` (8x16, the QB64-PE IDE's font) drawn at 1x in
  window px on an overlay image (`TXV.ovl`, `DIALOG_blit_over`), never scaled with the dialog; QA dump
  `<dump>.textview` `TXV 1 lines longest top left rows cols w h` / `TXV 0`). The log is the
  compile's output, then the last run's under `CLAY_LOG_RUN_MARK` (`CLAY_log_run`: what the
  program PRINTed, last 64 KB).
- **The command filter** (`CLAY_cmd_filter%`, and CLIP's) refuses image effects by
  `CMD_is_effect%` (GUI/COMMAND), never by an id range: 2001-2281 holds Settings (2100) and
  other non-effects - a code / clip layer current once blocked Settings (Rick 2026-12-14).
- **Canvas Recording**: a render is a recording step though not an undo step - `CLAY_RENDERS`
  is part of `CREC_sig$` (TOOLS/CANVAS-REC), the frame is named `CODE LAYER: <name>`
  (`CLAY_RENDER_NAME`, `CREC.prevRen`); a frame still needs changed pixels (`CREC_diff%`).
- **Thumbnails**: `CLAY_job_done` bumps `LAYER_THUMB_GEN` (the layer panel caches each
  thumbnail's content box until a history step, and a render is none).
- **EDIT SOURCE** (`CLAY_edit_source`): empty `CODE_EDITOR` = the OS opener; a legacy `%f`
  in it = one command; else `CLAY_editor$` (a path, or a bare name via `CLAY_which$`; `code`
  falls back to `CLAY_vscode$`'s install folders) + `CODE_EDITOR_ENV` (`CLAY_env_prefix$`) +
  `CODE_EDITOR_ARGS` (`@VAR@`, default `"@S_FQPN@"`), started in the source's folder.
  Settings > CODE > TEXT EDITOR: OPEN WITH System / VS Code / QB64PE IDE, EDITOR, ENVIRONMENT,
  ARGUMENTS. VARS = `SETTINGS_code_vars` (a source-like box drawn in the content; its `_FONT 16` text at 1x in window px by
  `SETTINGS_vars_overlay`, clipped to the scrolled content, put by `DIALOG_blit_over` in
  SETTINGS_show_dialog; `CLAY_var_type$`).
- **User docs**: `SAMPLES/CODE-LAYERS/README.md` -> `docs/MANUAL/23-code-layers.md` and
  `SAMPLES/CODE-LAYERS/FORMS.md` (forms: controls, attributes, CSS, reading values, the
  `TUTORIAL/` steps) -> `docs/MANUAL/24-code-layer-forms.md`. Edit the SAMPLES pages only,
  then run `DEV/code-layers/sync-manual.py` (title, intro, footer and links swapped;
  `--check` exits 1 when a chapter is stale). The wiki is made from the manual by `DEV/wiki.sh`.
  Form pictures for the docs: `DEV/code-layers/form-shot LAYER.draw.bas OUT.png [W [H
  [NAME=VALUE...]]]` (a form drawn headless, converter notes printed).

## Effects (GUI/CODE-EFFECT, `CFX_`; M5)

- **An effect** = a `.draw.bas` with `'$DRAW:EFFECT` (`CODEL_DIRECTIVES.isEffect`;
  `CODEL_fx_problems%`: name, the directive, an `OUTPUT$` - else "is not an effect",
  `CODEL_BAD_EFFECT`). Shipped: `ASSETS/EFFECTS/<FOLDER>/` (FILTER: BLUR, DITHER,
  HALFTONE, POSTERIZE; RENDER 5, SHAPE 13, TEXTURE 12: code versions of the native (WIP)
  effects, which stay in the menu - each makes a test picture when run by hand; factory
  presets ASSETS/PRESETS/EFFECTS/<ID> from DEV/code-layers/preset-spec/EFFECTS/<ID>.txt
  (`presets.py build EFFECTS/<ID>`: effect ids may equal code-layer ids - WEAVE, GRID)); the user's: `<data>/EFFECTS/` (seeded with a `DRAW-LAYER.BM`
  copy, and `FX-KIT.BI/.BM` kept equal to the shipped ones by `CFX_keep_copy`); NEW copies
  `ASSETS/CODE/NEW-EFFECT.draw.bas` there. EDIT (here, and the INSPECTOR's for a live effect:
  `LFX_edit_file`) goes through `CFX_own_file$`: a shipped effect / shader is copied there first,
  its `'../FX-KIT.` turned into `'FX-KIT.`; never `CLAY_edit_file` a file under ASSETS.
- **The kit** `ASSETS/EFFECTS/FX-KIT.BI` (top: `$CONSOLE:ONLY`, ON ERROR, INPUT -> `PX()` +
  `FX_ORIG()`, `W&` / `H&`, `FX_FG~&` / `FX_BG~&` from `DRAW_DO_FG/BG`, a test picture by
  hand, `GOTO FX_Start`) + `FX-KIT.BM` (inputs, colour / blend modes, seeded noise, EDT
  distances, blur, AA drawing; `FX_Done` saves + `SYSTEM 0`). Per-pixel speed: `FX_RampLut` /
  `FX_RampAt~&`, `FX_ModeId%` / `FX_BlendId~&`; `FX_Grad` reads a 1M cos / sin table made on
  its first call (the same numbers as COS / SIN of FX_Hash). Budget: 640x480 in ~1.5 s
  (the dialog previews every change). Effects include `'../FX-KIT.BI'`.
  The compile cache key is `CLAY_build_hash$` = source + every `'$INCLUDE` it reaches
  (`CODEL_includes$`, 4 deep), so editing the kit rebuilds its effects.
  QB64 programs chdir to their own folder: run one by hand with an absolute output path.
- **Groups** (`CFX_collect`, `CFX_GROUP()`): the assets top folder (group ""), its sub-folders
  (one level; PRESETS and dot folders skipped), `MY EFFECTS` (the data folder, its sub-folders
  as groups), `OPENED`; sorted by `CFX_sort_key$`. The list shows `<optgroup>` headings.
- **Menu rows** (`CFX_menu_register 9` from MENUBAR_init, include time - local arrays only,
  `CFX_MENU_PATH()` in MENUBAR.BI): a submenu per group, a row per effect, actions
  `CFX_ACT_ITEM0` 3200 + n - 1 (up to `CFX_MENU_MAX` 120), each also a palette command
  "Effect: GROUP > NAME...". A row -> `CFX_open_menu n` -> `CFX_open_path(path)`: the dialog
  ALONE (`CFX.alone`: no side column, `CFX_SIDE_W` narrower, title "GROUP: NAME", LOG in the
  bar). Rows are made at startup only.
- **The run**: `CLAY_fx_start%(path, vals, inImg, preview)` saves INPUT to
  `<cache>/CODE/<hash>/fx-in-p|f.png`, OUTPUT `fx-out-p|f.png`, compiles when there is no
  binary, runs. `CLAY_fx_vars`: the current layer's vars, then OUTPUT / INPUT / PREVIEW,
  `DO_CW` / `DO_CH` = the INPUT's size, `S_*`, the form's values. One job at a time: an
  effect job and a layer job share `CLAY_JOB`; `CLAY_job_poll` (split from `CLAY_tick`)
  is what the modal dialog calls. Result: `CLAY_FX_STATE` DONE + `CLAY_FX_IMG`, or FAIL +
  `CLAY_FX_ERR` / `CLAY_FX_LOG`. `CLAY_fx_cancel` kills it.
- **The dialog** (action `CLAY_ACT_EFFECT` 2947, EFFECTS > CODE EFFECT..., last in the menu
  so the QA row indexes stay): two UX forms - the frame (`CFX_frame_html$`, form id CFXDLG:
  the effects LIST, OPEN / NEW / EDIT / LOG, the PREVIEW canvas, `#FXBOX`, PRESET / SAVE /
  DEL / BEFORE, status, CANCEL / OK) and the effect's own `'$UX:INPUT` form drawn into
  FXBOX's box. The mouse goes to the form under it (a press holds it); keys to the form
  being typed in, except Enter / Esc in the LIST (OK / CANCEL) and Esc in an effect field
  (lets go of it first) - a form answers "taken" for every key while focused.
  The frame is remade when the preset list changes (`CFX_pr_key$`); `UX_focus%` keeps the
  LIST's keyboard across that, or Down Down Down stops after one.
- **INPUT**: the current layer (apron-aware) or the selection's box (`IMGADJ_sel_bbox%`);
  TEXT / GROUP / SYMBOL_CHILD / CLIP / CODE layers refused. Preview: whole when <= 640x480
  (`CFX_PV_MAX`), else a 480x360 centre crop with PREVIEW 1; debounced 0.15 s. OK reuses
  the preview's output when it was whole with the same values, else a full run, then
  `IMAGE_ADJ_apply_spatial` (one undo step, clip-to-selection, `FX_PENDING_ACTION`
  -> REDO LAST EFFECT = `CFX_repeat`, a blocking run with the last values, no dialog).
- **Presets**: `<data>/EFFECTS/PRESETS/<form id>/*.uxp` (DEFAULT first), `.last` = the
  values last used (also kept in `CFX_LAST_VALS` for the session).
- **QA**: `QA/tests/code-effect.sh` (scratch data dir with QAFILL + a BROKEN effect),
  `code-effect-menu.sh` (one effect alone through the palette, MY EFFECTS, the kit copy,
  CLOUDS applied), `code-effects-shipped.sh` (every shipped effect compiled 4 at a time + run
  on a test picture, its form id + factory presets, WOOD / GLASS applied in DRAW); the dialog writes `<DOCK_DUMP>.codefx`: `CFX 1 cur NAME n hasfx`,
  `CFXG alone group`, `CFXJ job okWait
  pvOut pvFull`, `CFXS status`, `CFXP preset count`, `CFXV NAME=val`, `CFXB ID x y w h`
  (viewport px = `(ctx.x + x) * ctx.fs / displayScale`, as `NEWIMG_qa_ctl$`); `CFX 0` when shut.
- **Action ids**: SEAS's seasonal rows took 2930-2999 and its CASE range
  (`SEAS_ACT_TOGGLE TO SEAS_ACT_ITEM0 + SEAS_MAX - 1`) came before LAYER PROPERTIES'
  (2946) and this one's in `CMD_execute_action`, so neither reached its own CASE; the rows moved to
  3100-3169 (2026-12-15). The duplicate-CASE audit cannot see overlapping ranges.

## DRAW STRING layers (`CLAY_KIND_DRAW`; PLANS/DRAW-STRING.md)

A code layer whose `CLAY(k).kind = CLAY_KIND_DRAW` holds one QB64 `DRAW` string (its
LAYER PROPERTIES value `SRC`) and is drawn in DRAW's process: `TOOLS/DRAW-STR` (`DSTR_`,
pure) reads the source (plain string or `"..." + VARPTR$(n)` expression) exactly as
`sub_draw` would and refuses what QB64 would error on; `TOOLS/DRAW-STR-RUN` (`DSTRX_`)
turns its slot marks into real `VARPTR$` of `DSTRX_N1..N24` / `DSTRX_S1..S8` and calls
`DRAW` on a clear canvas-size 32-bit image, placed by `CLAY_put_image` (shared with
`CLAY_job_done`).

- **No job, no file, no trust.** `CLAY_tick` draws queued DRAW-kind entries at once (any job
  state); `CLAY_may_run%` is TRUE; trust lists, `CLAY_src_now$`, EDIT / EMBED / LOG skip them
  (`CLAY_menu_enabled%` greys those). `CLAY_load_check` always redraws one (the palette may
  differ). `CLAY_schedule`: resize, frames (with keyframes), palette change (`DSTRX_PAL_SEEN`,
  COLORS=PALETTE only) - no directives, AUTO, EVERY.
- **The kind is saved twice:** `CLAY_state$` ends with `MKI$(kind)` (undo / redo), `drCd`
  version 4 appends `MKL$(id) + MKI$(kind)` per layer (an older DRAW keeps the pixels and
  calls the layer a broken code layer).
- **The form** is written by DRAW (`DSTRX_form_file$` -> `<cache>/CODE/FORMS/DRAW<id>/DRAWSTRING.html` (`FORMS-N` in DRAW N: `INSTANCE_own$`)
  + a stub `.draw.bas`); `LPP_source_file$` / `LPP_form_key$` hand off to it. The key is the
  variables' names + kinds, so typing a new `VARPTR$(x)` adds an input - but `LPP_sync` keeps
  the form while `LPP_typing%` (remaking it would drop the focus mid-word).
- **The Move tool moves its start** (X / Y, at the current frame's key with keyframes):
  `DSTRX_move_hold` from `MOUSE_dispatch_tool_hold` (before the code-layer refusal; it must
  NOT set `UI_CHROME_CLICKED` - that skips the rest of the drag), `DSTRX_move_end` at the top
  of `MOUSE_dispatch_tool_release` (one undo step), `DSTRX_nudge` from the Move tool's bare
  arrows in `KEYBOARD.BM`. QA dump: `CLAY ... (DRAW@x,y)`.
- **The form** is a two-column table (`.ux-row`: label column as wide as the longest label,
  fields `flex: 1`; section heads are rows, not fieldsets, so nothing indents the column),
  DRAW a `<textarea>`: `SRC` comes back escaped (`UX_value_esc$`) - read it with `DSTRX_src$`.
  `DSTR_parse%` takes line breaks as spaces and a `'` comment to its line's end.
- **RANDOM bounds**: `DSTRX_number$` writes `random-min` / `random-max` (UX library) so RANDOM
  never throws the drawing off the canvas; COLORS is `random="off"`.
- **Factory presets** `ASSETS/PRESETS/CODE-LAYERS/DRAWSTRING/*.uxp` (seeded per name by
  `LPPR_seed`; no X / Y, no DEFAULT). `LPP_apply_vals` keeps a preset's `V_` keys the current
  form lacks (`DSTRX_keep_vars$`), so the form grows their inputs. Preset matching
  (`PENPR_matches%`) is order-blind: a preset's lines need only be among the values.
- **`VARPTR$` costs a translate pass per statement** that first puts a variable in
  conventional memory: keep every `VARPTR$` in `DSTRX_vp$`'s single statement
  (DEV/UPSTREAM.md `varptr-passes`).

### The DRAW STRING panel (phase 2: `GUI/DRAW-STR-PANEL`, `DSP_`)

A dock panel (`DP_DRAWSTR` 20, "drawstring", a bottom row by default - `DOCK_drawstr_place`;
View > DRAW STRING = `DSP_ACT_PANEL` 2952, `CFG.DRAW_STRING_PANEL` / `_SCALE`, `REGION_DRAWSTR`
45) that shows while a DRAW-kind layer is current. Three layers, the first two DRAW-free so a
PLAY (MML) editor can reuse them:
- `TOOLS/STR-LANG` (`SLX_`, pure): per-char group (`SLX_CLS`) + token id (`SLX_TID`), tokens
  `SLX_TA/TB/TG/TK`, `SLX_set_error` (underlines the token at a place), `SLX_BYTES`.
- `GUI/STR-EDIT` (`SED_`, `SED_OBJ` passed in): word-wrapped code editor in `_FONT 8` -
  `SED_key%` (caret / selection / clipboard / word moves; Ctrl+Z / Y and Tab NOT taken),
  `SED_press` / `SED_drag` / `SED_wheel`, `SED_render(ed, litTok)` (colours `SED_colour~&` from
  the `STRED_*` theme keys - `STRED_HOVER` / `STRED_SELECT` behind the text -, zigzag error underline, caret blink). It reads `SLX_` only when
  `SLX_SRC = ed.txt`.
- The language: `DSTR_lex` / `DSTR_lex_draw` (TOOLS/DRAW-STR, the checker's reading), the
  help `DSTR_explain$`, the card `DSTR_ref$` / `DSTR_ref_row%` (`DSTR_REF_ROWS` 12).
- The host `DSP_`: `DSP_frame` after `LPP_frame` (press via `DSP_click%` -> `gotPress`, drag,
  hover, `DSP_apply` = write `SRC` + `DSTRX_render` at once, commit after `DSP_PAUSE` 1.5 s /
  Esc / click away / Ctrl+Z,Y / layer change); `DSP_sync` adopts an outside `SRC` change
  (undo, LAYER PROPERTIES, a preset) and drops its pending step; `DSP_forget` from
  `CLAY_new_document`. One `CLAY_record` per burst, skipped when `src = beforeSrc` (the whole
  `CLAY_state$` always differs: `ctime`). Keys: `DSP_key%` (DRAW.BAS + KEYBOARD's post-render
  loop), `DSP_typing%` -> `CTX_TEXT_ACTIVE` and KEYBOARD's early exit.
- QA: harness pins `DRAW_STRING_PANEL=FALSE`; `draw-string-panel.sh` turns it on. Dump
  `DSP vis x y w h layerId focus` (0 / 1), `DSPE`, `DSPG x0 y0 cw lh` (hover a char:
  `x0 + i*cw`), `DSPS caret anchor top lines cols rows bytes edits`, `DSPT` text, `DSPR a b msg`,
  `DSPH` help, `DSPL` card row, `DSPC`.

### Step-through + bare VARPTR$ (phase 3, PLANS/DRAW-STRING.md)

- Bare `VARPTR$`: `DSTR_parse%` takes a term that is neither `"..."` nor `VARPTR$` as DRAW
  text (`DSTR_bare_end&` / `DSTR_bare_last&`), and terms with no `+` between are joined.
- Steps come out of `DSTR_compile%`: `DSTR_FLAT` (X substrings inlined - `DSTR_emit`; the X
  letter and its call mark stay out of it), `DSTR_FLAT0` (the start), `DSTR_STEPS` records
  `DSTR_STEP_FLAT/DEPTH/A/B/TXT/SUB/TA/S/C` (`DSTR_step_rec`, after each command; B / N fold
  into the next move via `pfx`). **Any compile overwrites them** - other layers' renders too:
  read them right after `DSTRX_compile%` of the layer you mean (`DSP_step_load%`).
- `DSTRX_STEP_ID` (historyId) / `_H`: `DSTRX_render` calls `DSTRX_step_paint` - whole
  picture ghosted to `DSTRX_GHOST`, the first h steps solid, pen from `POINT(2)/(3)` ->
  `DSTRX_PEN_X/Y/TA/S/C`. The ghost IS the layer's pixels while stepping, so
  `CMD_execute_action` wraps every top-level command in `DSTRX_step_pause` / `_resume` (the
  layer drawn whole meanwhile - an export, Copy Merged, a merge see the whole drawing) and
  `DRW_save` calls `DSP_step_end`. Code that reads layer pixels OUTSIDE a command (a QA hook,
  a timer) still sees the ghost.
- A layer drawn frame by frame (`DSTRX_frames%`: keyframed, or REVEAL with frames) steps on
  `ANIM.current` only, with that frame's values; `DSP_step_load%` compiles
  `DSTRX_cur_vals$(k)`, which also sets `DSTRX_STEP_OX / OY` = that frame's cell. Steps are in
  cell px: **add the offset** wherever steps meet the canvas (outline / labels: `ex = dx +
  OX * z`; mouse: `MOUSE.X - OX`). `DSTRX_sheet_watch` re-draws the stepped layer when the
  frame changes.
- `DSTRX_turtle dx, dy` in SCREEN_render after FILL ADJ (only for the current, visible layer).
- Panel: transport row `DSP.ty` over the help line, buttons `DSP_BX/BW`, track `DSP.kx/kw`,
  `DSP_hot%` (-1 = track), `DSP_transport b` -> `DSP_step_target&` -> `DSP_step_go h`;
  `DSP_play_tick` in `DSP_frame`; `DSP.playing` in DRAW.BAS's `QASYNC_note`. The lit step is
  `SED_OBJ.markA/B` (theme `STRED_STEP`). Help text computed when the steps are fresh
  (`DSP.stepHelp` via `DSP_step_mark`). F10 / F11 / F5 (+ Shift) in `DSP_key1`.
- QA `draw-string-step.sh`; dump `DSPX stepping h n playing speed markA markB penX penY angle`,
  `DSPB i x y w h` (1 |< 2 < 3 > 4 IN 5 OUT 6 >| 7 PLAY 8 STOP 9 - 10 +), `DSPK` the track.

### Phases 3 (rest) - 7 + extras (2026-12-22; PLANS/DRAW-STRING.md has the list)

Actions 2953-2961 (`python3 DEV/check-action-ids.py` before taking another):
2953 REC, 2954 COPY AS QB64, 2955 EXPORT .draw.bas, 2956 IMPORT from a program, 2957
CONVERT TO DRAW STRING (trace), 2958 NEW FROM SVG, 2959 LABELS, 2960 INTO TEXTMODE, 2961
LINK TO A FILE. Pure code in `TOOLS/DRAW-STR` (`DSTR_pen_*`, `DSTR_rec_*`, `DSTR_qb64$`,
`DSTR_scan_bas%`, `DSTR_trace$`, `DSTR_svg$`, `DSTR_link_pick%`), DRAW's side in
`TOOLS/DRAW-STR-RUN` (`DSTRX_`), panel bits in `GUI/DRAW-STR-PANEL` (`DSP_`).

- **Values the form must show**: `LPP_sync` writes the form's values back over `CLAY_VALS`
  (`CLAY_VALS(k) = LPP.vals`), so a value with no input in `DSTRX_form_file$` is lost the
  first time the panel makes its form. A new layer value = a new form row (`LINK`,
  `LINK_DRAW`, `REVEAL`, `REVEAL_N` all are).
- **CLI**: `DSTRX_CLI_SET` (every `--draw-string-set`) goes to EVERY `--draw-string` layer of
  the run; `--draw-string-svg` / `-import` / `-trace` layers come first and get none.
  `--draw-string-set LINK=FILE` reads the file at once (`DSTRX_link_load%`) - the batch
  export can come before the first `CLAY_tick`.
- **Link** (`DSTRX_link_tick`, CLAY_tick, every `DSTRX_LINK_POLL` s): `DSTRX_LINK_KEY(k)` =
  LINK + CHR$(0) + LINK_DRAW last read, `CLAY(k).stamp` = the file's `gj_file_stamp`
  (unused by DRAW kind otherwise). Reset in both `CLAY` entry clears. The read is no undo
  step; an undo that brings back an older SRC stays until the file changes again.
- **Text mode** (`DSTRX_to_textmode%`): keys the grid as `TM_stroke_key` does (it only acts
  for CURRENT_LAYER + some tools, so it is done by hand: `TM_KEY_SLOT / LI`, `TM_IMG_OK =
  FALSE`, `TM_render`), copies, lays the picture, `TM_hb_commit%`, `TM_stroke_unkey`.
- Dumps: `DSLK slot string` (a linked layer), `DSRV slot n1 n2 ...` (lit px per cell),
  `DSPN on n first...` (labels). `DSPX`'s stepping field is 1 / 0 (not -1).
- **Theme Edit** (2026-12-22): the panel registers CODE EDITOR / REFERENCE CARD / HELP LINE
  in `DSP_render`; the strokes and labels are drawn into the *cached scene*, and
  `SCRN.CANVAS&` parts are dropped every render, so their renders only store a box
  (`DSP_TE`) and `DSP_theme_seen` (right after `SkipToPointer:`) gives them each frame.
  Colours: `STRED_STROKE / HANDLE / LABEL_BG / LABEL_FG` on the canvas. Test `draw-string-theme.sh`
  (a copied theme opened with `--theme-edit --theme-name`; the inspector shown only at
  the end - shown, it takes the typing).

## Entry points

Layer > NEW CODE LAYER... (2940, a picker; a new name is made from the template and opened
in the editor), File > Open (both dialogs) / the command line → a new document
(`CLAY_open_document%`: `'$DRAW:SIZE` else the NEW IMAGE default size; stays untitled),
File > Import Image and a drop (`DROP.BM`) → a layer in this document (a drop whose result is
a new window opens it there). The right-click items act on the row clicked; the LAYER menu's
on the current layer (greyed otherwise).

## Testing

- Unit: `cd QA/unit && ~/git/qb64pe/qb64pe -m -w -x -o code-layer-unit.run code-layer-unit.bas && ./code-layer-unit.run`.
- A sample through DRAW without a GUI session: `./DRAW.run SAMPLES/CODE-LAYERS/PLASMA.draw.bas --export /tmp/p.png`
  (under Xvfb; the export waits for the render).
- GUI: `QA/tests/code-layer.sh` (command line, button tooltip + click, refused stroke,
  RASTERIZE + undo, a drop that does not compile, Ctrl+O / Import Image / Alt+O dialogs;
  scratch `DRAW_DATA_DIR` so the trust list is never the user's). Dump lines (`CLAY_dump$`,
  GUI/DOCK): `CLAYJ job renders trusted pending`, `CANVAS w h crop unsaved`, `CLAY slot state busy embedOn W H file|error`;
  the TIP line carries the button's tooltip text (source 18). Never run a test DRAW on the user's desktop - Xvfb, muted.
