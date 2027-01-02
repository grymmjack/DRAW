# DRAW: rendering and layers

---

## Rendering Pipeline (`OUTPUT/SCREEN.BM` → `SCREEN_render`)

Composited back-to-front onto `SCRN.CANVAS&`, then GPU-scaled to window via `_PUTIMAGE`:

1. Transparency checkerboard
2. Layer compositing (by zIndex, bottom-to-top)
   - Normal blend: direct `_PUTIMAGE` (fast path)
   - Normal blend INTO the composite buffer (Preview open, a blend mode, a group): straight alpha via `MOVE_image_over` / `MOVE_image_over_rect` (TOOLS/MOVE.BM -> native `gj_sel_over` / `gj_over_rect` in `native/selmask.h`), never a blended `_PUTIMAGE` - QB64's `_BLEND` greys a half-transparent pixel landing on an empty one, so a soft (AA / MyPaint / feathered) stroke looked darker with the composite on than off (2026-11-18). Merges (`LAYERS_merge_down` / `_merge_visible` / `_merge_group`) and `LAYERS_flatten&` composite the same way. Test: `QA/tests/soft-composite.sh`
   - Non-Normal blend: per-pixel composite via `COMPOSITE_BUFFER&` using `_MEM` access
   - **Group compositing**: Groups use isolated compositing via `GROUP_COMP_STACK` (up to `MAX_GROUP_NESTING = 8` levels). Non-pass-through groups composite children into a temporary buffer, then blend the result with group opacity/blend mode. Pass-through groups skip isolation — children blend directly into the main composite — **unless their opacity is below 255**: `LAYERS_group_isolated%(g)` (normal group, or pass-through with opacity < 255) is the one test, used by `BLEND_needs_composite%`, `RENDER_layers` and `LAYERS_flatten` (2026-11-09, field kit R-5: new groups are pass-through and their opacity did nothing). A pass-through group nested in a faded one still composites flat (only the direct parent is looked up). `BLEND_HAS_ISOLATED_GROUPS%` is a cached flag to skip group stack allocation when unnecessary. `BLEND_invalidate_visibility` drops the below-cache for any **group** (its header sits above its children, so "above the current layer" did not mean the cache was still good - the lightbox kept showing a hidden group).
   - Partial composite cache: layers below current layer cached in `COMPOSITE_BELOW_CACHE&`
   - Opacity adjustment: cached per-layer in `opacityCacheImg&` (invalidated by `contentDirty%`)
3. Reference image (`REFIMG_render`), then the **CRT effect** (`CRT_render`, when `CFG.CRT_ENABLED%`): on the art only, so grids, symmetry, borders, previews and GUI are not darkened by scanlines / mask / vignette. Its window: `DIALOG_CRT_open` (`GUI/CANVAS-WINDOW`, action 951)
4. Grids (`RENDER_grids`: before the layers when `CFG.GRID_ON_TOP%` is off, here when on). Every straight grid is drawn by `GRID_lines` at screen pixels, 1 px thick: never stretch a picture of lines, it gives uneven ones
5. Symmetry guides, canvas border
6. Overlays of one tool or layer kind, each behind its own test: image import, crop, transform, fill adjust, vector / shader / 3D / teletext / RIP handles, retouch, warp, slice, guides + rulers. **A new layer kind's handles go in this list**
7. **Tool previews** (`RENDER_tool_previews`)
8. GUI layer (`SCRN.GUI&`: docked and floating dock panels, menu bar, bars, color strip)
9. Crosshair, scrollbars
10. **Scene cache save** -> `SCENE_CACHE&`
11. `SkipToPointer:`, where a cursor-only frame starts
12. **Selection outline** (`ANTS_tick`, `RENDER_selection_overlay`), then `SMART_GUIDES_render` (move tool)
13. `POINTER_update` + `POINTER_render`: brush / spray rings, custom brush. The arrow itself is the OS cursor (`_MOUSECURSOR`)
14. GUI layer again + scrollbars, `REFIMG_render_status`, `PICKER_LOUPE_render`
15. `POPUP_render_top`: every open popup of the registry, in z order. Never list a popup here by hand (`draw-zorder.md`, "The popup registry"); then `TOOLTIP_render`
16. `SCREEN_present_canvas`: `SCRN.CANVAS&` scaled to the window (screen 0)
17. `SCREEN_render_windows`: the native windows (Preview, Mixer, Browser ...) on screen 0 in `GUI/WINZ` order; a floating dock panel above one is copied again (`WZ_reblit_panel`)
18. Over the windows: `PREVIEW_render_loupe`, `PREVIEW_render_tooltip`, `TOOLTIP_reblit_to_screen0`, `POPUP_reblit_to_screen0`
19. `WALK_flip` (it hands screen 0 to the walkthrough recorder, then `_DISPLAY`). **Never call `_DISPLAY` for a finished window**

The cheaper paths (status bar only, dirty rectangle) end with the same steps 17-19: **an overlay on screen 0 must be added to all three.**

### Scene Cache (`SCENE_CACHE&`, `SCENE_DIRTY%`)

When only the cursor moved, `SCENE_DIRTY%` stays FALSE: the renderer copies the cached scene and jumps to `SkipToPointer:`, without layers, grids and tool previews.

**What sets `SCENE_DIRTY%`**: Key press, mouse button held, GUI redraw, panning, scroll wheel, active tool states, menubar open.

**What sets `FRAME_IDLE% = FALSE` but NOT `SCENE_DIRTY%`**: Mouse movement alone (cursor-only fast path), active selections (marching ants animate after `SkipToPointer:`).

**A bare move over the canvas does not dirty the scene.** The OS moves the pointer; rings and the custom brush stamp are erased and drawn again in a dirty rectangle whose pad grows with brush size x zoom (`POINTER_get_dirty_pad%`). Feedback that reaches further (Shift crosshair, marquee, transform, rubber band) sets `SCENE_CHANGED%` in `DRAW.BAS`.

**Rule**: per-frame animations MUST render after `SkipToPointer:`. Before it they need `SCENE_DIRTY% = TRUE` every frame, and the cache is worth nothing.

**Exception — palette color cycling** (`draw-color-cycling.md`): it changes canvas content, so it *does* dirty the scene, but **only on a frame where a range actually steps** (`PCYC_tick%`), never every frame. `RENDER_layers` shows `PCYC_present&(compositeImg&)` (a cycled copy); the composite and its caches stay uncycled, and the trivial single-layer path is skipped while cycling.

**Overlay rule**: what must stay visible above the GUI goes after the second GUI composite (step 14); what must stay above the native windows, after step 17.

### Performance

- **Persistent buffers**: `COMPOSITE_BUFFER&`, `SCENE_CACHE&`, `PG_CACHE_IMG&` — allocated once, never reallocated per frame
- **GUI redraw**: `GUI_NEEDS_REDRAW%` gates all of `SCRN.GUI&`; `STATUS_NEEDS_REDRAW%` alone redraws the status bar (coordinates while moving).
- **Region-based compositing**: `COMP_DIRTY_X1/Y1/X2/Y2` track the canvas region modified per frame (set by drawing dispatch, reset in `LOOP_start`). When `COMP_DIRTY_VALID% = TRUE` and `COMPOSITE_RESULT_VALID% = TRUE`, `RENDER_layers` restricts blend compositing to the dirty rect instead of the full canvas.
- **Layer render order**: `RENDER_ORDER%()` lookup table, rebuilt when `RENDER_ORDER_DIRTY%`
- **Opacity cache**: Per-layer `opacityCacheImg&` + `opacityCacheVal%` + `contentDirty%`. Cache hit skips expensive per-pixel `_MEM` opacity loop. Only mark `contentDirty% = TRUE` when pixel content actually changes.
- **`contentDirty%` discipline**: `BLEND_invalidate_cache` does NOT mark layers `contentDirty%`. It only sets `BLEND_COMPOSITE_DIRTY%`, `RENDER_ORDER_DIRTY%`, `SCENE_DIRTY%`, and `COMPOSITE_BELOW_VALID% = FALSE`.
- **Blend composite cache**: `COMPOSITE_BELOW_CACHE&` stores composited layers below `CURRENT_LAYER%`. When only the current layer changes, layers below are restored from cache instead of re-composited. It is only fresh while `COMPOSITE_BELOW_LAYER%` is current: painting doesn't invalidate it (the stroke lands above it), so `SCREEN_render` drops it on any frame where another layer is current. Without that, an edit on a lower layer followed by selecting the cached layer again showed the old composite (2026-11-10: a fill on the background vanished when the text layer above was selected; test `layer-below-cache-stale.sh` - assert with tolerance 0, a stroke is under the default 1500).
- **Never read the OS clipboard in a render path.** `_CLIPBOARDIMAGE` fetches *and decodes* the whole clipboard image on every call. [Linux] Measured 2026-10-06 on a real desktop: ~100ms for a screenshot, versus nothing under Xvfb with an empty clipboard, so headless tests miss it. `MENUBAR_update_checkboxes` (run from `MENUBAR_render`) used to call it every frame while a menu was open, which made menu hover lag (now once per menu open). Cache any clipboard-derived UI state and refresh it on an event, never per frame.
- **Menu-open partial present** (`SCREEN_present_canvas`): the final `SCRN.CANVAS&` → window upscale is the dominant per-frame cost at high display scale. [Linux] Measured 2026-10-05 at 4× scale (864×516 viewport, 3456×2064 window) under Xvfb: ~25ms of a 33ms frame. While a menu stays open across consecutive renders, only the bounding rect of canvas pixels that changed since the last present is upscaled, found by a row-string diff against `SCREEN_PRESENT_PREV&`. With that, menu hover drops to ~0.6ms.
  - It is safe because every floating screen-0 overlay hides while `MENUBAR_is_open%`.
  - The copy is kept only while a menu is open, and is used only when `SCREEN_PRESENT_SEQ& = SCREEN_RENDER_SEQ& - 1`, so any other present path in between forces a full upscale.
  - Any new screen-0 overlay that stays visible while a menu is open breaks that assumption, so check it here.
- **True pixel shape** (`OUTPUT/PIXEL-VIEW`, `PXV_`, 2026-12-28): the view may stretch the canvas in one direction (View > TRUE PIXEL SHAPE, action 4012, `CFG.TRUE_PIXEL_SHAPE%`; view only; **an opener of an old machine's file calls `PXS_machine w, h`**, not `PXS_set`: that document shows its shape whatever the setting, `PXV_DOC%`, and the `.draw` keeps it as `PIXEL_VIEW=`), so **every canvas <-> screen sum uses both, never the zoom alone** (each is 1 when off, one is >= 1 when on): across it is `SCRN.zoom! * PXV_X!`, down `SCRN.zoom! * PXV_Y!`, in both directions of the sum (drawing and hit-testing), also for sizes such as a brush ring or a dirty rectangle. `PXV_tick` (main loop) sets the two from the switch and the document's `PXS_W` : `PXS_H`, keeps the middle of the view and fits again if the whole canvas was in view. A stretched canvas at a whole zoom is not on whole px, so sharp zoom takes over below 8x. A tool whose Shift makes a square asks `PXV_square`, a round outline `PXV_ring`; the Preview, full screen and the lightbox have two scales of their own. New overlay = test it with `true-pixel-shape.sh`'s document. Dump `PXV`, tests `true-pixel-shape.sh`, `true-pixel-shape-views.sh`.
- **Sharp zoom** (`OUTPUT/SHARP`, `SHZ_`, `native/sharp_zoom.h`, 2026-12-27, `PLANS/SHARP-ZOOM.md`): at display scale > 1 and a zoom that is not whole, `RENDER_layers` hands its picture to `SHZ_picture` between `SHZ_begin` and `SHZ_end`; `SCREEN_upscale_rect` then lets `SHZ_put` paint every enlarged px that still shows only the picture with the picture shrunk straight to screen px. What is drawn over the canvas after `SHZ_end` stays as drawn, because its px differ. Off for CRT, GRAYSCALE PREVIEW and the lightbox: **a new full-canvas view mode that changes the px after the layers are drawn goes in `SHZ_wanted%`.** ACTUAL PIXELS (4011, `Ctrl+Alt+0`) = `ZOOM_actual!` = 1 / display scale. Test `zoom-sharp.sh`, unit `DEV/sharp-zoom/unit.cpp`.
- **Native upscale** (`SCREEN_upscale_rect` → `native/upscale.h`): every canvas → window upscale (full present, menu partial, status-only / dirty-rect partials) is whole-number row copies at -O3 when screen 0 is exactly `SCRN.w × SCRN.h × displayScale` and both images are 32-bit; otherwise it falls back to the scaling `_PUTIMAGE`. [Linux] Under Xvfb at 2× (958×514 → 1916×1028): `_PUTIMAGE` ~5.8 ms a frame → 0.3 ms. It copies raw pixels (no blend): fine because the canvas is opaque and covers the window. Don't reintroduce a `_PUTIMAGE (…), SCRN.CANVAS&, 0` stretch — call the helper.
- **Measuring render cost**: `QA/tests/perf-hover.sh` (pointer sweeps over the menu bar / canvas / right column under `--perf`, per-section ms + per-thread CPU) and `perf-idle-cpu.sh`. The timed DRAW runs **without** QA's dock dump: `DOCK_DUMP` writes a file on every `DOCK_layout`, which added ~2 ms twice a frame under QA and made `SCREEN_compute_layout` look like the bottleneck (0.18 ms without it). `--perf` sections include `gui panels` / `gui menus+popups` / `gui compose` / `after SkipToPointer` / `windows+overlays` / `layout`; the log is closed after every report so a script can read it mid-run.
- **The frame caps bound hover latency, not render cost**: hover renders at `FPS_CURSOR`, and an idle loop sleeps at `FPS_IDLE`, so the first move after a pause can wait up to 1/FPS_IDLE s. Both default to 60 since R4-43 (Rick 2026-12-08: "raise them to 60, make it the default"; they were 30 / 15 from aacb28f9). Idle CPU measured the same at FPS_IDLE 60 as at 15 (the cost is QB64-PE's display thread, not the loop). A cfg saved before keeps its own values.

---

## Layer System (`GUI/LAYERS.BI` / `GUI/LAYERS.BM`)

### DRAW_LAYER Type

| Field            | Type       | Purpose                                                 |
| ---------------- | ---------- | ------------------------------------------------------- |
| zIndex           | INTEGER    | Compositing order                                       |
| imgHandle&       | LONG       | QB64 image handle for pixel data                        |
| visible          | INTEGER    | Layer visibility                                        |
| name             | STRING\*64 | Layer name                                              |
| opacity          | INTEGER    | 0–255                                                   |
| opacityLock      | INTEGER    | Prevent alpha changes                                   |
| blendMode        | INTEGER    | One of 19 blend modes                                   |
| contentDirty%    | INTEGER    | Pixel content changed — invalidates opacity cache       |
| opacityCacheImg& | LONG       | Cached opacity-adjusted image                           |
| layerType        | INTEGER    | `LAYER_TYPE_IMAGE` (0), `LAYER_TYPE_TEXT` (1), `LAYER_TYPE_GROUP` (2), `LAYER_TYPE_SYMBOL_PARENT` (3), `LAYER_TYPE_SYMBOL_CHILD` (4), `LAYER_TYPE_AI` (5), `LAYER_TYPE_CLIP` (6), `LAYER_TYPE_CODE` (7) |
| (code kinds)     |            | A type 7 layer is one of `CLAY_KIND_*` (`TOOLS/CODE-LAYER-RUN`): program 0, DRAW string 1, vector 2, RIP 3, teletext 4, 3D 5, shader 6 |
| aiDataIdx        | INTEGER    | Index into the `AI_LAYER_DATA` pool for `LAYER_TYPE_AI` layers; 0 = none. An AI layer composites like an image layer; the type drives its panel mark, tooltip, regenerate and what is saved |
| parentGroupIdx   | INTEGER    | Index of parent group in `LAYERS()` (0 = top-level)    |
| collapsed        | INTEGER    | TRUE if group is collapsed in layer panel               |
| passThrough      | INTEGER    | TRUE = pass-through blend; FALSE = isolated group blend |

Max `MAX_LAYERS` (256) layer slots; the user-facing cap is `CFG.NUM_LAYERS` (Settings → General → Maximum Layers, default 256). 19 blend modes (Normal through Divide) plus Pass Through (`BLEND_PASS_THROUGH = -1`, group-only).

`LAYER_current_image&`: Returns `LAYERS(CURRENT_LAYER%).imgHandle&` or falls back to `SCRN.PAINTING&`.

### Multi-Layer Select

| Variable                     | Type     | Purpose                                          |
| ---------------------------- | -------- | ------------------------------------------------ |
| `MULTI_SELECT_LAYERS(1 TO MAX_LAYERS)` | INTEGER  | TRUE for each selected layer index               |
| `MULTI_SELECT_COUNT%`        | INTEGER  | Number of selected layers (always ≥ 1)           |
| `MULTI_SELECT_has_any%`      | FUNCTION | Returns TRUE when `MULTI_SELECT_COUNT% > 1`      |

- **Ctrl+Click / Shift+Click**: toggle layer into/out of multi-selection
- **Plain left-click**: calls `LAYERS_select` → `MULTI_SELECT_clear` → resets to 1 layer

When 2+ layers selected: Edit operations (Clear, Fill, Flip, Scale, Rotate) and `Layer → Merge Selected` apply to all. `Select → From Selected Layers` creates a union selection mask.

Helpers: `MULTI_SELECT_clear`, `MULTI_SELECT_toggle layerIndex%`

---

## Cache Invalidation Rules

### Mark `contentDirty% = TRUE` when layer pixels actually change:
- Drawing/painting committed (brush stroke, fill, text stamp)
- `LAYERS_clear`, `LAYERS_merge_down`, `LAYERS_duplicate`
- `HISTORY_undo` / `HISTORY_redo` when they restore pixel data
- Any `_COPYIMAGE` / `_PUTIMAGE` modifying layer `imgHandle&`

**Do NOT** blanket-set `contentDirty%` on all layers in `BLEND_invalidate_cache`.

### Call `BLEND_invalidate_cache` when layer structure/visibility changes (not pixels):
- Layer added, deleted, reordered
- Visibility toggled, opacity changed, blend mode changed
- Current layer selection changed
- File loaded (`DRW_load`)
- Group created, deleted, ungrouped, or collapsed/expanded
- Pass-through mode toggled on a group

**Note**: Group layers (`LAYER_TYPE_GROUP`) have no pixel data — their `contentDirty%` should never be set.

### Scene cache boundary summary:
- Drawn **before** step 10: cached, only redrawn when `SCENE_DIRTY%`
- Drawn **after** `SkipToPointer:`: every frame that is not idle

---

## The selection's outline (`OUTPUT/ANTS`, `native/ants.h`)

`ANTS_box` / `ANTS_mask` / `ANTS_line` keep bars in window px; `ANTS_put` (in `SCREEN_upscale_rect`) paints them on screen 0, a window px thick and **outside** the selected px. At display scale 1 and in the lightbox they go straight on the canvas. List 1 (a drag's preview) goes with the scene, list 0 is new every frame. **An outline that would hide the px it is about belongs there.** Look: `ANTS_COLOR_1` / `ANTS_COLOR_2` / `ANTS_WIDTH`. Tests `marquee-thin-outline.sh`, `marquee-ants-look.sh`.

## Painting inside a selection

- A tool that writes pixels asks `SELECTION_cover%` and `OPACITY_LOCK_allows_draw%` for each one (`PAINT_pset_with_symmetry` does).
- A whole stamp goes through `CUSTOM_BRUSH_render_in` (`native/stamp_clip.h`), never `CUSTOM_BRUSH_render` on a layer.
- Anything else laid on a layer (Move Brush): `STAMP_is_kept%` / `STAMP_keep` before, `STAMP_clip` after.
- A new painting tool gets a line in `marquee-keeps-paint-in.sh` (the custom brush has `marquee-keeps-brush-in.sh`).
