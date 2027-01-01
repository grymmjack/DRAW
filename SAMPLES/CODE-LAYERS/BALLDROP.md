# BALLDROP: a New Year's ball drop you can take apart

<!-- films: 9.10 7.13 -->
<a href="https://youtu.be/9ahbxpehxTw" title="A New Year's show in one layer"><img src="../../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[A New Year's show in one layer](https://youtu.be/9ahbxpehxTw) · <a href="https://youtu.be/dXpEjbygjFM" title="Direct the ball drop"><img src="../../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Direct the ball drop](https://youtu.be/dXpEjbygjFM)
<!-- /films -->

![Drones, message, finale](BALLDROP-PICTURES/show.png)

`BALLDROP.draw.bas` is one QB64-PE program that is two things:

- **a code layer in DRAW**: a countdown, a ball coming down its pole, fireworks and a drone
  show, with a form for every value and keyframes for nearly all of them;
- **a program of its own**: a window that counts down to the real midnight, with sound.

It has no pictures and no sound files. The city, the ball, every spark and every boom are
worked out in about 2,900 lines of BASIC, in the VGA palette, at 320 x 200.

## Contents

1. [Five minutes to a New Year](#five-minutes-to-a-new-year)
2. [Run it live at midnight](#run-it-live-at-midnight)
3. [The one idea: CLOCK](#the-one-idea-clock)
4. [Tutorial: animate it with keyframes and the X-sheet](#tutorial-animate-it-with-keyframes-and-the-x-sheet)
5. [Your own logo](#your-own-logo)
6. [The drones](#the-drones)
7. [Your own show: the script](#your-own-show-the-script)
8. [Every control](#every-control)
9. [Tour of the source](#tour-of-the-source)
10. [Change it: five small projects](#change-it-five-small-projects)
11. [From the command line](#from-the-command-line)
12. [When something is not right](#when-something-is-not-right)

---

## Five minutes to a New Year

You need DRAW and [QB64-PE](https://github.com/QB64-Phoenix-Edition/QB64pe/releases) (DRAW
finds it, or asks: Settings > CODE). Use the DRAW this file came with: older ones hand a
program 128 values at most, and this form has 138.

1. In DRAW, **File > Open** `SAMPLES/CODE-LAYERS/BALLDROP.draw.bas`. DRAW compiles it once
   (some seconds) and the picture appears.
2. Look at **LAYER PROPERTIES**, under the Layers panel. That is the form. On the **SHOW**
   tab press **COUNT**, **0:00**, **FINALE**, **DRONES**, **BOOM**: they jump through the
   evening by setting **CLOCK**.
3. Pick a **preset** from the bar on top of the form: DISCO, EGA 1984, DRONE PARTY ...
4. Press **NEW** beside **SEED**. Same show, dealt again.
5. On the **SCENE** tab type your own **MESSAGE**. `|` starts a new line.

To see it move, open **`BALLDROP-DEMO.draw`** and press `Num 0` for the lightbox, or play it
from the ANIMATION panel: 30 seconds, already keyed, with its soundtrack.

---

## Run it live at midnight

| How | What you get |
|-----|--------------|
| Open `BALLDROP.draw.bas` in QB64-PE, change `$LET STANDALONE = 0` to **`1`**, press `F5` | A window with the show, any system, no library needed |
| `./BALLDROP-LIVE.sh` | The same as a program, `BALLDROP-LIVE` (Linux, macOS, Git Bash) |
| `./BALLDROP-LIVE.sh form` | `BALLDROP-LIVE-FORM`: the show with its form beside it. This one needs DRAW's source around it, for the UX library |

`BALLDROP-LIVE.sh` is in DRAW's source, not in the downloads: with a download, use the first row.

It reads your computer's clock and counts down to the next January 1st. On January 1st it
counts up from midnight, so a window left open plays the whole show.

| Key | |
|-----|-|
| `SPACE` | Rehearse: jump to 20 seconds before midnight |
| `L` | Back to live |
| `F` | Full screen |
| `M` | Sound off / on |
| `ESC` | Quit |

Values go on the command line: `./BALLDROP-LIVE BALL=DISCO "MESSAGE=HELLO|2027" SHOWLEN=60`.
`CLOCK=-20` starts a rehearsal. In the version with the form, moving **CLOCK** rehearses
from there and **RESET** goes back to live.

The sound is made while the window already runs (it starts a second copy of itself for
that), so it is there some ten seconds after the start. **Rehearse once before the party.**

---

## The one idea: CLOCK

DRAW runs the program **once for every frame**, and each run knows nothing of the last. So
nothing in it "moves a little further" each time. Everything is worked out from one number:

> **CLOCK** = seconds from midnight. `-10` is ten to go, `0` is midnight, `5` is five past.

Same CLOCK, same picture, always. That is why you can scrub, render frames in any order, and
key one value to get a whole show. With the form's own values the evening goes like this:

| CLOCK | |
|------:|-|
| before -60 | the clock, the city, the ball on top of its pole |
| -60 | the first early shells (STARTING, BEFORE) |
| -20 | the ball starts down (TAKES) |
| -10 | big numbers instead of the clock (BIG FROM) |
| **0** | the ball lands, flash, the year lights up on the tower, a row of shells, bells |
| 0 to 5 | the message, confetti; then it makes room (STAYS) |
| 2 | Auld Lang Syne (MUSIC AT) |
| 19 to 25 | the finale (LASTS, FINALE) |
| 26.5 | the drones take off (LASTS + 1.5) |
| 56.5 | the drones blow up (their own LASTS), and the logo's shapes with them |
| 60 | the message is back |

---

## Tutorial: animate it with keyframes and the X-sheet

You make a 20-second loop, from T minus 6 to the first fireworks, with sound. Everything here
works for any code layer with a form, not only this one.

### 1. A picture with frames

1. **File > New**. Set **WIDTH** 320, **HEIGHT** 200, **# FRAMES** `200`. Click **OK**.
   DRAW makes a *sprite sheet*: one big canvas with 200 cells. Each cell is a frame.
2. Drag `BALLDROP.draw.bas` from your file manager onto the canvas. It becomes a code layer.
   For now it draws one giant picture over the whole sheet: it has no keys yet.
3. **ANIM > ANIMATION PANEL**, and set **FPS** to `10`. 200 frames at 10 a second = 20 seconds.
   (A sheet is at most 4096 x 4096, which is 240 frames of this size: 24 seconds at 10 FPS, 16 at 15. The demo runs at 8 for its 30.)

### 2. Two keys make the show

Every control that can be keyed has a **diamond** on its left:

| Diamond | |
|---------|-|
| dim outline | one value for every frame |
| bright outline | changes over the frames, no key on this one |
| filled | a key on this frame |

1. Go to the first frame (`Num 1`). Set **CLOCK** to `-6`. Click its diamond: **a key**.
2. Go to the last frame (`Num 9`). Set CLOCK to `13.9`. It has a key somewhere already, so
   changing it here makes the second key by itself.
3. DRAW now runs the program 200 times, once a frame (about half a minute). Step with
   `Num 4` / `Num 5`, or press **PLAY**.

Why 13.9 and not 14? The last frame is number 200, and 199 steps of 1/10 s is 19.9 seconds.
If CLOCK moves exactly one second a second, **the show runs in real time and the sound will
fit**. In numbers: *last CLOCK = first CLOCK + (frames - 1) / FPS*.

### 3. The X-sheet

Press `Num 8`. Layers go down, frames go across, and the BALLDROP row has a small arrow: click
it. There is one **lane** per keyed value, and CLOCK is a straight line rising from left to right.

- **Drag a key** sideways to change *when*, up or down to change *what*.
- **Double-click** a lane to add a key; double-click a key to type its value.
- **Right-click** a key for its **ease**: how the value travels to the next key.
- **+ LANE** lists the values that have no keys yet.
- `Ctrl+Z` undoes any of it.

### 4. Make the ball land (eases)

CLOCK stays LINEAR: it is time. Put the drama in other lanes. Midnight is frame **61**
(6 seconds x 10, plus 1).

1. Go to frame 58. Click the diamond of **SIZE** (SCENE tab, BALL).
2. Go to frame 64 and set SIZE to `26`.
3. Go to frame 77 and set it back to `16`.
4. On the X-sheet, right-click the key on 58: **EASE OUT**. On 64: **EASE IN-OUT**.

The ball swells as it lands and settles. A linear lane looks mechanical; EASE OUT starts fast
and arrives softly, EASE IN starts softly and arrives fast.

### 5. Switch something (held keys)

Dropdowns and checkboxes cannot be half way between two choices. They **hold** until the next key.

1. On frame 1 click the diamond of **LIGHTS** with `SPIRAL` chosen.
2. On frame 61 pick `RAINBOW`.

The lane shows each choice's name over the frames it lasts. Right-click a frame to change it.

### 6. Bend a value while the show runs

Key **WIND** (FIRE tab, HOW THEY FLY): `0` on frame 90, `55` on 130, `0` on 150, all EASE
IN-OUT. Sparks already in the air lean over with it.

Good to key: **AMOUNT** (thins the show without reshuffling it), WIND, GLOW, BEAM LIGHT,
COUNT SIZE, TURN, the hero shells. **Leave alone while a shell is in the air**: SHELLS (a
second), LASTS, SEED, SPREAD. Those deal the show again, so shells jump. That is the price
of a program with no memory.

### 7. Tricks with CLOCK

CLOCK is a lane like any other, so time is yours:

| Do this | You get |
|---------|---------|
| Key CLOCK 0 → 2 over 60 frames | slow motion |
| The same value on two keys | a freeze; everything hangs in the air |
| First key 8, last key 0 | fireworks that fly back into their rockets |
| `-10` on frame 60 HOLD, `20` on frame 61 | a cut |

(The soundtrack only fits CLOCK in real time.)

### 8. The sound

1. In the form: **MORE** tab, **SOUND**. Set **FROM** to `-6` (CLOCK on frame 1) and **SECONDS** to `20`.
2. Tick **SAVE THE SOUNDTRACK**. `BALLDROP.wav` appears beside the program.
   **Untick it**: it would write the file again with every frame.
3. **ANIM > SOUNDTRACK...** and pick that file. The X-sheet has a sound row with its waveform.
   The big spike sits at frame 61. Play it: every boom is on its flash.

Changed the show? Make the sound again. Both come from the same list of shells, so they
always agree as long as the values agree.

### 9. Layers of layers

**PART** draws one part on a see-through layer. Put three BALLDROP layers on top of each
other (SKY + CITY, FIREWORKS, COUNTDOWN), give the three the same CLOCK keys, and now each
one can have its own opacity, blend mode, live effect (GLOW on the fireworks!) and lanes. Or keep
only FIREWORKS and put it over **your own drawing**.

### 10. Out into the world

**ANIM > EXPORT**: animated GIF, APNG, PNG frames, a sprite sheet, or QB64 source that plays
it. For a video with sound, export PNG frames and join them with the WAV:

```
ffmpeg -framerate 10 -i frame%04d.png -i BALLDROP.wav -vf scale=1280:-1:flags=neighbor -pix_fmt yuv420p show.mp4
```

`BALLDROP-DEMO.draw` is this tutorial taken a little further. Open its lanes and look:

![The demo's lanes on the X-sheet](BALLDROP-PICTURES/xsheet.png)

---

## Your own logo

**DRONES > THE LOGO > FILE** takes any **SVG**. The program takes it apart and builds with
the pieces:

![An SVG becomes outlines, dots and shells](BALLDROP-PICTURES/logo.png)

| From the SVG | Becomes |
|--------------|---------|
| its **outlines** (the vectors) | the drones' first picture; the `TRACE` shell |
| each **shape**, on its own | a `SHAPE` shell; the volley after the drones |
| its **colors** | the color scheme THE LOGO'S; every spark of those shells |
| all of it **filled**, as dots | the drones, the `LOGO` shell, the one in the corner |

What it reads: `path` (every command, arcs too), `rect`, `circle`, `ellipse`, `line`,
`polyline`, `polygon`; groups; transforms; colors from attributes, `style=""` and `.class`
rules. What to know:

- **Text must be paths.** Inkscape: *Path > Object to Path*. Illustrator: *Create Outlines*.
- A **gradient** gives its first color.
- A plain **rectangle behind everything** is taken for a background and left out.
- Black does not shine, so **black outlines stay dark** and keep the colors apart. A logo that
  is *all* dark is lit in white.
- Rounded corners of a `rect` come out square. Clipping and masks are ignored.
- **DETAIL** is how many dots go across. A logo with thin lines wants 80 or more. More dots,
  more drones.
- A `.png`, `.jpg` or `.gif` works too. It has no shapes: all of it is `SHAPE 1`.

Empty = the QB64 Phoenix Edition phoenix, which is an SVG too, kept in `DATA` lines (and in
`BALLDROP-LOGOS/QB64PE.svg`): seven shapes, the bird and Q B 6 4 P E.

---

## The drones

![Eleven dances](BALLDROP-PICTURES/dances.png)

There is one drone for every lit dot of the logo. They fly a **ROUTINE**, a list of scenes:

```
OUTLINE LOGO * * * YEAR LOGO
```

| Word | Scene |
|------|-------|
| `OUTLINE` | the logo's lines |
| `LOGO` | the logo, filled; it beats its wings (WINGS) |
| `YEAR` | the YEAR |
| `"HAPPY 2027"` | any words, in quotes |
| `SPHERE` `GALAXY` `HELIX` `WAVE` `HEART` `CUBE` `TORUS` `ATOM` `SWARM` `FLOWER` `TUNNEL` | that dance |
| `*` | one of the ticked DANCES, by chance. SEED decides which |

The scenes share the time equally (LASTS), and at the end the last one blows up from where it
stands: finish with `LOGO` and the logo explodes, finish with `HEART` and the heart does.

---

## Your own show: the script

Set **FIRE > SHOW** to MY SCRIPT (or BOTH) and write in **MORE > MY SCRIPT**, or keep it in a
`.show` file and pick that. One line, one shell or one volley:

```
AT 0 PEONY X 50 Y 30 COLOR RED
AT 1 TO 9 EVERY 0.5 RANDOM X 10 ~ 90
AT 10 COUNT 5 GAP 0.1 WILLOW X 10 TO 90 COLOR GOLD
AT 12 TEXT "QB64PE" X 50 Y 25 SIZE 60      ' a comment
```

A line starts with `AT` and a time. The rest goes in any order, in capitals or not.

| | | If left out |
|-|-|-------------|
| `AT 5` | opens at 5 seconds from midnight (`-5`: before) | needed |
| `AT 5 TO 9 EVERY 0.5` | one every half second, from 5 to 9 | |
| a shell | `PEONY CHRYSANTHEMUM WILLOW RING SATURN PALM CROSSETTE CRACKLE STROBE HEART STAR SPIRAL` or `RANDOM` | needed |
| `TEXT "WORDS"` | spells them | |
| `LOGO` `TRACE` `BLAZE` | the logo filled / its outlines / blown apart | |
| `SHAPE 3` | the logo's third shape, in the SVG's own order | |
| `X 50` `Y 30` | where it opens, in % (0 0 = top left) | somewhere between |
| `SIZE 45` | how far the sparks reach, in rows of a picture 200 high | 45 |
| `COLOR RED` | names, `#FF8800`, or `RANDOM`. `RED,WHITE,BLUE` takes turns | RANDOM (the scheme) |
| `FADE CYAN` | the color it turns to | stays |
| `COUNT 5` `GAP 0.1` | 5 of them, 0.1 seconds apart | 1, 0 |
| `LIFT 2` | the rocket climbs 2 seconds; `0` = no rocket | ROCKETS |
| `SPARKS` `LIFE` `GRAVITY` `TRAIL` | in % of what is usual | 100 |
| `SEED 4` | other chances for this line | 1 |

**`TO` or `~`** after `X`, `Y` and `SIZE`: `X 10 TO 90` spreads the line's shells evenly from
10 to 90. `X 10 ~ 90` puts each one anywhere between. Those two are most of the art:

```
AT 0 TO 3 EVERY 0.15 STAR X 5 TO 95 Y 60 TO 15 SIZE 18 COLOR CYAN
```

Colors: `RED ORANGE GOLD YELLOW LIME GREEN CYAN SKY BLUE PURPLE MAGENTA PINK WHITE SILVER`.

A mistake is named with its line (`SHOW LINE 2: WHAT IS PEONI?`), on the layer's code button.
The layer keeps its last picture until it is right.

Three shows to read and change are in `BALLDROP-SHOWS/`: `SIXTY-SECONDS.show` (a whole show),
`FANS.show` (patterns out of one line each), `LOGO.show` (made of the logo's shapes).

---

## Every control

The form is `BALLDROP.html`. The name in `CODE` is what the command line, a preset file and
the program call it. ◆ = can be keyed.

<!-- CONTROLS: made from BALLDROP.html by DEV/code-layers/balldrop-doc.py -->

### SHOW

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| CLOCK ◆ | `CLOCK` | `3` | -60 to 120 | Seconds from midnight. Key it on the first and the last frame and the whole show plays |
| PART ◆ | `PART` | `ALL` | `ALL` `BACKDROP` `SKY` `CITY` `BALL` `COUNTDOWN` `FIREWORKS` | Draw one part only, see-through round it: Stack layers and key each on its own |
| SEED | `SEED` | `2027` | 1 to 99999 | Every chance in the show comes from this number: Another number, another show |

**COLORS + PIXELS**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| PALETTE ◆ | `PAL` | `VGA` | `VGA` `EGA` `TRUE` | The colors the picture is made of |
| DITHER ◆ | `DITHER` | `25` | 0 to 100 | How much two colors are mixed in dots to make one between them |
| PIXEL SIZE ◆ | `PIXEL` | `0` | 0 to 16 | How big a pixel of the show is (0: About 200 rows, whatever the canvas) |

### SCENE

**CITY**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| SKY ◆ | `SKY` | `NIGHT` | `NIGHT` `DUSK` `VIOLET` `TEAL` `BLACK` `NONE` | The sky's colors (none: See-through) |
| STARS ◆ | `STARS` | `90` | 0 to 400 | How many stars |
| MOON ◆ | `MOON` | `on` |  | A crescent, top left |
| BUILDINGS ◆ | `CITY` | `on` |  | The skyline. Shells light it up as they open |
| HEIGHT ◆ | `CITYH` | `100` | 0 to 200 | How high the buildings are |
| WINDOWS ◆ | `WINDOWS` | `35` | 0 to 100 | How many windows have their light on |
| TOWER ◆ | `TOWER` | `on` |  | The tower under the ball, with the year on its sign |
| WATER ◆ | `WATER` | `on` |  | A river in front that mirrors the sky |

**BALL**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| KIND ◆ | `BALL` | `CRYSTAL` | `CRYSTAL` `DISCO` `NONE` | Crystal: Lit triangles. Disco: Mirrors |
| COMES DOWN ◆ | `BALLMOVE` | `SMOOTH` | `SMOOTH` `TICK` `HAND` | By hand: Key down yourself |
| TAKES ◆ | `DROPLEN` | `20` | 1 to 60 | How many seconds it takes. It lands at midnight |
| DOWN ◆ | `BALLAT` | `0` | 0 to 100 | How far down the pole it is (100: Landed) |
| ACROSS ◆ | `BALLX` | `72` | 0 to 100 | Where the ball and its tower are |
| SIZE ◆ | `BALLSIZE` | `16` | 4 to 60 | How big the ball is |
| FACETS ◆ | `FACETS` | `7` | 3 to 20 | How many rows of facets or mirrors |
| SPIN ◆ | `SPIN` | `40` | -360 to 360 | How fast it turns, degrees a second |
| TURN ◆ | `TURN` | `0` | 0 to 360 | Turned this far to start with: Key it to spin it by hand |
| LIGHTS ◆ | `LIGHTS` | `RAINBOW` | `RAINBOW` `SPIRAL` `RINGS` `SPARKLE` `PULSE` `WHITE` `OFF` | The pattern the lights in the ball run |
| THEIR SPEED ◆ | `LIGHTSPEED` | `100` | 0 to 400 | How fast the pattern runs (twice that after midnight) |
| COLORS | `BALLINK` | `#55FFFF` |  | The pattern's two colors |
| COLORS | `BALLINK2` | `#FF55FF` |  | The pattern's two colors |
| BEAMS ◆ | `BEAMS` | `10` | 0 to 32 | Beams of light turning with the ball |
| THEIR LIGHT ◆ | `BEAMLIGHT` | `30` | 0 to 200 | How bright the beams are |
| GLOW ◆ | `GLOW` | `60` | 0 to 200 | The glow round the ball |
| FLASH ◆ | `FLASH` | `80` | 0 to 100 | The white flash at midnight |

**COUNT + MESSAGE**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| SHOWS ◆ | `COUNTER` | `AUTO` | `AUTO` `CLOCK` `NUMBER` `MESSAGE` `NONE` | Auto: The CLOCK, the last seconds as big numbers, then the message |
| BIG FROM ◆ | `FINAL` | `10` | 0 to 60 | The last this many seconds are counted in big numbers |
| LETTERS ◆ | `COUNTSTYLE` | `CHROME` | `CHROME` `SOLID` `LED` `OUTLINE` | How the numbers and the message look |
| COLORS | `COUNTINK` | `#FFFF55` |  | Their two colors |
| COLORS | `COUNTINK2` | `#FF5555` |  | Their two colors |
| ACROSS ◆ | `COUNTX` | `33` | 0 to 100 | Where they are, across |
| HOW HIGH ◆ | `COUNTY` | `36` | 0 to 100 | Where they are, from the top |
| SIZE ◆ | `COUNTSIZE` | `100` | 20 to 250 | How big the CLOCK and the numbers are |
| PUNCH ◆ | `PUNCH` | `60` | 0 to 200 | How hard each number lands |
| MESSAGE | `MESSAGE` | `HAPPY\|NEW YEAR` |  | The words at midnight. \| starts a new line. Empty: None |
| ITS SIZE ◆ | `MSGSIZE` | `85` | 20 to 250 | How big the message is |
| STAYS ◆ | `MSGFOR` | `5` | 0 to 60 | Seconds before it makes room for the show; it is back at the end (0: It stays) |
| YEAR | `YEAR` | `2027` |  | The year on the tower, and what the drones write |
| CONFETTI ◆ | `CONFETTI` | `80` | 0 to 400 | Pieces of confetti after midnight |

### FIRE

**THE SHOW**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| SHOW ◆ | `SHOW` | `AUTO` | `AUTO` `SCRIPT` `BOTH` `NONE` | My script: Write it in the more tab |
| LASTS ◆ | `SHOWLEN` | `25` | 0 to 120 | How long the show goes on after midnight |
| SHELLS ◆ | `RATE` | `1.6` | 0 to 10 | Shells a second after midnight |
| AT MIDNIGHT ◆ | `SALVO` | `5` | 0 to 20 | Shells side by side, all at once, at 0:00 |
| FINALE ◆ | `FINALE` | `6` | 0 to 30 | The last this many seconds of the show are the finale |
| ITS SHELLS ◆ | `FINALERATE` | `5` | 0 to 20 | Shells a second in the finale |
| BEFORE ◆ | `PRERATE` | `0.4` | 0 to 5 | Shells a second before midnight |
| STARTING ◆ | `PRELEN` | `60` | 0 to 60 | How long before midnight the first one goes up |
| QUIET FOR THE LAST COUNT ◆ | `HUSH` | `off` |  | No shells while the big numbers count |
| AMOUNT ◆ | `AMOUNT` | `100` | 0 to 100 | This is the one to key: It thins the show out without changing the rest |
| SPREAD ◆ | `SPREAD` | `90` | 0 to 150 | How far apart they are, across |
| HIGHEST ◆ | `HIGH` | `14` | 0 to 90 | The highest a shell opens, from the top |
| LOWEST ◆ | `LOW` | `48` | 0 to 90 | The lowest |
| COLORS ◆ | `SCHEME` | `PARTY` | `PARTY` `GOLD` `PATRIOT` `ICE` `NEON` `FIRE` `LOGO` `OWN` | Which colors the shells come in |
| MY OWN | `OWN1` | `#FF5555` |  | Your three colors |
| MY OWN | `OWN2` | `#FFFFFF` |  | Your three colors |
| MY OWN | `OWN3` | `#5555FF` |  | Your three colors |
| WORDS | `WORDS` | `2027\|QB64PE` |  | Shells that spell something, \| between them |
| ONE EVERY ◆ | `WORDSEVERY` | `7` | 0 to 30 | Seconds from one word to the next (0: None) |

**WHICH SHELLS**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| SHELLS | `SHELLS` | `all` | `PEONY` `CHRYSANTHEMUM` `WILLOW` `RING` `SATURN` `PALM` `CROSSETTE` `CRACKLE` `STROBE` `HEART` `STAR` `SPIRAL` | Ctrl + click: One more or one less. Shift + click: A run of them |

**HOW THEY FLY**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| SIZE ◆ | `SHELLSIZE` | `100` | 20 to 300 | How far the sparks reach |
| SPARKS ◆ | `SPARKS` | `100` | 10 to 300 | How many sparks a shell has |
| TRAILS ◆ | `TRAIL` | `100` | 0 to 300 | How long the sparks' trails are |
| LIFE ◆ | `LIFE` | `100` | 20 to 300 | How long the sparks last |
| GRAVITY ◆ | `GRAVITY` | `100` | -100 to 300 | How fast they fall (less than 0: They rise) |
| WIND ◆ | `WIND` | `0` | -100 to 100 | Which way it blows, and how hard |
| DRAG ◆ | `DRAG` | `100` | 20 to 300 | How soon the air stops them |
| TWINKLE ◆ | `TWINKLE` | `30` | 0 to 100 | How much they flicker as they die |
| ROCKETS ◆ | `LIFT` | `1.2` | 0 to 3 | How long a rocket climbs before its shell opens (0: No rockets) |
| CITY LIGHT ◆ | `LIGHT` | `100` | 0 to 300 | How much the shells light the city up |

**HERO 1** (and HERO 2, 3, 4: `H2...`, `H3...`, `H4...`)

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| HERO SHELL 1 ◆ | `H1ON` | `off` |  | A shell of your own: Every value here can be keyed |
| SHELL ◆ | `H1KIND` | `WILLOW` | `PEONY` `CHRYSANTHEMUM` `WILLOW` `RING` `SATURN` `PALM` `CROSSETTE` `CRACKLE` `STROBE` `HEART` `STAR` `SPIRAL` `TEXT` `LOGO` `TRACE` | What it is (TEXT spells the year; TRACE: The logo's outlines) |
| OPENS AT ◆ | `H1AT` | `2` | -60 to 120 | Seconds from midnight |
| AGAIN EVERY ◆ | `H1EVERY` | `0` | 0 to 30 | Seconds until the next one like it (0: Only once) |
| ACROSS ◆ | `H1X` | `20` | 0 to 100 | Where it opens, across |
| HOW HIGH ◆ | `H1Y` | `30` | 0 to 100 | Where it opens, from the top |
| SIZE ◆ | `H1SIZE` | `50` | 5 to 150 | How far its sparks reach |
| COLOR ◆ | `H1INK` | `GOLD` | `RED` `ORANGE` `GOLD` `YELLOW` `LIME` `GREEN` `CYAN` `SKY` `BLUE` `PURPLE` `MAGENTA` `PINK` `WHITE` `SILVER` `RANDOM` | Its color |

### DRONES

**THE ENDING**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| ENDING ◆ | `ENDING` | `DRONES` | `DRONES` `LOGO` `NONE` | What comes after the finale |
| LASTS ◆ | `DRONELEN` | `30` | 5 to 90 | How long the drones fly before they blow up |
| ROUTINE | `ROUTINE` | `OUTLINE LOGO * * * YEAR LOGO` |  | Scenes: Outline logo year, a dance, * for one by chance, or "words" |
| COLORS ◆ | `DRONEINK` | `RAINBOW` | `RAINBOW` `LOGO` `SCHEME` | The drones' colors while they dance |
| SPEED ◆ | `DANCESPEED` | `100` | -300 to 300 | How fast they dance |
| SIZE ◆ | `DRONESIZE` | `100` | 30 to 200 | How big their pictures are |
| WINGS ◆ | `FLAP` | `100` | 0 to 300 | How hard the logo beats its wings (0: It hangs still) |
| DANCES | `DANCES` | `all` | `SPHERE` `GALAXY` `HELIX` `WAVE` `HEART` `CUBE` `TORUS` `ATOM` `SWARM` `FLOWER` `TUNNEL` | Ctrl + click: One more or one less |

**THE LOGO**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| FILE | `LOGOFILE` |  |  | Any SVG: Its shapes, outlines and colors are the show's (empty: The QB64PE phoenix). A picture works too |
| DETAIL ◆ | `DETAIL` | `56` | 16 to 120 | Dots across the logo. More dots, more drones |
| IN THE SKY ◆ | `LOGO` | `MIDNIGHT` | `MIDNIGHT` `ALWAYS` `NEVER` | The logo in a corner of the sky |
| ACROSS ◆ | `LOGOX` | `90` | 0 to 100 | Where that one is, across |
| HOW HIGH ◆ | `LOGOY` | `20` | 0 to 100 | Where that one is, from the top |
| ITS SIZE ◆ | `LOGOSIZE` | `28` | 10 to 150 | How big that one is (in whole pixels a dot) |

### MORE

**MY SCRIPT**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| SCRIPT | `SCRIPT` |  |  | A line a shell: At 1 to 5 every 0.5 peony x 10 to 90 color red,white,blue |
| FILE | `SHOWFILE` |  |  | A .show file (some are in balldrop-shows). The lines above are added to it |

**SOUND**

| Control | Name | Starts at | | |
|---------|------|-----------|-|-|
| SAVE THE SOUNDTRACK ◆ | `WAVON` | `off` |  | Writes the .wav each time the layer draws. Put it on the X-SHEET, then switch this off |
| FILE | `WAVFILE` | `BALLDROP.wav` |  | Where to (a name alone: Beside the program) |
| FROM ◆ | `WAVFROM` | `-20` | -3600 to 3600 | The CLOCK at the start of the sound: The same as CLOCK on frame 1 |
| SECONDS ◆ | `WAVLEN` | `85` | 1 to 600 | How long it is: Frames divided by FPS |
| VOLUME ◆ | `VOLUME` | `80` | 0 to 200 | All of it |
| BOOMS ◆ | `VBOOM` | `100` | 0 to 200 | The shells |
| WHISTLES ◆ | `VWHISTLE` | `60` | 0 to 200 | The rockets |
| CRACKLES ◆ | `VCRACKLE` | `80` | 0 to 200 | Crackle, strobe, willow ... |
| COUNT ◆ | `VTICK` | `100` | 0 to 200 | The beeps of the last count, and the CLOCK before it |
| BELLS ◆ | `VBELL` | `100` | 0 to 200 | Midnight |
| CROWD ◆ | `VCROWD` | `70` | 0 to 200 | The people down there |
| MUSIC ◆ | `VMUSIC` | `70` | 0 to 200 | Auld lang syne |
| DRONES ◆ | `VDRONE` | `80` | 0 to 200 | Their hum and their tune |
| MUSIC AT ◆ | `MUSICAT` | `2` | -60 to 120 | When the tune starts, seconds from midnight |
| TEMPO ◆ | `TEMPO` | `116` | 40 to 240 | Beats a minute |

<!-- END CONTROLS -->

---

## Tour of the source

`BALLDROP.draw.bas` has thirteen numbered parts. Search for `#8` to get to number 8.

| Part | Read it to learn |
|------|------------------|
| #1 START | how a code layer gets its orders: the output file, the size, `NAME=value` |
| #2 VALUES | reading a form with `DRAW_IN$` / `DRAW_NUM#` into one `TYPE` |
| #3 THE PICTURE | drawing back to front, and one part on a see-through layer |
| #4 THE CITY | a skyline out of a seeded random function; a mirror in water |
| #5 THE BALL | a sphere of facets: rotate, project, shade by where a face looks |
| #6 THE COUNT | big letters from QB64's own font, four styles |
| #7 THE SHELLS | the show as a **list**, made before anything is drawn |
| #8 FIREWORKS | where a spark is at any moment, without stepping; the drones |
| #9 THE LOGO | reading SVG: tags, transforms, Bezier curves, arcs, filling a polygon |
| #10 THE SCRIPT | a small language: words, ranges, errors that say what is wrong |
| #11 THE SOUND | drums from noise, bells from sines, a WAV file by hand |
| #12 THE WINDOW | a live clock; sound that stays in step |
| #13 TOOLS | light that adds up, a palette with dither, colors, random numbers |

Three ideas carry it.

**A spark without a simulation.** A game would add speed to position sixty times a second.
Here frame 200 has never heard of frame 199. So a spark's place comes from two formulas. `Reach!` is how
far it got, with the air slowing it down: `1 - EXP(-drag * age)`. `Fall!` is how far gravity pulled
it: `(age - Reach / drag) / drag`. Put in the age, get the place (`SparkAt`). A trail is the same formula, asked a little earlier.

**Chance that repeats.** `RND` gives other numbers in another order. `Rn!(n, k)` is a function:
the same `n` and `k`, the same answer, on every run. Spark 17 of shell 5 always flies the same way.

**Light adds up.** Two sparks on a pixel are brighter than one, and `PSET` cannot do that. Sparks
go into three arrays (red, green, blue) with `Light`, and `LightAdd` puts the sums onto the
picture. `ToPalette` then finds the VGA colors, dithered.

---

## Change it: five small projects

1. **A new dance.** In #8, `DronePlace`, add a `CASE "LEMNISCATE"` with
   `x = COS(k * TAU + a): y = SIN((k * TAU + a) * 2) * .4: tone = k`. Add its name to the list in
   `DronesPlan`. Now `ROUTINE` knows it. (`k` runs 0 to 1 through the drones, `a` is time.)
2. **A new shell.** In #7, add `CASE "CROSS": sparks = 48: life = 1.8: trail = .5` to `KindOf`: how many
   sparks, for how long. In #8, `SparkWay` says which way spark `n` sets off, so add
   `CASE "CROSS": a = (n MOD 4) * TAU / 4: k = n / many: dx = COS(a) * k: dy = SIN(a) * k`. Add
   `CROSS` to the list in `KindOk%`, and to `SHELLS` in the form. Now a script can say `AT 0 CROSS`.
3. **A color scheme.** One line in `SchemeInk~&`, one `<option>` in the form.
4. **A control.** One line in `ReadValues`, a field in `TYPE VALUES`, a row in `BALLDROP.html`.
   It can be keyed at once; DRAW does that part.
5. **Another holiday.** Change `SecsToMidnight#` to count to your date, `YEAR` and `MESSAGE` to
   your words, `LOGOFILE` to your picture.

---

## From the command line

Build it once (`qb64pe -x BALLDROP.draw.bas -o balldrop`), then:

```
./balldrop out.png 320 200 CLOCK=-5 BALL=DISCO          one picture
./balldrop out.png 1280 800 CLOCK=12 PIXEL=1            any size
./balldrop --wav show.wav -20 85 SHOW=AUTO              the sound: from -20, 85 seconds
```

Give output files with their whole path: a QB64 program works from its own folder.

---

## When something is not right

| | |
|-|-|
| The code button is red | Hover it: the message says which line of your script, or which file |
| Nothing changes when I edit the script | FIRE > SHOW is on AUTOMATIC. Pick MY SCRIPT or BOTH |
| The message is missing | It steps aside after STAYS seconds, for the show, and comes back at the end. STAYS `0` keeps it |
| No year, no message, no shells, whatever I set | An older DRAW, see above |
| The sound is off | CLOCK is not in real time (step 2), FROM is not CLOCK's first key, or the show changed since |
| Every change takes long | You key many frames. Settings > CODE > REFRESH: MANUAL, and click the code button when ready |
| Text of my SVG is gone | Turn it into paths |
| Shells jump while a value is moving | That value deals the show again; see step 6 |
| Large canvas, tiny dots | PIXEL SIZE `0` picks the size of a pixel by itself; set it by hand |

---

Files: `BALLDROP.draw.bas` (the program), `BALLDROP.html` + `.css` (the form), `BALLDROP.md`
(this), `BALLDROP-DEMO.draw` + `.ogg` (keyed, with sound), `BALLDROP-LIVE.sh` (build it on its
own), `BALLDROP-SHOWS/`, `BALLDROP-LOGOS/`. Presets: `ASSETS/PRESETS/CODE-LAYERS/BALLDROP`.

Happy New Year from DRAW and the QB64PE community.
