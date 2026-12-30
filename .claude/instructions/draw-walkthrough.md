# Walkthrough recording (`TOOLS/WALK` `WALK_`, View > WALKTHROUGH, actions 4040-4045; manual Ch. 17)

Plan: `PLANS/WALKTHROUGH-RECORDING.md`. **Tutorial videos film themselves: `DEV/tutorial/film.py`** (README there; an
episode = a Python file, `cards.py` its first and last screen).

## Recording

- `native/walk_rec.h` (`wlk_`): `.walk` files, changed 64 x 64 tiles + timed input. Unit `DEV/walk/unit.cpp`.
- **A finished window is shown with `WALK_flip`, never `_DISPLAY`**: it hands screen 0 to the recorder first (not
  GUI/CAPTURE: the desktop's picture is private).
- **A window's backdrop is `WALK_screen&`, never `_COPYIMAGE(0)`**: that would keep DRAW's REC / PAUSE / STOP strip and
  record it. The strip itself is covered / uncovered, so it is never recorded.
- What is private: nothing is recorded while `FLW.isOpen`, and no typed letters (`WALK_typing%`: **a new place that
  takes text goes there**).
- The wheel is noted where it is READ (`WALK_wheel`: **a new place that drains it calls it**).
- The pointer is DRAW's own cursor: `WALK_cursor` notes it (J lines, each picture once as an I line),
  `WALKO_cursor_put` draws it. A new cursor needs an id in `GUI/CURSOR.BI` only.
- A `.walk` opened as a file (command line, drop, File > Open, LOAD IMAGE, browser) goes to the player: `WALK_took%(f)`
  before the caller asks about unsaved changes (**a new way to open a file calls it**). QA `walkthrough-file.sh`.

## The player (`GUI/WALK-WINDOW` `WLW_`, 4044)

- `TOOLS/WALK-SHOW` (`WALKO_`: input lines -> a state -> boxes, rings, pointer, the spot round it `CFG.WALK_HALO$`)
  draws on top. The same on DRAW's own window with `CFG.WALK_LIVE%` (4045).
- **Editing** = `TOOLS/WALK-EDIT` (`WLE_` items: bubbles, pauses, cuts, faster parts, the marked part; kept as text in
  the file's X block). `WLV_plan` = which moment shows when: player and video both show PLAY time; `WLV_at&` / `WLV_of&`
  turn it into the recording's and back. Unit `QA/unit/walk-edit-unit.bas`, QA `walkthrough-edit.sh`.
- Time line `WLW_lanes` / `WLW_mouse`; its zoom / snap / arrows `WLW_zoom` / `WLW_snap&` / `WLW_nudge` (`WALK_SNAP`). QA
  `walkthrough-timeline.sh`.
- **The keys' boxes never cover a bubble's words**: `WLE_paint` lists the bubbles it drew (`WALKO_TAKEN`), `WALKO_aside`
  puts the boxes beside, above or below them. So paint the bubbles first. Test `walkthrough-edit.sh`.
- **Looks** of bubbles and the keys' boxes = `TOOLS/WALK-LOOK` (`WLL_`): a look = one line of text with twelve parts, then up to
  seven for the marks (`WLL_BASE`, `WLL_PARTS`), left out where they are as `WLL_auto$` makes them;
  call `WLL_use look, ph` before anything is measured or drawn. `CFG.WALK_KEYS_LOOK$` / `WALK_BUBBLE_LOOK$`, own styles
  `<data>/WALKTHROUGH-STYLES/*.look`, on `native/walk_box.h` (`wbx_`, unit `DEV/walk/box-unit.cpp`); the LOOK tab
  `WLW_look_*`. QA `walkthrough-look.sh`.
- **Formatting in the words** (`` `Ctrl+N` ``, `**bold**` ...) = `TOOLS/WALK-MARKS` (`WLM_parse`: plain letters and two
  bytes for each: marks, color). `WLL_find%` = how letters with such marks look (font, colors, what is behind them),
  `WLL_wrap` / `WLL_lines_room` / `WLL_letters` lay them out in px of the picture. **Count letters with `WLM_plain$`, never
  `LEN(txt)`.** Letters of a normal font go on below `_FONTHEIGHT`: `WLL_FACE_OBJ.hh` (`_UFONTHEIGHT`). `DEV/tutorial/film.py`
  has its own `plain()` to place a bubble. The LOOK tab's PART: `WLW_mark_*`.
  QA `walkthrough-marks.sh`.
- **Zooms** = `TOOLS/WALK-ZOOM` (`WLZ_`: items of the kind `WLE_ZOOM`). `WLZ_auto` makes them from the strokes anew with
  every change, by `WLW_replan`; own = by hand, `WLE_OFF` = none here. `WLZ_look v` = what is seen, then `WLZ_x&` /
  `WLZ_px&`: **what is drawn on the picture goes through these**, its size stays. `CFG.WALK_ZOOM$`, the ZOOM tab
  `WLW_zoom_*`, a part of the picture `wlk_view`. QA `walkthrough-zoom.sh`.

## SAVE VIDEO (`TOOLS/WALK-VIDEO` `WLV_` + the window `WLW_video`)

- The plan which moment each picture shows, a batch a pass, ffmpeg's command line. `WLV_try%` = how large and how long,
  from short bits.
- `WLW_video_show`: while it works the window is drawn twice a second, or five times with the picture in it
  (`CFG.WALK_VIDEO_SHOW%`): drawing DRAW's window costs more than the video.
- Encoders: `native/video_out.h` (ffmpeg, a pipe and a thread) and `native/video_os.h` (Media Foundation /
  AVAssetWriter). DRAW ships no encoder. Unit `DEV/video/unit.cpp` (`-` = only the system's).
- A sound under it: `WLV_sound&` reads it; `vdo_wav` cuts, fades and writes the .wav both encoders take.
- Fades (`CFG.WALK_VIDEO_FADE%`) = `WLV_dark%` in WALK-EDIT.

Dump `WALK`, reader `QA/fixtures/walk-look.py`. QA `walkthrough-record.sh`, `walkthrough-play.sh`,
`walkthrough-video.sh`.
