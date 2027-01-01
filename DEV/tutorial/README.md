# Tutorial videos

<!-- films: playlist all -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLBg0Wa1dzw5A" title="Claude's own DRAW Video Manual"><img src="../../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Claude's own DRAW Video Manual](https://www.youtube.com/playlist?list=PLBg0Wa1dzw5A)
<!-- /films -->

`film.py` films an episode by itself and saves it as an `.mp4`. [Linux]

```bash
uv run -q --with python-xlib --with pillow python DEV/tutorial/film.py DEV/tutorial/episodes/04.py ~/Videos/DRAW
```

An episode is a small Python file in `episodes/`: `TITLE` (the file's name, numbered so a folder sorts like the
playlist), and `film(d)`, which moves the mouse, presses keys and says what the speech bubbles say. The words and what
is done stand beside each other, so changing a sentence means changing one line and filming again.

- **Nothing of yours is in it.** DRAW runs on a hidden screen (Xvfb, 2560 x 1440: there the toolbox and
  the bins stand four wide) with an empty profile made for that
  one run: default settings, default layout, no recent files. The date is set to one without a holiday, so no seasonal
  icon shows.
- **It is a walkthrough.** DRAW records itself (*View > Walkthrough*), `film.py` writes the bubbles into the recording,
  and `DRAW x.walk --export-walkthrough x.mp4` makes the video. The `.walk` stays beside the `.mp4`: open it in DRAW to
  look at one moment, or to change a bubble by hand (filming again makes a new one).
- What an episode can do: class `Film` in `film.py`. Places come from DRAW itself (`d.px(x, y)` = a canvas pixel,
  `d.tool('brush')` = a button), so a moved toolbox does not break an episode.
- **First and last screen**: `LEARN = [...]` and `NEXT = [...]` with `ART` and `COLORS` (a small sprite) make WHAT YOU
  WILL LEARN and WHAT'S NEXT (`cards.py`): pictures DRAW shows full screen, line by line, while the sprite is drawn.
  `d.show(FILE, seconds)` shows any other picture or `.draw` that way, for a drawing that is made already: put it in a
  folder of its own.
- `with d.cut():` what is done in it is not in the video, which goes through black there. The video fades in and out.
- `d.say(text, tail=False)` is for what is said about no one place: a bubble that points at nothing.
- `d.check(BRUSH_SIZE=1, TOOL='BRUSH')` stops the film when DRAW has something else than the bubble says. Use it after
  each step that sets something, and still look at the finished video.
- `SOUND = 'path/in/the/repo.ogg'` puts music under it.

The list of episodes: [PLANS/TUTORIAL](../../PLANS/TUTORIAL/OUTLINE.md).
