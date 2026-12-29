# Tutorial videos

`film.py` films an episode by itself and saves it as an `.mp4`. [Linux]

```bash
uv run -q --with python-xlib python DEV/tutorial/film.py DEV/tutorial/episodes/04.py ~/Videos/DRAW
```

An episode is a small Python file in `episodes/`: `TITLE` (the file's name, numbered so a folder sorts like the
playlist), and `film(d)`, which moves the mouse, presses keys and says what the speech bubbles say. The words and what
is done stand beside each other, so changing a sentence means changing one line and filming again.

- **Nothing of yours is in it.** DRAW runs on a hidden screen (Xvfb, 1920 x 1080) with an empty profile made for that
  one run: default settings, default layout, no recent files. The date is set to one without a holiday, so no seasonal
  icon shows.
- **It is a walkthrough.** DRAW records itself (*View > Walkthrough*), `film.py` writes the bubbles into the recording,
  and `DRAW x.walk --export-walkthrough x.mp4` makes the video. The `.walk` stays beside the `.mp4`: open it in DRAW to
  look at one moment, or to change a bubble by hand (filming again makes a new one).
- What an episode can do: class `Film` in `film.py`. Places come from DRAW itself (`d.px(x, y)` = a canvas pixel,
  `d.tool('brush')` = a button), so a moved toolbox does not break an episode.
- `SOUND = 'path/in/the/repo.ogg'` puts music under it.

The list of episodes: [PLANS/TUTORIAL](../../PLANS/TUTORIAL/OUTLINE.md).
