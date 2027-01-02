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

## IGS layers (`CLAY_KIND_IGS`, `TOOLS/IGS-LAYER` `IGSL_`, 4050-4079)

- Atari ST: 320 x 200, 640 x 200 or 640 x 400. Plan `PLANS/IGS-LAYERS.md`, the language `PLANS/IGS-REFERENCE.md`.
- CLAY_VALS = "IGS=", the resolution's digit, the file's bytes as they are. `native/igs_script.h` (`igs_`) holds **one** script:
  `IGSL_use%(slot)` loads it, anything that runs it again (`igs_who`, `IGSL_lasts#`) sets `IGSL.ran = 0`.
- Playing is state of the screen only (`IGSL.id`, `.at`, `.playing`): **`IGSL_rest` puts the finished picture back before a
  save, an export or a command on pixels** (`IGSL_needs_rest%` goes by the command's group; `DRW_save_binary`, `EXPD_open`,
  `FILE_QB64_export`, `MODEM_load%` call it too). A new way out of DRAW needs it as well.
- **Input** (`IGSL.asks`: -1 none, 0 key, 1 line, 2 click): `igs_live` mode stops the script at `<`, `igs_key` / `igs_click` answer it; loopback
  zones too. While it asks `IGSL_typing%` keeps every key from DRAW: **a handler that reads `_KEYDOWN` itself must check it**
  (KEYBOARD.BM's hold-E eraser did not). The palette strip follows the moment (dump `IGSC follows color0 color1`). QA `igs-input.sh`.
- **Drawing** (`TOOLS/IGS-DRAW`, `IGSD_`): `native/igs_edit.h` writes. Order: `IGSD_begin%` (place = what the layer shows), `igs_ed_*`, then
  `IGSD_show` (live) or `IGSD_commit` (undo step). A number in a file is never below 0: give points through `igs_ed_pt` + `igs_ed_poly`, they are
  cut there. Any use of the model in between is fine as long as the file is the layer's (`IGSL_use%`). A half-played layer stays at its command, also
  after undo (`IGSD_keep`, `IGSD_back&`). Changes of what is there: `igs_ob_*`, then `IGSD_changed`. Move picks (no tool of its own).
  Shapes: `VECT_writes%` = RIP or IGS. QA `igs-draw.sh`, `igs-pick.sh`, `igs-add.sh` (`QA/igs-lib.sh`); dumps `IGSD`, `IGST` (the file's last 8000 bytes).
- **A picture as IGS** (`native/igs_compile.h`, `IGSL_compile$`): its own file goes through the model at the end (run and compared), so `IGSL_IN = ""` after it.
  `.ig` export without an IGS layer, or `COMPILE=1`; `ATONCE=1` draws unseen, the colors last. QA `igs-compile.sh`. It must be the same on a real ST and in
  SyncTERM: patterns are its own (X 7), never the ST's by number, and **no side or line that passes exactly between two pixels** (`tied`, `tie`): programs
  round those differently. 2027-01-02: 0 of 60800 pixels differ in SyncTERM.
- **As it plays** (`IGSL_export_gif%`: `native/igs_film.h`; `IGSL_export_video%`: WALK-VIDEO with `WLV.src = 2`). QA `igs-film.sh`.
- **Moving a box** (`igs_ed_along`): the picture without the box in the ST's memory, the box copied on the screen, then what it uncovers out of the memory.
  Only whole-screen grabs (`G 1`): on an ST the width of a memory row is the last grab's. QA `igs-along.sh`.
- **Zones** (`IGSD_zones%`, `IGSD_ZS`, `igs_zones&`): shown and picked only while the panel's tab is ASK (`IGSP_TAB`); `IGSD.zone` = what is picked is one. QA `igs-ask.sh`.
- **Time and music** (`GUI/IGS-SHEET`, `IGSX_`, dock panel `DP_IGSX`): `native/igs_tune.h` runs the file (`igs_tn_scan`), finds clips (1 sound, 2 tune, 3 only
  shown) and writes them; then `IGSX_store`. The scan uses the model's run: `IGSL.ran = 0` after it. A note heard (`IGSD_hear`) leaves another file in the
  model: `IGSL_use%` before any call that reads items. A tune with no note is not in the file (`IGSX.clip = -1`). Presses are only noted by the mouse code,
  `IGSX_frame` takes them. QA `igs-sheet.sh`, `igs-tune.sh`; dumps `IGSX`, `IGSXS`, `IGSXB`, `IGSXC`, `IGSXN`.
- Panel `GUI/IGS-PROPS` (`IGSP_`), form `ASSETS/UI/igs.html`. Dump `IGSL slot res bytes commands at playing starts track-ms asks` (at -1 = finished).
- Sound: `native/igs_sound.h` renders the whole track from `State::sounds` (`IGSL_snd_play` keeps it until file or speed change);
  the effects' records are `native/igs_effects.h` (Mears' source: credit him). cfg `IGS_SOUND`, volume `ANIM_SOUND_VOLUME`.
- MODEM PREVIEW: kind 8; its bytes are 1/1000 s there (`MODEM_IG`), always go through `MODEM_end&` / `MODEM_through&`.
- Unit tests in `DEV/vector/unit.cpp`; `DEV/igs/compare.cpp` against other readers' pictures. QA `igs-layer.sh`.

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
