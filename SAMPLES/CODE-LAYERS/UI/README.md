# UI - widgets drawn by code

Fourteen code layers that draw user-interface parts: buttons, windows, menus, tabs and more.
Use them for mock-ups, game menus and title screens, tutorial pictures, or a theme you are
designing. Every one is a QB64-PE program (`UI-*.draw.bas`) with a form (`UI-*.html`).
Change the form and the layer is drawn again.

| Sample | What it draws |
|---|---|
| `UI-BUTTON` | a button: text, an icon (left, right, above or alone), BUTTON / PRIMARY / DANGER / GHOST |
| `UI-TOOLBAR` | icon buttons with dividers, across or down; pressed, under the mouse and greyed buttons; names under the icons |
| `UI-PANEL` | a panel: a title bar or a title over a line, a fold arrow, rows of `NAME: VALUE` or text |
| `UI-WINDOW` | a window: title bar, MIN MAX CLOSE or three dots, menu bar, content (text, list, grid, canvas), status bar, size grip |
| `UI-DIALOG` | a message box: an icon, a title, the message (wrapped), a check box, buttons, a dimmed backdrop |
| `UI-CHECK` | check boxes, radio buttons, switches or toggle buttons, one a line (`*` = on, `-` = greyed) |
| `UI-SLIDER` | a slider: one or two knobs (ROUND, SQUARE, BAR, ARROW), ticks, the value beside it or in a tip |
| `UI-SCROLLBAR` | a scroll bar with arrows, a track and a thumb, or a thin one; alone or beside the list it scrolls |
| `UI-TABS` | tabs (FOLDER, PILLS, LINE, JOINED) above or below a page, with icons and close buttons |
| `UI-PROGRESS` | a bar, stripes, blocks, a ring, a spinner or steps; stripes and the spinner move on an animated sheet |
| `UI-TEXTFIELD` | a text, search, password, number or dropdown field, or a text area: label, hint, caret, selection, error |
| `UI-MENU` | a menu bar, a drop-down or a right-click menu: icons, ticks, shortcuts, greyed items, a submenu |
| `UI-TOOLTIP` | a tool tip, a toast, a speech bubble or a notice, with a pointer on any side |
| `UI-BADGE` | badges, chips, tags, avatars (a stack, with a status dot), a count on an icon |

## Using them

Open a `UI-*.draw.bas` in DRAW (File > Open, drag it onto the canvas, or double-click it in
the browser). DRAW compiles it and runs it, and the layer shows the widget. Its form is in the
LAYER PROPERTIES panel under Layers:

- **The first tab** is the widget's own: its text, kind, parts and size.
- **STYLE** is the same in every sample. It sets the LOOK, the STATE, ZOOM, the corners, the
  border and the colours (FACE, TEXT, ACCENT, EDGE, and what is BEHIND it).
- **MORE** is also the same in every sample. It sets the drop shadow, the font and where the
  widget sits on the layer (ANCHOR, MARGIN).

The presets menu (the button at the top of LAYER PROPERTIES) has 8 to 17 ready-made settings
for each widget, in the themes below.

### LOOK

| LOOK | Drawn as |
|---|---|
| FLAT | a solid face, round corners, an outline when BORDER > 0 |
| ROUNDED | a soft top-to-bottom gradient, a light inner edge, an outline |
| BEVEL | square, lit from the top left: raised, or sunk when pressed. Title bars fade. A focused part has a dotted box. |
| PIXEL | hard edges (nothing smoothed), a lit top row and a dark bottom row, a hard drop shadow. Use it with ZOOM 2 or 3. |
| GLASS | a glossy top half over a gradient |
| NEON | a dark face, a glowing ACCENT outline, glowing text |

### STATE

NORMAL, HOVER (lighter), PRESSED (darker, sunk; BEVEL and PIXEL move the text a pixel),
DISABLED (greyed), FOCUSED (a ring in the ACCENT colour; a dotted box in BEVEL). Samples with
several parts use STATE for the main one: the default button of a dialog, the active tab. They
also have their own fields for which part is pressed or under the mouse (a toolbar's PRESSED
and MOUSE OVER, a menu's MOUSE OVER, a check list's FOCUS).

### ZOOM

The widget is drawn at 1/ZOOM of the layer's size and then scaled up ZOOM times with whole
pixels. With ZOOM 3 and LOOK PIXEL you get chunky 8-bit widgets that are still crisp. Sizes in
the first tab (WIDTH, HEIGHT, BUTTON ...) are in those zoomed pixels. MARGIN is in layer pixels.

### The themes of the presets

DARK (the defaults), WIN95, AQUA, MATERIAL, PIXEL RPG, NEON, AMIGA, GAMEBOY, C64, PASTEL,
TERMINAL and PARCHMENT. Each theme is one line in `DEV/code-layers/preset-spec/UI-THEMES.inc`.

## Writing your own widget

Copy any sample, keep its frame (the lines down to `UI_begin`, and from `UI_end` on), and draw
between those two lines. Everything you need is in `UI-KIT.BM`:

```basic
'$INCLUDE:'UI-KIT.BI'          ' near the top (the samples have it)
...
UI_begin OUTPUT_IMAGE&         ' reads STYLE + MORE, makes the work picture (layer / ZOOM)
w! = 120: h! = 32
UI_place w!, h!, x!, y!        ' ANCHOR + MARGIN: where a w x h widget goes
UI_surface x!, y!, w!, h!, "PRIMARY", UI.state      ' its body, in the LOOK and STATE
UI_icon "STAR", x! + 16, y! + h! / 2, 16, UI_ink~&("PRIMARY", UI.state)
UI_label x! + 28, y!, w! - 32, h!, "FAVOURITE", "PRIMARY", UI.state, "L"
UI_end                         ' onto the layer, ZOOM times bigger
...
'$INCLUDE:'DRAW-LAYER.BM'
'$INCLUDE:'UI-KIT.BM'
```

**Parts.** `UI_surface` draws a part of a given kind. Pressable kinds: `BUTTON`, `PRIMARY`
(the default one, in the ACCENT colour), `DANGER`, `GHOST` (outline only). Sunken kinds:
`FIELD` and `TRACK`. Others: `FILL` (a filled track), `KNOB`, `PANEL`, `WINDOW`, `TITLE`,
`BAR`, `MENU`, `TIP`, `TAB` and `TABON`, and `ITEM` (a menu row, highlighted on HOVER).
`UI_face~&` and `UI_ink~&` give a kind's face and text colour in a state.

**Shapes.** These are smooth unless the LOOK is PIXEL:
- `UI_box` draws a rounded box with a gradient, and `UI_ring` its outline.
- `UI_soft` draws a box blurred (a shadow or a glow).
- `UI_seg` draws a line, `UI_disc` a filled circle, `UI_circ` a circle's outline and `UI_arc`
  part of a circle.
- `UI_poly` fills the polygon in `UI_PX!()` / `UI_PY!()`, and `UI_tri` fills a triangle.
- `UI_rect` draws a hard rectangle.
- Set `UI.corners` to choose which corners are round (1, 2, 4 and 8, starting top left and
  going clockwise). Set it back to 15 afterwards.

**Text.** `UI_text`, `UI_textin` (aligned in a box: L / C / R, T / B), `UI_label` (in a part's
colour, glowing in NEON), `UI_labelc` (in your own colour), `UI_bold`, `UI_textw!`,
`UI_texth!`, `UI_fit$` (cuts text with `..`), `UI_wrap%` (breaks text into lines; it splits at
line breaks and at `\n`).

**Icons.** `UI_icon name$, x, y, size, colour` draws 49 icons: CLOSE CHECK PLUS MINUS UP DOWN
LEFT RIGHT MENU SEARCH HOME GEAR HEART STAR PLAY PAUSE STOP FOLDER OPEN FILE NEW SAVE TRASH INFO
WARN ERROR QUESTION USER BELL PENCIL LOCK EYE CUT COPY PASTE UNDO REDO BRUSH ZOOM GRID LAYERS
MAIL DOWNLOAD UPLOAD LINK CLOCK MIN MAX RESTORE.

**Colours.**
- `UI_mix~&` blends two colours.
- `UI_lit~&` makes a colour lighter (more than 0) or darker (less than 0).
- `UI_alpha~&` sets a colour's alpha.
- `UI_on~&` gives text that reads on a colour.
- `UI_grey~&` moves a colour toward grey.
- `UI_tone~&` gives a named colour: INFO, SUCCESS, WARN, DANGER or NEUTRAL.

**Values.** Read your own fields with `DRAW_IN$`, `DRAW_NUM#` and `DRAW_TEXT$` (from
`DRAW-LAYER.BM`). Inside DRAW, `DRAW_TEXT$` keeps an empty text empty.

**Forms.** The forms are written by `DEV/code-layers/ui-forms.py`, from one table. To add a
field, add it to the widget's list there and run the script. Do not edit the `.html` by hand:
the script overwrites it. A new widget is a new entry in the same table.

**Presets.** Each widget's presets come from a spec in `DEV/code-layers/preset-spec/UI-*.txt`.
A spec line can start from a theme (`WIN95 OK : @WIN95 LABEL=OK ...`) and then change any
value. `DEV/code-layers/presets.py build UI-BUTTON` writes the presets, and
`render UI-BUTTON` draws them all on one sheet so you can look them over.
