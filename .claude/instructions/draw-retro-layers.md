# RIP, teletext, sixel and Unicode text; BIG LETTERS; MODEM PREVIEW

Plan and reasons: `PLANS/RETRO-LAYERS.md`. RIP and teletext layers are code layers of their own kind
(`draw-code-layers.md`: per-layer data by historyId, read-only guards, `HISTORY_KIND_CODE`, the `drCd` chunk).

## RIP layers (`CLAY_KIND_RIP`, `TOOLS/RIP-LAYER` `RIPL_`, 3760-3799)

- The source is a RIPscrip recording. Player `native/rip_script.h`, writer `TOOLS/VECTOR-RIP` (with `VRP_RAW`),
  panel `GUI/RIP-PROPS`. One-step undo. Command line `--rip`.
- File > Open of a .rip = a RIP layer on black (`RIPL_open%`). Its shapes as objects: `--vector-svg` / NEW VECTOR
  LAYER FROM SVG; a flood fill then goes under the lines round it (`rips::flooded`).
- Level 1 buttons / regions: `RIPL_box_*`, tools 27 / 28, the RIP workspace.
- RIP SELECT (`TOOLS/RIP-SELECT` `RIPS_`, tool 24, 3766) on `native/rip_edit.h` (`rip_ed_*`): the recording as
  things, edited in place.
- The compiler `native/rip_compile.h` (`RIPL_compile%`): any picture or several layers -> one .rip, replayed to
  check it. COMPILED..., `--export-set COMPILE=1`.
- Dumps `RIPL` / `RIPT` / `RIPH`, `RIPE` / `RIPEB`. QA `rip-layer.sh`, `rip-buttons.sh`, `rip-select.sh`,
  `rip-compile.sh`.

## Teletext layers (`CLAY_KIND_TELETEXT`, 480 x 500, `TOOLS/TELETEXT-LAYER` `TTXL_`, 3800-3839)

- `native/teletext.h` (`ttx_`): decoder, glyphs, the solver that places the serial codes, clashes, level 2.5 X/26
  + X/28, .tti / .t42 / .bin / edit.tf.
- Painting comes in through `TOOLS/TEXTMODE-HB`'s hooks (`TM_KEY_SLOT = -1`). Panel `GUI/TTX-PROPS`, tools 25 / 26,
  command line `--teletext`.
- Dumps `TTX` / `TTXC` / `TTXA`. QA `teletext-layer.sh`, `teletext-files.sh`.
- The fonts Teletext / Teletext Double are made from `native/teletext.h` by `DEV/teletext/font.py`: **run it after a
  glyph changed** (QA `teletext-font.sh`).

## Sixel and UTF-8 ANSI

- `TOOLS/SIXEL` + `native/sixel.h`: .six in and out. 3840 = the EXPORT window with SIXEL picked (`EXPD_open_at`); there it is an IMG format that `EXPD_sixel&` makes (the look at scale 1, the bytes at SCALE). Its dither is `SIXDITHER`: DITHER is the machines' own. `--export-set` keeps DITHER. FIT TO (2027-01-01, asked for on r/bbs): `SXL_fit%` (pure: screen in letters x letter in pixels, less the prompt's row) + `SXL_resize` before the encoder; in the window `SIXFIT SIXCELL SIXPROMPT SIXEVEN SIXCOLS SIXROWS` (FIT is RIP's), `EXPD_fit%`, `EXPD_on_screen` = the preview as the caller's screen, cfg `SIXEL_FIT`; on the command line FIT LETTER PROMPT EVEN. QA `sixel.sh`, `sixel-export-window.sh`.
- UTF-8 ANSI in and out: `INPUT/ANS-PARSE`, `OUTPUT/FILE-ANS`. QA `utf8-ansi.sh`.

## Unicode layers (`TOOLS/TEXTMODE-UNI` `TMU_`, `TM_KIND_UNICODE` 3, 3841-3859)

- 31 pages of Unifont glyphs, `ASSETS/FONTS/UNIFONT`, made by `DEV/textmode/unifont-pages.py`. A cell's flags byte =
  the page. 256 24-bit colours a layer, in the TMXP block.
- Tools draw by halves / quadrants / sextants / octants / Braille: `native/uni_cell.h`.
- Symbols two cells wide: `uc_wide`, `TM_wide%`, `TM_put_wide%`.
- CONVERT TO UNICODE (2834): `native/unicode_conv.h` in `GUI/TEXTCONV`, dump `TCY`.
- Dumps `TMU` / `TMUR`. QA `textmode-unicode.sh`, `textmode-wide.sh`, `textmode-convert-unicode.sh`.

## BIG LETTERS (`TOOLS/TM-BIG` `TBIG_`, 2070-2072)

Typed letters of an 8 x 8 bitmap font as quarter blocks (PETSCII, 4 x 4 cells) or sixels (teletext pages, 4 x 3).
cfg `TEXTMODE_BIG_FONT` / `_TWO`. QA `textmode-big-letters.sh`.

## MODEM PREVIEW (`TOOLS/MODEM`; `Num .`, View > MODEM PREVIEW, 2539, 4010; manual Ch. 11)

Text art, teletext, RIP or an opened .six coming in at a baud rate, in its own full-screen loop `MODEM_show`.
`MODEM_can%`: the menu row is grey for the rest.

- `native/modem.h` (`mdm_`): a stream -> steps, each with its code, its words and its end byte; the RIP replay on an
  interpreter state of its own; changed parts for GIF frames. `MODEM_load%` picks what is sent; `MODEM_edit_here`,
  `MODEM_export`; cfg `MODEM_*`.
- An ANSI file that was opened and is not edited plays as its own bytes (`MODEM.asFile`, `MODEM_FILE`;
  `native/ansi_play.h` `apl_`: a screen after N bytes). `apl_moves` = is it an ansimation, asked by `ANSMI_offer%` at
  open: FRAMES / ONE PAGE.
- **Its rules and `INPUT/ANS-PARSE.BM`'s must stay the same** (kaleidotron's: a full row wraps before anything but
  CR / LF, a colour too). QA `modem-ansimation.sh`.
- Dumps `MODEM` / `MODEMB` / `MODEMS`, helpers `QA/modem-lib.sh`, QA `modem-*.sh`.
