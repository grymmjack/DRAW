# Chapter 24 — 🧾 Code Layer Forms

> 🎯 **Goal:** Give a code layer controls of its own. Write its form in HTML and
> CSS, and read each value in your QB64-PE program by name.

<!-- films: playlist 9 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLXrYICT3E7UM" title="DRAW in detail 9: Code, shaders and 3D"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 9: Code, shaders and 3D](https://www.youtube.com/playlist?list=PLXrYICT3E7UM)
<!-- /films -->

A code layer's **form** is the set of controls DRAW shows for it in the **LAYER
PROPERTIES** panel: sliders, colours, lists, text, tabs. Move one and the layer draws
again with the new value. You write the form in **HTML and CSS**, as for a web page, and
your QB64-PE program reads each value by its name.

This page covers how a value travels from a control to your program and back to the
layer, every control and attribute a form can use, styling with CSS, reading values in
QB64-PE, presets, and finding mistakes. It ends with a **tutorial that builds a form from
scratch** in six steps. The code layers themselves (writing a program, directives, the
values DRAW passes, refresh, saving) are in [Chapter 23 — Code Layers](23-code-layers.md).
The text is also `SAMPLES/CODE-LAYERS/FORMS.md`, beside the samples.

## Contents

- [How a value travels](#how-a-value-travels)
- [Where a form comes from](#where-a-form-comes-from)
- [What your program gets](#what-your-program-gets)
- [The controls](#the-controls)
- [Attributes](#attributes)
- [Expressions](#expressions)
- [Buttons and actions](#buttons-and-actions)
- [Styling with CSS](#styling-with-css)
- [Reading values in QB64-PE](#reading-values-in-qb64-pe)
- [Presets and keyframes](#presets-and-keyframes)
- [Finding mistakes](#finding-mistakes)
- [Tutorial: a star, from scratch](#tutorial-a-star-from-scratch)
- [The same forms in your own programs](#the-same-forms-in-your-own-programs)
- [The samples, by what their forms show](#the-samples-by-what-their-forms-show)

---

## How a value travels

```
 STAR.html + STAR.css          the form you write
        |  converted by the UX library (QB64_GJ_LIB/UX) to RmlUi's own markup
        v
 LAYER PROPERTIES panel        drawn in DRAW's theme; every name= is a value
        |  you move a slider: POINTS = 7          (one undo step)
        v
 the layer's values            POINTS=7, SHAPE=STAR ... kept in the .draw
        |  DRAW runs the program it already compiled:
        |      STEP6.draw  OUTPUT.png  256 256
        |  with DRAW_POINTS=7, DRAW_SHAPE=STAR ... in its environment
        v
 your program                  points = DRAW_NUM#("POINTS", 5)  ... draws ...
        |                      _SAVEIMAGE OUTPUT$, img&, "PNG"
        v
 the layer                     DRAW puts the PNG on the layer
```

1. **The form is found.** DRAW looks beside the program for a form named like it
   (`STAR.html` for `STAR.draw.bas`), then for a form inside the source, then for
   `'$UX:INPUT` lines (see [Where a form comes from](#where-a-form-comes-from)).
2. **It is converted.** The UX library in DRAW (`includes/QB64_GJ_LIB/UX`) turns the HTML
   and CSS into the markup of RmlUi, the library that draws it. Edit the HTML or CSS while
   DRAW is open and the panel shows the new form straight away.
3. **Every element with a `name=` is a value.** Its first value comes from the HTML:
   `value="5"`, `checked`, `selected`. The values live with the layer, not the form: two
   layers of one program each keep their own.
4. **You change a control.** The layer's values change, and the change is one undo step:
   a whole slider drag, or a text field from the first key until you click away.
5. **DRAW runs your program** - the one it already compiled. Changing a value never
   compiles again; saving the source does. It runs as `program OUTPUT.png WIDTH HEIGHT`
   with each value in the environment as **`DRAW_<NAME>`**: `DRAW_POINTS=7`. DRAW's own
   values are there too (`DRAW_FRAME`, `DRAW_DO_CW` ...: [Every value](23-code-layers.md#every-value)).
   While a run is going, only the newest values wait for the next one.
6. **Your program reads them** with `DRAW_NUM#`, `DRAW_IN$` or `DRAW_TEXT$`
   ([Reading values in QB64-PE](#reading-values-in-qb64-pe)), draws, and saves the PNG.
7. **DRAW puts the picture on the layer.** If the program fails, the layer shows the error.
8. **The values are kept**: in the `.draw` file with the layer, in presets you save, and
   per frame when you key them ([Presets and keyframes](#presets-and-keyframes)).

The same values also fill `@NAME@` in the command lines of Settings > CODE.

---

## Where a form comes from

| Where | Looks like | Use it for |
|-------|------------|------------|
| A file beside the program, named like it | `STAR.html` (and `STAR.css`, linked from it) beside `STAR.draw.bas` | Any form: the most room, and it opens in a web browser too |
| A block inside the source | `'$UX:FORM` ... `'$UX:END FORM`, each line a comment | A small form that travels inside the one file |
| `'$UX:INPUT` lines | `'$UX:INPUT POINTS RANGE 3 24 5 1 "POINTS"` | A plain list of controls, no HTML at all ([the line types](23-code-layers.md#inputs-the-layer-properties-panel)) |

DRAW takes the first it finds, in that order. A form block or HTML file makes the
`'$UX:INPUT` lines unused: keep only one.

**The form's id** names the folder its presets are kept in. It is the `id` of the
`<form>` (`<form id="STAR">`), else the program's name in capitals. Give two programs
the same id and they share presets.

A form file is ordinary HTML:

```html
<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>STAR</title>
<link rel="stylesheet" href="STAR.css">
</head><body>
<form id="STAR">
  <label>POINTS <input type="range" name="POINTS" min="3" max="24" value="5"></label>
  <output>{POINTS}</output>
</form>
</body></html>
```

`<style>` blocks work as well as `<link rel="stylesheet">`. There is no JavaScript: what
a script would do, [attributes](#attributes) and [expressions](#expressions) do.

---

## What your program gets

Each value reaches the program as text in `DRAW_<NAME>`, the name in capitals.

| Control | Your program gets |
|---------|-------------------|
| a slider, a number box | the number: `7`, `0.25`, `-40` |
| a checkbox, a switch, a toggle button | `-1` when on, `0` when off |
| radio buttons, a segmented row, a dropdown | the chosen one's `value` (else its text): `STAR` |
| a list of many (`select multiple`) | the chosen ones joined by `\|` in list order: `SUN\|BORDER`; none: empty |
| a table | the chosen row's key: its `value=`, else its first cell |
| a tree | the chosen node's `value=`, else its label |
| a colour | `#RRGGBB` |
| a text field, password, search, email, url, tel | the text (it may be empty) |
| a text area | the text, its lines split by real line breaks |
| a file, folder or save field, a picture browser | a path (a browser: several joined by `\|`) |
| a key field | the key's name: `ENTER`, `F5`, `CTRL+SHIFT+S` |
| a hidden input | its `value` |
| named tabs (`<tabs name="PAGE">`) | the open tab's label |

Names are not case sensitive (`points` and `POINTS` are one value) and use letters,
digits and `_`. Two rules:

- **DRAW's own names are taken.** `FRAME`, `FRAMES`, `OUTPUT` and every `DO_`, `DL_`,
  `S_` and `D_` name are values DRAW sets. A control with one of those names is left
  out, and the panel says so under the form.
- **Every name in a `{...}` is a value.** Text in braces is an expression even inside a
  tooltip: `title="USE {expr}"` makes a value called `EXPR`. Write braces only where you
  mean one.

---

## The controls

LAYER PROPERTIES shows all of these (the CODE EFFECT dialog's forms use the same library). `GAMUT.html`
beside this file uses every one of them; the comment at its top says where each one is.

### Text and numbers

```html
<input type="text" name="TITLE" value="GAMUT" maxlength="20" placeholder="A NAME">
<input type="password" name="CHEAT">              <!-- the text, shown as dots -->
<input type="search" name="FIND">                 <!-- search / email / url / tel: text fields -->
<textarea name="CREDITS" rows="4">ONE LINE
ANOTHER</textarea>
<input type="number" name="SEED" min="1" max="9999" step="1" value="64">
<input type="hidden" name="VERSION" value="1.2.0">
```

- A **number box** has ▲ / ▼ buttons (held, they repeat; `Shift` = ten steps), takes the
  wheel, and keeps a typed number inside `min` / `max` when you press Enter or click away.
- `readonly` shows a field you cannot change; `required`, `pattern="[A-Z]{1,3}"` and
  `case="upper"` check or change what is typed.
- A **hidden** input is a value with nothing on screen: a version number, a setting the
  form's buttons change (`on-click`).

### Sliders, checkboxes, choices

```html
<input type="range" name="WAVE" min="0" max="12" step="1" value="3">
<input type="range" name="TITLEY" min="0" max="100" value="70" orient="vertical">
<label><input type="checkbox" name="SCANLINES" checked> SCANLINES</label>
<label><input type="checkbox" name="CRT" switch checked> CURVED GLASS</label>
<button toggle name="BLINK" checked>BLINK</button>
<label><input type="radio" name="BG" value="SOLID"> SOLID</label>
<label><input type="radio" name="BG" value="GRID" checked> GRID</label>
```

- `orient="vertical"` stands a slider up.
- `switch` draws a checkbox as a sliding switch; `<button toggle>` is a button that stays
  down. Both give `-1` / `0`, like a checkbox.
- Radio buttons with one `name` are one value. Wrap them in `<div role="radiogroup">` and
  the arrow keys move between them.

A **segmented row** is buttons that pick one value:

```html
<div role="segmented" name="SHAPE">
  <button value="STAR" checked>STAR</button><button value="BURST">BURST</button>
</div>
```

### Dropdowns and lists

```html
<select name="TFONT">
  <optgroup label="PIXEL"><option>PRESS START<option>04B</optgroup>
  <optgroup label="DISPLAY"><option>ALAGARD</optgroup>
</select>
<select name="PICFIT" size="4"><option>FIT<option selected>FILL<option>STRETCH<option>TILE</select>
<select name="DECOR" multiple size="6"><option selected>SUN<option>RAYS<option selected>BORDER</select>
```

- `<optgroup label>` is a heading inside the list; it is never the value.
- With `size="4"` the dropdown becomes a **list** four rows high that scrolls.
- With `multiple` the list takes several: `Ctrl+click` one more or one less, `Shift+click`
  a run of them. The value is `SUN|BORDER`.

### Colours, files, keys

```html
<input type="color" name="TCOL1" value="#FFE45C">
<input type="file" name="TFILE" accept=".ttf, .otf">
<input type="folder" name="SPRITEDIR">
<input type="save" name="COPYTO" accept=".png">
<input type="key" name="STARTKEY" value="ENTER">
```

- A **colour** is a swatch and its `#RRGGBB`. Click the swatch for DRAW's colour picker, or
  type into the field.
- **File**, **folder** and **save** are a path field and a `...` button that opens DRAW's
  file dialog (`accept` = the kinds of file it lists).
- A **key** field: click it, then press a key (with `Ctrl` / `Shift` / `Alt` if you like).
  `Backspace` clears it, `Esc` leaves it.

### Tables, trees, a file browser

```html
<table name="HILITE" sortable resizable>
  <thead><tr><th>NAME</th><th>SCORE</th></tr></thead>
  <tbody>
    <tr value="ACE"><td>ACE</td><td>98000</td></tr>
    <tr value="BOB" selected><td>BOB</td><td>75500</td></tr>
  </tbody>
</table>

<table name="STAR" data-rows="CREDITS">
  <thead><tr><th>ON THE SCREEN</th></tr></thead><tbody></tbody>
</table>

<tree name="EMBLEM">
  <node label="GAME" open>
    <node value="STAR" selected>STAR</node>
    <node value="HEART">HEART</node>
  </node>
</tree>

<browser name="PICTURE" path="../" accept=".png, .jpg" view="thumbs" thumb-size="48"></browser>
```

- A **table** with a `name` is a choice: click a row, or use the arrow keys. `sortable`:
  a click on a header sorts by that column (again: backwards); `resizable`: drag a
  header's right edge.
- `data-rows="CREDITS"` fills the table from another value: one row a line, cells split
  by a Tab. Above, the table follows the CREDITS text area as you type.
- A **tree** opens and closes with the arrow beside a node, a double-click, or
  `Right` / `Left`.
- A **browser** lists files: `path` (from the form's folder), `accept`, `view` (`list`,
  `details`, `thumbs`), `sort`. Double-click a folder to go in. The value is the chosen
  path.

### Readouts

```html
<output>{WAVE}</output>
<progress max="9" value="{LIVES}"></progress>
<meter min="0" max="99990" low="30000" high="75000" optimum="99990" value="{MYSCORE}"></meter>
```

- An `<output>` after a slider is the number beside it: the wheel, a middle-click (back
  to the default) and a double-click (type a value) work on it too.
- A **meter** is a bar coloured by how good its value is: the part of the range
  (below `low`, between, above `high`) holding `optimum` is green, the next amber,
  the far one red.

### Grouping

```html
<tabs name="PAGE">
  <tab label="TITLE"> ... </tab>
  <tab label="SCENE"> ... </tab>
</tabs>

<fieldset enable-if="COINOP">
  <legend>COINS</legend> ...
</fieldset>

<details name="MORE" open><summary>PRESS START</summary> ... </details>
<details name="MORE"><summary>COIN-OP</summary> ... </details>
```

- **Tabs** are pages. The open one is kept with the form; with a `name`, it is a value
  too (the program can tell which page you are on).
- A **fieldset** is a box with a heading; `enable-if` on it greys everything inside.
- **Details** fold. Give several the same `name` and they are an accordion: opening one
  closes the others.

### Menus

```html
<button menu="OPTS">TITLE OPTIONS ...</button>
<p contextmenu="OPTS">... right-click here ...</p>

<menu id="OPTS">
  <li type="checkbox" name="GLOW" checked>GLOW</li>
  <hr>
  <li type="radio" name="ALIGN" value="LEFT">LINE UP LEFT</li>
  <li type="radio" name="ALIGN" value="CENTER" checked>LINE UP IN THE MIDDLE</li>
  <menu label="LETTERS">
    <li type="radio" name="TCASE" value="UPPER" checked>UPPER CASE</li>
  </menu>
  <hr>
  <li action="reset">EVERY VALUE BACK</li>
</menu>
```

`menu="ID"` opens the menu under the element on a click; `contextmenu="ID"` opens it at
the pointer on a right-click. Checkbox and radio items are values like any other. A
`<menu label>` inside is a submenu.

### Not in the panel

`<canvas>`, `<panel>` and `<dialog>` windows, and submit / cancel buttons are for
programs that show a form of their own (with `DRAW-LAYER-FORM`, see
[On its own, with its form](23-code-layers.md#on-its-own-with-its-form)). The library's full
list is `includes/QB64_GJ_LIB/UX/docs/SUPPORT.md`.

---

## Attributes

| Attribute | What it does |
|-----------|--------------|
| `name="POINTS"` | makes the element a value |
| `value`, `checked`, `selected` | the starting value |
| `show-if="SHAPE <> 'BURST'"` | shows the element only while the expression is TRUE |
| `enable-if="OUTLINE"` | greys it (and everything inside it) unless TRUE |
| `checked-if="MYSCORE >= 98000"` | a checkbox that shows the expression - an indicator, with no `name` (use it with `disabled`) |
| `value-if="IIF(MYSCORE >= 75500, '2ND', '3RD')"` | a field that shows the expression (use it with `readonly`) |
| `{expr}` in text | the expression's value, worked out again whenever a value changes |
| `{expr}` in an attribute | the same: `max="{IIF(SPRITES > 8, 24, 40)}"` |
| `{expr}` in `style=` | a live style: `style="background-color: {TCOL1}"` (a swatch that follows a colour) |
| `on-click="SEED = SEED + 1"` | a button that sets values ([Buttons and actions](#buttons-and-actions)) |
| `action="reset"`, `action="cmd:NAME"` | a button that resets the form, or runs a DRAW command |
| `status="THE HINT"` | the hint on DRAW's status bar while the pointer is over it |
| `title="THE TIP"` | a tooltip; `&#10;` starts a new line |
| `random="off"` | the panel's **RANDOM GO** leaves it alone (on a control, or on a row around it) |
| `live` | a slider sends its value while you drag (the layer may draw many times) |
| `default="70"` | the value a middle-click or double-click puts back |
| `readonly`, `disabled` | cannot be changed; disabled is also greyed |
| `placeholder="A NAME"` | grey text in an empty field |
| `maxlength`, `size`, `rows`, `cols` | as in HTML |
| `required`, `pattern`, `case="upper"` | checking and changing what is typed |
| `hidden` | not shown at all |
| `menu="ID"`, `contextmenu="ID"` | opens a `<menu id>` ([Menus](#menus)) |
| `host-value="FG"` | the control shows and sets DRAW's own foreground colour (`BG`: background) |
| `tabindex="-1"` | `Tab` skips it |

---

## Expressions

`show-if`, `enable-if`, `checked-if`, `value-if`, `on-click` and `{...}` take BASIC:

| Write | Means |
|-------|-------|
| `SHAPE = 'STAR'`, `SHAPE <> 'STAR'` | equal, not equal (text in `'...'` or `"..."`) |
| `POINTS > 8 AND OUTLINE` | `AND`, `OR`, `NOT` - true or false, not bit by bit |
| `+ - * / \ MOD`, `( )` | arithmetic; `\` is whole-number division; `+` also joins text |
| `TRUE`, `FALSE` | -1 and 0 |
| `IIF(c, a, b)` | `a` when `c` is TRUE, else `b` |
| `ABS INT FIX SGN SQR MIN MAX CLAMP` | numbers |
| `LEN UCASE$ LCASE$ LEFT$ RIGHT$ MID$ STR$ VAL HEX$` | text |
| `FORMAT$(x, 2)` | `x` with two decimals |

A checkbox is TRUE when ticked, so `enable-if="OUTLINE"` needs no `= -1`. Examples from
the samples:

```html
<p>{IIF(LEN(WORDS), WORDS + ' - ', '')}A {POINTS}-POINT {SHAPE}</p>
<div class="row" show-if="BG = 'STARS' OR BG = 'GRID'"> ... </div>
<input type="range" name="SPRITESIZE" min="8" max="{IIF(SPRITES > 8, 24, 40)}">
```

In an HTML attribute, **quote an expression that has `>` or spaces in it**:
`checked-if="S >= 10"`. Unquoted, the attribute ends at the first space or `>`.

---

## Buttons and actions

```html
<button on-click="SEED = IIF(SEED >= 9999, 1, SEED + 1)">REROLL</button>
<button on-click="MYSCORE = 99990: LIVES = 9">MAX OUT</button>
<button action="reset">RESET</button>
<a action="cmd:Reset Zoom">RESET THE ZOOM</a>
```

- `on-click` runs statements: `NAME = expression`, several split by `:`. It is one
  change - one undo step, one new picture.
- `action="reset"` puts every value back to the form's own.
- `action="cmd:NAME"` runs a DRAW command by its name in the command palette
  (`?`), or by its number. It works on a button, a link or a menu item.

---

## Styling with CSS

The panel draws the form with RmlUi, which reads CSS much as a browser does: selectors,
the box model, flexbox, borders, radii, shadows, gradients, transitions. A narrow panel
suits flexbox rows:

```css
form { display: block; padding: 2px 4px; }
.row { display: flex; align-items: center; gap: var(--ux-gap); margin: 3px 0; }
.row > label { flex: 0 0 auto; width: 33%; }
.row > input.range, .row > select, .row > .ux-color { flex: 1 1 0; width: 1px; }
.row > .ux-output { flex: 0 0 auto; width: 3em; text-align: right; }
```

`flex: 1 1 0; width: 1px` lets a control take the room that is left without pushing
the row wider than the panel.

### DRAW's theme

`var(--ux-...)` gives DRAW's theme, so the form follows any theme:

| Variable | Is |
|----------|----|
| `--ux-bg`, `--ux-fg`, `--ux-dim` | the panel's background, text, quiet text |
| `--ux-border`, `--ux-field` | edges; the inside of fields |
| `--ux-button`, `--ux-button-hover` | buttons |
| `--ux-accent`, `--ux-accent-fg` | the highlight colour, and text on it |
| `--ux-danger`, `--ux-selection` | warnings; selected text |
| `--ux-font`, `--ux-font-size`, `--ux-gap` | the panel's font, its size, the usual gap |

Any theme key is `var(--theme-<key>)` (`--theme-panel-bg`), and these colour names work
anywhere a colour does: `fg` and `bg` (DRAW's paint colours), `pal-0`, `pal-1` ... (the
palette).

### The classes UX gives controls

Style these like any class:

| Class | On |
|-------|----|
| `input.range`, `input.text`, `input.checkbox` ... | inputs, by their type |
| `.ux-output` | an `<output>` |
| `.ux-number`, `.ux-color`, `.ux-file` | the number box, colour and file controls (the whole control) |
| `.ux-segmented` | a segmented row; its buttons inside |
| `.ux-switch` | a switch |
| `.ux-list`, `.ux-opt`, `.ux-sel` | a list, its rows, the chosen ones |
| `.ux-tree`, `.ux-node` | a tree and its nodes |
| `.ux-tabs`, `.ux-tab`, `.ux-tabpanel` | tabs |
| `progress.ux-meter.ux-good` / `.ux-fair` / `.ux-poor` | a meter, by how good it is (style its `fill`) |
| `.ux-menu`, `.ux-item` | a menu and its items |

**INSPECT FORM...** ([Finding mistakes](#finding-mistakes)) shows the classes and the
styles each element ends up with.

### Pictures and fonts

- `<img src="TILES-IMAGES/arc.png">`: a path from the form's folder. `src="theme:NAME"`
  is a picture from the current theme's `IMAGES` folder.
- `@font-face { font-family: X; src: url(x.ttf) }` loads a font; `"QB64 8"` and
  `"QB64 16"` are QB64's own 8x8 and 8x16, crisp.
- Any font in the Text tool's font list works by the name the list shows:
  `font-family: "IDC Topaz1.3.8X8 8x8"` for a bitmap font, `"Tiny5"` for a TrueType one.
  A bitmap or colour bitmap font is drawn at a whole-number size of its own (an 8-pixel
  font at `font-size: 16px` is drawn twice as big; 12px rounds to that too), in the text
  colour - a colour font's own colours are not kept. Characters past plain ASCII follow
  the PC (CP437) character set. A web browser previewing the form does not have these
  fonts and uses its own.

### What CSS cannot do here

No `display: grid` (use flex rows), no `order`, no `::before` / `::after`, no
`clip-path`. Bold and italic need a bold or italic font loaded. CSS variables are set
once for the whole form, not per element. `includes/QB64_GJ_LIB/UX/docs/SUPPORT.md`
has the full list.

---

## Reading values in QB64-PE

`DRAW-LAYER.BM` (in `ASSETS/CODE`; the samples have copies) reads them. Include it at
the very end of the program, after `SYSTEM 0`:

```vb
points = DRAW_NUM#("POINTS", 5)        ' a number; 5 when DRAW_POINTS is not set
shape$ = DRAW_IN$("SHAPE", "STAR")      ' text; "STAR" when not set or empty
words$ = DRAW_TEXT$("WORDS", "STAR!")   ' text that may be empty on purpose
...
SYSTEM 0
'$INCLUDE:'DRAW-LAYER.BM'
```

The second argument is the value to use when the program runs **by hand**, outside
DRAW, so it still draws something. Use the form's own defaults there.

| Function | In DRAW | Run by hand |
|----------|---------|-------------|
| `DRAW_NUM#(name, d)` | the value as a number | `d` |
| `DRAW_IN$(name, d)` | the value; **`d` when it is empty** | `d` |
| `DRAW_TEXT$(name, d)` | the value as it is, empty included | `d` |

Use `DRAW_TEXT$` for anything a person may leave empty: a text field, a list of many
with nothing chosen, a path. `DRAW_IN$` would give its default instead.

Recipes:

```vb
' a checkbox / switch / toggle button
IF DRAW_NUM#("OUTLINE", -1) <> 0 THEN ...

' a colour, #RRGGBB
FUNCTION HexColor~& (h$)
    HexColor~& = _RGB32(VAL("&H" + MID$(h$, 2, 2)), VAL("&H" + MID$(h$, 4, 2)), VAL("&H" + MID$(h$, 6, 2)))
END FUNCTION

' a list of many: is SUN one of the chosen?
decor$ = "|" + UCASE$(DRAW_TEXT$("DECOR", "SUN|BORDER")) + "|"
IF INSTR(decor$, "|SUN|") THEN ...

' a text area, line by line
t$ = DRAW_TEXT$("CREDITS", "") + CHR$(10)
DO WHILE LEN(t$)
    p = INSTR(t$, CHR$(10)): line1$ = LEFT$(t$, p - 1): t$ = MID$(t$, p + 1)
    ...
LOOP

' a path chosen in a browser may be relative to the form's folder
IF _FILEEXISTS(p$) = 0 THEN p$ = DRAW_IN$("S_PN", "") + p$
```

`DRAW_S_PN` is the folder of the program's source: the form's folder. A program
starts in its own folder (QB64 programs do), which is not always that one.

---

## Presets and keyframes

<!-- films: 9.02 -->
<a href="https://youtu.be/mzMv5NcdA-c" title="A code layer that moves"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A code layer that moves](https://youtu.be/mzMv5NcdA-c)
<!-- /films -->

**Presets** are saved values. The bar on top of every form lists them: **SAVE**, **REN**,
**DEL**, and RANDOM **GO** ([Kept with the picture](23-code-layers.md#kept-with-the-picture)).
Each preset is a text file of `NAME=value` lines, `<name>.uxp`, in DRAW's data folder
under `CODE-LAYERS/PRESETS/<form id>/`:

```
POINTS=6
SHAPE=STAR
WORDS=SHERIFF
```

- A preset named **DEFAULT** gives a new layer of the program its first values.
- To ship presets with your program, put `.uxp` files in
  `ASSETS/PRESETS/CODE-LAYERS/<form id>/`. DRAW copies each into the user's folder once.
- Mark a control `random="off"` and GO leaves it alone: a seed, words, a path.

**Keyframes**: when the picture has frames, a diamond beside a slider, number box,
checkbox, dropdown or radio group keys it per frame, and the layer draws once per frame
with `DRAW_FRAME` = 1, 2 ... ([Keyframes](23-code-layers.md#keyframes-values-that-change-over-the-frames)).
A program can also use `DRAW_FRAME` / `DRAW_FRAMES` itself to move with no keys at all
(step 6 of the tutorial does both).

---

## Finding mistakes

- **INSPECT FORM...** (the command palette, or right-click the LAYER PROPERTIES panel):
  the UX INSPECTOR on the form - every element, its classes, its styles, and a place to
  try a style live ([Inspecting a form](23-code-layers.md#inspecting-a-form)).
- **What the converter did not understand** - an element, an attribute, a CSS property -
  goes to DRAW's log as `LAYER PROPERTIES: ...` (`make run-logged`, or run DRAW with
  logging on).
- **A control does nothing**: check its `name` is not one of DRAW's own (the panel says
  so under the form), and that the program reads that name.
- **An expression is ignored**: quote attributes with `>` or spaces; braces in text are
  always an expression.
- **A value comes back as its default**: `DRAW_IN$` treats empty as not set; use
  `DRAW_TEXT$`.
- **The program**: the code button's **SHOW COMPILE LOG**, the error on the layer, and
  the samples in `DEBUG/` (`DEBUG-VARS` prints every value the program received).
- **Outside DRAW**: with `DRAW-LAYER-FORM` the program shows its own form in a window
  ([On its own, with its form](23-code-layers.md#on-its-own-with-its-form)); `GAMUT` and `MOIRE`
  do.

---

## Tutorial: a star, from scratch

<!-- films: 9.03 -->
<a href="https://youtu.be/zro9ACZ8Iz8" title="Write your own code layer"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Write your own code layer](https://youtu.be/zro9ACZ8Iz8)
<!-- /films -->

Six steps, each a working code layer in `TUTORIAL/` beside this page. Open any one
(FILE > OPEN..., or drag it onto the canvas) to see where that step ends.

![The tutorial's forms: STEP2 to STEP6](images/ch24-tutorial-forms.png)

### Step 1: a picture, no inputs

`TUTORIAL/STEP1.draw.bas` draws a gold star. Its first lines are the frame every code
layer has (DRAW writes it for you in a new layer: Layer > NEW LAYER OF KIND >
NEW CODE LAYER... and type a new name). Then the star:

```vb
points = 5: inner = .45
fill = _RGB32(255, 210, 63): edge = _RGB32(122, 59, 0)
cx = DO_CW& / 2: cy = DO_CH& / 2
r = cx: IF cy < r THEN r = cy
r = r * .9
FOR i = 0 TO points * 2 '               out to the radius, in to inner of it, by turns
    a = i * 3.14159265 / points - 3.14159265 / 2
    rr = r: IF i MOD 2 THEN rr = r * inner
    x = cx + COS(a) * rr: y = cy + SIN(a) * rr
    IF i > 0 THEN LINE (x0, y0)-(x, y), edge
    x0 = x: y0 = y
NEXT
PAINT (cx, cy), fill, edge '              the inside, up to the outline
```

Change a number, save, and the layer draws again. It works - but every change means
editing code.

### Step 2: ask for the values

`STEP2.draw.bas` asks DRAW for them. Each `'$UX:INPUT` line is a control:

```vb
'$UX:INPUT SHAPE   SELECT STAR|BURST|FLOWER STAR "SHAPE"
'$UX:INPUT POINTS  RANGE 3 24 5 1 "POINTS"
'$UX:INPUT INNER   RANGE 10 90 45 1 "INNER %"
'$UX:INPUT SECTION "COLOR"
'$UX:INPUT FILL    COLOR #FFD23F "FILL"
'$UX:INPUT OUTLINE CHECK TRUE "OUTLINE"
'$UX:INPUT EDGE    COLOR #7A3B00 "EDGE"
```

and reads them where the numbers were:

```vb
shape$ = UCASE$(DRAW_IN$("SHAPE", "STAR"))
points = DRAW_NUM#("POINTS", 5)
inner = DRAW_NUM#("INNER", 45) / 100
fill = HexColor~&(DRAW_IN$("FILL", "#FFD23F"))
edge = HexColor~&(DRAW_IN$("EDGE", "#7A3B00"))
IF DRAW_NUM#("OUTLINE", -1) = 0 THEN edge = fill
...
'$INCLUDE:'DRAW-LAYER.BM'
```

Now the panel has a dropdown, two sliders, a section with two colours and a checkbox.
Move POINTS and the star changes with no code edited and nothing compiled. The drawing
moved into a SUB, `Outline`, so the three shapes share it.

### Step 3: the form in HTML

`STEP3.draw.bas` is the same program with the `'$UX:INPUT` lines taken out. Its form is
`STEP3.html` beside it - found by the name:

```html
<form id="STEP3">
  <p>A {POINTS}-POINT {SHAPE}</p>
  <label>SHAPE
    <select name="SHAPE"><option>STAR<option>BURST<option>FLOWER</select>
  </label>
  <br>
  <label>POINTS <input type="range" name="POINTS" min="3" max="24" value="5"></label>
  <output>{POINTS}</output>
  ...
  <label><input type="checkbox" name="OUTLINE" checked> OUTLINE</label>
</form>
```

The names are the same, so the program needs no change. Two things are new: the line
at the top, `A {POINTS}-POINT {SHAPE}`, which follows the values, and `<output>` showing
a slider's number. With no stylesheet the controls simply follow one another.

### Step 4: a stylesheet

`STEP4.html` puts each control in a row, `<div class="row">`, links `STEP4.css`, and
gives each row a `status=` hint:

```html
<div class="row" status="HOW MANY TIPS">
  <label for="points">POINTS</label>
  <input id="points" type="range" name="POINTS" min="3" max="24" value="5">
  <output>{POINTS}</output>
</div>
```

`STEP4.css` lines the rows up with flexbox and takes its colours from DRAW's theme:

```css
.readout { color: var(--ux-accent); background-color: var(--ux-field); border: 1px var(--ux-border); }
.row { display: flex; align-items: center; gap: var(--ux-gap); margin: 3px 0; }
.row > label { flex: 0 0 auto; width: 33%; }
.row > input.range, .row > select, .row > .ux-color { flex: 1 1 0; width: 1px; }
```

Change DRAW's theme and the form changes with it.

### Step 5: tabs, conditions, buttons, words

`STEP5.html` grows into three tabs and adds:

```html
<div role="segmented" name="SHAPE">
  <button value="STAR" checked>STAR</button><button value="BURST">BURST</button> ...
</div>

<div class="row" show-if="SHAPE <> 'BURST'"> ... INNER ... </div>
<div class="row" show-if="SHAPE = 'BURST'">
  <label for="seed">SEED</label>
  <input id="seed" type="number" name="SEED" min="1" max="999" value="1">
  <button on-click="SEED = IIF(SEED >= 999, 1, SEED + 1)">NEW</button>
</div>

<select name="PALETTE">
  <optgroup label="WARM"><option>GOLD<option>FIRE</optgroup>
  <optgroup label="COOL"><option>ICE<option>MINT</optgroup>
  <optgroup label="YOURS"><option>OWN</optgroup>
</select>
<div class="row" show-if="PALETTE = 'OWN'"> ... FILL ... </div>
<div class="row" enable-if="OUTLINE"> ... THICK ... </div>

<div class="row" random="off">
  <input type="text" name="WORDS" value="STAR!" maxlength="16" placeholder="NONE">
</div>
<button action="reset">RESET</button>
```

- The **segmented row** replaces the dropdown: the three shapes are one click each.
- INNER shows only for STAR and FLOWER; SEED and its **NEW** button only for BURST.
- A **palette** picks both colours at once; the colour fields show only for OWN.
- **THICK** greys out while OUTLINE is off.
- **WORDS** go in the middle. `random="off"` keeps GO from touching them.

The program reads the new values. `PALETTE` picks the two colours, `SEED` makes the
burst's spikes ragged (`RANDOMIZE USING seed`: the same seed, the same spikes), and
`DRAW_TEXT$` reads WORDS because an empty field means "no words":

```vb
SELECT CASE UCASE$(DRAW_IN$("PALETTE", "GOLD"))
    CASE "FIRE": fill = _RGB32(255, 106, 0): edge = _RGB32(90, 0, 0)
    ...
    CASE "OWN": fill = HexColor~&(DRAW_IN$("FILL", "#FFD23F")): edge = HexColor~&(DRAW_IN$("EDGE", "#7A3B00"))
END SELECT
Words DRAW_TEXT$("WORDS", "STAR!"), DRAW_NUM#("TEXTSIZE", 2), HexColor~&(DRAW_IN$("INK", "#3A1C00")), cx, cy
```

### Step 6: motion and presets

`STEP6.html` adds a MOTION tab and changes the form's id to `<form id="STAR">`, so its
presets are kept under STAR:

```html
<input type="range" name="TURN" min="0" max="360" value="0">
<label><input type="checkbox" name="PULSE"> PULSE OVER THE FRAMES</label>
```

- **TURN** turns the star. Give the picture frames (ANIM), click the diamond beside TURN
  on the first frame, go to the last frame and drag TURN: the layer draws once per frame
  and the star spins.
- **PULSE** needs no keys: the program reads the frame DRAW is drawing itself:

```vb
frm = DRAW_NUM#("FRAME", 1): frms = DRAW_NUM#("FRAMES", 1)
IF DRAW_NUM#("PULSE", 0) <> 0 _ANDALSO frms > 1 THEN r = r * (1 + .1 * SIN((frm - 1) / frms * 6.2831853))
```

Save a few looks with the bar's **SAVE**. DRAW ships six for this form (SHERIFF, SALE,
SNOWFLAKE, DAISY, LUCKY, SPINNER) in `ASSETS/PRESETS/CODE-LAYERS/STAR/`.

![STAR's presets](images/ch24-star-presets.png)

### Where next

- `LEARN/` - eleven short lessons, from HELLO to ERRORS.
- `UI/` - fourteen interface widgets drawn by code, each with a big form.
- `GAMUT.draw.bas` - every control at once.
- Add `DRAW-LAYER-FORM` to run your program on its own with its form (`MOIRE`, `GAMUT`: switched on by `$LET STANDALONE = 1`).

---

## The same forms in your own programs

The library behind these forms, UX, also works without DRAW: a QB64-PE program of your own gets
windows, sliders and buttons from the same HTML and CSS. It is part of
[QB64_GJ_LIB](https://github.com/grymmjack/QB64_GJ_LIB), free, and the films build such a program,
PLANET MAKER, from the download to one file to give away.

<!-- films: playlist 14 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLWoV6m7eQpro" title="DRAW in detail 14: UX for your own programs"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 14: UX for your own programs](https://www.youtube.com/playlist?list=PLWoV6m7eQpro)
<!-- /films -->

Get started:

<!-- films: 14.01 14.02 14.03 14.04 -->
<a href="https://youtu.be/Ado6qkS3_oc" title="Windows for your BASIC program"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Windows for your BASIC program](https://youtu.be/Ado6qkS3_oc) · <a href="https://youtu.be/peXmriSdyxw" title="Get it running"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Get it running](https://youtu.be/peXmriSdyxw) · <a href="https://youtu.be/iZl4tKycYc8" title="A tour of the samples"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A tour of the samples](https://youtu.be/iZl4tKycYc8) · <a href="https://youtu.be/qpeiYUstDs0" title="Your first form"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Your first form](https://youtu.be/qpeiYUstDs0)
<!-- /films -->

Values, buttons and tidy rows:

<!-- films: 14.05 14.06 14.07 14.08 -->
<a href="https://youtu.be/EphjgKrbkaE" title="Sliders move a planet"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Sliders move a planet](https://youtu.be/EphjgKrbkaE) · <a href="https://youtu.be/ZUaYC-g6HPM" title="Buttons do something"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Buttons do something](https://youtu.be/ZUaYC-g6HPM) · <a href="https://youtu.be/8OlK0UKI0w0" title="Rows that line up"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Rows that line up](https://youtu.be/8OlK0UKI0w0) · <a href="https://youtu.be/1nUv95729C0" title="No code for that"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[No code for that](https://youtu.be/1nUv95729C0)
<!-- /films -->

Windows that ask, themes, and one file to give away:

<!-- films: 14.09 14.10 14.11 -->
<a href="https://youtu.be/GdQq0tFzH9A" title="Ask, and keep the values"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Ask, and keep the values](https://youtu.be/GdQq0tFzH9A) · <a href="https://youtu.be/dRqxdyAbvIk" title="A look for your program"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A look for your program](https://youtu.be/dRqxdyAbvIk) · <a href="https://youtu.be/Oor0xhriABo" title="Look inside, then give it away"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Look inside, then give it away](https://youtu.be/Oor0xhriABo)
<!-- /films -->

---

## The samples, by what their forms show

| Sample | Its form shows |
|--------|----------------|
| `RINGS` | a segmented row, `show-if`, `enable-if`, `{expressions}`, folding sections |
| `KALEIDO` | tabs, a seed with a NEW SEED button, a switch, a toggle button |
| `LIFE` | a dropdown in groups, a number box with buttons, a radio group |
| `CITY` | radio buttons in fieldsets, a text field, a slider shown only when lit |
| `BANNER` | a text area, tabs, colour fields, toggle buttons |
| `ISLAND` | a seed, a grouped list, a progress bar, sections, RESET |
| `SPIRO` | toggle buttons, colour fields, a switch that greys a colour |
| `TILES` | pictures in the form (`<img>`), a SHUFFLE button |
| `WEAVE` | tabs, a segmented weave, a progress bar |
| `GRID` | controls that show only for their kind |
| `VAPORWAVE` | four tabs of dropdowns, colours and text |
| `MOIRE` | runs on its own with its form |
| `GAMUT` | every control: tree, two tables, menus, a browser, lists, a key field, a meter ... |
| `LEARN/04-HTML-FORM`, `07-TEXT`, `09-RANDOM` | an HTML form, a text area, a seed |
| `UI/UI-*` | big forms in tabs: STYLE and MORE on every one, shared themes as presets |
| `TUTORIAL/STEP1` ... `STEP6` | this page's tutorial |

---

See also: [Chapter 23 — Code Layers](23-code-layers.md)

➡️ Next: [Chapter 25 — Vector Layers](25-vector-layers.md)
