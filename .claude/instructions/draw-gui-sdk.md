# DRAW GUI SDK (branch `draw-gui-sdk`)

The plan, its 26 decisions and the milestone list are in `PLANS/DRAW GUI SDK.md`. This
file is the working guide to what is built so far: M0 (spec, browser kit), M1 (the
library) and M2 (code-layer inputs). Read the plan's section 2 (architecture) before
changing the library / host split.

## The pieces

| Where | Prefix | What |
|-------|--------|------|
| `includes/QB64_GJ_LIB/UX/` (QB64_GJ_LIB branch `ux`) | `UX_` (BASIC), `uxr_` (C) | The library: forms written as HTML + CSS, converted on load to RmlUi's RML, drawn by RmlUi 6.3 into a QB64 image. **Nothing DRAW-specific** (decision 21) - paths, `.draw` chunks, theme keys and actions are the host's |
| `UX/native/` | `uxr_` | C++: `ux_rml.cpp` (forms, render, input), `ux_convert.cpp` (HTML -> RML, the BASIC expression language), `ux_source.cpp` (`'$UX:` lines -> a default form), `ux_model.cpp` (values), `ux_events.cpp`, `ux_host.cpp` (asks), `ux_check.cpp`, `ux_sheet.cpp`. `rmlui/` is vendored from the fork `grymmjack/RmlUi` tag 6.3 (`vendor.sh`) - never hand-edit it |
| `UX/UX.BI` / `UX.BM` | `UX_` | The BASIC API (table in `UX/README.md`) |
| `UX/UX-HOST-DEFAULT.BM` | `UX_host_*` | The default host for a standalone program |
| `GUI/UX-DRAW.BI/BM` | `UXD_` + `UX_host_*` | DRAW's host (the adapter): included **instead of** UX-HOST-DEFAULT.BM in `_ALL.BM` |
| `GUI/LAYER-PROPS.BI/BM` | `LPP_`, `LPPR_` | The LAYER PROPERTIES dock panel (`DP_LAYERPROPS` 19): the current code layer's form |
| `TOOLS/CODE-LAYER-RUN` | `CLAY_VALS(k)` | Each code layer's values (`NAME=value` lines), handed to its program |

## Building

`make` runs `includes/QB64_GJ_LIB/UX/native/build.sh` first (incremental; writes
`native/libux_link.a` + `native/ux_link.bi`, neither in git). RmlUi's first build takes
minutes ([macOS] ~220 s on the mac). Windows: `QB64PE=<qb64pe folder>` so it uses that
MinGW. The library's own tests: `includes/QB64_GJ_LIB/UX/TEST/run.sh [NAME...]` -
headless `$CONSOLE:ONLY` programs, exit code = failures; run them after any library
change (they pass on Linux, macOS and Windows).

## The library by itself (2026-12-20)

`UX` is meant to be used without DRAW; keep it that way (`DEV/ux-purity-check.sh`, run by make).

- **Examples**: `UX/SAMPLES/CONTROLS/` has one page + one program per control, listed in
  `index.txt`; `all-controls.html` is made from them. `UX/UX-SANDBOX.BAS` = all of them in one
  program, `UX/UX-EXAMPLE.BAS` = a small real tool. Docs: `UX/README.md`, `UX/docs/CONTROLS.md`
  (every control), `docs/SUPPORT.md` (what HTML / CSS works), `docs/SOURCE-FORMS.md`.
- **A new or changed control**: its page + program + `index.txt` line + `CONTROLS.md` section,
  then `UX_TEST_UPDATE=1 TEST/run.sh UX-CONTROLS` (writes `docs/controls/*.png` and
  `all-controls.html`) - look at the pictures. `TEST/samples.sh` builds and starts every
  sample (Linux: under Xvfb).
- **The unified include** (`_GJ_LIB.BI` / `.BM`) brings UX in only with `$LET GJ_LIB_UX = TRUE`
  before it (no comment on a `$LET` line - "Invalid value"); `GJ_LIB_UX_OWN_HOST = TRUE` leaves
  out `UX-HOST-DEFAULT.BM`. DRAW includes the UX files directly, not through it. Theme pictures:
  `UX/docs/themes.png` + `docs/themes/<theme>.png` (the sandbox's `UX_SANDBOX_SHOT=file` + `UX_THEME`,
  under Xvfb; never a page that shows a home path, e.g. BROWSER).
- **Windows builds without Git Bash**: `native\build.bat C:\path\to\qb64pe` (`windows.mk`);
  DRAW's make and CI keep using `build.sh`.
- **CSS RmlUi would draw wrong or drop silently** (box-shadow, filter, gradients, masks) is
  taken out and reported by the converter (`ux_color.cpp: css_not_drawn`); color names and
  `rgb()` / `rgba()` are rewritten there too (RmlUi reads alpha as 0..255).
- **No attribute may start with `data-for-` / `data-if` / ...** for our own use: RmlUi takes it
  for a data binding (a dialog named like a value lost its backdrop).
- **The scale** (`UX_set_scale`, 2026-12-20): the converter writes every CSS `px` as RmlUi's `dp`
  (`css_px_to_dp`) and each context's dp ratio is the scale; built-in QB64 fonts are drawn k times
  larger in `UX_font_add`, faces are dropped on a change. C++ that sets a length from the form's
  own numbers multiplies by `ui_scale` (window x= / y=, tooltip offset, thumbs); from the mouse
  or boxes it stays px. DRAW scales its whole window, so `GUI/UX-DRAW.BI` calls `UX_set_scale 1`
  (a `UX_SCALE` in the environment would grow forms twice).
- **Themes** (`UX_theme%`, 2026-12-20): `UX/THEMES/*.css` are `--ux-*` sets, `UX_let` each one
  (comments stripped first), then `UX_restyle` reloads every open form from its stored
  src / dir / isText, draws it once (an on-mouseover= under a still mouse runs then) and puts its
  values back. They only reach a form through the default `UX_host_var$`; DRAW's answers from its
  own theme, and `GUI/UX-DRAW.BI` sets `UX_THEME_SET = -1` so a `UX_THEME` in the environment is
  never even loaded. Mouse statements: `on-mouseover=` / `-out` / `-down` / `-up` / `-dblclick` /
  `-focus` / `-blur` are RmlUi `data-event-*`; the `hover` attribute (`data-hover`) gives
  `UX_EV_HOVER` ENTER / LEAVE from `ux_events_hover`. Tests `UX-STATES`, page `states.html`.
- **Drawing only what changed** (2026-12-20): `uxr_form_render` turns the recorded command list
  into items (`Render::items`: a key = geometry + texture **content** hashes + offset + scissor +
  transform + mask state, and a pixel box). RmlUi rebuilds untouched text with new handles, so
  keying on handles made the whole window dirty. Items that differ from the last frame give boxes
  (`changed_boxes`, merged to <= 8), each cleared + rasterised + converted on its own; geometry
  outside the box is skipped. A CANVAS repainted in place marks its texture (`texDirty`), no
  longer forcing a whole frame. A dst other than the last one gets a whole copy. Boxes add up in
  `pending` until `UX_put_changed%` puts them (`UX_dirty_box&`, `UX_dirty&`); a forced render
  (`force` = -1) adds the whole form - `TEST/UX-DIRTY` clears it after its reference draw.
  Sandbox at 2x: idle 59% -> 8% CPU, a hover 30-90 ms -> 1-4 ms. DRAW still `_PUTIMAGE`s the whole
  form each frame (it repaints its screen), but gets the raster savings. Never draw on a form's
  image: only the changed boxes are repainted.
- [Windows] RmlUi keeps a drive as `C|/...` in its addresses; `doc_url` (`ux_rml.cpp`) makes
  that, else every relative `<img>` of a form on a drive is missing (shipped broken until
  2026-12-20: the tests did not look at the log - UX-CONTROLS does now).

## The host contract (why `UX_host_*` exist)

C++ cannot call BASIC. A form load is first a dry run (`uxr_form_prepare`) that records
**asks** - fonts, images, variables, colours, host values - which `UX_host_answer_asks`
answers by calling the program's `UX_host_*` functions; the real load then uses the
answers. Answers are cached until `UX_host_forget` (DRAW forgets everything when the
theme changes: `UXD_theme_changed%`). Events (`UX_host_status`, `_sound`, `_action`,
`_value_set`) are BASIC calls made while polling.

DRAW's answers (`GUI/UX-DRAW.BM`):

- fonts: `DRAW` = the menu font; `QB64 8/14/16` = the built-ins; a file = the theme's
  FONTS folder or `THEME_font_path$` (bold / italic siblings by name); DRAW's bitmap / CBF
  fonts by their font-list name (Rick 2026-12-21: no prefix) - `UX_host_glyph&` hands the
  library one glyph at a time (`FONT_bitmap_glyph&`, CP437 past ASCII via `_MAPUNICODE`) and
  `UX_font_add_glyphs%` builds the atlas at whole-number scales of the glyph height, ink =
  alpha > 127 (a CBF draws in the text colour); a TTF in the list by name too (`UX_host_font&`,
  bold / italic siblings); QA `ux-bitmap-font.sh`, library `TEST/UX-GLYPHS.BAS`
- images: `theme:NAME` = `ASSETS/THEMES/<theme>/IMAGES`, else DEFAULT's
- vars: `ux-*` = the theme mapped onto the form's CSS variables (bg = PANEL_bg, fg =
  PANEL_label_fg, field, border, button, accent = PANEL_slider_fill ...; the font and
  row height from the menu font); `theme-<key>` = any theme key (`THEMEP_get$`); `DO_*` /
  `DL_*` = the code layer vars (`CLAY_vars_build`)
- colours: `fg`, `bg`, `pal-N`, theme colour keys; host values `FG` / `BG` (setting FG
  updates `PAL_FG_IDX%` / `PAL_FG_IS_TRANSPARENT%`)
- status -> `UX_STATUS` (the status bar shows it), sound -> `SOUND_play` by category,
  action `cmd:N` / `cmd:NAME` -> `CMD_execute_action`

Surface helpers `UXD_update%` / `UXD_put` / `UXD_mouse` / `UXD_wheel` / `UXD_key%` save
and restore `UX_CUR`, so a panel never leaves another form current.

## The LAYER PROPERTIES panel

- **Shown** when `CFG.LAYER_PROPS_PANEL` (default TRUE, View > Panels) and the current
  layer is a code layer. Placed under the Layers panel (`DOCK_layerprops_place`).
- **The form** (`LPP_make`): `UX_from_source%` of the layer's source - its `'$UX:INPUT`
  lines, its `'$UX:FORM` block, or a `NAME.html` / `.css` sidecar. An embedded source
  with no file is written to `<cache>/CODE/FORMS/<layerId>/<its own name>` (`FORMS-N` in DRAW N) (the name
  matters: a default form's id is the file name). `LPP_form_key$` = path + file stamps
  of the source and sidecars: any edit makes the form again; so does a theme change.
  Wrap `UX_from_source%` in `_DEST 0` (it draws).
- **Values**: `CLAY_VALS(k)`. `CLAY_vars_build` adds them as `DRAW_<NAME>` env vars and
  `@NAME@` (upper-cased; a built-in var's name is left out and the panel notes it - Rick
  2026-12-21: form values share `DRAW_<NAME>`, no `DRAW_IN_` prefix).
  A change -> `CLAY_refresh` (queued: no compile, the newest values run next).
- **Its pages by name** (VIEW > PANELS: 3D, FILL AND STROKE, RIP, TELETEXT, SHADER, CODE, LIVE EFFECTS,
  SLICES): `LPP_page_do` / `LPP_page_shows%` / `LPP_page_of%`, actions 2970-2977. **A new page (layer kind)
  gets an `LPP_PG_*` and a row there**; QA `view-menu-layer-panels.sh`.
- **Input**: `LPP_frame` (DRAW.BAS, after `MOUSE_input_handler`) feeds the mouse while
  over the form or while a press that began on it is held (`LPP.held`); ignores the
  mouse while a dock menu is open. `LPP_key%` (right after `_KEYHIT` in DRAW.BAS)
  drains every waiting key into a text field being edited; `KEYBOARD.BM` returns
  early and `INPUT.BM` reports `CTX_TEXT_ACTIVE` while `LPP_typing%`.
- **Value keys** (Rick 2026-12-14: forms follow DRAW's universal value controls):
  `LPP_make` calls `UX_value_keys TRUE`. The library does it (`ux_events.cpp`):
  wheel over a range / number box / the `.ux-output` beside a range = +/-step (Shift
  x10), over a select = the choice before / after (an open select list still scrolls);
  middle-click = the binding's first value (`ux_model_default_text`, else `default=`) - on a
  COLOR (swatch or field), a `role=segmented` row (the converter puts its value's name in
  `ux-seg=`; the button with the default value is clicked) and a check box too (`middle_reset`),
  a double-click on a range's track the same; a double-click on its `.ux-output` queues
  `UX_EV_ASK` -> `UX_poll%` calls `UX_host_ask$(label, value)` (DRAW: the "Enter Value"
  box) -> `uxr_form_answer` (clamped, snapped). Each is a CHANGE at once (so one undo
  step). Double-clicks are timed in the capture phase on mousedown: a slider's track
  takes the press, so RmlUi's own `dblclick` never fires there.
- **The widget hosts (M3)** follow the same ASK shape - a click queues an event, `UX_poll%`
  calls the host, `uxr_form_answer` sets the control (one CHANGE): COLOR's swatch ->
  `UX_host_pick_color$` (DRAW: `DRAW_pick_color&`), FILE / FOLDER's browse ->
  `UX_host_browse$(kind OPEN|SAVE|FOLDER, label, value, accept= patterns)` (DRAW:
  `DRAW_open_file$` / `DRAW_save_file$` / `DRAW_choose_folder$`), a KEYBIND's key ->
  `UX_host_keyname$(code, mods, name$)` (DRAW: `SHORTCUTS_modstr$` + `SHORTCUTS_keyname$`,
  upper case). A host answer of `""` leaves the control alone. Every DRAW modal here hides
  the pointer and calls `MOUSE_cleanup_after_dialog` like the rest of DRAW's dialogs.
  Tooltips (`title=`, `div.ux-tip`), popup menus (`<menu id>`, `menu=` / `contextmenu=`)
  and LIST (`<select size>` / `multiple`, `div.ux-list`) are drawn by the library itself.
- `reorder="NAME"` on a container: its children are dragged by a `.ux-grip` inside them, the library draws the
  drop line, the host gets `UX_EV_ORDER` (value "from to", 1 = top) and puts its own data in order and makes the
  form again. First user: the live effects lanes (`GUI/LAYER-FX-PANEL`).
- **Values the form sets itself** (a segmented button, an `on-click` statement, a menu's
  check item) queue no
  CHANGE event: `LPP_poll` also checks `UX_changed$` (the model's own list).
- **Kept**:
  - `.draw`: `drCd` chunk **version 2** = the v1 entries + a trailer of
    `MKL$(layerId) + CLAY_lp$(vals)` per entry (a v1 reader stops before it);
    **version 3** adds a keyframes trailer after it (`MKL$(layerId) + lp(CLAY_lanes$)`).
  - undo: `CLAY_state$` ends with the values; `LPP_poll` takes the state before the
    first change of a gesture (`LPP.before`), `LPP_commit` records one
    `HISTORY_KIND_CODE` step when the gesture ends (mouse up and not typing, layer
    change, preset). `CLAY_history_apply` re-renders when the values differ; `LPP_sync`
    pushes `CLAY_VALS` into the form whenever it differs from `LPP.vals`.
    `CLAY_new_document` calls `LPP_forget` (an edit in progress belonged to the old
    document).
  - presets: `<data>/CODE-LAYERS/PRESETS/<form id>/*.uxp` via `UX_preset_*`; the
    right-click menu borrows the dock menu (`DOCK_UI.menuLpp`, `LPP_MENU_NEXT`);
    DEFAULT lists first and seeds a new layer's values (then queues a render: the
    first one may have run without them).
- **QA dump** (`DOCK_DUMP`): `LPP vis x y w h hasForm layerId`, `LPPP <presets folder>`,
  `LPPV NAME=value`, `LPPB NAME x y w h` (viewport px - click targets), `LPPO NAME x y w h`
  (the value beside a slider), `LPPM` / `LPPN`, `LPPC preset amount count dropdown`,
  `LPPX ID x y w h` (the bar: PRESET SAVE REN DEL AMOUNT GO).
- **The bar** (UX-31, Rick 2026-12-14): a second UX form (`LPP.bar`, `LPP_bar_html$` -
  markup, value keys on) over every form: PRESET dropdown (the preset the values are,
  `LPPR_CUR` via `LPPR_scan` after each commit / apply / sync - not per slider tick) +
  SAVE / REN / DEL (`LPPR_menu_do`, `LPPR_ACT_RENAME` = `NAME` the file), RANDOM
  [AMOUNT 0-100 step 5] GO (`LPP_randomize` = `UX_random_values$` -> `LPP_apply_vals`,
  one undo step; `CFG.LAYER_PROPS_RANDOM`, saved when the mouse lets go). Made again when
  the preset names change (`LPP_bar_key$`). `LPP_frame` routes the mouse to the bar or the
  form (`LPP.heldOn`), `LPP_wheel%` by y. Library: `UX_random_values$` (`random="off"`).
  QA `code-layer-bar.sh`. A dropdown's list cannot draw past its form, and the bar's form is
  two rows: while the list is open (`LPP.drop`, the library's `UX_drop_box&`) the bar's form
  reaches down to the panel's end (`LPP_bar_update%`), the list is drawn last, over the form
  (`LPP_bar_draw`), and the bar has the whole panel's mouse; Esc / a press off the panel
  closes it (dump `LPPX LIST`). `--ux-accent-fg` is picked for contrast (`UXD_on_accent~&`).
  The qa-harness pins `LAYER_PROPS_PANEL=FALSE` so older layouts stay put; a test
  that needs it passes `--option LAYER_PROPS_PANEL=TRUE`.
- **Presses it was given only** (2026-12-14/15): `LPP_frame` takes the mouse on a button
  that went down this frame (`pressed`, a STATIC `oldB`), and a LEFT press only when the
  mouse pipeline handed it over this frame (`LPP_click%` sets `LPP.gotPress`; MOUSE.BM
  calls it before `LPP_frame` runs). The dock menu acts on the press and closes in that
  same frame, so the edge alone was not enough: the press that picked a presets-menu row
  ticked the RED checkbox under it (code-layer-inputs.sh: a preset made two undo steps).
  A panel that drives its own widget from raw `MOUSE.B*` needs the same hand-off.
- **Keyframes** (UX-35, `PLANS/CODE-LAYER-KEYS.md` "as built"): while the document has
  frames, a gutter (`LPP_GUT`) left of the form with a diamond per keyable value
  (`LPP_keys_scan`: range / `ux-number` / checkbox / a select or radio group = a held CHOICE lane by its place in `UX_choices$`, `CLAY_LN_OPTS`; `ANIM_XL_key_glyph`; dim = one value,
  outline = animated, filled = a key here); a click = `LPP_key_click` (key here / take
  it away, one undo step). Keyed, the form shows `CLAY_vals_at$` at the current frame
  (`LPP.src`); a change keys the current frame (`LPP_take_vals%`, presets / RANDOM too).
  The model + per-frame render are CLAY's (`CLAY_LN_*`, `drCd` v3, `FRAME` / `FRAMES`
  vars); the X-sheet shows the lanes (`CLAY_XL_BASE` ids, `ANIM_XL_*` dispatch on
  `CLAY_of%`). Dump `LPPK NAME state x y`. QA `code-layer-keys.sh`.

## The UX INSPECTOR (M6)

Devtools for a UX form shown in DRAW. The library's `UX-INSPECT` (`UXI_`, test `UX-INSPECT`)
is the inspector form + its logic (elements from `UX_tree$`, styles from `UX_el_props$`, a
style set with `UX_el_set%`); `GUI/UX-INSPECTOR` (`UXIN_`) is its modal window: the target
form drawn left at its own size (capped 640 x 520), the inspector right (300 px). The pointer
outlines the element under it (`THEME.DIALOG_inspect_hover`), a click picks it (outline
`DIALOG_inspect_sel`); Enter in NAME / VALUE = SET (`UXI_key%` before the form's key); Esc
lets go of a field, then shuts. Opened by **Inspect Form** (action `UXIN_ACT_OPEN` 2948, the
command palette and the LAYER PROPERTIES right-click menu: `LPP.form`) and **F12** in the CODE
EFFECT dialog (the form under the pointer). Styles set there stay on the live form until it is
made again (they are not saved). The hit test uses the tree's boxes (`UXI_at&`), not RmlUi's
`GetElementAtPoint` - that gave 0 inside DRAW (the library test found the element). QA:
`QA/tests/ux-inspector.sh`; dump `<DOCK_DUMP>.uxi` (`UXI 1 n sel hover`, `UXIS`, `UXIA`, `UXIB`,
`UXIF NAME`, `UXIE n x y w h label`, `UXIP name=value`, `UXIX status`; `UXI 0` shut). RmlUi's own
Debugger is vendored and built but not used: it draws inside the form's own context, too small in
a 236 px panel, and needs a font face DRAW's font engine does not give it.

## Settings tabs in markup (M7)

Settings tabs drawn from `ASSETS/UI/settings-<page>.html` by `GUI/SETTINGS-UX` (`SETUX_`):
**every tab** (2026-12-20, branch `settings-ux`): ANIMATION was the first (2026-12-15), then AUDIO, PALETTE,
APPEARANCE, FONTS & TEXT, DIRECTORIES, BROWSER, GRID & GUIDES, PEN CONTROL, TEXTMODE, CODE, PANELS, GENERAL.
The bindings for the later tabs were generated from short specs (key, kind, clamp) - one `get$` and one
`put` CASE per key, the same shape as the hand-written ones.
Each `SETTINGS_render_<tab>` calls `SETUX_page%(ctx, cx, cy, cw, contentH, "<page>")` first; FALSE
(the page did not load - logged once per Settings open) falls through to the BASIC tab, which stays
as the fallback. One form at a time: another tab's page closes the last one and loads fresh.

- **Binding = the input's name.** An input named for a DRAW.cfg key is bound; `SETUX_get$(key,
  found)` gives its value as the form holds it (checkbox `-1` / `0`, numbers, `#RRGGBB`) and
  `SETUX_put key, value` writes `SETTINGS_CFG` (clamped as the old widgets clamped). A new tab = a
  page + one CASE per key in both. Inputs with other names are the page's own.
- **Pull / push.** The form loads when the tab first draws in a Settings session (closed at open and
  close, so it always starts from the shadow); `SETUX_pull` sets each bound value that differs
  (exact compare: `#ff0000` would stay lowercase otherwise). `SETUX_push` writes back **only the
  keys the user changed since the last sync** (`SETUX.last` = the form's values at the last pull /
  push, from `SETUX_formv$`) and sets `pendingChanges`; every other key is then refreshed from the
  config. Before this it wrote every key that differed, so a key derived from another (GRID_SQUARE
  from the grid size, CODE_OPEN_WITH from CODE_EDITOR) went stale in the form and a later push wrote
  the stale value back over the change. `SETUX_sig$` (all bound values) catches a
  change from elsewhere - a button, a reset - and pulls again. OK / CANCEL / APPLY are Settings' own.
- **Buttons**: `UX_EV_CLICK` -> `SETUX_button` by id (`LANE_DEFAULTS`, `SF2_CLEAR`); list each page's
  buttons in `SETUX_buttons$` too, for the QA boxes.
- **A FILE input** opens DRAW's own file dialog (`UX_host_browse$`); its title is the text of a
  `<label>` just before it - a `<span>` there gives the key name instead. The library wraps the
  field in `span.ux-file` (16em): size that span (`.row > .ux-file { flex: 1 1 auto }`), not the input.
- **Input.** The mouse in the content's px (`ctx.mx - cx`), fed while over the content or while a
  press that began there is held (`mb1raw` and `inputArmed`), the middle button too (`mb3raw` -> 4).
  The form has the value keys on (`UX_value_keys TRUE`, as the old widgets): the wheel over a
  slider / number box / dropdown steps it (Shift x10) - `UX_wheel_took%(ctx.mwheel)` TRUE zeroes
  `ctx.mwheel` so Settings does not scroll too; anywhere else the wheel scrolls the tab. A
  slider's value is a number box on the same key (`<input type=number id=p_KEY name=KEY>` after
  the range, `value=` the range's; `p_` = the QA dump's second control on a key) - never an
  `<output>`: a double-click on that asked in a prompt that hid Settings (Rick 2026-12-21).
  It types like a text box and is checked only when left (library `typed_number` / `commit`):
  half a number ("", "-", "1.") leaves the value alone, and the slider on the same value is kept
  from writing its clamped number back mid-typing (a change event is not interruptible - the
  library sets `data-binding-override-value` instead). A press off the form (margins, tabs, background) blurs a
  field (`SETUX.ob` = the press edge).
- **Nothing a host dialog opens may redraw the screen under it.** `SETUX_page%` / `CFX_poll_fx`
  set `UXD.inModal` around `UX_poll%`: the colour picker / ask / file dialogs then skip
  `POINTER_hide_for_dialog` (it ran `SCREEN_render`, and the picker took a half-drawn Settings
  as its backdrop - `UXD_modal_open` / `_close`).
- **Shown only when laid out.** A page just loaded (`SETUX.ready <> SETUX.page`) is sized + drawn
  off the screen until its height stops changing and `UX_draw%` draws nothing new (8 passes at
  most) - the first frame a tab shows is the finished page. A tab click scrolls to the top.
- **Every button edge is a frame.** Settings skips idle frames; a release on a still mouse was
  skipped, so the form never saw it and took the next press for none (no focus / blur, clicks
  felt queued). The modal loop counts any `mb1raw` / `mb2raw` / `mb3raw` change as not idle.
  Keys: `SETTINGS_handle_keyboard` asks `SETUX_key%` first - Esc in a typing field blurs it (so Esc
  after Tab into a number box takes two presses), Enter there puts the value in (checked) and blurs
  it - never OK (Rick 2026-12-21); Enter / Esc otherwise stay OK / CANCEL. A test that types (Tab can
  leave the keyboard in the next field) leaves it with `su_blur` before its Enter = OK.
  The field being typed in is never written from the config (`SETUX_typed$`, skipped by
  `SETUX_push` / `SETUX_pull`): the config holds its value clamped for the live preview ("3" -> 15),
  and writing that back refilled a box as it was erased. It gets the config's value once left. Settings
  idles when nothing moves, so the page asks for frames (`needsRedraw`) while it redraws and 1.2 s
  after a move over it (a tooltip's wait).
- **Resets come from DRAW, not the page.** A middle-click (or a double-click on a slider) puts back
  the control's default; `SETUX_defaults` sets each bound one (`UX_set_default`) on load from the
  factory config (`DLG_DEF_CFG`, `CONFIG_set_defaults`) run through
  `SETTINGS_resolve_shadow_sentinels` - so a "0 = the theme's" key resets to the theme's value
  (the loupe zoom: the DEFAULT theme's 3). A page's `value=` is only what a web browser shows;
  keep it near the factory value (the AUDIO test still checks its sliders against DRAW.cfg.default).
- **Lists DRAW knows at run time**: `<!--#OPTIONS KEY-->` inside a `<select>` - `SETUX_load_page%`
  reads the page, replaces each marker with `SETUX_options$(KEY)` (`<option>`s, HTML-escaped by
  `SETUX_html$`; THEME = the installed themes) and loads the text with the page's folder as its base
  (`UX_load_into%`). Never write the literal marker inside another comment (its `-->` ends it).
- **Colours**: `SETUX_hexa$` writes `#RRGGBB`, or `#RRGGBBAA` below full alpha (the default layer BG
  is `#00000000`); `SETUX_color` reads either. DRAW's colour picker returns opaque `#RRGGBB`; an
  alpha is typed.
- **A value beside a slider** (`<output>{KEY}</output>`) needs a fixed width (`.row > output {
  display: block; flex: 0 0 30px; text-align: right }`), or the slider shifts as digits come and go
  (Rick 2026-12-20). The converter turns `<output>` into `span.ux-output` and, since then, rewrites
  `output` in the page's CSS to match - before that the rule silently matched nothing.
- **Height**: laid out at the content width and its own height (`form` box), which becomes the tab's
  `contentH` - it scrolls like the others.
- **Theme**: `--ux-*` plus any theme key as `--theme-<key>` (the headings use
  `--theme-dialog-section-fg` / `--theme-dialog-divider` to look like `SW_draw_section_header`).
  `body` / `form` transparent, so the dialog's own background shows.
- **DRAW's values in text**: `{NAME}` that no control gives goes to `UX_host_var$` - DIRECTORIES shows
  `{DIR_CFG}` / `{DIR_DATA}` / `{DIR_CACHE}` / `{DIR_MODE}` (`UXD_dir$`, GUI/UX-DRAW). Use `_`, not `-`,
  in such names: a template is a BASIC expression (`DIR-CFG` is a subtraction).
- **OPEN_<KEY> buttons** (DIRECTORIES): `SETUX_button` shows that key's path (or `UXD_dir$`'s) in the file
  manager; a `.slot` of fixed width keeps their place while `show-if=` hides them, so the fields line up.
  QA never clicks them (they start xdg-open).
- **Lists that are not config keys** (BROWSER's places): a fixed set of `<input type="hidden" name="PLACE_<n>">`
  values, each with a `show-if="PLACE_<n> <> ''"` row and an X button (`PLACE_DEL_<n>`); `SETUX_get$` reads
  them from the live list. A field that should act only when asked (ADD FOLDER) keeps its text in `SETUX`
  (`addPlace`) and a button acts - each keystroke is pushed, so a setter that acted on the text would add
  `/`, `/h`, `/ho` ...
- **Pull-back**: on a finished change (UX_EV_CHANGE: Tab / Enter out of a field, a click, the wheel - not
  typing) `SETUX_push (done)` pulls the config back into the form when a setter clamped or refused the
  value (9999 typed in WIDTH shows 2000). Never while typing: `#` alone is no colour, and pulling then
  would undo each keystroke.
- **Values that are not config keys** (pseudo-keys, handled in `get$` / `put`'s CASE ELSE):
  TEXTMODE's editor rows `ED<n>` / `ED<n>NAME|PATH|ARGS|ENV` (`SETUX_ED_ROWS` = 8 hidden rows +
  `show-if`; a row with an empty name or path is refused, `ED<n>DEL` / `TM_ED_ADD` buttons); PANELS'
  per-panel scales `PSCALE_<n>` and `PSCALE_ALL` (a dropdown; `M` = MIXED when they differ) -
  `SETTINGS_pscale_put`; CODE's `CODE_OPEN_WITH` (from / to CODE_EDITOR) and the read-only notes
  `CODE_QB64PE_NOTE` / `CODE_EDITOR_NOTE` (cached by path). CODE's VARS list is raw HTML from
  `SETUX_options$("CODE_VARS")` - in the UI font: "QB64 8" in a page draws at 2x the UI text at
  display scale 2.
- **The frame** (2026-12-27): the tabs at the left and the foot (RESET ALL TO DEFAULT, hint, APPLY / OK /
  CANCEL) are one UX form of their own in `GUI/SETTINGS` (`SETFR_open` / `_input` / `_click` / `_draw`,
  `SETFR_html$`); the page is drawn into the hole between them. A tab switches when the button goes up on
  it; APPLY opens the frame again (the theme may have changed). The scroll bar stays DRAW's own: it shows
  the Scrollbar setting live. Dump `SETTAB n x y w h`, `SETBTN RESET|APPLY|OK|CANCEL x y w h`, `SETHINT text`;
  QA `settings-frame.sh`, `settings-frame-ok.sh`.
- **Preset rows**: a second control on the same key (a `role="segmented"` row of preset values beside a
  number box) has `name=` the key and the id `p_<KEY>`: both show the value, either sets it (FONTS & TEXT).
- **QA**: on any markup tab, `SETTMB key x y w h` per bound input (its element id `c_<KEY>`; a preset
  row as `p_<KEY>`) and button - only what shows (`UX_box&(id, 4)`: a `show-if=` keeps a hidden
  element's old box) and only what is wholly inside the tab's scrolled view (`SETUX_qa_box`: a box
  below the fold is not clickable; `fonts-settings-markup.sh`'s `ft_show` wheels the tab over its
  left column until the box is there) - and
  `SETUXV <PAGE> KEY=value` per bound key (the Settings copy) and `SETUXH <page height>`; `SETANIM` stays for ANIMATION.
  Older tests written against the BASIC tabs click boxes by their old names: `SETUX_qa_alias$(page)` lists
  `NAME=element id` (or a bare id) lines, dumped as extra `SETTMB` boxes - TEXTMODE (AUTHOR, ADD, BGM0-2,
  AFG0..15 ...) and CODE (`VARS`). PANELS' SET ALL still writes its `SETPS` line (`SETTINGS_pscale_qa`) from
  the `c_PSCALE_ALL` box, item height 0 (a dropdown: the test steps it with the wheel).
  The shared test helpers are `QA/settings-ux-lib.sh` (`su_open`, `su_v`, `su_show` - wheels the tab over
  its labels' column, never over a control -, `su_type` - Tab out, never Return: Enter is Settings' OK -,
  `su_wheel_middle`); a read must agree twice (DRAW can be rewriting the dump mid-read). On
  every tab `SETTAB n x y w h` = each tab button, so a test can click any tab (`palette-settings-markup.sh`).
  An `--option KEY=...` is never saved, so a test that checks what OK saves must not pin that key
  (read the start value from `$QA_CFG`, written CRLF). A `QA-LAUNCH: self` test starts from the config
  the run primed, which is not always the factory one (a DRAW before it may have written it): read
  start values from `$QA_CFG`, never hard-code them (`browser-settings-markup.sh`). Tests: `anim-settings-markup.sh`,
  `audio-settings-markup.sh` (AUDIO > AUDIO SETTINGS..., action 2949), `palette-settings-markup.sh`, `appearance-settings-markup.sh`, `fonts-settings-markup.sh`, `dirs-settings-markup.sh`, `browser-settings-markup.sh`, `grid-`, `pen-`, `textmode-`, `code-`, `panels-`, `general-settings-markup.sh`. Settings' **OK clears the pinned DISPLAY_SCALE**
  (`CFG.DISPLAY_SCALE% = 0`, Settings owns the scale), so under QA the window rescales after OK -
  click everything before the one OK (found as "a click after reopening does nothing").

## Gotchas found building it

- **The converter renames some tags**: `<output>` becomes `<span class="ux-output">`,
  `<canvas>` a `div.ux-canvas`, and so on. CSS that names the original tag
  (`output { }`) matches nothing - write `.ux-output`. (The converter does not rewrite
  selectors yet.)
- **RmlUi does not blockify flex items**: an inline element in a flex row ignores
  `width`. Give it `display: block`.
- **RmlUi keeps flex items at their content size**: `flex: 0 1 8em` did not shrink. The
  default form uses fixed shares instead (label 35% no-wrap, controls
  `flex: 1 1 0; width: 1px`, value 4em).
- QB64 reserved names hit here: `base`, `key` ("Name already in use").
- A param passed in from a shared value is by reference: copy before changing it
  (`UX_host_font&`'s size).
- `DRAW_HEADLESS` set to **any** value (even `0`) forces headless.
- **A focused form answers "taken" for every key** (`uxr_form_keyhit` returns
  "focused"), so a host decides Enter / Esc itself before handing them to a focused LIST
  (the CODE EFFECT dialog: OK / CANCEL). `UX_focus%(sel)` gives an element the keyboard -
  needed after remaking a form (`UX_free` + `UX_load_string%`) the user was arrowing in.
- **Two forms in one dialog** (CODE EFFECT: a frame + the effect's form in `#FXBOX`):
  read the box with `UX_box&`, route the mouse to the form under it (a press holds it
  until let go), draw the inner form at the box's offset. Each form keeps its own focus;
  a press on one blurs the other.
- `UX-TEST`'s widgets golden lists the real `SAMPLES/` folder in its BROWSER: a new
  folder there changes the picture (regenerate: run `TEST/build/ux-test` with
  `UX_TEST_UPDATE=1` - `run.sh` clears it - and look at the PNG).

## Testing it

- Library: `UX/TEST/run.sh` (headless).
- DRAW: Xvfb on a display of its own, a scratch `--config` with the harness overrides
  plus `LAYER_PROPS_PANEL=TRUE`, `--option DOCK_DUMP=<file>`, then xdotool and the dump
  lines. A `.draw` with a code layer comes from `--export pic.draw` (needs a display
  too). `QA/tests/code-layer-inputs.sh` covers slider -> render, save / reopen,
  presets and the value keys (wheel, Shift+wheel, middle-click, double-click + type);
  `QA/tests/code-layer-form-file.sh` a form of its own beside the program (NAME.html:
  segmented, show-if, an edit while DRAW runs remakes the form, values kept).
- A form on its own: a few lines of BASIC around `UX_from_source%` + `_SAVEIMAGE
  UX_image&` render it to a PNG without a window.
