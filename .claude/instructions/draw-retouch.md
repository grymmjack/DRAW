# Retouch tools (`TOOLS/RETOUCH` `RTCH_`, `TOOL_RETOUCH` 23, actions 4020-4039; manual Ch. 2)

Eight tools, one tool id: `RTCH.tool` 0-7 = CLONE, HEAL, DODGE, BURN, SHARPEN, BLUR, PIXELATE, SCRAMBLE. The toolbox
buttons are commands (`TB_CMD_BASE + 4020`...) with pictures in `IMAGES/TOOLBOX`.

- **Native** `native/retouch.h` (`rtc_`): the mask, dabs against the stroke's own copy so ONCE A STROKE never adds up,
  HEAL's spot finder + fill, palette-only. Unit `DEV/retouch/unit.cpp`.
- `RTCH_mouse` is the whole pointer. `RTCH_peek` runs the same dab on a copy for the preview.
- **Tool Options**: ids are `SBC_RT0` + the place of a two-letter key in `RTCH_BAR_KEYS`. A new control = a key there +
  a CASE in `RTCH_bar_*`.
- **CLONE**: the source flipped / turned / scaled = `rtc_clone_*` (`RTCH_source_do`, 4032-4037); RELATIVE / ABSOLUTE /
  STAMP (`RTCH_stamps%`). The custom brush's keys work on it through `RTCH_clone_key%` (keys only, the menus still do
  the layer). QA `retouch-clone-source.sh`.
- **HEAL** MODE OUTLINE (`CFG.RETOUCH_OUTLINE%`, `RTCH_outline%`, `RTCH_loop_*`): a line round the thing, no brush. The
  points are in the native part, `RTCH_LOOP` = where each piece began; `RTCH.doing` 3. QA `retouch-heal-outline.sh`.
- Ctrl+wheel = the size of the tool in hand (`WHEEL_sizes%`: **a new tool with a size goes there**).

Dump `RTCH`. QA `retouch-tools.sh`.
