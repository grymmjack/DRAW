# IGS (Instant Graphics and Sound) - implementation reference

Written 2027-01-01 from the sources below, in own words. Nothing was built or run; where a
statement comes from reading code or documents only, it has not been checked on a real ST.

## 0. Sources and how far to trust them

| Tag | Source | Use |
|---|---|---|
| [DOC] | Larry Mears' manuals, versions 1.01 and 2.10-2.21: `https://breakintochat.com/files/graphics/igs/textfiles/` (`IG.DOC`, `IG210.TXT` ... `IG221.TXT`; there is no 2.13 file) | The author's specification |
| [SRC217] | `IG217.C`, source of 2.17 in `https://breakintochat.com/files/graphics/igs/IG217SRC.ZIP` | What the program really did in 1992. Parts of the serial half are garbled in the file; the script-file half is whole |
| [TURN] | S. Turnbull ('Mr. Rodgers'), *Instant Graphics Made Simple!*, IG 2.13's time; given by Rick 2027-01-01, kept in `~/.cache/igs-ref/turnbull/` (not ours to ship) | How an artist used it: which commands, which order, what was slow. Its two scripts, `FLY.IG` (blits) and `CARD.IG` (a calling card), come out right in DRAW (2027-01-01) |
| [SYNC] | SyncTERM, local `(SyncTERM source, 2027-01-01)/` (`docs/IGS.adoc`, `docs/VT52.adoc`, `src/terminal/igs/`, `src/audio/atari_st/`); manual also at `https://syncterm.net/IGS.html` | States as its target the 2.21 accessory with TOS 1.04. The most exact description of 2.21 behaviour |
| [ICY] | icy_tools, local `(icy_tools)` (commit `ed19563b`), `https://github.com/mkrueger/icy_tools` | Second implementation, the only modern full editor, test pictures |
| [WIKI] | `https://breakintochat.com/wiki/Instant_Graphics_and_Sound_(IGS)` | History, downloads |
| [PACK] | `!INFO.txt` in IGNITE01.ZIP; `https://breakintochat.com/blog/2024/12/31/ignite-the-first-all-igs-artpack/` | Credits of the sample art |
| [SCAN] | My own small tokenizer run over the 18 + about 60 sample files of [ICY] | Checks the grammar and argument counts; counts of use |

There is no later source than 2.17, so for the additions of 2.18-2.21 only [DOC], [SYNC] and [ICY] exist.
**When they disagree, prefer [SRC217] for 2.17 features and [SYNC] for 2.18+.** [SYNC] says itself that it
bounds memory and uses local timing instead of copying the machine exactly.

[SCAN] result: with the grammar of part 1, 28 places in about 27,000 commands did not
tokenize. Those I looked at were mistakes in the art files, which a reader must survive (part 1.8), or harmless
(a space after the `@` of a chained `W`).

---

## 1. Syntax
Sources: [DOC] 2.17 and 2.21, [SRC217], [SYNC] `docs/IGS.adoc`.

### 1.1 Shape of a command

```
G#  c  k  parameters
```

- `G#`: two bytes, case matters. A `G` without `#` after it is ordinary text and is printed.
- `c`: the command, **one** byte. `A` and `a` are different commands.
- `k`: the **chain byte**, always exactly one byte, always consumed.
  `>` = another command letter follows after this command, without `G#`. Anything else (by habit a space) =
  this is the last command, then back to text.
- Parameters are decimal numbers. **Any non-digit ends a number and is consumed**: `,` and `:` are habit, not
  grammar. So `:` is *not* a statement terminator: a command is over when it has read as many numbers as it needs.
- A missing number reads as 0. There is no negative literal.

```
G#C>1,2:L>10,10,90,50:L 90,50,10,90:
```
sets line pen 2, draws two lines, and the space after the last `L` ends the chain.

### 1.2 End of line

- If a chain is still open at the end of a line, the CR is taken as an (unknown) command and the LF as its
  chain byte, which is not `>`: the chain ends and **nothing is printed**. That is why nearly all art writes
  every command with `>` and ends lines with `:` CR LF.
- After a non-chained command CR LF goes to the text console and moves the cursor (it can scroll the screen).
- **Files need CR LF.** With LF only, the LF is eaten as the command and the `G` of the next line as its chain
  byte, so the next command is lost by the letter of the grammar. All 18 IGNITE files have CR LF. A reader of
  files should accept LF alone by swallowing CR/LF after an open chain; a writer must write CR LF.

### 1.3 Numbers over several lines

- From 2.18, CR and LF inside a number field are skipped.
- From 2.13/2.14, `_` in place of the first digit swallows the next two bytes (CR LF) and the number goes on.
- Longest number: 4 digits. In 2.17 five or more digits gave 0. Write at most 4.

### 1.4 Special values

| Written | Meaning | Since |
|---|---|---|
| `r` | random value from range 1 (set by `X 2`) | 2.14 |
| `R` | random value from range 2 | 2.18 |
| `x` | in a loop: the current step value | 2.14 |
| `y` | in a loop: the value running the other way | 2.14 |
| `+n` | in a loop: step value + n | 2.16 |
| `-n` | in a loop: step value - n | 2.16 |
| `!n` | in a loop: n - step value | 2.16 |
| `n]` | word n of the math array (see `X 13`) | 2.21 |

Each of these also consumes one delimiter after it. The default of range 1 is 0-199.

Internally IGS stores them as reserved negative numbers, which is why literals cannot be negative. An
implementation should use a tagged value instead.

### 1.5 Text of `W`

`W x,y,text@`: after the second number the text runs to `@`. CR and LF inside are ignored (2.14+). `@` cannot
be written inside, except that an **empty** text draws one `@`. 128 characters end the text even without `@`.
The next chained letter follows the `@` directly: `G#W>20,50,HELLO@L 0,0,90,90:`.

### 1.6 Raw data

`N` 0/1/3/4, `X 4`, `X 3`, `X 9`, `X 11` carry counted or delimited raw bytes which may contain `G#`, `:`, ESC or
CR LF. **A parser cannot resynchronise by searching for `G#`**; it must know these commands.

### 1.7 Between commands

Everything outside commands is Atari ST **VT52** text, drawn into the same screen: `ESC A B C D H Y I J K L M E b c
d e f j k l o p q v w`. `ESC Y row+32 col+32`; `ESC b n` / `ESC c n` set text / background color by the low 4
bits; LF, VT and FF all move down one line; `ESC j`/`ESC k` is one saved position, used up when restored ([SYNC]
`docs/VT52.adoc`). ANSI sequences are not part of IGS. [SYNC] allows a different connection encoding; for files use
the Atari ST character set.

### 1.8 Errors

- Unknown letter: letter and chain byte are dropped; if the chain byte is `>` the next byte is again a command.
- Values out of range are not errors, they are replaced (given per command below).
- On a BBS: 5 s without a byte rings the bell and aborts the command; Ctrl-C / Ctrl-X abort a loop.
- Mistakes that occur in real art: a letter O for 0 (`E>5,20,O:`, CARD); a wrong string length in `X 4` (SKYLINE2);
  a loop whose parameter count is two too small, `b 22` without its number, one number too many after `Z` (all KM-8CALV). Leftover digits become an unknown command
  or visible text. A reader should keep going, keep the raw bytes, and maybe warn.

### 1.9 Coordinates and scaling

Pixels, origin top left. `g 1` maps 0-9999 on both axes to the screen; `g 2` doubles Y on a monochrome screen.
The 2.17 arithmetic for `g 1`, kept by [SYNC]: d = 9999 \ value (**integer** division), result = (width-1) / d,
rounded half up; 0 stays 0. Every value above 4999 therefore lands on the far edge, and small screen fractions are
coarse. The resolution is the one in force when `g` was sent. Radii scale like X; angles do not scale; values
inside loops do not scale. [ICY] stores the mode and I found no place that applies it. Treat `g 1` as rare (one
use in all samples).

---

## 2. Commands

47 letters and 16 numbered `X` commands. "Since" = first manual that describes it; the 2.13 manual is not
online, so "2.14" can mean 2.13. Anything from 1.01 is in every version.
Sources: [DOC] all versions for names, order and "since"; [SRC217], [SYNC] for limits; differences are marked **(!)**.

### 2.1 Set-up and attributes

| Cmd | Parameters in order | Effect, limits | Since |
|---|---|---|---|
| `I` initialize | mode | 0 desktop palette + attributes; 1 desktop palette; 2 attributes; 3 IG palette; 4 VDI palette; 5 resolution and full clip area. Other -> 0. "Desktop" is what the machine had when IG started, so it is not fixed: use the VDI palette. Attributes: all four pens 1, marker type 1, solid line width 1 square ends, solid fill, replace mode, no text effects, rotation 0, 8x8 font | 1.01; 3: 2.10; 4, 5: 2.19 (5 also clips since 2.20); in 2.21 0 and 2 also reset X 14 and the q double step |
| `R` resolution | res, palette | res 0 low, 1 medium, other: no change; no effect on a mono screen. palette 0 keep, 1 desktop, 2 IG, 3 VDI. Resolution first, then palette. **(!)** [ICY] also takes res 2 = high, ignores the palette argument outside low, and resets pens on a change; [SYNC] does not reset pens | 1.01; palette 2: 2.10; 3: 2.19 |
| `g` scaling | 0 off, 1 on, 2 Y x 2 on mono | part 1.9 | 2.11; 2: 2.14 |
| `S` set pen color | pen 0-15, red 0-7, green 0-7, blue 0-7 | Changes the palette entry of a **VDI pen** (part 3.2); everything already drawn with it changes too. Component out of range -> 0, pen -> 0 | 1.01 |
| `C` choose pen | use (0 marker, 1 line, 2 fill, 3 text), pen 0-15 | Out of range -> 0. Each use keeps its own pen. In medium/high, [SYNC] treats pens above the available ones as 1 | 1.01 |
| `M` drawing mode | 1 replace, 2 transparent, 3 XOR, 4 reverse transparent | Other -> 1. Part 3.6 | 1.01 |
| `T` marker | 1, type, size 1-8 | 1 point, 2 plus, 3 star, 4 square, 5 diagonal cross, 6 diamond | 1.01 |
| `T` line | 2, type, width or ends | Type 1 solid, 2 long dash, 3 dot, 4 dash-dot, 5 dash, 6 dash-dot-dot, 7 user. Third value 1-41 = width, or 0 / 50-54 / 60-64 = ends (part 3.4). Width and ends are kept apart: send `T` twice to have both | 1.01; 7: 2.18 |
| `A` fill | kind, index, border | kind 0 hollow, 1 solid, 2 pattern 1-24, 3 hatch 1-12, 4 user 0-7; bad kind -> 0, bad index -> 1. border 1 = outline around fills. For kind 4: index 8 fills slot 0 with random dots, 9 or more restores slot 0 | 1.01; 4: 2.18 |
| `H` hollow | 1 on, 0 off | A shortcut that changes three things: on = hollow + transparent mode + border; off = solid + replace + no border | 1.01 |
| `E` text style | effects, points, rotation | effects add up: 1 bold, 2 light, 4 slanted, 8 underlined, 16 outlined. points 8, 9, 10, 16, 18, 20. rotation 0-3 = quarter turns counter-clockwise; >4 -> 0; 4 is accepted but has an odd origin in [SYNC]: do not write it. **(!)** [ICY]'s notes allow 1-48 points | 1.01 |

### 2.2 Drawing

| Cmd | Parameters in order | Effect | Since |
|---|---|---|---|
| `P` marker | x, y | One marker with marker pen, type, size. Sets the draw-to point | 1.01 |
| `L` line | x1, y1, x2, y2 | Line style, width, ends. Sets the draw-to point to the end | 1.01 |
| `D` draw to | x, y | Line from the draw-to point, which moves | 1.01 |
| `z` polyline | n, then n pairs | n 2-128. **(!)** draw-to point afterwards: [SYNC] unchanged, [ICY] last point | 2.19 |
| `f` filled polygon | n, then n pairs | n 1-128, closes itself. Fill style, border if on. **(!)** I saw no border in [ICY]'s handler | 2.19 |
| `B` box | x1, y1, x2, y2, rounded 0/1 | Filled with fill style, border if on | 1.01 |
| `Z` plain filled rectangle | x1, y1, x2, y2 | Fill pattern and mode, never a border | 1.01 |
| `U` rounded box | x1, y1, x2, y2, flag | **(!)** [DOC]: 0 = filled without border, 1 = all attributes. [SRC217] and [SYNC]: 0 = **outline only, with line attributes**, 1 = filled. [ICY]: flag ignored, always filled. To be safe write `B` with rounded = 1 | 1.01 |
| `O` circle | x, y, radius | Filled, y radius corrected for pixel shape | 1.01 |
| `Q` ellipse | x, y, rx, ry | Filled. **(!)** [SYNC]: radii as given; [ICY] has an aspect correction on some of this family (`Y`) | 1.01 |
| `K` arc | x, y, radius, start, end | Line attributes. Degrees, 0 = 3 o'clock, counter-clockwise; aspect corrected | 1.01 |
| `J` elliptical arc | x, y, rx, ry, start, end | As K, radii as given | 1.01 |
| `V` pie slice | x, y, radius, start, end | Filled, closed through the centre | 1.01 |
| `Y` elliptical pie | x, y, rx, ry, start, end | Filled | 1.01 |
| `F` flood fill | x, y | Replaces the connected area of the color under the point (4 directions), with the fill style. Not a "fill to border color" | 1.01 |
| `W` write text | x, y, text`@` | Text pen and style; x, y = left end of the baseline. Does not move the cursor or draw-to point | 1.01 |
| `G` blit | op, logic, ... | Part 4.3 | 2.12; op 3: 2.14; op 4: 2.19 |
| `s` clear | 0-5 | 0 clear + home; 1 home to cursor; 2 cursor to end; 3 VDI clear; 4 VDI clear + cursor home; 5 quick text reset (normal video, background 0, default ink, clear). Other -> 0 | 1.01; 3, 4: 2.15; 5: 2.17 |

### 2.3 Text console (VT52 by number)

Counts repeat at least once, even for 0.

| Cmd | Parameters | Effect | Since |
|---|---|---|---|
| `c` text color | 0 background / 1 ink, color | **Color register, not pen** | 1.01 |
| `p` cursor position | column, row | 0-based | 1.01 |
| `m` cursor move | 0 home, 1 up, 2 down, 3 right, 4 left; count | | 1.01 |
| `r` remember cursor | 0 save, 1 restore | **(!)** [ICY] always saves | 1.01 |
| `k` cursor | 0 off, 1 on, 2 destructive backspace, 3 plain backspace | | 1.01; 2, 3 by 2.15 |
| `v` reverse video | 0/1 | | 1.01 |
| `w` line wrap | 0/1 | | 1.01 |
| `l` delete line | 0 whole, 1 start to cursor, 2 cursor to end | | 1.01 |
| `d` delete lines | count | | 1.01 |
| `i` insert | 0 reverse line feed / 1 insert line; count | | 1.01 |

### 2.4 Time, sound, loops, host

| Cmd | Parameters | Effect | Since |
|---|---|---|---|
| `t` pause | seconds, at most 30 | A key ends it | 1.01 |
| `q` frame pause | 1-180 | Waits n + 1 screen refreshes (so the code; [SYNC]). 9999 / 9998 / 9997 / 9996 / 9995 switch the double step of `G`: part 4.4 | 2.18 |
| `&` loop | part 4.1 | | 2.14 |
| `b` sound effect | part 5.1 | | 2.10; 20-22 by 2.14; 23: 2.18 |
| `n` chip note | part 5.2 | | 2.15 |
| `N` music | part 5.3 | | 2.14; chip 3-5: 2.15; 6: 2.18 |
| `<` input | send CR 0/1, type, output | type 0 key, 1 line, 2 zone with marker, 3-10 zone with a mouse shape; output 0 silent, 1 echo, 2 echo, not sent, 3 neither | 2.14 |
| `?` ask | 0 version; 1,w cursor; 2,w mouse; 3 resolution | Answers go to the host: 0 `2.21`; 1 three bytes +32; 2 `x,y,b:`; 3 `0:` `1:` `2:` | 2.12 |

### 2.5 `X` commands

Form `X k number , parameters`.

| No. | Name | Parameters | Effect | Since |
|---|---|---|---|---|
| 0 | Spray | x, y, width, height (to 255), count | Random markers in the rectangle x..x+width, y..y+height. From 2.18 `0,pen,0,0,0,0` switches pen cycling on/off | 1.01 |
| 1 | Color register | register, value | Value = decimal of hex 0RGB, 0-7 each (1911 = white). Register, not pen | 1.01 |
| 2 | Random range | from, to - or n, n, to | The second form (two equal values) sets range 2 | 2.14; range 2: 2.18 |
| 3 | Right button macro | host | | 2.14 |
| 4 | Mouse zone | id 0-47, x1, y1, x2, y2, length (to 80), string + 1 byte | Part 4.5. 9999 clear, 9998 loopback on, 9997 off (loopback 2.16) | 2.14 |
| 5 | Flow control | mode, ... | Host only. Number of parameters depends on the mode: 2 and 3 read two more | 2.14 |
| 6 | Left button | mode | Host only | 2.14 |
| 7 | User pattern | slot 0-7, then 16 rows of 16 characters, each ended by `@` | `X` = dot. Loads only; select with `A 4,slot`. Slots 6 and 7 double as user line styles | 2.18 |
| 8 | Color rotation | from, to, times, delay | Part 4.6 | 2.16 |
| 9 | Script memory | 0 + script up to `||}`, 1 run, 2 clear | Shares memory with `N` | 2.18 |
| 10 | Draw-to point | x, y | Sets it without drawing | 2.19 |
| 11 | Blit memory | 0 wipe / 1 load + show / 2 load, section 0 or 1-8, then value or bytes | Section 0 = 32000 bytes, 1-8 = 4000 each, in the ST's interleaved bit planes. Wipe value 0-255, 256 = noise | 2.20 |
| 12 | Four registers | bank 0-3, v, v, v, v | Like X 1, four at once | 2.20 |
| 13 | Math | 0 store value, i; 1 add, 2 sub, 3 mul, 4 div, 5 mod: a, b, i; 6 clear from, to; 7 print 0, i or 1, i, x, y | 128 signed 16-bit words, read as `i]` | 2.21 |
| 14 | Memory screen | 0-5 | Which memory screen `G` uses, part 4.3 | 2.21 |
| 15 | Line sweep | anchor x, y, from x, y, axis, to, add, step, frames | A fan of lines from the anchor to a moving end. Bounds are exclusive per [SYNC]; too new for any sample art | 2.21 |

Which commands matter only on a live BBS is in part 8.4.

### 2.6 What artists really use [SCAN]

IGNITE01 (18 files): `P` 8012, `L` 2134, `C` 1938, `S` 1138, `B` 996, `O` 926, `f` 472, `G` 405, `b` 384, `q` 358, `W` 270,
`A` 267, `M` 236, `z` 212, `D` 167, `E` 140, `&` 113, `F` 84, `n` 55; single digits: `Z V H`, `X 5 8 11`. Never: `U J K Q Y N g`,
`X 7`, `X 13-15`. The other samples add `J K Q c p Z T`, `X 2 4 7`. `P` is so common because JoshDraw's pencil writes single points.

---

## 3. Screen
Sources: [DOC] (names), [SRC217] and [SYNC] (numbers), [ICY] `vdi_paint/`, `palette_handling.rs`.

### 3.1 Resolutions

| | Pixels | Colors | Text | Pixel size w x h (VDI, microns) |
|---|---|---|---|---|
| Low | 320 x 200 | 16 | 40 x 25, 8x8 | 338 x 372 |
| Medium | 640 x 200 | 4 | 80 x 25, 8x8 | 169 x 372 |
| High | 640 x 400 | 2 | 80 x 25, 8x16 | 372 x 372 |

Medium should be shown with pixels about twice as tall as wide. **A file does not state its resolution unless it
has an `R`.** Many old files have none. [ICY] assumes medium in its editor and low or medium per test folder. Guess:
x > 319 = medium, y > 199 = high, else low - plus a switch for the user. High cannot be selected by the spec.

### 3.2 Pens and registers

Most commands use VDI **pens**; `c`, `X 1`, `X 12` and VT52 colors use hardware **registers**. Blits and XOR work on register bits.

| Pen | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Register, low | 0 | 15 | 1 | 2 | 4 | 6 | 3 | 5 | 7 | 8 | 9 | 10 | 12 | 14 | 11 | 13 |
| Register, medium | 0 | 3 | 1 | 2 | | | | | | | | | | | | |
| Register, high | 0 | 1 | | | | | | | | | | | | | | |

### 3.3 Palettes, in pen order, levels 0-7 per channel

| Pen | IG 2.18+ | IG 2.17 where different | VDI |
|---|---|---|---|
| 0 | 777 | | 777 white |
| 1 | 000 | | 000 black |
| 2 | 700 | | 700 red |
| 3 | 070 | | 070 green |
| 4 | 007 | | 007 blue |
| 5 | 077 | | 077 cyan |
| 6 | 000 | 770 | 770 yellow |
| 7 | 770 | 707 | 707 magenta |
| 8 | 546 | | 555 |
| 9 | 532 | | 333 |
| 10 | 743 | | 733 |
| 11 | 043 | | 373 |
| 12 | 333 | | 337 |
| 13 | 134 | 444 | 377 |
| 14 | 030 | 555 | 773 |
| 15 | 210 | 666 | 737 |

"2.18+" is checked for 2.21 [SYNC] and equals [ICY]'s (2.19) table; I did not verify 2.18 and 2.20 separately.

**(!)** Level to 8 bits: [SYNC] level x 255 / 7 rounded (0, 36, 73, 109, 146, 182, 219, 255); [ICY] level x 34 (0 ... 238).
For an art program the first is the better picture; the second is needed to compare with [ICY]'s PNGs. Compare by
register number instead of RGB where possible.

On an STE the low bit of each channel is stored in the 4th bit; [ICY] reads `X 1` values that way, [SYNC] as plain 3 bits.
No sample depends on it as far as I saw.

### 3.4 Lines

- Patterns are 16 bits, first pixel = top bit: long dash 12 on 4 off; dot 2 on 6 off; dash-dot 8 on 3 off 2 on 3 off;
  dash 8 on 8 off; dash-dot-dot 4 on 3 off 2 on 2 off 1 on 3 off 1 on. Both implementations agree.
- Bresenham from left to right. Horizontal lines: the pattern is tied to x; other lines: it starts at the line's start.
- Width: only odd (even rounds down), at most 39, **only for solid lines**; others are width 1.
- A wide line is a filled quadrilateral per segment, a round pen at every joint; the pen is an ellipse that is a
  circle on the real screen. Square ends stop exactly at the point.
- Ends: 0 square; 50 arrow both; 51 arrow / square; 52 square / arrow; 53 and 64 arrow / round; 54 and 63 round / arrow;
  60 round both; 61 round / square; 62 square / round (start / end).
- Arrow head: length 8 for width 1, else 3 x width - 1; half as wide to each side; the line is shortened to the
  head's base. If no point is far enough away, no head is drawn. [ICY] uses length 8 for widths below 4 and the
  formula above for the rest: same result for width 3.
- User style 7: third value 1-16 = row of pattern slot 6, 17-32 = row of slot 7; an empty row gives a fine dotted line.
- In XOR, joints of a polyline are not drawn twice ([SYNC]).

### 3.5 Markers

Strokes around the centre, multiplied by size: plus +-4 wide, +-3 high; star = vertical +-3 and two diagonals (3, 2); square,
diagonal cross and diamond all reach +-4, +-3. Point is one pixel in every size. Markers ignore the line style.

### 3.6 Fills and drawing modes

- Patterns are fixed to the **screen**, not to the shape: column = x mod 16, row = y mod its height (4, 8 or 16). Moving a
  shape changes its pattern; adjoining shapes match.
- Kind 2: 1-8 = eight densities from about 1/16 dots to solid, 9-24 = the drawn GEM patterns. Kind 3: 1-6 narrow, 7-12 wide hatches.
- Mode 1 replace: pattern holes are painted in pen 0. Mode 2: holes left alone. Mode 3 XOR: inverts **all** bits of the
  register number where the pattern is set; twice = undone. Mode 4: only the holes are drawn, in the pen's color.
  **(!)** [ICY] XORs with the pen's number instead of inverting, and its mode 4 draws only color 0.
- Borders are width 1, solid, in the **fill** pen.
- Polygon fill: even-odd rule by scanline; an edge counts from its upper y (exclusive) to its lower y (inclusive), so the
  top row is empty until the border is drawn; spans include both ends.

### 3.7 Curves

- All curves are polygons. Number of steps = larger radius / 4, at least 32, at most 128.
- y radius of `O K V` = radius x pixel width / pixel height (338 / 372 in low, 169 / 372 in medium). **(!)** [SYNC] rounds, [ICY]
  truncates: one pixel of difference for some radii. Real TOS source is at `https://github.com/th-otto/tos1x/` (not read).
- Angles in tenths of a degree, a sine table per degree with linear interpolation, integer truncation. If end < start, 360 is added.
- Rounded boxes: corner x radius = (screen width - 1) \ 64 (4 in low, 9 otherwise), y by aspect; 5 points per corner.
- For exact pixels the order of integer operations matters. Floating point will be off by single pixels; the test PNGs show where.

### 3.8 Text

| Points | Glyphs | Baseline below top ([ICY]) |
|---|---|---|
| 8 | 6x6 | 4 |
| 9 | 8x8 | 6 |
| 10-15 | 8x16 | 13 |
| 16-17 | 6x6 doubled | 9 |
| 18-19 | 8x8 doubled | 13 |
| 20 | 8x16 doubled | 27 |

Fixed width. Bold smears by 1 pixel (2 or 4 in doubled sizes); light knocks out every other pixel; slant shifts rows;
underline is a bar at the bottom; outline is the edge around the glyph with an empty inside and makes each
character 2 wider. Effects together are where [ICY] has most of its known failures (`text_effect/*.skip`).
The font is Atari's: ship a free replacement (EmuTOS fonts are GPL) or glyphs of our own.

---

## 4. Loops, animation, blits
Sources: [DOC] 2.14-2.21, [SRC217], [SYNC] `cterm_igs_loop.c`, `cterm_igs_blit.c`, `cterm_igs_rotate.c`.

### 4.1 Loop `&`

`& from, to, step, delay, COMMAND mode count, parameters`

- delay: 1/200 s per step. mode: `,` normal; `|` every value is drawn twice (with XOR: draw and erase);
  `@` (only `W`) a new text for each pass. With `,`, `W` draws the last text again.
- count = number of parameters that follow, 1-2048. It may be a **multiple** of what the command needs: one step then
  runs through all of them, like DATA lines. So one loop can hold hundreds of lines.
- **Chain gang**: instead of one letter `>` + up to 128 letters + `@`, e.g. `>CL@`. Every group of parameters begins with the
  index of its command, closed by `)` or by the letter itself: `0)1,3:1)319,99,x,0:` or `0C1,3:1L319,99,x,0:`.
  **The index counts as a parameter** (this example: 3 + 5 = 8).
- from > to counts down; step 0 counts as 1.
- The value changes at the first varying parameter of each pass after the first. The end test comes after the pass:
  stop when the value has reached or passed `to`. The last value can overshoot `to`.
- `y` = `to` - current value when counting up, `from` - current value when counting down, 0 if from = to. So with
  from 0 it runs from `to` down to 0; with another `from` it does **not** end at the same values as `x`.
- Loops do not nest. A loop may contain `G`, `S`, `X`, `n`, `b`.

### 4.2 Typical animations in the samples

`&` with `G` from memory (sprites), `&` with `S` (fades), `S` + `q` by hand (color cycling), XOR `G`, and `X 8`.

### 4.3 Blit `G op, logic, ...`

| op | After logic | Copies |
|---|---|---|
| 0 | x1, y1, x2, y2, dx, dy | screen to screen |
| 1 | x1, y1, x2, y2 | screen to memory, **to the same place** and remembers the size |
| 2 | dx, dy | the remembered rectangle to the screen |
| 3 | x1, y1, x2, y2, dx, dy | part of memory to the screen |
| 4 | x1, y1, x2, y2, dx, dy | memory to memory |

logic for source S and destination D, on register bits: 0 zeros; 1 S and D; 2 S and not D; **3 S (copy)**; 4 not S and D; 5 D;
**6 XOR**; **7 S or D**; 8 nor; 9 equal; 10 not D; 11 S or not D; 12 not S; 13 not S or D; 14 nand; 15 ones. Over 15 -> 3.

Corners may be given in any order and are inclusive; parts off the screen are cut off. Overlapping copies must work.
Memory is the size of the screen. **Memory coordinates are screen coordinates**: op 1 keeps the piece at its own x, y, op 2 takes it
from there, and op 3 and 4 use the same coordinates ([SRC217] and [SYNC] agree). The bytes per memory row follow from the width of
the **last** op 1, so a second, narrower grab garbles older content; whole-screen grabs avoid that and are what the samples do.
**(!)** [ICY] keeps only the grabbed piece and counts op 3 and 4 from its corner: equal for grabs from 0,0, different otherwise.
Transparent sprites: mask with 4 or 1, then 7.
**(!)** [ICY]'s logic 15 writes 1 instead of all bits; its results are masked to 4 bits even in medium.

2.21 has two memory screens; `X 14` chooses: 0 / 1 = use memory 0 / 1; 2 / 3 = op 1 and 3 copy between the two memories;
4 / 5 = op 2 and 3 copy from the screen to memory 0 / 1.

### 4.4 Double step

With this on, every `G` that touches the screen is done a second time after a wait. `q 9995`, `9996`, `9997`, `9998` = with 3, 2, 1, 0
frame waits between, `q 9999` = off. There is no page flipping: everything is drawn on the visible screen. Players in low rates may
therefore show tearing as the original did; an art program should draw a whole step before showing it.

### 4.5 Mouse zones

`X 4`: 48 zones, id 47 is the answer for "nowhere". Where zones overlap the lowest id wins. The string is sent to the host
when `<` with type 2-10 is waiting. Nothing is drawn.

### 4.6 Color rotation `X 8 from, to, times, delay`

`1,1,1,1` stores the palette; times 0 restores it; from < to shifts to the right, from > to to the left; delay in 1/200 s.
**(!)** [SRC217] rotates by pen; [SYNC] says 2.21 uses pens up to 15 and raw registers above. Per [SYNC] it makes times + 1 passes.

### 4.7 Clock

200 per second for `&`, `n`, `N`, `X 8`; screen refresh for `q`, where [SYNC] assumes 60 per second (a European ST has 50, mono about 71).
Modem speed is part of how art looks: [ICY] plays files at a chosen speed, 1200 by default. Bits per second / 10 = bytes per second.

---

## 5. Sound
Sources: [DOC] 2.15-2.21, [SRC217], [SYNC] `src/audio/atari_st/`.

### 5.1 `b`

| No. | Effect | No. | Effect | No. | Effect | No. | Effect |
|---|---|---|---|---|---|---|---|
| 0 | Alien Invasion | 5 | Teleport | 10 | Radio Broadcast | 15 | Steam Locomotive |
| 1 | Red Alert | 6 | Explosion | 11 | Bounce Ball | 16 | Wave |
| 2 | Gunshot | 7 | Laser 2 | 12 | Eerie Sound | 17 | Robot Walk |
| 3 | Laser 1 | 8 | Long bell | 13 | Harley Motorcycle | 18 | Passing Plane |
| 4 | Jackhammer | 9 | Surprise | 14 | Helicopter | 19 | Landing |

[DOC] 2.14 credits them to Kevin Moody and Anthony Rau. Effects 0-4 are triggered 1000 times in a row by default (5 x 200, under a
second); 23 changes the 5 (0-16).
`20, play, effect, element 0-55, negative 0/1, thousands 0-32, rest` changes one number of an effect; `21` stops all; `22, effect` restores; 
`23, n` repeats.

An effect is a record of 56 words for the GIST player: duration, tone period (or none), noise period (or none), volume, then volume,
tone and noise envelopes and low-frequency modulation, updated 200 times a second on the YM2149. **Real playback needs the
20 tables and a small YM2149 synthesizer.** The tables are in `IG217.C` (terms: part 6.3).

### 5.2 `n effect, voice, volume, pitch, time, stop`

effect 0-19 as the instrument; voice 0-2; volume 0-15; pitch = **MIDI note number**, 60 = middle C, useful range 24-108 (outside it is
folded by octaves); 0 = no note, only wait and stop; time 0-9999 in 1/200 s, IG waits that long; stop 0 nothing, 1 release this
voice, 2 cut this voice, 3 release all, 4 cut all. Tone period = 125000 / frequency. A note on a busy voice replaces it. Chords: two notes with time 0, the
third with the wait.

### 5.3 `N`

0 load MIDI, 1 load + play, 2 play, 3 load chip notes, 4 load + play, 5 play, 6 from, to = play part. 0, 1, 3, 4: byte count, one
delimiter, then raw bytes. MIDI = pairs (byte, wait in 1/200 s). Chip = records of 6 bytes: the parameters of `n`. Buffer 10001
bytes ([DOC] says 9999 max). [ICY] does not play MIDI.

---

## 6. Files

### 6.1 Extensions

`.IG` (most; the only one [ICY] opens), `.IGS` (IGS Editor 2.5 and some in the 2.21 package), `.IG0` `.IG1` `.IG2` (low, medium, high, in the 2.21
package), `.GR1` (medium menu screens). Not pictures: `.SNG` (tunes of IGDEV), `.C` (GIST sounds). There is no header and no SAUCE in the
samples; detect by `G#` + a known letter in the first bytes. Other BBS formats use other prefixes (`!|` RIP).

### 6.2 Samples

| What | Where | Whose | Terms |
|---|---|---|---|
| IGNITE01, 17 pictures + title, low, 8 animated; PNG and MP4 beside them | [PACK]; local `.../icy_parser_core/doc/igs/IGNITE01.ZIP` | KM Josh Renaud (Kirkman), LDA, PDX Polyducks, HK Heikki Lotvonen, DUD Asher Gomez (PixelDud), MOTH Moth, AC Alexander Corris, WM Weatherman115 | **None stated** in the pack's info file |
| IGS 2.21 package: HWEEN20, IGNITE, MAGICMNT, PYRAMID2, PMIDLTYP, E_ARC_* and the three menus | `https://breakintochat.com/files/graphics/igs/IG221D14.ZIP` | Larry Mears and users | Freeware; no licence for the art |
| 1990s: CUBES, XNET_LST, CLRDEMO, TYPE1-5, TIE_MED, SHUT_MED | `IG217.ZIP`, `IGSED25.ZIP`, same folder | Not credited in what I read | None found |
| PHAROAH, SLICK | `IGS_PRO6.ZIP` | Not checked | None found |
| DEMO, TRYON, WINK (version 1.01) | `IG101.zip` | Larry Mears (presumably) | None found |

### 6.3 Terms of IGS itself

- 2.17: shareware, $15. 2.18-2.21: "Freeware", copyright 1988-2025 Larry Mears. No permission to copy the manuals is given: link to them.
- `IG217.C`: may be used freely, **if** the documentation or credits name Larry G. Mears' Instant Graphics! source as used - he includes using
  ideas from it - and he gets a free registered copy of the product. The GIST libraries are not included.
  This reference used that file, so **credit him in DRAW in any case**.
- [WIKI] text: CC BY-NC-SA 3.0.

### 6.4 Which files for tests

Under `(icy_tools)/crates/icy_engine/tests/output/igs/`, each `.ig` with a `.png`:

1. **First**: `lowres/` `lines poly polymaker patterns custom_fill_pattern circle circtest1 circtest2 arc epilliptical_arc ovals round_rect rectangle
   bar blts2s blit2memory font_sizes rotated`; `midres/circtestm`. Small, one feature each.
2. `palette/*`, `text_effect/*` (several are `.skip` = [ICY] does not pass them; names end in `.ig.skip`).
3. Whole pictures: `ignite01/` and `midres/` (FENCE, XMAS, JOYRIDE, tie, skyline1, WL_ADVRT), `gof/` (spock, ncc-1701).

Cautions: **the PNGs are another program's output, not an ST's** - I could not find out which of them were captured from a real
machine. The 18 `ignite01` scripts differ slightly in size from the pack's (e.g. 00-IGNIT 5501 against 5531 bytes): edited copies.
The crate `icy_engine` states no licence of its own (the repository: Apache-2.0 or MIT), and the art has its artists' rights. So keep
the art out of DRAW's repository unless the artists agree; write own small scripts for shipped tests and use the rest locally.
Charcoal did include the small `lowres` ones, citing icy's licence.

---

## 7. Existing implementations

| Program | Language, licence | Does |
|---|---|---|
| IG.ACC / IG.EMU / IGDEV 1.4 (Larry Mears), [WIKI] | C, Atari ST; freeware | The reference. IGDEV draws, plays, has Tap-a-Tune and a pattern editor |
| IGS Editor 1.6, 2.5 (Kevin Moody, Anthony Rau), LineDraw 2 (Rabaut), [WIKI] | Atari ST; binaries only | Editors of the 1990s |
| SyncTERM, `https://syncterm.net/IGS.html` | C | All 47 + 16 commands, sound. See below |
| icy_tools: icy_term, icy_draw, `https://github.com/mkrueger/icy_tools` | Rust; Apache-2.0 / MIT | 2.19 level. Not done: `<`, macros, flow, MIDI, loading in `X 11`, `I 5`, `X 13-15` (absent from what I read) |
| JoshDraw (igs.js), `https://github.com/Kirkman/igs.js`, `https://breakintochat.com/atari/igs.js/` | JavaScript; **no licence file** | Paint program, writes `.IG`, subset, no animation, own JSON project file. Its VDI part is derived from TOS / EmuTOS code |
| Charcoal, `https://github.com/creep-ltx/charcoal` | Go; MIT | Shows IGS, keeps the drawing's bytes, edits only the VT52 text. Ported from icy. Useful design note in `docs/igs-design.md` |
| dexvert, `https://github.com/Sembiance/dexvert` | Python / JS; licence not recognised by GitHub | Recognises and converts; not read |

JoshuaTerm was named in the task; I did not find or examine an IGS implementation in it.

**SyncTERM's licences.** Each file under `src/terminal/igs` and `src/audio/atari_st` is marked BSD-2-Clause, Stephen Hurd 2026, except
`st_igs_gist_data.h`, which has no licence line; the program as a whole is given out under AGPLv3. But the patterns, sine table, mouse
shapes and fonts are stated to be **Atari TOS 1.04 ROM data**, which no BSD note can free. This reference treats all of it as GPL: behaviour only.

**icy's** source comments name VDI routines but no origin. Its curves and lines look close to EmuTOS (GPL) to me; that is an
impression, not a finding. Treat it as "read, do not port" until cleared.

### 7.1 Where SyncTERM, icy and the manual differ

| Point | Manual | SyncTERM | icy |
|---|---|---|---|
| Version aimed at | 2.21 | 2.21 | 2.19 |
| End of a command | number of parameters | the same | `:` ends it; other characters are errors or ignored |
| Chain byte | needed | needed | ignored: after `:` it always expects a command |
| LF alone | not supported | not checked in the line reader | accepted |
| `_` | line break inside a number | takes two bytes | ignored |
| `+n -n !n`, `n]` | yes | yes | first three in loops; no `]` |
| `U` flag | fill / attributes | 0 outline, 1 filled | ignored |
| `z` and draw-to | not stated | not moved | moved |
| `R` high | no | no | yes |
| `g 1` | yes | yes | stored only |
| Mode 3, mode 4 | names only | invert; draw holes | xor with pen; only color 0 |
| Circle y radius | not stated | rounded | truncated |
| 3-bit color to 8 | - | x 255 / 7 | x 34 |
| `W@` in loops | text per pass | read as needed | number of texts computed from the range |
| `r 1` | restores cursor | restores | saves |
| `G` 3, 4 memory coordinates | example only | screen coordinates (as 2.17) | relative to the grabbed piece |
| Sound | yes | GIST + YM2149 + MIDI | effects and `n`, no MIDI |

### 7.2 What the icy editor offers (`crates/icy_draw`, README and `igs*.rs`)

A good measure for ours.

- Model: **the document is the command list**, covering every byte of the file; unedited items keep their bytes, so open + save
  is lossless; edited ones are written as one `G#` command per line. Undo = snapshots of the list.
- Canvas: tools for every shape, text typed in place, spray, blit areas, zones. Select, move, resize, nudge. A new shape goes in after
  the previewed item.
- Attributes: side panel and toolbar show what is **in effect at the insert point**; changing one adds a `C A T M E`
  command, or changes the one just before, so trying colors leaves one command. After a loop the state counts as uncertain.
- Command list: numbers, icons, color swatches, summary; text and unreadable bytes are rows too; reorder, duplicate, filter, preview
  up to a row. Any row can be edited as source, with `\xNN` for odd bytes. `+` menu with templates by group.
- Patterns: one window with all fills as swatches, border, and a 16 x 16 editor with tiled preview that writes `X 7` + `A 4`.
- Palette: pens with 8 levels per channel, live; writes one `S` per changed pen. An `R` after drawing is flagged.
- Line and marker controls: a swatch opening types, width, ends.
- Tune editor: piano roll for three voices, notes on a 1/200 s clock, snap 5-100, note keys, record; release / cut / hold per
  note; written as `n` commands.
- Player: play, pause, step, slider, modem speed (1200 default); loops with delay shown step by step; random values have a fixed seed.
- Import of a picture into an IGS drawing. AI drafts are limited to a static subset.

---

## 8. Open questions and recommendation

### 8.1 Open

1. `U` flag: manual against source. 2.21 on a real or emulated ST would settle it.
2. Loop counts that are too small (KM-8CALV plays for its author, with a count of 16 for 18 numbers).
3. Exact rounding of circles; which test PNGs come from a real ST.
4. `X 8`: pens or registers, and the number of passes. `X 15`: only described, no sample.
5. `J Q Y` on non-square pixels: aspect applied or not (icy does for `Y`).
6. Everything that came with 2.13 (manual missing).
7. Terms for the art. Ask Josh Renaud (breakintochat.com), who also knows Larry Mears.

Questions 1, 2, 3 and 5 need one session with Hatari and `IG221D14.ZIP` - not done here, as nothing was to be run.

### 8.2 For a still picture (first step)

Syntax of part 1; `I R g S C M T A H E`; `P L D z f B Z U O Q K J V Y F W`; `G` 0-4; `s`; VT52 text and `c p m k r v w l d i`; `X 0 1 2 7 10 11 12`; and
`&`, **run at once** - loops also draw still pictures. Ignore sound and pauses, but **read their parameters**.

Which moment is "the picture"? Many files end with a pause and then clear the screen or reset the palette. Taking the last state gives an empty
picture. Stop before a final clear that follows a `t`, and prefer the state before a fade to black.

### 8.3 For playback

`t q & X 8`, `S` over time, modem speed, `b` and `n`. Sound can come last; without it, pauses inside `n` must still be kept.
`N` chip music is little more than `n`. MIDI, `X 9`, `X 13-15` only if files turn up: none of the samples use them.

### 8.4 Live BBS only

`< ?`, `X 3 4 5 6`, loading over the line in `X 9`, backspace modes of `k`. An editor should **show and keep** zones (menu art needs them),
and keep all others as unchanged items.

### 8.5 Writer

- CR LF; every command as `c>` with a closing `:`; a line under 80 characters, no wrap needed for 2.18+.
- Begin: `G#R>0,2:` or `R>0,3:`, `G#s>4:`, `G#k>0:`, all attributes set. End: nothing, or `t` and a reset if wanted.
- Numbers 0-9999. Prefer `f` and `z` (2.19) for size, or `L` and `D` for old terminals: make the version a choice.
- Avoid: `U`, `g 1`, rotation 4, `T` type 7, XOR borders, aspect-dependent curves where pixels must match everywhere.
- Say which pen means which color by writing `S` for each used pen; the default palettes differ between versions.

### 8.6 Order of work

Tokenizer with lossless items, VDI drawing core, comparison with the small PNGs, loops and blits, then the player, then the editor
on top of the command list, sound last. The drawing core (integer lines, curves, fills, text effects) is the largest part, and the one where
"nearly right" shows: fills leak when an outline is one pixel off. `F` occurs in a minority of the samples, which limits that damage.
DRAW already has the Atari ST palettes and new-image presets (`ASSETS/PALETTES/ATARI-ST (16).GPL`, `11-ATARI-ST-LOW.nip`).
