# Walkthrough recording (being built, branch `walkthrough`)

Record the whole DRAW window with the pointer, clicks, keys and pen shown on top, add speech
bubbles, and save a small video to share. For tutorials (see `PLANS/TUTORIAL/`). Asked for by Rick
2026-12-28, "for the later bin"; mockup and Rick's answers come before any code.

## Rick's words

> modify canvas recording to include the entire program window and mouse movements so that the process
> and tooling changes and hot keys are displayed (hotkey display can be simply skinned/themed and
> positioned in a corner or put somehwere) and mouse buttons and movements. so that the entire process
> can be captured. also gif export is fine but it's kinda crapppy quality. definitely need ffmpeg like
> export with mp4 or such, something small and easy to share online... for tools that support pressure
> and gestures and things would want those too. so like an input dashboard with overlays that were small
> and semi-transparent of keyboard, mouse, pen/tablet. make sense? if it was not too difficult adding an
> insert pause / comment tool also would be nice. like speech bubbles, that can type themselves out in a
> format/font that we configure and point to things on canvas, then be hidden/erased - so basically a
> paint-walkthrough or how-to could be made just using the program itself. that would be AMAZINGLY helpful
> for me to make the tutorial videos i've been wanting to make too. we can plan this out and make it more
> robust but please capture.

## What he asks for

- [ ] The entire program window: panels, menus, dialogs, tool changes
- [ ] Mouse: movements and buttons
- [ ] Hotkeys shown: themed, in a corner or wherever it is put
- [ ] Pen / tablet: pressure and gestures, for the tools that use them
- [ ] Those together = an input dashboard: small, semi-transparent overlays for keyboard, mouse, pen
- [ ] A video such as MP4: small, easy to share online, better than the GIF
- [ ] Insert a pause / a comment: speech bubbles that type themselves out, in a format and font that is
      set, point at things on the canvas, then are hidden / erased
- [ ] A walkthrough made with nothing but DRAW

## What is there today

- `TOOLS/CANVAS-REC` keeps the flattened picture, one frame per undo step, inside the `.draw`. No panels,
  pointer, keys or time between steps. Viewer; exports APNG, GIF, PNG sequence.
- Annotate (`GUI/ANNOTATE`) has a callout tool; workspaces and screen capture are in `GUI/CAPTURE`.
- Key names and pen pressure are already known to DRAW (`INPUT/INPUT`, `INPUT/PEN`).

## Ideas to weigh (Claude's, nothing decided)

- A mode beside the canvas recording, not in place of it: that one is small and always on; this one is
  started on purpose, runs in real time and is far bigger.
- Keep the input as events with their times, apart from the picture: overlays, bubbles and pauses can then
  be moved, restyled or switched off after recording, without recording again.
- Overlays drawn into the video only, or on the screen too (for OBS or a live stream).

## To settle first

1. How the video is made. DRAW has no runtime dependencies: use an `ffmpeg` the user has, offer to fetch
   one, or build in a small encoder? Size, licences (H.264 / x264 above all) and all three systems.
2. Sound: a spoken voice, DRAW's own sounds, or silent?
3. Bubbles placed while recording, afterwards on a time line, or both?
4. Typed text: names, paths and dialogs show up in the video. A way to hide them?
5. Speed: what reading back the whole window each frame costs at 4K while painting. Measure this first.
6. Cutting: trim, speed up dull parts, skip idle time?

## Plan, 2026-12-28

Mockup with the questions: https://claude.ai/artifact/U9fJw4ZAbB5EeKQc8wGuFj (Rick's own page).

Measured [Linux], a small GL test program and ffmpeg, not DRAW itself; middle of 85 frames:

| Per frame | 1920 x 1080 | 3840 x 2160 |
|---|---|---|
| Read the window back, straight (780M / RX 6600M) | 0.8 / 1.4 ms | 5.6 / 7.6 ms |
| Read it back through three pixel buffers | 0.5 / 0.5 ms | 4.8 / 4.6 ms |
| x264 `veryfast`, crf 20, 4 threads (a test pattern) | 8 ms | 27 ms |
| x264 `ultrafast` | 3 ms | 9 ms |

So 30 frames a second fit at 4K when encoding is not on the main loop. Not measured: the same in DRAW, Windows /
macOS, and the size of the kept recording on disk. Those come first in step 1.

Decided (Rick, 2026-12-28: every pick below taken; 30 frames a second, 3 s count down, MP4 1080p GOOD to start with; the walkthrough comes before the text features):

- Video: the user's `ffmpeg`; without one, Windows' and macOS' own H.264 encoder; nothing shipped (x264 is GPL).
- Sound: a sound file laid under it first, microphone later.
- Bubbles while recording and afterwards; a switch per bubble whether the picture holds while it types.
- Privacy: the picture holds while a file window is open; only shortcuts are shown, never typed text.
- Overlays drawn into the video; on the screen too with a switch (OBS), off at first.
- Waits over 2 seconds become 1, unless a bubble shows.
- View > WALKTHROUGH, beside CANVAS RECORDING, which stays as it is.
- The recording is a file of its own: window parts that changed + timed input. The pointer is the system's own
  cursor, so it is not in the picture and is drawn from the input.

Step 1 is built (`TOOLS/WALK`, `native/walk_rec.h`; test `walkthrough-record.sh`). DRAW has its finished window in
ordinary memory (screen 0), so nothing is read back from the graphics card. In DRAW, window 1916 x 1032 [Linux]:
1.5 ms a picture, the longest 6.6 ms; 12 seconds of work = 22 pictures, 40 KB. A 3840 x 2160 window in the unit
test: 3.7 ms. BUBBLE on the status bar comes with step 4, SHOW LIVE with step 2.

Steps: 1 recorder, 2 playback with overlays, 3 save video, 4 bubbles + pauses, 5 time line (trim, cut, speed),
6 sound.

Steps 2-6 are built: 2 `GUI/WALK-WINDOW` + `TOOLS/WALK-SHOW`, 3 `TOOLS/WALK-VIDEO` + `native/video_out.h` (ffmpeg) and
`native/video_os.h` (Media Foundation, AVAssetWriter), 4 and 5 `TOOLS/WALK-EDIT` + the time line, 6 a sound file. Tests
`walkthrough-play.sh`, `-video.sh`, `-video-none.sh`, `-edit.sh`, `-video-sound.sh`, `QA/unit/walk-edit-unit.bas`,
`DEV/video/unit.cpp`. Later: the microphone.

The time line zooms and snaps (`WLW_zoom` / `WLW_snap&` / `WLW_nudge`, cfg `WALK_SNAP`, `walkthrough-timeline.sh`). The video's
size SHARP = 2 x 2 px a DRAW dot (`WLV_shrink`, `wlk_shrink`): 1080P of a 4K window is no whole number of px a dot, so small letters
get soft there. Next: fonts, colors, lines and smooth edges of the bubbles and boxes (mockup first).

## The smaller ones on the same page (all built)

- **Big letters for PETSCII** (`TOOLS/TM-BIG`): any 8 x 8 font as quarter blocks, 4 x 4 cells a letter (PETSCII has all sixteen
  quarter patterns, with reverse); own sets drawn on a PETSCII page second. One color, or a top and a bottom half.
- **Text in vector layers** (`TOOLS/VECTOR-WORDS`): a text object that keeps its words, font and outlines (outlines used where the
  font is missing); TEXT TO OUTLINES stays. First round: text, font, size, style.
- **Teletext letters**: (Rick: yes, both) teletext lettering as a font for text layers, and the
  big letters above in 2 x 3 blocks on teletext pages.
- **The rest of anti-aliasing**: `AA-EVERYWHERE.md` is finished; nothing known is left.
- **Teletext letters**: the fonts Teletext / Teletext Double (`DEV/teletext/font.py`); big letters on pages as sixels.

## Looks (Rick's seven answers, 2026-12-28; mockup: https://claude.ai/artifact/CFmW7EpKLHhQCWCueW1ceo)

`TOOLS/WALK-LOOK` (`WLL_`): a look is one line of text, twelve parts (`WALK-LOOK.BI`). A new bubble = the last one that was changed
(`CFG.WALK_BUBBLE_LOOK$`); the keys' boxes, ring and pen bar `CFG.WALK_KEYS_LOOK$`; own styles in `<data>/WALKTHROUGH-STYLES/*.look`.
Drawn by `native/walk_box.h` (distances to a shape: smooth = how much of the pixel it covers, sharp = dots on the box's own grid).
Later: bold / colored words inside a bubble.

## Zooms (Rick's seven answers, 2026-12-28; mockup: https://claude.ai/artifact/4Q9uSitFtnzU2n7djGs6Vw)

One row ZOOM; by themselves for new recordings, a button for old ones; from strokes and three clicks or more in one place; at a bubble
out only when its box or its point is not in view; bubbles and keys keep their size on top; the view stands still round the whole
drawing; a ZOOM tab beside OPTIONS and LOOK. ON, 2.5 x, glide 0.8 s, stays 1 s, together 4 s, OUT IF NEEDED.
`TOOLS/WALK-ZOOM` (`WLZ_`), `CFG.WALK_ZOOM$`. A bubble that stays while it is near stands beside the same thing, wherever that is in the view.
The same day: the pointer is DRAW's own cursor (J and I lines, `WALK.BI`), and SAVE VIDEO beeps when it is done.
A `.walk` opens in the player from any way to open a file (2026-12-29): `WALK_took%`, QA `walkthrough-file.sh`.
