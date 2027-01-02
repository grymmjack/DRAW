## 2027-01-02 (night) - IGS: drawing, music, any picture, asking and moving
**Status:** ⚠️ built and tested on Linux, on branch `theme-course` (c21d886d), not released; you have not seen it yet
**What changed:**
- DRAW's tools draw on an IGS layer: lines, boxes, curves, fills with the ST's patterns, and text in all six sizes, turned and styled. The commands go in after the one shown, each shape is one undo step
- The Move tool picks and moves what is there (Shift: straight); the panel recolors, removes, puts it earlier or later
- ADD tab: pauses, sounds, loops, copies of a part of the screen (the sixteen blit modes, through memory too), and MOVE TO...: the selected box slides over the picture and leaves no trail
- ASK tab: wait for a key, a line or a click, and click zones, framed on the picture
- IGS X-SHEET (`Num 8`): PICTURE, IGS MUSIC and IGS SOUND rows in seconds; the ST's twenty sounds by name; a piano roll with three voices, twenty instruments and PLAY strings
- Any picture of an ST's size as IGS, drawn bit by bit or SHOWN ALL AT ONCE: FILE > EXPORT IGS PICTURE, or LAYER > NEW LAYER OF KIND > IGS LAYER FROM THE PICTURE. The file is run and compared before it is saved
- The IGS panel's EXPORT also writes `.mp4`, `.gif` and `.wav` of it playing
- Fixed: SOUND in the IGS panel stayed off once it was unticked; three loud voices distorted; the ATARI ST IGS system was gray in EXPORT; panels with pages of their own (IGS, slices, 3D ...) jumped to the top when something was added

**How to see it:** `./DRAW.run --workspace igs`, then FILE > NEW > SYSTEMS > ATARI ST IGS, and `Num 8`
**Verified:** all eleven IGS tests, and neighbors: EXPORT window, walkthrough video, canvas recording, GIF, slices, live effects, teletext, 3D; 361 unit checks. Compiled pictures and the moving box look the same in SyncTERM (0 of 60,800 pixels differ). Sound was measured (pitch, length, loudness), not heard: tests run muted. Nothing ran on a real ST. No full run. Linux, Windows and macOS build (run 53277062170); Windows and macOS were not played by hand
**Decisions for you:**
1. Is the X-SHEET panel the way you want it? I built it from the mockup without your answer. IGS pictures have no frames, so the rows got a panel of their own. My pick: play with it first
2. The ASK tab had no mockup; I followed the ADD tab. My pick: keep it
3. Release 3.6, the Atari release, after your test? My pick: yes
4. Icons: twenty sounds (9 x 9) and a button for the panel are in `DEV/new-image-icons/TO-DRAW.md`. Numbers and letters stand there until then

**Next:** Rick tests. Then the release, then a mockup of the same piano roll for ANSI MUSIC
**Briefing:** docs/briefings/2027-01-02-igs-drawing-music.html, also https://claude.ai/artifact/7baiVwqdzoGn1qsircy4Wx

## 2027-01-01 (night) - the Atari work for 3.6
**Status:** ⚠️ built and tested on Linux, on branch `theme-course`, not released; Rick tests it first
**What changed:**
- TEXTMODE has two more kinds: VT-52 (Atari ST, three screens) and ATASCII (8-bit Atari, one of 128 colors). They open and save as `.vt52` / `.ata`, with NEW IMAGE presets, MODEM PREVIEW and INSPECTOR
- CONVERT TO makes VT-52 and ATASCII from a picture; the FONT list shows the PETSCII and ATASCII fonts beside QB64's
- The Atari ST's own fonts in six sizes (ASSETS/FONTS/ATARI): VT-52 and IGS use them; credits for Josh Renaud, Larry Mears, Steve Turnbull
- Fixed: `.psf` fonts of version 2 showed the wrong characters
- IGS layers: Atari ST Instant Graphics opens, plays with its sound, exports
- Blinking text in ANSI and the other kinds; SIXEL has FIT TO
- Fixed: ENTER in a number box of the TEXTMODE panel moved the text cursor
- UX library: `on-change=` reads the new value (26d6045)

**How to see it:** `./DRAW.run --textmode vt52` or `--textmode atascii`; SAMPLES/IGS/HELLO.IG
**Verified:** textmode-atari, igs-layer, textmode-blink and their neighbors, unit tests, 21 library tests, and a look at the windows on a hidden screen. No full run; Windows and macOS: see the build run 53244172600, not played by hand
**Decisions for you:**
1. Release 3.6 after your test? (my pick: yes)
2. Icons: two system pictures, one layer mark, 15 buttons in `DEV/new-image-icons/TO-DRAW.md` (placeholders work until then)

**Next:** Rick tests, then the release; after it a mockup for drawing and composing IGS

## 2027-01-01 - DRAW 3.5.1: Mac trackpad, sixel preview
**Status:** ✅ released (v3.5.1; the v3.5.0 page has the same files). Linux: 467 of 467 related tests pass. Rick tried it on the Mac: fine
**What changed:**
- Mac: two fingers scroll LAYERS, double-tap fits the view and goes back, a tick when a drag snaps
- Small laptop screens: docked panels find room
- SIXEL in the EXPORT window, with the picture as a terminal shows it
**How to see it:** https://github.com/grymmjack/DRAW/releases/tag/v3.5.1
**Verified:** the tests above, builds of Windows, macOS and Linux, Rick's hands on the Mac. Windows: built, not played by hand
**Decisions for you:** none for the release. Issue #172 waits for michael-lazar's answer
**Next:** sixel FIT TO (branch `theme-course`), then blinking text and IGS after Rick's answers

## 2027-01-01 - sliders: ticks, true defaults, colors for every piece
**Status:** ✅ full test run on Linux: 1150 of 1151 passed; what it found is fixed and those tests pass. Windows / macOS / Linux builds pass; Windows and macOS are built, not played by hand
**What changed:**
- A large tick in the track marks a slider's default, where a middle-click goes; small ones mark its steps; the part up to the knob is filled, from the default when values go below 0; the knob has a line while it stands on the default
- A middle-click gives the value of a new DRAW everywhere, not the lowest or the current one
- STYLE MAP > CONTROLS > SLIDERS: a color for knob, track, outline, fill, ticks and default tick, and how much of each shows (0 = gone), for a part, its group or EVERYTHING
- All twelve themes have slider colors of their own
- STYLE MAP: a click right on a slider's knob picks it, its row comes into view, LOOKS can be read after a light theme is picked, the SAMPLE's pictures follow PICTURES at EVERYTHING too; WORKBENCH's labels are white again
- Ten films, chapter 12 "Style DRAW", and 5.01 and 20 again with the new look
- Found by the full run: STYLE MAP had no picture in CUSTOMIZE TOOLBARS; in menus and lists a mouse moved by one pixel took the lit row away from the keys (now it takes more than two)
- Code: UX library `ux_slider.cpp` (submodule pushed), `CFG/THEME-COLORS`, theme keys `PANEL_SLIDER_BAR/_TICK/_DEFAULT_TICK`

**How to see it:** `make run`, EDIT > STYLE MAP..., CONTROLS, down to SLIDERS; or any effect window
**Verified:** full suite on e38f41fd (1151 tests, 20,372 checks, 2 workers, 4 h 35 min); `tbed-list-pictures` again after its fix; the two fixes after it with five tests (menus, lists, color cycling), not with the whole suite again; 3-OS build 53153927796 on fd4746fc (everything in it); all twelve films looked at on contact sheets, without sound
**Decisions for you:**
1. Merge into main and release as v3.5.0? (my pick: yes) Draft notes: `PLANS/RELEASE-3.5.0-NOTES.md`
2. The ten films: nothing is uploaded. Look at the preview (`cd ~/git/yta-cli/projects/draw && ../../yta project preview`, playlist 12), then say yes in the yta-cli chat. My pick: unlisted, with or right after v3.5, because they show the STYLE MAP
3. 5.01 and 20 were filmed again; YouTube still has the old ones. Replace them? A new upload gets a new address (my pick: leave them until other films change too)

- The placeholder picture for STYLE MAP is mine, yours to draw over: `ASSETS/THEMES/DEFAULT/IMAGES/COMMANDS/style-map.png` and `TOOLBOX/style-map.png`

**Next:** v3.5 together: merge, `APP_VERSION$` 3.5.0, CHANGELOG "Unreleased" -> 3.5.0, release notes, tag
**Briefing:** docs/briefings/2027-01-01-slider-ticks.html (https://claude.ai/artifact/A3z3LnsEvw8zeuszPSaJt8)

## 2027-01-01 — DRAW 3.5.0
**Status:** ✅ Released for Linux, macOS and Windows
**What changed:** see the release page, https://github.com/grymmjack/DRAW/releases/tag/v3.5.0 (made from `PLANS/RELEASE-3.5.0-NOTES.md`, pictures in `docs/releases/3.5.0/`). README, manual, PDF, wiki, shortcuts card and cheatsheet are up to date. The ten films about styling DRAW are on YouTube. QB64_GJ_LIB's `vector-layers` is merged into its main.
**Verified:** full suite 1150 of 1151, none new; the builds of all three systems; the Linux download says 3.5.0. The Windows and macOS downloads were not started by hand.
**Decisions for you:** none; the announcements are posted (Reddit, QB64PE forum, 2027-01-01).
**Next:** film chapter 13, Make your own theme, then 14, UX for your own programs (`PLANS/TUTORIAL/OUTLINE.md`).

## 2026-12-31 (evening) - the STYLE MAP
**Status:** ✅ full test run on Linux, Windows / macOS / Linux builds pass; Windows and macOS are built, not played by hand
**What changed:**
- EDIT > STYLE MAP... (also SETTINGS > APPEARANCE): DRAW as a large picture, a click picks a part; colors for THIS PART, its group (ALL TOOLS, BARS, PANELS, MENUS, WINDOWS) or EVERYTHING
- CONTROLS: OK, CANCEL, DELETE, RESET buttons, pressed buttons, sliders, checks, lists, headings ... each with its own color; SAMPLE shows menus and windows that are not open
- PICTURES: HUE, SATURATION, BRIGHTNESS, CONTRAST and TINTED of their own; EVERYTHING's color sliders leave them alone
- LOOKS: a part or group as in another theme, MY LOOKS, COPY / PASTE LOOK; a pipette on every color; UNDO, HOLD: BEFORE, RESET THIS / ALL
- SETTINGS > COLORS is gone; colors set there before are kept
- Code: `CFG/THEME-COLORS`, `GUI/STYLE-MAP`, `native/look_swap.h`, UX library (`UX_host_look`, submodule pushed)

**How to see it:** `make run`, EDIT > STYLE MAP..., click a part
**Verified:** the full suite on e6e7438b (2026-12-31 / 2027-01-01, gyromite): 1146 of 1150 pass. The four others: two bugs, fixed (a click on a menu over the status bar also opened the bar's own list; CUSTOMIZE TOOLBARS lay 5 px over a docked Browser) and two tests older than the new stock toolbars. After the fixes the 91 tests of the changed code pass. The map, its pages, a question window and PAPER looked at in 3840x2160. Not checked: the tests on Windows and macOS
**Decided by Rick (2026-12-31):** full run + builds, then main; all ten themes stay; films 5.01 and 20 again after the merge
**Next:** film 5.01 and 20 with the new look
**Briefing:** docs/briefings/2026-12-31-style-map.html

## 2026-12-31 - your own colors, ten themes, the last surfaces in one look
**Status:** ✅ works on Linux; ⚠️ no full test run and no Windows / Mac build of this branch yet
**What changed:**
- SETTINGS > COLORS: eight main colors, single parts, ALL AT ONCE (hue, brightness, contrast, invert), seen live; BUTTON ICONS as drawn or tinted
- MY COLORS: 16 places of your own in the color window, COLOR MIXER and ADVANCED COLOR PICKER
- Ten themes: HIGH-CONTRAST, PAPER, GRAY-95, PLUM, CANDY, SYNTHWAVE, WORKBENCH, C64, DOS-BLUE, GREEN-SCREEN; SETTINGS lists themes A to Z
- Menu bar, status bar (its parts can be clicked), tooltips, help card, pattern bar, ABOUT (COPY VERSION) and the ADVANCED COLOR PICKER in the UX look; the four circles on the wheel stay
- Branch `theme-colors`, pushed, not in main

**How to see it:** SETTINGS > COLORS: pick a theme and change it; `make run ARGS="--option THEME=WORKBENCH"` for one run
**Verified:** the tests of these parts, run a few at a time; all 22 workspaces looked at in 3840x2160, four compared with the build of 2026-12-30. Not checked: the whole suite, Windows, macOS
**Decisions for you:**
1. Which of the ten themes stay? (my pick: all)
2. Merge into main? (my pick: after the three builds and one full test run)
3. Font choices for DRAW's own text: mockup first, when you want it
4. The films show the old status bar and tooltips (my pick: film 5.01 and 20 again, leave the rest)

**Next:** your OK for the full test run, then a pull request
**Briefing:** docs/briefings/2026-12-31-theme-colors.html

## 2026-12-29 (day) - canvas recording as video, tutorial videos
**Status:** ✅ the recording work is tested on Linux; ⚠️ the first tutorial video waits for Rick's eyes
**What changed:**
- `keep-and-keys` is in main (PR #203, 54736e42): SHOW LIVE's keys go when the recording stops
- Branch `canvas-rec-video` (pushed, not in main): CANVAS RECORDING has trim markers and EXPORT VIDEO; `--export-recording x.mp4 --recording-range A-B`; `--export-walkthrough x.mp4`
- `DEV/tutorial/film.py` films an episode by itself in a clean DRAW on a hidden screen; `episodes/04.py` is the pilot

**How to see it:** View > CANVAS RECORDING; `uv run -q --with python-xlib python DEV/tutorial/film.py DEV/tutorial/episodes/04.py OUT_DIR`
**Decisions for you:**
1. Is the pilot's pace, look and wording right?
2. Music under the videos: which track of yours? (none now)
3. Which folder for the MP4s?

**Next:** change the pilot as Rick says, then bring the 55-episode outline up to date with the manual

## 2026-12-29 (night) — AA in the last places, .walk files, exports without a window
**Status:** ✅ works on Linux, the Mac and Windows
**What changed:**
- AA on: brushes and patterns turned or scaled in F8, live effects, shader layers, vector patterns, and TERRAIN / STONE WALL / DIAMOND PLATE are smooth. PALETTE ONLY counts; older pictures look as they did
- A `.walk` opens in the player from File > Open, the browser, a drop or the command line
- `--export` and the other writing runs open no window and need no display (shaders still show it for a moment)
- Fixed: `--effect` / `--shader` after `--vector-svg`, `--rip` or `--model` did nothing to that layer
- Fixed: FILL AND STROKE's DRAWER and BRUSH buttons cut off in a narrow panel
- Branch `night-fixes` (from main), merged into main 2026-12-29 (PR #202, 0767b45f)

**How to see it:** `./DRAW-night.run`, AA button on, F8 on a brush fill; or add a live effect to a layer
**Verified:** every test file touched tonight and its neighbors pass here (about 40 files); release builds green on Windows, macOS and Linux (ccbbf1d1); all 52 shaders and 27 code effects looked at with AA on and off. NOT checked: `--export` by hand on the Mac and Windows desktop (their test runs do it, nobody watched for a window)
**The other machines:** Mac, 22 tests: 455 checks pass, 2 failed because the test compiled several effects at once and QB64-PE mixed them up (#848); fixed in the test, run again: 142 checks, all pass. DAW, 22 tests: 435 checks pass; walkthrough-video failed because its frames were done before the test pressed STOP: fixed in the test, run again with 3 others: 127 checks, all pass. DAW, your list from yesterday: aa-own-layers, pen-presets, code-layer-samples-folders and vector-fade-sides pass now; teletext-font, walkthrough-video and vector-origin were faults in the tests, fixed. titan's full run (1,086 tests, ebcc625a, the code before the walkthrough work): 18,819 checks pass, 1 failed (popup-registry, one Esc lost under load; passes here).
**Decisions for you:**
1. ~~Merge `night-fixes` into main?~~ Done, PR #202

**Next:** the merge; then PLANS/NOTES.md
**Briefing:** docs/briefings/2026-12-29-aa-everywhere.html

## 2026-12-27 — every machine in EXPORT has a format
**Status:** ✅ works; titan's full run is read, no bug in DRAW among its failures
**What changed:**
- SYSTEMS tab: no gray tiles, 62 more formats (83 in all); they open again too
- ROMs, cartridges, tapes and disks that show the picture; tiles + map + palette; assembler text
- Files beside a picture (.pal, .map) are read back and never written over unasked
- Dither works on gray-only and one-tint screens
- `native/retro_sys.h`, `retro_tiles.h`, `retro_micros.h`, `TOOLS/RETRO-FMT`, `GUI/EXPORT-DIALOG`; manual ch. 27

**How to see it:** `./DRAW-systems.run`, open a picture, Alt+Shift+E, SYSTEMS
**Verified:** 18 machines in emulators; 2,191 unit checks; export-dialog, retro-systems, retro-formats, export-resize-fit. NOT confirmed by any other program: the list in PLANS/EXPORT-DIALOG.md
titan's full run (Mon morning): 1,071 of 1,082 passed; the 11 others were 9 out-of-date tests (fixed, c642ec2c) and 2 flaky ones. All pass on this machine.
**Decisions for you:** none; `suite-fixes` is merged into main (PR #199), which also fixes the Windows build

**Next:** read DAW's repeat of its 11 failing tests (`DEV/farm-check.sh stats daw`, `./DEV/qa-stats.sh new`)
**Briefing:** docs/briefings/2026-12-27-systems.html

## Stashes dropped 2026-12-29 (Rick said go)
Bring one back while git still has it: `git stash store -m back <id>`

- 9e6b4113ee0cd167dafc23a016560af43e7b25b2 stash@{0} On fx-blurs-soft-selections: backup 2026-11-18 day run (final): B1-B4, P1-P4, M7, Z1, A1, U1 + tests (incl. untracked)
- 3e200d3c451240a8ad81f19c46afe92740991310 stash@{1} backup 2026-11-18 midday: fx-blurs-soft-selections WIP (B1-B3, P1-P4, A1 airbrush, incl. untracked)
- 89cbc8c9316ae1ec15f3ddf44f90155e49f8c05c stash@{2} On fx-blurs-soft-selections: backup 2026-11-18 05:12 WIP incl. untracked (after QA fixes: MyPaint selection, tests)
- 05e9f8606d71087219a291b9118b570d794f58ef stash@{3} On fx-blurs-soft-selections: backup 2026-11-18 01:25 WIP incl. untracked (soft selections, Selection Bar, MyPaint)
- 84bbe0384fbf51711ee33ee9eed9b668b25d393a stash@{4} WIP on main: 4a339b54 feat(transform): honor snap-to-grid in Edit > Transform
- f389a7193269ae4f9dd9b6dfe237af28fbae68e7 stash@{5} On main: wip-artifact-memory-48bbf52c
- b8662e883ac4433a32ed0dea246a64beb78c0b58 stash@{6} WIP on tdf-support: e6ede54 fix(scale): never hand _NEWIMAGE a zero-sized GUI surface
- 207e2455eb03ea9039f62c2778bc6cfa6842492f stash@{7} WIP on main: eeb96a9 Adding .mcp.json to gitignore
- 9f64bdc96fcc00952f0e8802adb171d6257264e4 stash@{8} WIP on main: 6d1882a Merge pull request #63 from grymmjack/selection-move-keys
- 7d0c75be473d7f5e5aa63185ec9f91cd95ddc5bb stash@{9} WIP on main: d7853db feat: update DRAW feature mindmap with new diagrams
- 5553325b38831ee1edb1663dff1707a18f370b83 stash@{10} WIP on layer-groups: 9615670 Add QA tests for Layer Groups functionality
- 8b9407c21f47cade596c6f202ad5e492870ff125 stash@{11} WIP on main: 6ac4495 Merge pull request #57 from grymmjack/dset-wheel-scans
- 4674a3be31fe806fbbdb37f9772392dd55a9bd16 stash@{12} WIP on main: 7b6802c feat: add dot tool functionality and enhance toolbar interaction logic
- 44513ee8a3c165b1c28df91b377d5ec5ff4adc63 stash@{13} WIP on undo-refactor: b818f2a refactor: move display scale change check to shutdown process
