# DRAW GUI SDK (UX)

Status: **M0 - M7 built and in main** (section 14); how it works now: `.claude/instructions/draw-gui-sdk.md`.

A declarative GUI toolkit for QB64-PE: forms written in an **HTML / CSS subset** (and a
terse `'$UX:INPUT` shorthand), laid out and drawn by a library, with values a program
reads by name. Its first job is the **inputs of code layers**, then the **Effects SDK's
dialogs**, then standalone QB64 apps and, over time, DRAW's own dialogs and panels.

- Library: `QB64_GJ_LIB/UX`, prefix **`UX_`**. Host-independent: **nothing DRAW-specific in it** -
  no DRAW global, name, directive, theme key or action (decision 21, section 2.5).
- DRAW adapter: theme, docks, actions, the LAYER PROPERTIES panel, code-layer glue.
- Baseline: Rick's notes (appendix), the *DRAW GUI Control Atlas* artifact, HTML / CSS.

---

## DECISIONS (Rick, 2026-12-14)

| # | Question | Decision |
|---|----------|----------|
| 1 | Written in | **HTML / CSS subset** for rich forms, plus a **terse shorthand** (`'$UX:INPUT` lines) for small code layers that expands into the same tree. |
| 2 | Where the code lives | **`QB64_GJ_LIB/UX`** (core) + a thin **DRAW adapter**. |
| 3 | Who shows a code layer's form | **Both, from the same file**: DRAW reads the declaration (running nothing) and draws the form; run standalone, `DRAW-LAYER.BI` has the library show the same form. |
| 4 | Where a code layer's form lives | **In the `.draw.bas`** (embedded in the `.draw` with it); a sidecar **`NAME.html` / `NAME.css`** beside it (plain names: `PLASMA.draw.bas` -> `PLASMA.html`, `PLASMA.css`) overrides when present and is embedded too. |
| 5 | Layout modes in v1 | **block / inline-block / flex / none**, **position static / relative / absolute**, **overflow visible / hidden / auto / scroll**. Grid later. |
| 6 | `IS_FLOAT` | Meant CSS `float`. **Dropped**: Rick is "fine without it" - flex rows and `flex-wrap` do its jobs. Later, if ever. |
| 7 | Panels / docks / floats | **Declared in markup**. In DRAW the adapter puts a panel in the real dock tree; standalone, the library gives **floating windows** (move, resize, z-order, minimize), no docking yet. |
| 8 | Scaling | **Crisp at native pixels**: layout in CSS px x the UI scale, drawn at window resolution; fonts loaded at the scaled size; bitmap fonts (8x16 ...) at integer scales only. |
| 9 | Selectors | **Practical core**: type, `.class`, `#id`, descendant, `>`, `[attr=value]`, `:hover :focus :active :checked :disabled`, specificity + order, inheritance, `var(--x)`; the default look is in the library's own `--ux-*` variables, which a host maps its theme onto (DRAW also exposes `--theme-*`). |
| 10 | Values in a program | **A store by name** (`UX_num#("SPEED")`) **plus a generated `.BI`** (a TYPE with typed fields, kept in sync). |
| 11 | Logic in markup | **A tiny safe expression language** in attributes: `show-if`, `enable-if`, `{SPEED}%` text, computed attributes. |
| 12 | Events | **An event queue** polled in the program's loop, plus a **one-call modal** `UX_run%`. Actions the library does not know go to the host (DRAW's adapter reads `cmd:2100` -> `CMD_execute_action`). |
| 13 | First proof | **Code-layer inputs**, end to end. |
| 14 | Re-render on change (DRAW) | **Live, debounced**; an element can opt out (`live="false"`). |
| 15 | Kept between sessions | **In the `.draw`** (per layer) **+ named presets** per program. |
| 16 | Widgets in v1 | **All four groups**: form basics, containers, pickers, data views (milestones below order them). |
| 17 | Prefix | **`UX_`** (free in DRAW and QB64_GJ_LIB; `GUI_` is taken by DRAW). |
| 18 | Where a code layer's form shows in DRAW | A **LAYER PROPERTIES dock panel** that follows the current layer. |
| 19 | DRAW's own UI | **New dialogs and panels are written in markup; old ones move over when touched**, retiring `SW_*` / `NIC_` / `EXPL_` tables. |
| 20 | The shorthand's shape | **`'$UX:INPUT` lines**, one per input (written like DRAW's `'$DRAW:SIZE`, but the library's own: any QB64 program can declare its form this way); HTML goes in a `'$UX:FORM ... '$UX:END FORM` comment block. |
| 21 | DRAW in the library | **None** (Rick, 2026-12-14). The library knows no DRAW name, directive, theme key, variable or action; all of it reaches the library through the host functions or `draw-*` attributes only DRAW's adapter reads (section 2.5). The shorthand is `'$UX:`, not `'$DRAW:`. |
| 22 | Prototyping | **Design the form in a browser, then use the same file** (Rick, 2026-12-14). A UX form is a real HTML page; the browser kit (`ux.css` + `ux.js`) makes it look and behave like the library, and `ux-check` lists (and with `--fix` rewrites) anything outside the subset. No conversion step for a prototype that stays inside it (section 2.6). |
| 23 | Logic in markup, revisited | **Statements now, scripts later; BASIC-flavoured** (Rick, 2026-12-14): expressions + `on-click` / `on-change` statements (assign, `IF()`, `RESET`, `SHOW`, `FOCUS`, `OPEN`, `EMIT`; no loops, always finishes, safe before the trust question); `<script type="text/ux">` only in a later phase if forms need it. *Kept on RmlUi (decision 26): translated into its syntax.* |
| 24 | The engine | **RmlUi under `UX_`** (Rick, 2026-12-14, after the spike in section 17): `UX_` wraps RmlUi 6.x (MIT) - its parser, CSS, flex, scrolling, controls, events and data binding - and adds the QB64 API, the HTML conversion, the default stylesheet, the host functions, the missing widgets and windows. Not litehtml (layout only), not our own engine in QB64 (the most work). A system webview was ruled out for DRAW (a separate native window, no docking, WebKitGTK needed on Linux); Chromium (CEF) / Ultralight for size / licence. |
| 25 | Markup on RmlUi | **Forms stay plain HTML / CSS, converted on load** (Rick, 2026-12-14): decision 22 holds - written and previewed as HTML, `UX-CONVERT` turns them into RmlUi's markup (RML / RCSS) when loaded. |
| 26 | Expressions on RmlUi | **BASIC-flavoured, translated** (Rick, 2026-12-14): decision 23 holds - forms say `MODE = 'WAVE' AND NOT WRAP`, `SPEED MOD 10`; `UX-CONVERT` rewrites them into RmlUi's data expressions (`==`, `&&`, `!`, transforms), with `MOD` and the plan's functions added as RmlUi transform functions. |

---

## 1. What it looks like

A code layer with the shorthand only:

```basic
'$DRAW:LAYER
'$DRAW:SIZE 320 200
'$UX:INPUT SPEED   RANGE  1 100 40  "SPEED"
'$UX:INPUT WRAP    CHECK  TRUE      "WRAP AROUND"
'$UX:INPUT PALETTE SELECT FIRE|ICE  "PALETTE"
'$UX:INPUT TINT    COLOR  #FF8800   "TINT"
'$INCLUDE:'DRAW-LAYER.BI'
' ... DRAW_SPEED, DRAW_WRAP, DRAW_PALETTE, DRAW_TINT are set (and FORM.SPEED ...)
```

The same layer with a richer form, in the source:

```basic
'$UX:FORM
'<form id="PLASMA" title="PLASMA">
'  <style>
'    .row { display:flex; gap:6px; align-items:center }
'    .row > label { flex:0 0 7em }
'  </style>
'  <details open>
'    <summary>MOTION</summary>
'    <div class="row"><label for="speed">SPEED</label>
'      <input id="speed" type="range" name="SPEED" min="1" max="100" value="40">
'      <output>{SPEED}</output></div>
'    <label><input type="checkbox" name="WRAP" checked> WRAP AROUND</label>
'  </details>
'  <select name="MODE"><option>WAVE<option>NOISE</select>
'  <fieldset show-if="MODE = 'WAVE'">
'    <legend>WAVE</legend>
'    <input type="range" name="FREQ" min="1" max="{DRAW_CW / 2}" value="8">
'  </fieldset>
'</form>
'$UX:END FORM
```

...or the same HTML in `PLASMA.html` (and its CSS in `PLASMA.css`) beside it, without the `'` prefixes (editor
highlighting, and it opens in a browser for a rough preview).

A standalone app:

```basic
'$INCLUDE:'QB64_GJ_LIB/UX/UX.BI'
SCREEN _NEWIMAGE(800, 600, 32)
IF UX_load%("TOOL.html") = 0 THEN PRINT UX_LAST_ERROR: END
DO
    UX_frame                        ' input + style + layout + paint (what changed)
    DO WHILE UX_poll%
        SELECT CASE UX_EVENT.target
            CASE "RENDER": render_now UX_num#("SPEED"), UX_get$("MODE")
            CASE "QUIT": SYSTEM
        END SELECT
    LOOP
    _DISPLAY: _LIMIT 60
LOOP
'$INCLUDE:'QB64_GJ_LIB/UX/UX.BM'
```

A dialog: `IF UX_run%("OPTIONS.html") = UX_OK THEN gain# = UX_num#("GAIN")`.

---

## 2. Architecture (on RmlUi, decision 24)

```
 FORM.html + FORM.css  /  '$UX:FORM  /  '$UX:INPUT        (what people write - section 3, 4)
                 |
           UX-CONVERT  (C++)    HTML -> RML, CSS -> RCSS, the default sheet, BASIC expressions
                 |              -> RmlUi data expressions, name= -> data-value bindings
                 v
   native/ux_rml (C++)          RmlUi: parse, cascade, layout (block / flex / positioned),
                 |              scrolling, controls, events, data binding, animation
                 |              + our render interface (triangles -> a QB64 image's pixels),
                 |              system interface (time, log), font engine (glyph atlases)
                 v
   UX_ API (BASIC)              UX_load%, UX_frame, UX_poll%, UX_num# / UX_get$ / UX_set,
                 |              UX_run%; input forwarded from the program's loop
                 v
   host functions (2.2)  ->  DRAW's adapter (2.3) or UX-HOST-DEFAULT (standalone)
```

RmlUi keeps its own dirty state; `UX_frame` only redraws the form's image when RmlUi
reports a change (or an animation runs), so idle frames cost nothing (DRAW's idle rule).

### 2.1 The library (`QB64_GJ_LIB/UX`, `UX_`)

| File | Contents |
|------|----------|
| `UX.BI` / `UX.BM` | Leader: includes the parts in order; the QB64 API (`UX_load%`, `UX_frame`, `UX_poll%`, `UX_run%`, values, queries). |
| `UX-SOURCE` | The `'$UX:` source reader (`UX_from_source%`: `'$UX:INPUT` lines and the `'$UX:FORM` block of any QB64 source) and the INPUT shorthand expander -> HTML. |
| `UX-CONVERT` | (`native/ux_convert.cpp` - built in C++ in M1, not BASIC: one forgiving HTML parser shared by forms, `ux-check` and tests through `uxr_convert`) HTML / CSS -> RML / RCSS: loose text in flex rows wrapped in spans, `<details>` / `<tabs>` / `<tree>` / `<panel>` / `<fieldset>` -> RML templates, `show-if` -> `data-if`, `enable-if` -> `data-attr-disabled`, `{expr}` -> `{{ }}`, `name=` -> `data-value` / `data-checked` bindings, `on-click` statements -> `data-event-click`; BASIC expressions -> RmlUi's; unsupported things reported (the same table as `ux-check`). |
| `UX-SHEET` | The default stylesheet (RmlUi has none): HTML-like defaults + every control's parts, in `--ux-*` variables (RmlUi 6 has CSS variables? - checked in M1; else `UX-CONVERT` substitutes them). |
| `UX-VALUES` | The value store (names -> typed values) behind RmlUi's data model (custom getters / setters per name, so names come from the form, not from a compiled struct), presets (`.uxp`). |
| `UX-EVENTS` | The queue (`UX_EVENT`) fed from RmlUi events, `UX_poll%`, modal `UX_run%`, actions (`submit`, `cancel`, `reset`, `close`; any other -> `UX_host_action`). |
| `UX-WIDGETS` | Widgets RmlUi lacks, as RML templates + custom elements drawn through the host: COLOR (swatch + `UX_host_pick_color~&`), FILE / FOLDER, KEYBIND, TABLE, TREE, CANVAS (a program image as a texture), BROWSER (host). |
| `UX-WINDOWS` | Floating windows for standalone programs: `<dialog>`, `<panel>` (float only), `<menu>` popups, tooltips; z-ladder. |
| `UX-GEN` | The `.BI` generator (also a CLI `ux-gen FORM.html > FORM.BI`; `--html` turns `'$UX:INPUT` lines into an HTML page): the typed TYPE, and the form's text as string data. |
| `UX-HOST-DEFAULT.BM` | A ready host for standalone programs (2.2), on GJ_LIB's COLOR_PICKER, FILE_DIALOG. |
| `native/ux_rml.h` + `libux_link.a` | The C++ side: RmlUi built in, the render / system / font interfaces, a C API (`uxr_*`) for BASIC. No FreeType: the font engine draws glyph atlases the BASIC side renders with QB64-PE's own fonts (open question 9). Built per OS by `native/build.sh`, which also writes `ux_link.bi` (the archive by absolute path) (Linux / macOS / Windows MinGW - the compilers QB64-PE uses); RmlUi vendored at a pinned release by a script (like DRAW's `DEV/mypaint/vendor.sh`). |
| `BROWSER-KIT/` | `ux.css`, `ux.js`, `ux-check` (section 2.6). |
| `UX-TEST.BAS` | Headless tests: conversion golden files, values / events through scripted input, rendered-form pixel checks. |

### 2.2 The host contract (link-time, like `UIP_host_get$` / `UIP_host_set%`)

QB64 has no function pointers, so the library calls functions **the host defines**. A
standalone program includes `UX-HOST-DEFAULT.BM`; DRAW defines its own.

```basic
FUNCTION UX_host_font& (family$, file$, sizePx%, weight%, italic%) ' a font handle (built-ins, TTF, DRAW's bitmap fonts)
FUNCTION UX_host_image& (src$)                         ' an image the library cannot load itself ("scheme:NAME")
FUNCTION UX_host_var$ (name$, found%)                  ' var(--NAME) the form lacks, every --ux-* (theme), expression names
FUNCTION UX_host_color~& (name$, found%)               ' a colour name the library does not know
FUNCTION UX_host_value$ (name$)                        ' host-value="NAME": read a host setting
SUB      UX_host_value_set (name$, v$)                 ' ... and write it back (CHANGE and live INPUT)
SUB      UX_host_status (text$)                        ' STATUS_TEXT while hovered ("" = clear)
SUB      UX_host_sound (name$)                         ' SOUND
SUB      UX_host_action (action$, target$)             ' an action the library does not know
' with the widgets (M3):
FUNCTION UX_host_palette$ ()                           ' the host's palette for COLOR source="palette"
FUNCTION UX_host_eyedrop~& (found%)                    ' COLOR eyedropper: pick a colour from the host's screen
FUNCTION UX_host_pick_color~& (title$, c~&)            ' COLOR widget
FUNCTION UX_host_open_file$ (title$, filter$, start$)  ' FILE widget
FUNCTION UX_host_choose_folder$ (title$, start$)       ' FOLDER widget
FUNCTION UX_host_keyname$ (code&)                      ' KEYBIND widget's label for a key
```

Built (UX-15): C++ cannot call BASIC, so a load lists what it could not resolve
(`uxr_host_asks`), `UX_load%` asks the host and loads once more with the answers; answers
are kept per name until `UX_host_forget`. The default host answers from the program's
`UX_let` table, keeps the status text in `UX_STATUS`, plays `sound=` files and logs actions.

### 2.3 The DRAW adapter (`GUI/UX-DRAW.BI/BM`)

- Defines the host functions: DRAW's fonts (THEME fonts, `_FONT 16` at 1x), theme
  images, `PALETTE_PICKER` / the Advanced Color Picker, `DRAW_open_file$`, `CMD_execute_action`.
- **Theme -> CSS**: DRAW's sheet sets the library's `--ux-*` variables from `THEME.*`, and
  every theme key is also `--theme-<key>` (from the generated key table,
  `CFG/THEME-PROPS.BM`), so every form follows the current theme and Theme Edit changes it live.
- Host answers: `theme:NAME` images, colours `fg` / `bg` / `pal-N`, `DRAW_*` variables,
  `host-value` names (`FG`, `BG`, CFG keys - the Settings port binds through these),
  `cmd:N` actions, the status bar, UI sounds, the eyedropper.
- `draw-*` attributes (the library keeps them, DRAW reads them): e.g. `draw-autohide`
  (a panel hides while painting under it).
- Surfaces: a form paints into an image the adapter blits - a dock panel's surface, or
  a dialog through `DIALOG_blit_over` (window px, never scaled twice).
- `<panel dock="right" ...>` becomes a real dock panel (`DOCK_*`); `<dialog>` a DRAW
  modal / modeless window on the REGION z-ladder.
- The **LAYER PROPERTIES** panel (section 9).
- QA: a `UXD` dump of the DOM (node, box, value, state) beside DOCK_DUMP.
- The **UIKIT inspector** shows UX trees as nodes (`UIP_NODE`), with computed styles -
  devtools for forms.

### 2.4 What already exists to build on

| Piece | Use |
|-------|-----|
| RmlUi 6.x (vendored) | The engine (decision 24): layout, CSS, controls incl. text editing, scrolling, binding. `LAY_` stays DRAW's dock solver; TEXT_INPUT stays for DRAW's own dialogs. |
| `native/mypaint_draw.h` | The pattern for C / C++ built into the single executable. |
| `QB64_GJ_LIB/DICT` | Attribute maps and the value store. |
| `QB64_GJ_LIB/COLOR_PICKER`, `FILE_DIALOG` | Default host pickers; FILE_DIALOG's embedded mode is the BROWSER widget. |
| `GUI/POPUP-MENU` | POPUP / DROPDOWN lists (the cleanest existing primitive). |
| `GUI/SETTINGS-WIDGETS` (`SW_*`) | The look and feel to match (and later retire). |
| `GUI/UIKIT` (`UIP_`) | Property registry + inspector -> devtools. |
| REGION z-ladder (`INPUT/INPUT`) | The window / popup / tooltip stacking order. |
| `GUI/DOCK` | Panels in DRAW. |

### 2.5 No DRAW in the library (decision 21)

The library must build and run in a program that has never heard of DRAW. So:

| Rule | How |
|------|-----|
| No DRAW names in its code | no `DRAW_*`, `THEME.*`, `CFG.*`, `CMD_*`, `LAYERS`, `SCRN` ...; it reads only its own `UX_*` state |
| No DRAW directive | its in-source syntax is `'$UX:INPUT` / `'$UX:FORM` / `'$UX:END FORM`; DRAW's `'$DRAW:` directives stay in `CODEL_` |
| Its own look | the default stylesheet uses `--ux-*` variables with neutral values; a host maps its theme onto them |
| Unknown things go to the host | colour names, `var()` names, expression names, image schemes, actions, sounds, `host-value` names, the status hint: each has a `UX_host_*` function (2.2) |
| Host-only attributes | kept and readable (`UX_attr$`), never acted on: DRAW's are `draw-*` |
| No DRAW file paths or formats | presets are `NAME=value` files wherever the host says; `.draw` chunks are the adapter's job |
| Tested alone | `UX-TEST.BAS` and the demo build with `UX-HOST-DEFAULT.BM` and nothing from DRAW; a check in DRAW's `make` greps the library for DRAW names |

Where DRAW shows up in this plan as an example ("DRAW: ..."), it is what DRAW's adapter
answers, not something the library knows.

### 2.6 Prototype in a browser, then use the same file (decision 22)

The workflow:

```
 design in a browser                check                       use
 FORM.html + FORM.css   ---->   ux-check FORM.html   ---->   UX_load%("FORM.html")
 (live reload, devtools,         - OK: nothing to do           a code layer's sidecar,
  Claude artifacts, VS Code      - lists what is outside        a DRAW dialog, an app
  Live Preview ...)                the subset, line by line
                                 - --fix rewrites what it can
```

1. **A form is a valid HTML page.** Everything the library reads is standard HTML / CSS
   or a custom element / attribute a browser ignores harmlessly (`<tabs>`, `<panel>`,
   `show-if`). So a prototype opens anywhere HTML does, and the finished form is the same file.
2. **The browser kit**, shipped with the library (`QB64_GJ_LIB/UX/BROWSER-KIT/`):
   - `ux.css` - the library's user-agent stylesheet as real CSS, with the same `--ux-*`
     variables and defaults, so a page looks close to what the library draws; plus looks
     for the custom elements (TABS, TREE, PANEL, SEGMENTED, SWITCH ...) and the widget parts
     (`.ux-thumb` ...).
   - `ux.js` - the behaviour a browser lacks: `show-if` / `enable-if` / `{expr}` (the same
     expression language), `<tabs>` / `<tree>` / `<panel>` / `<menu>`, `host-value` with a
     stand-in host, and a **values panel** showing exactly what the program would receive
     (`SPEED=40`, ..., as `UX_values$` gives them) plus the event log.
   - Include them with `<link rel="stylesheet" href="ux.css">` / `<script src="ux.js">`;
     the library ignores both tags, so the file is unchanged between browser and program.
   - A theme file for the kit (`ux-theme-draw.css`, written by DRAW's adapter from the
     current theme) previews a form in DRAW's look.
3. **`ux-check`** (a CLI built on the library's own parser, and `UX_check$` in code):
   reports every tag, attribute, property, value, selector and unit the library does not
   support, with the line and what to use instead, e.g.:
   - `display:grid` -> flex rows (simple column grids are rewritten by `--fix`)
   - `float:left` -> a flex row (`--fix`)
   - `calc(100% - 8px)` -> `{...}` or flex grow (`--fix` for simple cases)
   - `vw` / `vh` -> `%` of the form
   - `<script>` handlers / `onclick` -> `action=` + events, or `show-if` (reported, not rewritten)
   - `transition`, `@media`, `::before` -> dropped (section 15)
   - fonts: a web font -> the host's names (`"QB64 16"`, a TTF path)
   `--fix` writes `FORM.ux.html` (never over the original) with the safe rewrites and a
   comment at each change.
4. **The other way**: `ux-gen --html PLASMA.draw.bas > PLASMA.html` expands a source's
   `'$UX:INPUT` shorthand into an HTML page (with the kit linked), so a quick code-layer
   form can be opened, restyled in the browser, and kept as its sidecar.
5. **Fidelity**: layout matches the browser for the supported subset (block, flex,
   positioned, overflow) within a pixel or two - text metrics differ by font. The kit is
   for designing; the library's drawing is the truth. DRAW's QA can render a form both
   ways (headless browser screenshot vs the library's dump) to catch drift.

---

## 3. Elements (WIDGET TYPES)

Rick's list, the HTML each one is, and what was added. Each one's full property list is in **4A**. Every element takes the common
properties (**section 4**): `id`, `class`, `style`, `title` (TOOLTIP), `hidden`, `disabled`, `tabindex`,
`accesskey`, `show-if`, `enable-if`, `action`, `live`.

### 3.1 Form basics

| Widget | Markup | Value | Specific attributes |
|--------|--------|-------|---------------------|
| TEXT_LABEL | `<label>`, `<span>`, `<p>`, `<h1>`-`<h4>`, `<b>`, `<i>`, text | - | `for` (click focuses that input) |
| BUTTON | `<button>` | - | `type` = button / submit (Enter) / reset / cancel (Esc); `action`; `icon` (theme image) |
| CHECKBOX | `<input type="checkbox">` | -1 / 0 | `checked`, `indeterminate` |
| SWITCH *(added)* | `<input type="checkbox" switch>` | -1 / 0 | as checkbox, drawn as a toggle |
| RADIO | `<input type="radio">` | the group's `value` | `name` groups them, `value`, `checked`; arrows move in a group |
| SEGMENTED *(added)* | `<div role="segmented">` of buttons / radios | the picked value | (SW_btn_group) |
| TEXT_INPUT | `<input type="text">` (also `password`, `search`) | string | `placeholder`, `maxlength`, `pattern`, `required`, `readonly` |
| TEXT_AREA | `<textarea>` | string | `rows`, `cols`, `wrap`, `placeholder`, `readonly` |
| SPINNER | `<input type="number">` | number | `min`, `max`, `step` (decimals from `step`), wheel / arrows / type-in |
| SLIDER | `<input type="range">` | number | `min`, `max`, `step`, `orient="vertical"`, `list` (tick marks via `<datalist>`) |
| DROPDOWN | `<select>` + `<option>` / `<optgroup>` | option `value` (else its text) | `size` > 1 makes it a LIST |
| PROGRESS *(added)* | `<progress>`, `<meter>` | number | `value`, `max`, `low` / `high` / `optimum` (meter) |
| SEPARATOR *(added)* | `<hr>` | - | |
| IMAGE | `<img>` | - | `src` (path / `canvas:NAME` / a host `scheme:NAME`), `width`, `height`, `image-rendering` in CSS |
| OUTPUT *(added)* | `<output>` | - | text with `{expr}` interpolation |

### 3.2 Containers

| Widget | Markup | Notes |
|--------|--------|-------|
| FLEX / box | `<div>`, `<section>`, `<form>` | `display:flex` etc.; `<form>` is the root, holds `id` (preset key) and `title` |
| DISCLOSE | `<details>` + `<summary>` | `open`; its open state is a value (kept, like Settings' disclosures) |
| FIELDSET *(added)* | `<fieldset>` + `<legend>` | `disabled` disables everything inside |
| TABS *(added)* | `<tabs>` + `<tab label="...">` | the active tab is a value; `placement="top|left"` |
| SCROLL box | any box with `overflow:auto|scroll` | section 7 |
| PANEL *(added)* | `<panel title dock="left|right|float" resizable collapsible>` | docked by a host that docks (DRAW); else a floating window |
| DIALOG *(added)* | `<dialog title modal>` | modal / modeless window; `UX_run%` runs one |
| POPUP | `<menu id>` + `<li action>` / `<hr>`, opened by `menu="id"` on a button or `contextmenu="id"` on any element | POPUP-MENU look |
| TOOLTIP | `title="..."` (multi-line with `&#10;`) | deferred, drawn on top (the SW idiom) |

### 3.3 Pickers

| Widget | Markup | Value |
|--------|--------|-------|
| COLOR | `<input type="color">` | `_UNSIGNED LONG`; markup `#RRGGBB[AA]`, `rgb()`, `rgba()`, host names; `host-value` links it to a host colour |
| FILE | `<input type="file" accept=".png,.gif">` | a path; `save` for a save dialog |
| FOLDER | `<input type="file" directory>` | a path |
| KEYBIND *(added)* | `<input type="key">` | a key code (+ modifiers), shown by `UX_host_keyname$` |
| BROWSER | `<browser path filter view="list|details|thumbs">` | the selected path(s); FILE_DIALOG's embedded mode |

### 3.4 Data views

| Widget | Markup | Value / data |
|--------|--------|--------------|
| LIST | `<select size="8">`, `multiple` | value(s) `a|b|c`; items from markup or `UX_items "NAME", "a|b|c"` |
| TABLE | `<table>` `<thead><tr><th sortable resizable>` `<tbody>` | selected row(s); rows from markup or `UX_table_*` |
| TREE *(added)* | `<tree>` + nested `<node label open>` | selected node's `value` |
| CANVAS *(added)* | `<canvas name width height>` | the program puts an image: `UX_canvas_put "PREVIEW", img&`; mouse events with canvas coords. The Effect dialog's preview. |

---

## 4. COMMON WIDGET PROPERTIES

Every element has these. **FROM**: `RICK` = in Rick's list, `NEW` = added here. Names
are the SDK's (UPPER_SNAKE, for the docs, the inspector and the generated `.BI`); the
**MARKUP / CSS** column is how a form writes them.

### 4.1 Identity and binding

| PROPERTY | MARKUP / CSS | VALUES | FROM | NOTES |
|----------|--------------|--------|------|-------|
| ID | `id` | name | NEW | unique in the form; selectors `#id`, `UX_find%` |
| CLASS | `class` | names | NEW | style hooks; variants by convention (`.primary`, `.danger`, `.small`) |
| NAME | `name` | name | NEW | **the value's name** - what the program reads (`UX_num#("SPEED")`; DRAW hands it to a code layer as `DRAW_SPEED`) |
| TYPE | the tag / `type` | | NEW | which widget it is |
| VALUE | `value` | per widget | NEW | the starting value (the store holds the live one) |
| DEFAULT | `default` | per widget | NEW | what RESET / double-click goes back to (else the starting VALUE) |
| LABEL | `label` / `<label for>` | text | NEW | the widget's caption; also its name in tooltips, the inspector, error messages |
| DATA_* | `data-*` | text | NEW | free data for the program (`UX_attr$("#x", "data-layer")`) |
| HOST_VALUE | `host-value` | name | NEW | the value is a host setting, both ways (`UX_host_value$` / `_set`): DRAW's `FG`, `BG`, CFG keys |
| HOST_* | `<host>-*` (`draw-*`) | | NEW | attributes for one host; the library keeps them (`UX_attr$`) and does nothing with them |

### 4.2 Box

| PROPERTY | MARKUP / CSS | VALUES | FROM | NOTES |
|----------|--------------|--------|------|-------|
| WIDTH / HEIGHT | `width`, `height` | `auto`, px, %, em, ch | RICK | |
| MIN_WIDTH / MAX_WIDTH | `min-width`, `max-width` | as above | NEW | the flex solver's min / max |
| MIN_HEIGHT / MAX_HEIGHT | `min-height`, `max-height` | as above | NEW | |
| ASPECT_RATIO | `aspect-ratio` | `1`, `16/9` | NEW | swatches, canvases, image cells |
| BOX_SIZING | `box-sizing` | `border-box` (default) / `content-box` | NEW | |
| PADDING_T/R/B/L | `padding`, `padding-top` ... | lengths, 1-4 value shorthand | RICK | |
| MARGIN_T/R/B/L | `margin`, `margin-top` ... | lengths, `auto` | RICK | `auto` centres / pushes in flex; no margin collapsing |

### 4.3 Border, outline, shadow

| PROPERTY | MARKUP / CSS | VALUES | FROM | NOTES |
|----------|--------------|--------|------|-------|
| BORDER_COLOR | `border-color` (+ per side) | colour | RICK | |
| BORDER_WIDTH_T/R/B/L | `border-width` (+ per side) | px | NEW | |
| BORDER_STYLE | `border-style` | `none` `solid` `dotted` `dashed` `double` `inset` `outset` `ridge` `groove` | NEW | inset / outset = the classic bevelled button and sunken field |
| BORDER_RADIUS | `border-radius` | px | NEW | small radii, drawn as pixel steps (no anti-aliasing unless asked) |
| BORDER_IMAGE | `border-image` | image + slice | NEW | nine-slice frames from theme images |
| OUTLINE_COLOR / WIDTH / OFFSET | `outline`, `outline-offset` | | NEW | the focus ring; not part of the box size |
| BOX_SHADOW | `box-shadow` | `x y [colour]` | NEW | a hard offset shadow (no blur in v1): pixel-art drop shadows |

### 4.4 Position and stacking

| PROPERTY | MARKUP / CSS | VALUES | FROM | NOTES |
|----------|--------------|--------|------|-------|
| POSITION | `position` | `static` / `relative` / `absolute` / `fixed` | NEW | `fixed` = against the window / panel, not the scroll box |
| OFFSET X / OFFSET Y | `position:relative; left / top` | lengths | RICK | moved from its place, its space kept |
| POSITION_X / POSITION_Y | `position:absolute; left / top` | lengths, % | RICK | out of the flow |
| POSITION_R / POSITION_B | `right`, `bottom` | lengths, % | NEW | anchor to the other edges (left + right = stretch between) |
| Z_INDEX | `z-index` | integer | NEW | stacking among siblings; popups / tooltips / dialogs sit above all of it |

### 4.5 Display and flow

| PROPERTY | MARKUP / CSS | VALUES | FROM | NOTES |
|----------|--------------|--------|------|-------|
| IS_BLOCK | `display` | `block` `inline-block` `flex` `inline-flex` `none` | RICK | one property with more values |
| IS_FLOAT | - | - | RICK | dropped (decision 6) |
| HIDDEN | `hidden` / `display:none` | | NEW | takes no space |
| VISIBILITY | `visibility` | `visible` / `hidden` | NEW | invisible, keeps its space |
| OPACITY | `opacity` | 0-1 | NEW | the whole element, children included |

### 4.6 As a flex item (any element whose parent is a flex box)

| PROPERTY | MARKUP / CSS | FROM | NOTES |
|----------|--------------|------|-------|
| FLEX_GROW / FLEX_SHRINK / FLEX_BASIS | `flex-grow` ... / `flex` | RICK (FLEX) | listed under FLEX, but they belong to every widget |
| ALIGN_SELF | `align-self` | RICK (FLEX) | |
| ORDER | `order` | RICK (FLEX) | |

### 4.7 Alignment

| PROPERTY | MARKUP / CSS | FROM | NOTES |
|----------|--------------|------|-------|
| ALIGN_H | `text-align` (its content), `justify-self` / `margin:auto` (itself) | RICK | |
| ALIGN_V | `vertical-align` (inline), `align-self` (flex) | RICK | |

### 4.8 Overflow and scroll

| PROPERTY | MARKUP / CSS | VALUES | FROM | NOTES |
|----------|--------------|--------|------|-------|
| OVERFLOW_X / OVERFLOW_Y | `overflow`, `overflow-x/y` | `visible` `hidden` `auto` `scroll` | NEW | section 7 |
| SCROLL_X / SCROLL_Y | (state) `UX_scroll_to` | px | NEW | kept per form (reopens where it was) |
| SCROLLBAR_WIDTH | `scrollbar-width` | `thin` / `auto` / px | NEW | |
| SCROLLBAR_COLOR | `scrollbar-color` | thumb track | NEW | |

### 4.9 Text and font

| PROPERTY | MARKUP / CSS | VALUES | FROM | NOTES |
|----------|--------------|--------|------|-------|
| FONT_FACE | `font-family` | names | RICK | `"QB64 16"`, `"QB64 8"`, TTF names, DRAW's fonts (host) |
| FONT_SIZE | `font-size` | px, em | RICK | bitmap fonts snap to integer scales |
| FONT_STYLE | `font-style`, `font-weight`, `text-decoration` | italic / bold / underline / line-through | RICK | split into three, as CSS does |
| FONT_COLOR | `color` | colour | RICK | inherited |
| LINE_HEIGHT | `line-height` | number, px | NEW | |
| LETTER_SPACING | `letter-spacing` | px | NEW | |
| TEXT_TRANSFORM | `text-transform` | `none` / `uppercase` / `lowercase` | NEW | DRAW's chrome rule (UI text in caps) lives here, user data opts out |
| WHITE_SPACE | `white-space` | `normal` / `nowrap` / `pre` / `pre-wrap` | NEW | wrapping |
| TEXT_OVERFLOW | `text-overflow` | `clip` / `ellipsis` / `ellipsis-middle` | NEW | `ellipsis-middle` (not CSS): paths keep both ends |
| LINE_CLAMP | `line-clamp` | integer | NEW | at most N lines, then ellipsis |
| TEXT_SHADOW | `text-shadow` | `x y colour` | NEW | the 1 px shadow pixel UIs use |
| USER_SELECT | `user-select` | `none` / `text` | NEW | can its text be selected and copied |

### 4.10 Colour and background

| PROPERTY | MARKUP / CSS | VALUES | FROM | NOTES |
|----------|--------------|--------|------|-------|
| BG_COLOR | `background-color` | colour | RICK | |
| FG_COLOR | `accent-color` | colour | RICK | a widget's own ink: slider fill, check mark, progress bar, selection |
| BG_IMAGE | `background-image` | path / `checker` / a host `scheme:NAME` | NEW | `checker` = a transparency checkerboard (`--ux-checker-a` / `-b`) |
| BG_REPEAT / BG_POSITION / BG_SIZE | `background-repeat` ... | | NEW | `background-size` takes integer scales for pixel art |
| IMAGE_RENDERING | `image-rendering` | `pixelated` / `auto` | NEW | inherited; icons and previews |
| SELECTION_COLOR | `--ux-selection` | colour | NEW | selected text / rows |
| TINT | `--ux-tint` | colour | NEW | recolours monochrome icons (DRAW tints its theme icons) |

Colours: `#RGB`, `#RRGGBB`, `#RRGGBBAA`, `rgb()` / `rgba()`, names (`transparent`,
`black` ...), `var(--x)`; a name the library does not know goes to `UX_host_color~&` (DRAW: `fg`, `bg`, `pal-N`).

### 4.11 State (the program reads it; CSS styles it)

| PROPERTY | MARKUP | CSS | FROM | NOTES |
|----------|--------|-----|------|-------|
| DISABLED | `disabled` | `:disabled` | NEW | greyed, no input; a disabled FIELDSET disables everything in it |
| READONLY | `readonly` | `:read-only` | NEW | focusable and copyable, not editable |
| REQUIRED | `required` | `:required` | NEW | SUBMIT refuses while empty |
| INVALID | (computed) | `:invalid` | NEW | outside MIN / MAX / PATTERN; the reason is a tooltip |
| FOCUSED | (state) | `:focus`, `:focus-visible` | NEW | |
| HOVERED / PRESSED | (state) | `:hover` / `:active` | NEW | |
| CHECKED / SELECTED / OPEN | per widget | `:checked` / `:selected` / `:open` | NEW | |
| BUSY | `busy` | `:busy` | NEW | working (DRAW's turning code button); a spinner over it, input refused |
| CHANGED | (computed) | `:changed` | NEW | differs from DEFAULT (a dot / bold label, like Theme Edit's pending props) |

### 4.12 Interaction

| PROPERTY | MARKUP | VALUES | FROM | NOTES |
|----------|--------|--------|------|-------|
| TOOLTIP | `title` | text (`&#10;` for lines) | RICK | |
| TOOLTIP_KEY | `tooltip-key` | an action / key | NEW | the tooltip names the live key (DRAW's rule: rebinds follow) |
| STATUS_TEXT | `status` | text | NEW | a hint while hovered, through `UX_host_status` (DRAW: its status bar; the default host: none) |
| CURSOR | `cursor` | `default` `pointer` `text` `crosshair` `move` `ew-resize` `ns-resize` `nwse-resize` `wait` `not-allowed` | NEW | the OS cursors QB64 can set |
| TAB_INDEX | `tabindex` | integer, -1 = never | NEW | focus order |
| ACCESSKEY | `accesskey` | a letter | NEW | Alt+letter focuses / clicks it |
| HOTKEY | `hotkey` | `ctrl+r` ... | NEW | a key that fires its ACTION while the form is active |
| ACTION | `action` | `submit` `cancel` `reset` `close`, or anything for the host | NEW | what activating it does (section 8.3; DRAW: `cmd:N`) |
| CONTEXT_MENU | `contextmenu` | a `<menu>` id | NEW | right-click |
| DRAGGABLE | `draggable` | `true` + `drag-data` | NEW | drag it (reorder, drag a swatch / layer / file) |
| DROP_ACCEPT | `drop` | `files:.png,.gif` / `data:swatch` | NEW | what it takes when dropped on (OS file drops through the host) |
| LIVE | `live` | `true` / `false` | NEW | send values while dragging, or only on release |
| SOUND | `sound` | a name | NEW | optional click / toggle sound, played by `UX_host_sound` |
| SCALE | `--ux-scale` | integer | NEW | per-element integer scale (icons, pixel previews) on top of the UI scale |

### 4.13 Logic (section 8.2)

| PROPERTY | MARKUP | FROM | NOTES |
|----------|--------|------|-------|
| SHOW_IF | `show-if="expr"` | NEW | hidden (no space) while false |
| ENABLE_IF | `enable-if="expr"` | NEW | disabled while false |
| CHECKED_IF / VALUE_IF | `checked-if`, `value-if` | NEW | computed state (one-way) |
| `{expr}` | in any text or attribute | NEW | `max="{W / 2}"`, `<output>{SPEED} PX</output>` |

---

## 4A. SPECIFIC WIDGET PROPERTIES

Each widget: its own properties (on top of section 4), its **PARTS** (named pieces the
library draws, styled as `.ux-<part>` inside it: `input[type=range] .ux-thumb { ... }`),
its **STATES** beyond the common ones, and its **EVENTS** (section 8.3). VALUE is listed
with its type.

### FLEX (`<div>` / `<section>` / `<form>` with `display:flex`)

Container properties: section 5 (FLEX_DIRECTION, FLEX_WRAP, JUSTIFY_CONTENT,
ALIGN_ITEMS, ALIGN_CONTENT, GAP). `<form>` adds:

| PROPERTY | MARKUP | NOTES |
|----------|--------|-------|
| TITLE | `title` | the window / panel / dialog title when the form is one |
| FORM_ID | `id` | presets are kept under it |
| PRESETS | `presets` | `true` shows the preset menu (right-click / a header button) |
| SUBMIT_ON | `submit-on` | `button` / `enter` / `change` (every change submits: live forms) |

### DISCLOSE (`<details>` + `<summary>`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| OPEN | `open` | flag | its open state is a value (`UX_get$`), kept with the form |
| SUMMARY | `<summary>` | text / markup | the header row |
| GROUP | `name` | name | accordion: one open per group (as HTML's `<details name>`) |
| TWISTY | `twisty` | `left` / `right` / `none` | the arrow's side |
| HEADER_ACTIONS | buttons inside `<summary>` | | e.g. RESET in the header; clicks do not toggle |

PARTS: SUMMARY, TWISTY, BODY. EVENTS: OPEN, CLOSE.

### TEXT_LABEL (`<label>` `<span>` `<p>` `<h1>`-`<h4>` text)

| PROPERTY | MARKUP | NOTES |
|----------|--------|-------|
| TEXT | content | inline `<b> <i> <u> <kbd> <code> <br> <span class>`; `{expr}` interpolation |
| FOR | `for` | clicking it focuses / toggles that input |
| ICON | `icon` | a leading icon (path / a host `scheme:NAME`) |
| LEVEL | `<h1>`-`<h4>` | heading sizes from the user-agent sheet |

PARTS: ICON. EVENTS: CLICK (with an ACTION).

### CHECKBOX (`<input type="checkbox">`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| VALUE | `checked` | -1 / 0 | |
| INDETERMINATE | `indeterminate` | flag | tri-state display ("some of them") |
| VALUE_ON / VALUE_OFF | `value-on`, `value-off` | text | what the store holds (default -1 / 0; e.g. `TRUE` / `FALSE`) |
| LABEL_SIDE | `label-side` | `right` / `left` | |

PARTS: BOX, MARK, LABEL. EVENTS: CHANGE.

### SWITCH (`<input type="checkbox" switch>`)

As CHECKBOX, plus TEXT_ON / TEXT_OFF (`text-on`, `text-off`). PARTS: TRACK, KNOB, LABEL.

### RADIO (`<input type="radio">`)

| PROPERTY | MARKUP | NOTES |
|----------|--------|-------|
| GROUP | `name` | the group's value is the checked one's VALUE |
| VALUE | `value` | |
| CHECKED | `checked` | |

A group is a `<div role="radiogroup">` (arrows move inside it, Tab leaves it). PARTS:
CIRCLE, DOT, LABEL. EVENTS: CHANGE (on the group's name).

### SEGMENTED (`<div role="segmented">`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| ITEMS | child `<button value>` or `items="A|B|C"` | | |
| VALUE | `value` | an item / `a|b` when MULTIPLE | |
| MULTIPLE | `multiple` | flag | each segment toggles |
| EQUAL | `equal` | flag | all segments as wide as the widest |

PARTS: SEGMENT (`:checked`). EVENTS: CHANGE. (Settings' button groups.)

### LIST (`<select size="N">` / `<list>`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| ITEMS | `<option>` children / `UX_items` | | an item: VALUE, TEXT, ICON, DISABLED, `<hr>` |
| VALUE | | an item / `a|b|c` | |
| SELECT_MODE | `select` | `single` / `multi` (Ctrl / Shift) / `toggle` (click toggles) | |
| ROWS | `size` | integer | visible rows (the rest scroll) |
| ROW_HEIGHT | `--ux-row-height` | px | |
| CHECKBOXES | `checkboxes` | flag | a check list |
| REORDER | `reorder` | flag | drag rows to reorder (the value is the new order) |
| FILTER | `filter` | flag | typing filters; else typing jumps |
| EMPTY_TEXT | `empty` | text | shown when there are no items |

PARTS: ROW (`:selected`, `:hover`), ICON, CHECK, EMPTY, DROP_MARK. EVENTS: CHANGE,
ACTIVATE (double-click / Enter), REORDER.

### SPINNER (`<input type="number">`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| VALUE | `value` | number | |
| MIN / MAX | `min`, `max` | numbers / `{expr}` | |
| STEP | `step` | number | arrows / wheel; decimals follow it |
| BIG_STEP | `big-step` | number | PgUp / PgDn, Shift + wheel |
| DECIMALS | `decimals` | integer | shown places (else from STEP) |
| WRAP | `wrap` | flag | past MAX goes to MIN (angles, hues) |
| SCRUB | `scrub` | flag | drag the label / field sideways to change it |
| PREFIX / SUFFIX | `prefix`, `suffix` | text | `PX`, `%`, `deg` - drawn, not typed |
| BUTTONS | `buttons` | `right` / `sides` / `none` | |
| REPEAT | `repeat` | flag | held arrow repeats (delay, rate from the host) |

PARTS: FIELD, UP, DOWN, PREFIX, SUFFIX. EVENTS: INPUT (live), CHANGE.

### SLIDER (`<input type="range">`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| VALUE | `value` | number | |
| VALUE_LOW / VALUE_HIGH | `low`, `high` + `range` | numbers | a two-thumb range slider |
| MIN / MAX / STEP / BIG_STEP | as SPINNER | | |
| ORIENT | `orient` | `horizontal` / `vertical` | |
| INVERTED | `inverted` | flag | max at the left / bottom |
| SCALE_MODE | `scale` | `linear` / `log` | log for sizes and zoom |
| FILL_FROM | `fill-from` | `min` / `zero` / `center` | bipolar sliders fill from 0 |
| TICKS | `ticks` / `<datalist>` | every N / a list | |
| TICK_LABELS | `tick-labels` | flag | |
| SHOW_VALUE | `show-value` | `none` / `right` / `thumb` / `tooltip` | |
| EDIT_VALUE | `edit-value` | flag | click the value to type one (SW_slider does) |
| TRACK_GRADIENT | `gradient` | colours / `hue` / `alpha` | channel sliders |

Double-click resets to DEFAULT. PARTS: TRACK, FILL, THUMB, TICK, TICK_LABEL, VALUE.
EVENTS: INPUT (dragging), CHANGE (release).

### COLOR (`<input type="color">`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| VALUE | `value` | `_UNSIGNED LONG` (`#RRGGBBAA` in markup) | |
| ALPHA | `alpha` | flag | allow transparency |
| ALLOW_NONE | `allow-none` | flag | "no colour" is a value |
| SOURCE | `source` | `picker` / `palette` / `both` | the picker, or `UX_host_palette$`'s colours |
| SWATCHES | `swatches` | colours / a palette name | preset chips beside it |
| EYEDROPPER | `eyedropper` | flag | `UX_host_eyedrop~&` (DRAW: from the canvas); with `host-value="FG"` it follows DRAW's FG |
| SHOW_HEX | `show-hex` | flag | |

PARTS: SWATCH, CHECKER, HEX, CHIP. EVENTS: CHANGE.

### DROPDOWN (`<select>`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| VALUE | `value` | an option's value | |
| OPTIONS | `<option value icon disabled>`, `<optgroup label>`, `<hr>` | | or `UX_items` from the program |
| PLACEHOLDER | `placeholder` | text | when nothing is chosen |
| EDITABLE | `editable` | flag | a combo box: type a value not in the list |
| FILTER | `filter` | flag | type to filter the open list |
| MAX_ROWS | `max-rows` | integer | rows before the list scrolls |
| LIST_WIDTH | `list-width` | `box` / `content` / px | |

PARTS: BOX, ARROW, LIST, OPTION (`:hover`, `:selected`), GROUP_LABEL. EVENTS: CHANGE,
OPEN, CLOSE. (The deferred overlay: the open list draws on top, last.)

### FILE (`<input type="file">`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| VALUE | | path(s) | |
| MODE | `mode` | `open` / `save` | |
| ACCEPT | `accept` | `.png,.gif` / named filters | |
| MULTIPLE | `multiple` | flag | `a|b|c` |
| START_DIR | `start` | path | |
| DIALOG_TITLE | `dialog-title` | text | |
| SHOW_PATH | `show` | `full` / `name` / `middle` (ellipsis in the middle) | |
| RELATIVE_TO | `relative-to` | path / `base` | store it relative; `base` = a folder the host gives (DRAW: the `.draw`'s) |
| MUST_EXIST | `must-exist` | flag | |
| DROP | `drop` | flag | accept a file dropped on it |
| RECENT | `recent` | integer | a recent-files menu on its button |

PARTS: FIELD, BUTTON, ICON. EVENTS: CHANGE.

### FOLDER (`<input type="file" directory>`)

As FILE without ACCEPT / MULTIPLE / MODE, plus CREATE (`create`: may make a new folder).

### POPUP (`<menu>`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| ITEMS | `<li action icon hotkey checked disabled>`, `<hr>`, `<li><menu>` (submenu), `<header>` | | |
| ANCHOR | opened by `menu=` / `contextmenu=` / `UX_popup` | element / pointer | |
| PLACEMENT | `placement` | `below` / `above` / `right` / `left` / `pointer` | flips to stay on screen |
| MAX_HEIGHT | `max-height` | px | scroll arrows past it |
| FILTER | `filter` | flag | type to find |
| CHECK_GROUP | `group` on `<li>` | name | radio items |

PARTS: MENU, ITEM (`:hover`, `:checked`, `:disabled`), ICON, CHECK, HOTKEY, ARROW,
SEPARATOR, HEADER. EVENTS: an item's ACTION (CLICK), OPEN, CLOSE.

### BUTTON (`<button>`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| TEXT | content | | |
| ICON | `icon` | path / a host `scheme:NAME` | |
| ICON_SIDE | `icon-side` | `left` / `right` / `top` / `only` | |
| ROLE | `type` | `button` / `submit` (Enter) / `reset` / `cancel` (Esc) | |
| ACTION | `action` | | |
| TOGGLE | `toggle` | flag | stays pressed; PRESSED is its value |
| GROUP | `group` | name | exclusive toggles (a tool row) |
| MENU | `menu` | a `<menu>` id | a menu button (arrow drawn) |
| REPEAT | `repeat` | flag | fires while held |
| CONFIRM | `confirm` | text | asks first ("DELETE THE PRESET?") |

PARTS: ICON, LABEL, ARROW. STATES: `:active`, PRESSED (`:checked`). EVENTS: CLICK.

### TEXT_INPUT (`<input type="text|password|search">`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| VALUE | `value` | string | |
| PLACEHOLDER | `placeholder` | text | |
| MAX_LENGTH | `maxlength` | integer | |
| PATTERN | `pattern` | a simple pattern | `INVALID` when it does not match |
| ALLOWED | `allowed` | `digits` / `hex` / `filename` / `name` / a set | refuses other keys as typed |
| CASE | `case` | `upper` / `lower` / `as-is` | |
| PASSWORD | `type="password"` | | masked |
| SELECT_ON_FOCUS | `select-on-focus` | flag | |
| CLEAR_BUTTON | `clearable` | flag | an x at the end |
| SUGGESTIONS | `list` -> `<datalist>` | | drop-down of suggestions |
| COMMIT | `commit` | `live` / `enter` / `blur` | when CHANGE fires |
| PREFIX / SUFFIX | `prefix`, `suffix` | text / icon | |

PARTS: FIELD, CARET, SELECTION, PLACEHOLDER, CLEAR, PREFIX, SUFFIX. EVENTS: INPUT,
CHANGE, SUBMIT (Enter).

### TEXT_AREA (`<textarea>`)

As TEXT_INPUT, plus:

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| ROWS / COLS | `rows`, `cols` | integers | its size in lines / characters |
| WRAP | `wrap` | `soft` / `off` | off = scrolls sideways |
| TAB_INSERTS | `tab-inserts` | flag | Tab types a tab (else moves focus) |
| LINE_NUMBERS | `line-numbers` | flag | a gutter |
| MONOSPACE | `font-family` | | |
| RESIZE | `resize` | `none` / `vertical` / `both` | a grip |
| MAX_LINES | `max-lines` | integer | |

PARTS: GUTTER, CARET, SELECTION, GRIP. EVENTS: INPUT, CHANGE.

### BROWSER (`<browser>` - the embedded file browser)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| PATH | `path` | folder | |
| VALUE | | selected path(s) | |
| FILTER | `accept` | patterns | |
| VIEW | `view` | `list` / `details` / `thumbs` | |
| THUMB_SIZE | `thumb-size` | px | |
| SORT | `sort` | `name` / `date` / `size` / `type` + `asc` / `desc` | |
| SHOW_HIDDEN | `show-hidden` | flag | |
| PLACES / PREVIEW / PATH_BAR | `places`, `preview`, `path-bar` | flags | the sidebar, the preview pane, the breadcrumb |
| MULTIPLE | `multiple` | flag | |

PARTS: PATH_BAR, PLACES, ITEM, THUMB, PREVIEW, COLUMN_HEADER. EVENTS: CHANGE (select),
ACTIVATE (open), NAVIGATE.

### IMAGE (`<img>`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| SRC | `src` | path / `canvas:NAME` / a host `scheme:NAME` | DRAW answers `theme:NAME` |
| FIT | `object-fit` | `none` / `contain` / `cover` / `fill` / `integer` | `integer` = the largest whole scale that fits (pixel art) |
| ALIGN | `object-position` | | |
| FRAME | `frame`, `frame-size` | index, `W H` | one cell of a sprite sheet |
| ANIMATE | `fps` | number | cycle the frames |
| CHECKER | `checker` | flag | transparency checkerboard behind it |
| TINT | `--ux-tint` | colour | |
| ALT | `alt` | text | shown if it fails to load |

PARTS: none. EVENTS: CLICK (with an ACTION).

### TABLE (`<table>`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| COLUMNS | `<th key width min-width align sortable resizable type>` | | `type`: `text` / `number` / `color` / `image` / `check` / `edit` |
| ROWS | `<tr>` / `UX_table_*` | | |
| VALUE | | selected row key(s) / `row,col` | |
| SELECT_MODE | `select` | `row` / `multi` / `cell` / `none` | |
| SORT_KEY / SORT_DIR | `sort`, `sort-dir` | | |
| STRIPED | `striped` | flag | |
| GRID_LINES | `grid` | `none` / `rows` / `all` | |
| HEADER | `header` | `show` / `sticky` / `none` | |
| FROZEN_COLS | `frozen` | integer | stay put while scrolling sideways |
| EMPTY_TEXT | `empty` | text | |

PARTS: HEADER, HEADER_CELL, SORT_ARROW, RESIZE_GRIP, ROW (`:selected`), CELL, EMPTY.
EVENTS: CHANGE (selection), SORT, EDIT, ACTIVATE.

### TREE (`<tree>` + `<node>`)

| PROPERTY | MARKUP | VALUES | NOTES |
|----------|--------|--------|-------|
| NODES | `<node label value icon open>` nested / `UX_tree_*` | | |
| LAZY | `lazy` on a node | flag | its children are asked for on open (an event) |
| VALUE | | selected node value(s) | |
| SELECT_MODE | `select` | `single` / `multi` | |
| CHECKBOXES | `checkboxes` | flag | tri-state up the tree |
| INDENT | `--ux-indent` | px | |
| LINES | `lines` | flag | connector lines |
| REORDER | `reorder` | flag | drag nodes (into / between) |

PARTS: NODE, TWISTY, ICON, LABEL, LINE, DROP_MARK. EVENTS: CHANGE, OPEN, CLOSE,
ACTIVATE, REORDER, LOAD (lazy).

### Added widgets

| WIDGET | Its own properties |
|--------|--------------------|
| TABS (`<tabs>` / `<tab>`) | ACTIVE (value), PLACEMENT (`top` `bottom` `left` `right`), OVERFLOW (`scroll` / `menu` / `wrap`), REORDER; per tab: LABEL, ICON, BADGE, CLOSABLE, DISABLED, LAZY. PARTS: STRIP, TAB (`:checked`), CLOSE, BADGE, PANE. EVENTS: CHANGE, CLOSE. |
| FIELDSET (`<fieldset>`) | LEGEND, DISABLED (cascades), COLLAPSIBLE. PARTS: FRAME, LEGEND. |
| PROGRESS (`<progress>` / `<meter>`) | VALUE, MAX, INDETERMINATE (animated), SHOW_TEXT (`{pct}%`), ORIENT; meter: LOW / HIGH / OPTIMUM (colours by range). PARTS: TRACK, BAR, TEXT. |
| SEPARATOR (`<hr>`) | ORIENT, LABEL (text in the middle), THICKNESS (border). PARTS: LINE, LABEL. |
| OUTPUT (`<output>`) | TEXT with `{expr}`, FOR (the names it shows), FORMAT. |
| KEYBIND (`<input type="key">`) | VALUE (key + modifiers), ALLOW_MODIFIERS, ALLOW_MOUSE (buttons / wheel), CLEAR_KEY (Backspace clears), CHECK_CONFLICTS (asks the host). PARTS: FIELD, PROMPT ("PRESS A KEY..."). EVENTS: CHANGE. |
| CANVAS (`<canvas>`) | NAME, WIDTH / HEIGHT (image px), FIT, ZOOM / PAN (wheel, drag), CHECKER, GRID (overlay), MOUSE (`click` `drag` `move` `wheel`: which events to send). EVENTS: CANVAS (x, y in image px, button). |
| PANEL (`<panel>`) | TITLE, ICON, DOCK (`left` `right` `top` `bottom` `float`), DOCK_ALLOWED, RESIZABLE, MIN / MAX size, COLLAPSIBLE, COLLAPSED, CLOSABLE, MOVABLE, REMEMBER (its place is saved), PANEL_MENU. PARTS: TITLE_BAR, TITLE, BUTTONS, BODY, GRIP. EVENTS: OPEN, CLOSE, RESIZE, DOCK. |
| DIALOG (`<dialog>`) | TITLE, MODAL, CENTER or X / Y, WIDTH / HEIGHT, RESIZABLE, MOVABLE, CLOSABLE, BACKDROP (dims what is behind), ESC_CLOSES, REMEMBER. PARTS: TITLE_BAR, BODY, BUTTON_BAR, GRIP. EVENTS: OPEN, SUBMIT, CANCEL, CLOSE. |
| TOOLTIP (the bubble) | DELAY, PLACEMENT, MAX_WIDTH, TITLE + BODY (2 lines), KEY. PARTS: BUBBLE, TITLE, BODY, KEY. |
| SCROLLBAR (any scroll box) | WIDTH, COLOR, ARROWS (flag), MIN_THUMB. PARTS: TRACK, THUMB, ARROW, CORNER. |

---

## 5. FLEX

Rick's FLEX list, sorted into container and item properties (the first six entries in
his list are the values these take).

**Container** (`display:flex` / `inline-flex`):

| Property | Values |
|----------|--------|
| `flex-direction` | `row` / `row-reverse` / `column` / `column-reverse` |
| `flex-wrap` | `nowrap` / `wrap` / `wrap-reverse` |
| `flex-flow` | shorthand of the two |
| `justify-content` | `flex-start` / `flex-end` / `center` / `space-between` / `space-around` / `space-evenly` |
| `align-items` | `flex-start` / `flex-end` / `center` / `baseline` / `stretch` |
| `align-content` | `flex-start` / `flex-end` / `center` / `space-between` / `space-around` / `stretch` (lines, when wrapping) |
| `gap`, `row-gap`, `column-gap` | lengths |

**Item**:

| Property | Values |
|----------|--------|
| `order` | integer |
| `flex-grow` / `flex-shrink` / `flex-basis` | number / number / length or `auto` |
| `flex` | shorthand (`1`, `0 0 7em`, `auto`, `none`) |
| `align-self` | `auto` + the `align-items` values |

**Layout engine**: RmlUi lays flex out (decision 24); `LAY_` is not extended for UX
(it stays DRAW's dock solver). M1 checks RmlUi's flex against a browser on the M0 samples
(the browser kit's screenshots vs the library's) and lists any property RmlUi lacks, for
`UX-CONVERT` to rewrite or `ux-check` to report.

---

## 6. Selectors, cascade, theme

- Selectors: `E`, `.c`, `#i`, `*`, `A B`, `A > B`, `[a]`, `[a=v]`, `:hover`, `:focus`,
  `:focus-visible`, `:active`, `:checked`, `:disabled`, `:enabled`, `:open` (details,
  menus); several selectors with `,`.
- Specificity + source order; `!important` honoured. Inherited: `color`, `font-*`,
  `line-height`, `text-align`, `white-space`, `visibility`, `cursor`, `accent-color`.
- Sources, low to high: the **user-agent stylesheet** (the default look, written in
  the library's `--ux-*` variables) < the host's sheet (DRAW's: `--ux-*` from its theme) < `<style>` / the sidecar `NAME.css` / `<link rel="stylesheet">` <
  `style=""`.
- `:root { --x: ... }` and `var(--x, fallback)`; an unknown `var()` asks `UX_host_var$`
  (DRAW: `--theme-<KEY>` for every theme key, so forms follow the theme and Theme Edit).
- Widget parts are styled with classes the library sets (`.ux-track`, `.ux-thumb`,
  `.ux-arrow`, `.ux-scrollbar`, `.ux-check`) - no `::part()` parser needed.

---

## 7. Scrolling

- Any box with `overflow:auto` (bars when needed) or `scroll` (always) scrolls;
  `hidden` clips. Both axes.
- Bars: thumb drag, track click pages, wheel (vertical), Shift + wheel / tilt
  (horizontal), keyboard (arrows / PgUp / PgDn / Home / End when it has focus).
- Focus moving into a hidden part scrolls it into view; a drag near the edge auto-scrolls.
- Styled with `scrollbar-width` (`thin` / `auto` / px) and `scrollbar-color`, or the
  `.ux-scrollbar` classes (-> RmlUi's `scrollbarvertical` / `scrollbarhorizontal` parts).
  RmlUi scrolls smoothly over time, so the host keeps sending time while it animates.

---

## 8. Values, expressions, events

### 8.1 Values

- An input's `name` is its value's name (upper-cased; letters, digits, `_`). Types: range
  / number -> DOUBLE (integer when `step` is whole), checkbox -> -1 / 0, color ->
  `_UNSIGNED LONG`, everything else -> STRING (a multiple list: `a|b|c`).
- API: `UX_get$(n$)`, `UX_num#(n$)`, `UX_set n$, v$`, `UX_setn n$, v#`, `UX_values$`
  (all as `NAME=value` lines), `UX_set_values s$`, `UX_reset`.
- Presets: `UX_preset_save` / `UX_preset_load` (`NAME=value` files, `.uxp`), keyed by
  the `<form id>`.
- **Generated `.BI`** (`UX-GEN`): a TYPE with one field per input and
  `UX_pull FORM` / `UX_push FORM` to sync. DRAW writes it beside a code layer's build when
  it compiles one; `ux-gen` makes it for standalone programs.

### 8.2 The expression language (attributes, `{...}` in text)

Small, safe, no side effects, no loops:

- Operands: numbers, `'strings'`, `TRUE` / `FALSE`, form value names, host variables (`UX_host_var$`: DRAW answers `DRAW_CW` ...).
- Operators: `+ - * / MOD ^`, `& ` (join strings), `= <> < > <= >=`, `AND OR NOT` -
  **logical** here (not BASIC's bitwise), and they short-circuit.
- Functions: `MIN MAX CLAMP ROUND INT ABS LEN UCASE LCASE LEFT RIGHT MID FMT(n, decimals) IF(c, a, b)`.
- Used in: `show-if`, `enable-if`, `{...}` in text and attribute values
  (`max="{W / 2}"`; in a DRAW code layer `{DRAW_CW}`), `checked-if`.
- An error shows in the form (red outline + tooltip) and in `UX_LAST_ERROR`; it never stops the form.

### 8.3 Events

```basic
TYPE UX_EVENT_OBJ
    kind   AS INTEGER ' UX_EV_CHANGE (committed) / UX_EV_INPUT (live, while dragging) /
                      ' UX_EV_CLICK / UX_EV_SUBMIT / UX_EV_CANCEL / UX_EV_FOCUS / UX_EV_OPEN /
                      ' UX_EV_CLOSE / UX_EV_CANVAS (mouse on a canvas)
    target AS STRING  ' the element's name, else its id
    value  AS STRING
    x      AS LONG    ' canvas events: canvas px
    y      AS LONG
    button AS INTEGER
END TYPE
```

- `UX_poll%` takes the next event into `UX_EVENT` (FALSE when none).
- `UX_run%(src$)` runs a form as a modal dialog and returns `UX_OK` / `UX_CANCEL`.
- `action="..."`: `submit` / `cancel` / `reset` / `close` handled by the library;
  anything else goes to `UX_host_action` (DRAW's adapter: `cmd:N` -> `CMD_execute_action N`);
  names also arrive as click events.

---

## 9. Code layers (the first slice)

- **Declaring**: `'$UX:INPUT NAME TYPE ARGS "LABEL"` lines (types: `RANGE min max value`,
  `NUMBER min max value [step]`, `CHECK TRUE|FALSE`, `SWITCH`, `SELECT a|b|c [value]`,
  `RADIO a|b|c [value]`, `COLOR #RRGGBB`, `TEXT "value"`, `FILE [filter]`, `FOLDER`,
  `SECTION "TITLE"` starts a disclosure). They expand into a default form (label column,
  control column - the Settings look). A `'$UX:FORM` block replaces the default form
  and may use the inputs' names; a sidecar `NAME.html` / `NAME.css` (no `.draw` in the name) overrides both.
- **Parsing**: `UX_from_source%` reads the `'$UX:` lines (the library's, not DRAW's);
  `CODEL_` keeps the `'$DRAW:` directives and adds only DRAW's checks (no input named
  like a built-in var).
- **Shown** in the **LAYER PROPERTIES** dock panel (new `DP_` panel) for the current layer.
  Inert: nothing runs to show a form, so it shows before the trust question.
- **Values** go to the program as `DRAW_<NAME>` environment variables and `@NAME@`
  arguments, exactly like the built-in vars; an input may not take a built-in var's name
  (`CW`, `CH`, `SEED` ... - an error in the form). `DRAW-LAYER.BI` reads them and also
  fills the generated `FORM`.
- **Re-render**: a value change does **not** change the source hash, so it re-runs without
  recompiling. Live and debounced (decision 14): while a job runs the newest values wait,
  only the latest runs next; `live="false"` waits for release.
- **Kept**: per layer in the `drCd` chunk (a `NAME=value` block) and as presets
  (`<data>/CODE-LAYERS/PRESETS/<form id or file name>/*.uxp`, DEFAULT first) - right-click
  the panel, like Pen presets.
- **Undo**: a value change is one history step (`HISTORY_KIND_CODE` with the values), and a
  Canvas Recording step when it re-renders (as now).
- **Standalone**: run outside DRAW with no values given, `DRAW-LAYER.BI` shows the form
  (the library + the default host), then renders. See the open question on `$CONSOLE:ONLY`.

## 10. Effects SDK

An effect is a code-layer program that also takes an **INPUT image** (the selection or
the layer) and returns an OUTPUT image. Its form is declared the same way; DRAW shows an
**Effect dialog**: the form, a `<canvas>` preview (a downscaled or cropped region, live and
debounced), presets, OK / CANCEL. OK runs it at full size as one undo step. The runner is
already generic (`PLANS/CODE-LAYER.md`, "Next phase").

## 11. DRAW's own UI (decision 19)

- New dialogs and panels: markup in `ASSETS/UI/*.html` + `.css`, values bound to `CFG`
  fields through the adapter (a name -> config key table), actions to `CMD_execute_action`.
- Port when touched; good first candidates: **Export Layers** (already a control table),
  a **Settings tab**, the **New Image** setup columns. Each port retires its hand table.
- Rules carried over: UI text UPPERCASE at the draw site (the user-agent sheet sets
  `text-transform: uppercase` on chrome; user data elements opt out), QA dump lines, no
  dialogs on errors.

## 12. Windows, panels, popups (decision 7)

- Standalone: `UX-WINDOWS` manages `<dialog>` and floating `<panel>`s - title bar drag,
  8-way resize, minimize to the title bar, close, z-order on click, kept on screen.
  The z-ladder: page < floating < popup < modal < tooltip (DRAW's REGION order).
- DRAW: `<panel dock="...">` registers a dock panel through the adapter, so it docks,
  tabs, floats and saves its place like the built-in ones.
- Docking in the library (a port of DRAW's dock tree) is a later phase, if ever.

## 13. Keyboard and focus

Tab / Shift+Tab in document order (`tabindex` changes it), a focus ring (`outline`,
`:focus-visible` - keyboard only), Enter = the `type="submit"` button, Esc = `cancel`,
`accesskey` = Alt+key, arrows inside radio groups, lists, tables, trees, tabs, sliders.
DRAW: a focused form takes keys before DRAW's hotkeys only while a text field is being
edited (the TEXT_INPUT rule: drain every key).

---

## 14. Milestones

Each ends with tests that run headless (the library's own `UX-TEST.BAS`, layout dumps)
and, in DRAW, QA scripts on Xvfb.

| M | Scope | Done when |
|---|-------|-----------|
| **M0** | This plan agreed; the markup + CSS subset written as a spec page (`docs/UX.md`), each property marked native in RmlUi / converted / UX-drawn / not supported; 10 sample forms (code-layer, effect, settings-like, app), designed in a browser; the browser kit's first cut (`ux.css`, `ux.js`: expressions, values panel). | Rick signs off the spec and the samples look right in a browser. |
| **M1** | The engine in the library: RmlUi vendored at a pinned release; `native/build.sh` makes the archive on Linux, macOS and Windows (MinGW), no FreeType (fonts from QB64-PE); the render interface (software, into a QB64 image), input, values and events through `uxr_*`; the `UX_` API skeleton; `UX-CONVERT` + `UX-SHEET` + the expression translator; `ux-check`. | The M0 samples load from HTML, draw close to the browser, take scripted input and report values, on all three OSes (farm builds); `UX-TEST.BAS` passes. |
| **M2** | **Code-layer inputs**: `'$UX:INPUT` / `'$UX:FORM` (read by the library) + sidecar, the DRAW adapter (host functions, theme vars), the LAYER PROPERTIES panel, values -> vars, live debounced re-run, `drCd` values, presets, undo. Samples get inputs (PLASMA, SUNSET). | `code-layer-inputs.sh` QA: change a slider -> the layer re-renders with the value; save / reopen keeps it; preset round trip. |
| **M3** | The widgets RmlUi lacks (`UX-WIDGETS`): COLOR, FILE, FOLDER, KEYBIND, TABLE, TREE, CANVAS, BROWSER; the custom elements (TABS, SWITCH, SEGMENTED, PANEL, DIALOG); tooltips and popup menus. | Each has a gallery form + test; QA on the gallery in DRAW. |
| **M4** | Standalone apps: `UX_run%`, `UX-WINDOWS` (dialogs, floating panels), `UX-GEN` + generated `.BI`, the default host, `DRAW-LAYER.BI` standalone form. | A sample app and a standalone code-layer run with forms. |
| **M5** | Effects SDK: INPUT image, the Effect dialog with canvas preview, effect presets. | An effect sample through the dialog; one undo step. **Done 2026-12-15**: `'$DRAW:EFFECT` programs (INPUT / PREVIEW vars, `CLAY_JK_EFFECT` on the code-layer job), EFFECTS > CODE EFFECT... (`GUI/CODE-EFFECT`: effects list, the effect's own form, live debounced preview, crop for big pictures, presets + `.last`, NEW / EDIT / OPEN / LOG, Ctrl+F repeat), four shipped effects in `ASSETS/EFFECTS`, `UX_focus%` in the library; QA `code-effect.sh` (20 checks), guide = manual Ch. 23 "Effects". |
| **M6** | Devtools: UX trees in the UIKIT inspector (and/or RmlUi's own visual debugger, which it ships), computed styles, live CSS edit; `UXD` QA dump. | Inspect + edit a form live. **Done 2026-12-15** as a UX inspector of its own rather than in the UIKIT one (CSS properties are not theme keys; UIP's registry saves to THEME.CFG): library `UX-INSPECT` (elements, hover / pick, styles own / inherited / defaults, a style set live) + DRAW's UX INSPECTOR window (Inspect Form, F12 in CODE EFFECT), dump `.uxi`, QA `ux-inspector.sh` 16/16, lib test `UX-INSPECT` 24. RmlUi's Debugger: not used (draws inside the form's small context). |
| **M7** | First DRAW port: Export Layers (or a Settings tab) on markup. | Its QA tests pass unchanged. **Done 2026-12-15**: Settings > ANIMATION is `ASSETS/UI/settings-animation.html` (each input named for its DRAW.cfg key) drawn by `GUI/SETTINGS-UX` (`SETUX_`: the page in the tab's scrolling content, values pulled from / pushed to the Settings copy, buttons, keys before Settings' Enter / Esc, `SETTMB` QA boxes; the BASIC tab stays as the fallback when the page does not load). `anim-settings-tab.sh` passes unchanged (11/11); new `anim-settings-markup.sh` (16) works the form. The next tabs: one `SETUX_get$` / `SETUX_put` CASE per key and a page. **M7-2 (branch `settings-ux`, 2026-12-20)**: AUDIO (`settings-audio.html`: the SF2 file through DRAW's file dialog, CLEAR by `show-if=`; AUDIO > AUDIO SETTINGS..., action 2949) and PALETTE (`settings-palette.html`: number boxes, STRIP EDGE segmented); the QA dump generic for any markup tab (`SETUXV`, `SETTAB`); tests `audio-settings-markup.sh` (25), `palette-settings-markup.sh` (19). Then the value keys on markup tabs (wheel, middle-click; library `UX_wheel_took%`, `output` CSS that applies) and APPEARANCE (`settings-appearance.html`: THEME from `<!--#OPTIONS THEME-->`, colours with alpha, resets from DRAW's factory / theme values through the library's new `UX_set_default`; `appearance-settings-markup.sh` 21), FONTS & TEXT (`settings-fonts.html`: preset rows `p_<KEY>` on the same key as the number box, the sample text's insert buttons, `\{` for a literal brace; the char grid's colour setting is now read - it never was; `fonts-settings-markup.sh` 20), DIRECTORIES (`settings-dirs.html`: folder / `.dset` fields through DRAW's dialogs, DRAW's own folders as `{DIR_*}` host vars, OPEN_<KEY> buttons; `dirs-settings-markup.sh` 19), BROWSER (`settings-browser.html`: the places as 16 hidden values + `show-if` rows, ADD / X / RESET buttons; `SETUX_push` pulls a clamped value back on a finished change; `browser-settings-markup.sh` 20). Then GRID & GUIDES, PEN CONTROL, TEXTMODE (editor rows as pseudo-keys), CODE (VARS as raw HTML), PANELS (the panel scales and SET ALL as dropdowns) and GENERAL - **every Settings tab is on markup (2026-12-20)**; `SETUX_push` now sends only the keys the user changed (a derived key went stale and was pushed back), tests `grid-`, `pen-`, `textmode-`, `code-`, `panels-`, `general-settings-markup.sh`. |

---

## 15. Later / out of scope

- CSS `float` (decision 6), `display:grid`, `@media`, transitions / animations,
  `::before` / `::after`, sibling selectors, `:nth-child`, `calc()`.
- A script language in markup (decision 11 chose expressions).
- Docking in the library (decision 7).
- Right-to-left text, IME, screen readers.

## 16. Open questions

1. ~~**`$CONSOLE:ONLY` vs a standalone form**~~ - DECIDED in M4-3 (2026-12-15): opt-in per
   program. A layer that wants its form on its own uses `$CONSOLE` + `$SCREENHIDE`, includes
   the UX library and `ASSETS/CODE/DRAW-LAYER-FORM.BI/BM`; run with no arguments it opens a
   window (picture + form, values as `DRAW_<NAME>` env so `DRAW_IN$` / `DRAW_NUM#` are
   unchanged), run by DRAW / with an output file it draws once, window hidden. The template
   stays `$CONSOLE:ONLY` (no display needed, a fast link). A helper program was dropped: it
   would need the UX library on the user's machine just the same. Sample `MOIRE.draw.bas`,
   QA `code-layer-standalone.sh`.
2. ~~**Name clashes**~~ - DECIDED (Rick, 2026-12-21): form values share the `DRAW_<NAME>`
   namespace; a value named like a built-in var is left out (the panel notes it). No
   `DRAW_IN_<NAME>` prefix - programs keep reading `DRAW_IN$` / `DRAW_NUM#` as they do.
3. ~~Margin collapsing~~ / 4. ~~HTML strictness~~ - RmlUi decides layout; `UX-CONVERT` reads
   forgiving HTML5-style markup (unquoted attributes, optional end tags) and writes strict RML.
5. ~~**Bitmap fonts in CSS**~~ - DECIDED (Rick, 2026-12-21): by the name the Text tool's font
   list shows (`font-family: "Topaz"`); QB64's built-ins stay `"QB64 8"` / `"QB64 14"` /
   `"QB64 16"`. A bitmap font draws at whole-number scales of its own size only. A web
   browser previewing the page falls back to its own font for these names.
6. ~~Sidecar preview in a browser~~ - decided: yes, the browser kit (decision 22, section 2.6).
7. ~~TEXT_INPUT~~ - RmlUi edits text itself (decision 24).
8. **Drawing path**: software into a QB64 image (the spike: ~2.4 ms per full redraw of
   400x420; a large dialog redrawn whole every change may need dirty rectangles) or RmlUi's
   OpenGL backend inside QB64-PE's `_GL` - measure in M1 with a full-size Settings-like form.
9. **Fonts** - DECIDED in M1 (2026-12-14): neither. UX's own RmlUi font engine draws
   glyph atlases that the BASIC side renders with QB64-PE's fonts (`_LOADFONT` TTF / OTF,
   the built-in `_FONT 8 / 14 / 16`, and through the host any font the program has - DRAW's
   bitmap fonts). The engine asks the host for a face it lacks (family, size, weight,
   style) and lays the text out on the next update. Why: QB64-PE links its own FreeType
   only when a program loads fonts, so a second, vendored FreeType would clash at link
   time; QB64's fonts are what a QB64 program already uses; pixel fonts stay crisp at 1x.
   Cost: one atlas per (family, size, weight, style), built in BASIC (~ms each).
10. **Licences**: RmlUi (MIT) notices shipped with the library and with DRAW (FreeType is
    QB64-PE's own, already credited by QB64-PE; UX adds none).
11. **Building** - DECIDED in M1 (2026-12-14): `native/build.sh` once per checkout and OS
    (RmlUi's 195 sources: ~17 s at -j16 on gyromite, a 7.6 MB archive). A unity header fails
    on RmlUi's duplicate file-static names and would recompile RmlUi in every program
    build. The archive is linked through a generated `ux_link.bi` that names it by
    absolute path, because QB64-PE looks for a static library relative to its own
    folder (only `./` means the source folder), not the including file.

---

## 17. ENGINE SPIKE (2026-12-14, decision 24)

Rick asked whether an existing engine could be built in instead of writing one. Spiked
**RmlUi 6.3** (MIT) and **litehtml v0.10** (BSD) on the same form (title, a disclosure,
SPEED slider + value, WRAP checkbox, MODE dropdown, a FREQ box shown only for WAVE, a
RANDOMIZE button, a scrolling log), drawn by our own software renderer into a buffer in
QB64's pixel layout, text in `unscii-16.ttf` (DRAW's VGA 8x16 font). Code and pictures:
`/tmp/claude-1000/s/860386557018/scratchpad/uxspike/` (scratch, not kept).

| | RmlUi | litehtml |
|---|-------|----------|
| What it is | a UI toolkit: HTML-like markup (RML) + CSS (RCSS), layout, controls, events, data binding, animation | an HTML / CSS layout engine: parses, cascades, lays out, asks you to draw |
| Source | ~54k lines C++17 | ~55k lines C++ (incl. the gumbo parser) |
| Build (16 cores) | 9.7 s | 6.8 s |
| Our glue | render interface: 7 functions (triangles + textures + scissor) ~90 lines | container: ~25 functions (fonts, text, fills, borders, clips) ~110 lines |
| Flex, overflow | yes; scrollbars + wheel (smooth, needs time ticks) | flex yes (browser-faithful: loose text becomes an item); overflow clips, **no scrolling** |
| Controls | range, checkbox, radio, text, textarea, select (list on top), button, progress, tabs; styled by parts (`slidertrack`, `sliderbar`, `selectbox` ...) | **none** - inputs, select, details draw nothing |
| Binding | `{{ speed }}`, `data-value` (two-way), `data-checked`, `data-if`, `data-visible`, `data-for`, `data-event-click="seed = seed + 7"`, `data-attr-*`, `data-class-*`; the program's own variables, `DirtyVariable` to push a change | none |
| Default look | **none** (no user-agent sheet: even `<p>` is inline) - ours to write | browser-like defaults |
| Browser differences | loose text in a flex row is dropped (needs a `<span>`); no `<details>`; expressions are C-like (`==`, `&&`, `? :`), no `%` | close to a browser |
| Speed (400x420, software) | first frame 13 ms, then ~2.4 ms per full redraw | parse + layout 1.4 ms, draw 0.5 ms |
| Crisp pixel text | yes (unscii-16 at 16 px) | yes |
| **From QB64-PE** | **works**: `DECLARE LIBRARY "./ux_rml"` + `libux_rml.a` (RmlUi + FreeType + its png / zlib / bzip2 / brotli merged); BASIC sends mouse input, reads and sets values; draws straight into `_MEMIMAGE` | not tried (same route) |
| .exe size | +3.8 MB (2.3 -> 6.1 MB console build; DRAW is 37 MB) | ~+2 MB (estimate) |

Findings:

- **RmlUi does most of what this plan would otherwise build** (M1 + most of M3): parser,
  cascade, flex, scrolling, controls, events, binding. Left for UX: the `UX_` QB64 API (a
  value store by name through RmlUi's custom getters / setters, not fixed structs), the
  default stylesheet, the host functions, widgets it lacks (COLOR, FILE, FOLDER, KEYBIND,
  TABLE / TREE as RML templates), windows / docks, and an **HTML -> RML step** so forms are
  still written as HTML that opens in a browser (wrap loose text, `<details>` -> a template,
  link the default sheet, BASIC-flavoured expressions -> RmlUi's).
- **litehtml** gives browser-faithful layout only; every control, scrolling, input and
  binding would still be ours - roughly half of writing our own.
- **Costs of either**: C++ inside QB64_GJ_LIB (prebuilt `lib*.a` per OS, built by a script /
  CI, or compiled from a unity header at first build), and FreeType's static dependencies
  (or a FreeType built without png / brotli / bzip2, or RmlUi's font interface on stb_truetype).
- QB64-PE notes: on Linux / macOS a static library must be named `lib<name>.a` (Windows:
  `<name>.a`); pass `_OFFSET` as `intptr_t` in the header. A header is found beside the
  file that includes it (a fallback in `qb64pe.bas`), a static archive is not - see open
  question 11.

## Appendix: Rick's original notes (2026-12-14)

```
## WIDGET TYPES
- FLEX
- DISCLOSE
- TEXT_LABEL
- CHECKBOX
- RADIO
- LIST
- SPINNER
- SLIDER
- COLOR
- DROPDOWN
- FILE
- POPUP
- FOLDER
- BUTTON
- TEXT_INPUT
- TEXT_AREA
- BROWSER
- IMAGE
- TABLE

## COMMON WIDGET PROPERTIES
- OFFSET X
- OFFSET Y
- POSITION_X
- POSITION_Y
- WIDTH
- HEIGHT
- PADDING_T
- PADDING_R
- PADDING_B
- PADDING_L
- MARGIN_T
- MARGIN_R
- MARGIN_B
- MARGIN_L
- IS_BLOCK
- IS_FLOAT
- ALIGN_H
- ALIGN_V
- FONT_FACE
- FONT_SIZE
- FONT_STYLE
- FONT_COLOR
- BG_COLOR
- FG_COLOR
- BORDER_COLOR
- TOOLTIP

## SPECIFIC WIDGET PROPERTIES

### FLEX
(from: https://flexbox.malven.co/)

- FLEX_START
- FLEX_END
- CENTER
- STRETCH
- SPACE_BETWEEN
- SPACE_AROUND
- FLEX_DIRECTION
  - ROW
  - ROW_REVERSE
  - COLUMN
  - COLUMN_REVERSE
- FLEX_WRAP
  - NOWRAP
  - WRAP
  - WRAP_REVERSE
- JUSTIFY_CONTENT
  - FLEX_START
  - FLEX_END
  - CENTER
  - SPACE_BETWEEN
  - SPACE_AROUND
  - SPACE_EVENLY
- ALIGN_ITEMS
  - FLEX_START
  - FLEX_END
  - CENTER
  - BASELINE
  - STRETCH
- ALIGN_CONTENT
  - FLEX_START
  - FLEX_END
  - CENTER
  - SPACE_BETWEEN
  - SPACE_AROUND
  - STRETCH
- ORDER
- FLEX_GROW
- FLEX_BASIS
- FLEX_SHRINK
- ALIGN_SELF
```
