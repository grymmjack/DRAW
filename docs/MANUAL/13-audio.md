# Ch. 13  🔊 Audio: Music & Sound Effects

<!-- films: playlist 11 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLHDy5DMRFJAI" title="DRAW in detail 11: Make DRAW yours"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 11: Make DRAW yours](https://www.youtube.com/playlist?list=PLHDy5DMRFJAI)
<!-- /films -->

> **What you'll learn:** DRAW's per-theme sound effect bank and tracker-music player, plus how to swap, mute, and customize the audio experience — including MIDI playback and SF2 SoundFont configuration.

---

## Audio System — SFX, Music & Customization

<!-- films: 11.08 -->
<a href="https://youtu.be/bzyglW9KMn0" title="Music and sounds"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Music and sounds](https://youtu.be/bzyglW9KMn0)
<!-- /films -->

> 🎯 **Goal:** Configure the creative audio experience.

### Sound effects (21 categorized slots)

DRAW emits short SFX for distinct UI actions — menus, tools, selection, fill, clipboard ops, layer ops, text entry, sliders, drag-and-drop, and more. The sounds live in the active theme's `SOUNDS/` folder as WAV or OGG files. Replace any file with one of the same name to retheme that action without touching code.

You can:

- Globally enable / disable SFX.
- Adjust master SFX volume.
- Mute (independent of disabling).

### Background music

DRAW plays **tracker** modules and **MIDI** files natively:

| Format | Description |
| --- | --- |
| `.mod` | Amiga ProTracker / FastTracker. |
| `.xm` | FastTracker II Extended Module. |
| `.it` | Impulse Tracker. |
| `.s3m` | Scream Tracker 3. |
| `.rad` | Reality Adlib Tracker. |
| `.mid` / `.midi` | Standard MIDI Format (SMF). |
| `.rmi` | RIFF MIDI (Windows MIDI container). |

<div class="page-break"></div>

Music and sound effects are both **off** in a new DRAW. The **Audio** menu (rightmost in the menu bar) turns them on with **Music** and **Sound FX**, and hosts:

- **Loop Track** — the playing track starts again at its end, forever. **Next**, **Previous** and **Random track** still change it; the new one loops. While it is off, DRAW picks a random next track from the active music folder when one ends.
- **Next track** — `}`
- **Previous track** — `{`
- **Random track** — picks at any time. Use the **Random Track** submenu to restrict by format: `.MOD`, `.IT`, `.XM`, `.RAD`, `.MID`, or `.RMI`.
- **Volume up / down** — ±10% increments, independent of SFX volume.
- **NOW PLAYING** — read-only display of the current track name and format (e.g. `NOW: jester - stardust [MOD]`). Name is truncated to 32 characters.
- **Explore Music Folder** — opens the music directory in your OS file manager.
- **Audio Settings...** — opens Settings on its **Audio** tab (sound effects, music, the holiday emoji, the MIDI soundfont).

All audio settings persist in `DRAW.cfg`.

### Seasonal music

Holiday music packs live in `ASSETS/MUSIC/SEASONS/<HOLIDAY>/<YEAR>/` (shared by every
theme), for example `SEASONS/CHRISTMAS/2026/`. Any music format DRAW plays works there,
including `.wav`, `.ogg`, `.mp3` and `.flac`.

| Holiday folder | In season |
| --- | --- |
| `CHRISTMAS` | December |
| `EASTER` | the two weeks before Easter Sunday, and the Monday after |
| `VALENTINES` | February 1 - 14 |
| `JULY4TH` | June 28 - July 5 |
| `HALLOWEEN` | October |

- **Plays by itself in season** — while a holiday is in season and music is on, its
  music plays in place of the theme's (**AUDIO > SEASONS > PLAY IN SEASON**, on by default).
- **The holiday emoji** — left of **AUDIO** in the menu bar. Click it to turn seasonal
  music on or off. If the holiday's music started by itself, a click turns it off for
  the rest of that season. The emoji is chosen at random for each run. A holiday with no
  emoji drawn yet shows its short name instead (`XMAS`, `BOO`, ...).
- **AUDIO > SEASONAL MUSIC** — turns seasonal music on or off at any time of year. It
  turns music on with it.
- **AUDIO > SEASONS** — a row for each holiday's year (`CHRISTMAS 2026 (12)`). Tick rows
  to make a playlist. With none ticked, the holiday in season plays (out of season, the
  next holiday). Below the rows: the emoji choice (in season, always, never) and
  **OPEN SEASONS FOLDER**.

Settings > Audio > Music has the same switches. The emoji pictures are 10 x 10 PNGs in
`ASSETS/EMOJI/`, named by codepoint (`1F384 christmas tree.png`).

---

## MIDI Playback & SoundFont Configuration

> 🎯 **Goal:** Get the best possible MIDI sound quality.

DRAW uses QB64-PE's built-in **OPL3 FM emulator** for MIDI/RMI playback out of the box — no extra files required. For richer, more realistic MIDI audio you can supply your own **SoundFont2** (`.sf2`) file.

### Configuring an SF2 SoundFont

1. Open **Settings** (Edit → Settings or `Ctrl+,`).
2. Navigate to the **Audio** tab.
3. Scroll to the **MIDI Soundfont** section.
4. Click the `...` browse button to locate a `.sf2` file on your system.
5. Click **Apply** or **OK** — the font is loaded before every MIDI/RMI track.
6. To revert to built-in OPL3 FM synthesis, click the **Clear** button next to the path field.

> **Tip:** Free general-MIDI soundfonts such as *GeneralUser GS* or *SGM-V2.01* work well and are widely available online.

### How MIDI playback works

- `_MIDISOUNDBANK` is called with the SF2 path immediately before `_SNDOPEN` for each MIDI/RMI track.
- If the SF2 path is empty or the file no longer exists, DRAW automatically falls back to the built-in OPL3 emulator.
- The `MIDI_SF2_FILE` key in `DRAW.cfg` stores the path so it persists across sessions.
- Drop `.mid`, `.midi`, or `.rmi` files into `ASSETS/THEMES/DEFAULT/MUSIC/` and they will be included in random-track auto-shuffle alongside tracker modules.

<div align="center">
  <img src="images/ch13-audio.png" alt="DRAW can play music and has sound effects" style="max-width: 8.0in; width: 95%; height: auto;" />
</div>

---

➡️ Next: [Chapter 14 — Pixel Art Analyzer](14-analyzer.md)
