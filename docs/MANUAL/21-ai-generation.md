# Chapter 21 — 🤖 AI Image Generation

<!-- films: playlist 11 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLHDy5DMRFJAI" title="DRAW in detail 11: Make DRAW yours"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 11: Make DRAW yours](https://www.youtube.com/playlist?list=PLHDy5DMRFJAI)
<!-- /films -->

> 🎯 **Goal:** Generate pixel art from a text prompt using an external generator of your choosing, and work with the results as ordinary layers.

---

## Off by default

<!-- films: 11.15 -->
<a href="https://youtu.be/YP9safNkHm4" title="AI pictures, only if you want"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[AI pictures, only if you want](https://youtu.be/YP9safNkHm4)
<!-- /films -->

AI features are **disabled until you ask for them**, and while disabled DRAW
shows nothing about them at all — no AI menu, no commands, no layer markers, no
status text. Enable them in **Settings → General → Enable AI Features**.

Turning the feature off again hides it completely, including on projects that
already contain AI layers: those layers keep working and simply render as
ordinary layers.

## DRAW does not talk to a model

DRAW runs an **external command-line generator that you configure**. It builds a
command, runs it, and imports the PNG that comes back. You choose the engine,
the models, and whether anything leaves your machine.

The bundled example is [pixelmon](https://github.com/grymmjack/pixelmon), a
local ComfyUI + SDXL pipeline. A test engine (`DEV/ai-echo.sh`) is also included
so you can exercise the whole pipeline in about a second.

Generators live in `DRAW.ai.cfg` in your config directory. **AI → Tools...**
edits them; the first time you use an AI command with nothing configured, DRAW
offers to write a starter file.

---

## Generating

**AI → New AI Layer...** opens the AI window on its **GENERATE** tab. The other tabs,
**TOOLS**, **STYLES** and **PROMPTS**, are the lists it picks from.

| Field | Notes |
| --- | --- |
| **PROMPT** | `Enter` is a new line, `Ctrl+Enter` generates |
| **SAVED** | Your saved prompts; picking one fills the box. **KEEP THIS ONE** saves what you typed |
| **TOOL** | Which generator to run |
| **STYLE** | An optional style, see below |
| **SHOW COMMAND** | The command DRAW will run, with everything filled in |
| **SIZE** | **IMAGE** and **SELECTION** fill it in; **IMAGE X N** appears when your display is scaled. Sums work: `320/2` |
| **POSITION** | One of nine places, or type X and Y |
| **SEED** | The same seed gives the same picture. With **USE THE SEED** off every run gets a new one |
| **COUNT** | Above 1 makes a batch, see below |
| **SURPRISE ME** | A style, a saved prompt and a seed by chance |

**GENERATE** and **OK** keep what you changed in the lists, **CANCEL** takes it back.

Generation runs **in the background**. DRAW stays fully usable, and the status
bar shows an animated progress line with the elapsed time. Press **`Ctrl+Alt+K`**
to abort — this terminates the generator process, it does not merely stop
watching it.

### Working with a selection

With a selection active, the dialog starts with the selection's **size** and its
**top-left corner**. The result is scaled to fit inside the selection with its
aspect ratio preserved, so nothing is skewed: the limiting dimension fills the
selection exactly and the other is centred.

Enlarging is restricted to **whole-number factors**, because scaling pixel art by
a fractional amount resamples it into mush. A small result inside a large
selection therefore sits centred at 1×, 2× or 3× rather than being smeared to
fill.

---

## Painting out and painting in

A generator sometimes leaves things behind that don't belong: a stray head in the
sky, half a wheel. You can have AI take them away.

1. Pick the layer the leftover is on.
2. Select it with any selection tool. A loose lasso works well; include its
   shadow and outline.
3. **AI → Paint Out Selection** (also at the end of the **SELECT** menu).

What was behind it is painted in, going by the layer around the selection (by
everything you can see, where the layer is see-through there), and
arrives on a **new layer** just above. Your own layer is not touched: hide or
delete the new one to compare, erase parts of it, or merge it down when you like
it. Pixels outside the selection stay as they are.

**AI → Paint In Selection...** asks for words first (*a small pine tree covered in
snow*) and paints that into the selection instead, going by everything you can
see, not just the current layer. A tip that ends up a little taller than your
selection is kept.

A cut-out with nothing at all behind it is a job for the eraser: there is nothing
to paint in.

Like a generation, it runs in the background and `Ctrl+Alt+K` stops it. If it
fails or you stop it, the empty layer goes away again. Not happy with the result?
Undo and run it again: every run has a new seed.

[pixelmon](https://github.com/grymmjack/pixelmon) can do both, with its FLUX.2
klein engine, and needs no setting up beyond its entry in **AI → Tools...**. For
another tool, add its arguments to `DRAW.ai.cfg`:

```ini
[TOOL]
NAME=my tool
EXE=/path/to/tool
ARGS="{prompt}" --size {sw}x{sh} --output-to {outdir}
PAINT_OUT=--picture "{limg}" --mask "{mask}" --output-to "{outdir}"
PAINT_IN="{prompt}" --picture "{dimg}" --mask "{mask}" --output-to "{outdir}"
```

It must leave a PNG the size of the canvas in `{outdir}`, see-through except for
the new pixels.

---

## Batch generation

Set **Count** above 1 (up to 20) to generate several variations at once. They
land in a **layer group**, and every item shares identical settings — same tool,
style, prompt, size and position — differing **only by seed**. A batch is a set
of variations on one idea, not a set of unrelated images.

Seeds run from the seed shown in the dialog upward, so re-running a batch with
the same starting seed reproduces the same set.

Items are generated one at a time. The status bar shows progress as `[2/10]`,
and `Ctrl+Alt+K` stops the remainder — anything already generated is kept.

---

## AI layers

A generated layer is marked **`[AI]`** at the right of its row in the layer panel. Hovering it shows the
full prompt, with the engine, model, style and seed beneath.

Right-click an AI layer for:

- **Edit Prompt...** — change the stored prompt without regenerating
- **Regenerate** — re-run it, pre-filled with the prompt, the seed, the size and the
  place it was made with. The new picture replaces what is on the layer (`Ctrl+Z`
  brings it back)

The prompt, style, tool, seed and size are **saved in the `.draw` file**, so a
layer can be regenerated — or reproduced exactly — after reloading a project.

---

## Styles and prompts

The **STYLES** tab (**AI → Style Editor...**) holds your styles. A style can:

- wrap your prompt with a **BEFORE** and **AFTER** text (`PREFIX=` / `SUFFIX=` in the file)
- add its own **CLI arguments** (e.g. pixelmon's `--style ega`)
- be **scoped to one tool**, since a style name means nothing to a different generator
- **lock a seed**, so its look is reproducible

> ⚠️ Command-line flags belong in a style's **ARGUMENTS** box, not its prefix or
> suffix. Prefix and suffix are *prompt text* — a flag placed there is passed
> inside the quoted prompt and the generator never sees it as a flag. DRAW
> migrates obviously-misplaced flags automatically and notes it in the log.

The **PROMPTS** tab (**AI → Prompt Editor...**) holds your saved prompts, the ones
**SAVED** offers.

---

## Argument macros

A tool's arguments are a **template**. DRAW expands `{macros}` before running it,
so one configuration adapts to whatever you are working on.

The words are under the fields of the **TOOLS** and **STYLES** tabs. Rest the mouse on
one to see what it is and **its value now**; click it to put it where you were typing.
**MORE...** shows all of them.

| Group | Macros |
| --- | --- |
| Run | `{prompt}` `{style}` `{seed}` `{outdir}` `{outname}` |
| Document | `{if}` `{id}` `{iw}` `{ih}` |
| Selection | `{sw}` `{sh}` |
| Layer | `{numlayers}` `{lidx}` `{lname}` `{lw}` `{lh}` `{lx}` `{ly}` |
| Brush / grid | `{bw}` `{bh}` `{gw}` `{gh}` |
| Colour | `{pal}` `{numpal}` `{fg}` `{bg}` `{pmode}` |
| Context | `{tool}` `{px}` `{py}` `{font}` `{fsize}` `{fontfile}` |
| Steering | `{limg}` `{dimg}` `{bimg}` `{mask}` |

`{sw}` and `{sh}` are the numbers in **SIZE**, which begins as the selection's size (or
the canvas's, with nothing selected).

Three rules apply to every macro:

1. **Values are whitespace-trimmed.**
2. **An UPPERCASE name yields an UPPERCASE value** — `{PAL}` gives `ANSI32`,
   `{pal}` gives it as-is. `{pal:lower}` and `{pal:slug}` are also available.
3. **`sc*` variants give the screen-scaled value** — `{sciw}` is the image width
   multiplied by the display scale. Every dimension and position macro has one.

DRAW supplies `{outdir}` as a fresh directory per run and imports the newest PNG
it finds there, so tools that name their own output files work unchanged.

### Steering images

`{limg}`, `{dimg}` and `{bimg}` export the **current layer**, the **flattened
document** and the **custom brush** as PNGs, for generators that accept a
reference image. `{dimg}` is the artwork only — never DRAW's interface. `{mask}` is
the selection, white on black, as big as the canvas.

---

## The log

Every run is recorded in **`ai.log`** in your config directory: the full command
line, the exit code, the tool's own output, and the imported file or the reason
it failed. When a generation misbehaves, that file will tell you why. A failure
dialog offers to open it for you.

---

## Exercises

1. Enable AI features and let DRAW write the starter config. Generate once with
   the bundled `echo (test)` engine to confirm the pipeline end to end.
2. Make a selection, then generate into it. Note that the dialog pre-fills the
   selection's size and corner.
3. Create a style with a suffix of `pixel art, bold outlines` and generate the
   same prompt with and without it.
4. Run a batch of 4 and compare the variations — same prompt, four seeds.
5. Open the **[?]** macro reference and find three macros whose current values
   change when you switch tool or palette.

---

➡️ Next: [Chapter 22 — Workspaces & Screenshot Annotation](22-workspaces-capture.md)
