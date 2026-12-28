# DRAW — Rendering & Layer System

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
3. **CRT effect** (`CRT_render`, when `CFG.CRT_ENABLED%`) — applied to the art content (transparency + layers + refimg) only, so grids/symmetry/borders/tool-previews/GUI render on top and are NOT darkened by scanlines/mask/vignette. Settings dialog: `DIALOG_CRT_open` (action 951)
4. Grid overlay
5. Symmetry guides
6. Canvas border
7. Image import preview
8. **Tool previews** (marquee, line, rect, ellipse, polygon, move, text, zoom)
9. GUI layer (`SCRN.GUI&` — toolbar, organizer, drawer panel, edit bar, status bar, palette strip, layer panel, menubar)
10. Crosshair overlay
11. Scrollbars
12. **Scene cache save** → `SCENE_CACHE&`
13. `SkipToPointer:` — fast path target for cursor-only updates
14. **Selection overlay** (marching ants) — AFTER cache, so animation doesn't invalidate it. `OUTPUT/ANTS` (`ANTS_box` / `ANTS_mask` / `ANTS_line`, `native/ants.h`): kept as bars in window px, painted onto screen 0 by `ANTS_put` in `SCREEN_upscale_rect`, a window px thick and outside the selected px; at display scale 1 and in the lightbox straight onto the canvas. List 1 (a drag's preview) goes with the scene, list 0 is new every frame. QA `marquee-thin-outline.sh`
15. **Smart Guides** — alignment lines during move tool operations (when `SMART_GUIDES.ENABLED%` and `MOVE.TRANSFORMING`)
16. Pointer cursor (`POINTER_update` + `POINTER_render`)
17. **Preview window** (`PREVIEW_render`) — before the second GUI composite so menus and overlays stay above it
18. GUI recomposite + scrollbars + contextual status bars
19. Picker loupe overlay (`PICKER_LOUPE_render`) when the picker is active
20. **Final overlay popups** — `POPUP_render_top`: every open top-stage popup of the popup registry, in z order (lightbox menu, layer blend / context menus, drawer menu, color strip size menu, dock handle menu, command palette) + the dock's hover grip. Never list a popup here by hand: see *The popup registry* in `draw-zorder.md`
21. Cursor overlay → **`SCRN.CURSOR&`** (its own layer, not baked into the scene)
22. Scale `SCRN.CANVAS&` to window (integer scaling, nearest neighbor)
23. Floating windows (Preview/Mixer/Browser) blit to screen 0 back to front by `GUI/WINZ`
    order (`SCREEN_render_windows`; a floating dock panel above one is re-copied from
    `SCRN.CANVAS&` - `WZ_reblit_panel`, see `draw-zorder.md`), then
    **`POINTER_composite_cursor_to_screen0`** blits `SCRN.CURSOR&` on top
24. `_DISPLAY`

**Cursor-on-top invariant (z-order Z1):** the pointer is drawn into a dedicated
`SCRN.CURSOR&` layer and composited to screen 0 *after* the floating windows, so it
is never buried under the Preview/Mixer/Browser. `SCRN.CURSOR&` is allocated next to
`SCRN.CANVAS&`/`SCRN.GUI&`, cleared each frame, and freed in `MAIN_shutdown`. Before
this fix the cursor was baked into `SCRN.CANVAS&` and the floating windows blit over
it. See `.claude/instructions/draw-zorder.md`.

### Scene Cache (`SCENE_CACHE&`, `SCENE_DIRTY%`)

When only the cursor moved, `SCENE_DIRTY%` stays FALSE. The renderer copies the cached scene image, then jumps to `SkipToPointer:` — skipping all layer compositing, grid rendering, and tool previews.

**What sets `SCENE_DIRTY%`**: Key press, mouse button held, GUI redraw, panning, scroll wheel, active tool states, menubar open.

**What sets `FRAME_IDLE% = FALSE` but NOT `SCENE_DIRTY%`**: Mouse movement alone (cursor-only fast path), active selections (marching ants animate after `SkipToPointer:`).

**Cursor lag fix (v0.29.0)**: `DRAW.BAS` now sets `SCENE_CHANGED% = TRUE` when the mouse moves over the canvas. This forces the full render path (with `COMPOSITE_RESULT_VALID%` caching) instead of the STATUS-ONLY / dirty-rect partial-present fast paths, which caused visible PNG cursor lag.

**Rule**: Per-frame animations MUST render after `SkipToPointer:`. Placing them before forces `SCENE_DIRTY% = TRUE` every frame, defeating the cache.

**Exception — palette color cycling** (`draw-color-cycling.md`): it changes canvas content, so it *does* dirty the scene, but **only on a frame where a range actually steps** (`PCYC_tick%`), never every frame. `RENDER_layers` shows `PCYC_present&(compositeImg&)` (a cycled copy); the composite and its caches stay uncycled, and the trivial single-layer path is skipped while cycling.

**Overlay rule**: Any overlay that must remain visible above the recomposited GUI layer belongs after the second GUI composite. The picker loupe and final popup overlays are the current examples. The preview window is the counterexample: it renders before the second GUI composite so menus, status overlays, and pickers can remain on top of it.

### Performance Patterns

- **Persistent buffers**: `COMPOSITE_BUFFER&`, `SCENE_CACHE&`, `PG_CACHE_IMG&` — allocated once, never reallocated per frame
- **Conditional GUI redraw**: `GUI_NEEDS_REDRAW%` gates toolbar/status/palette/layer re-rendering. Per-widget dirty flags allow selective rendering of individual GUI components without redrawing the entire GUI layer.
- **Region-based compositing**: `COMP_DIRTY_X1/Y1/X2/Y2` track the canvas region modified per frame (set by drawing dispatch, reset in `LOOP_start`). When `COMP_DIRTY_VALID% = TRUE` and `COMPOSITE_RESULT_VALID% = TRUE`, `RENDER_layers` restricts blend compositing to the dirty rect instead of the full canvas.
- **Status-only redraw**: When only the status bar content changes (e.g. coordinate display during mouse movement), the renderer can skip full GUI redraw and update only the status bar.
- **Layer render order**: `RENDER_ORDER%()` lookup table, rebuilt when `RENDER_ORDER_DIRTY%`
- **Opacity cache**: Per-layer `opacityCacheImg&` + `opacityCacheVal%` + `contentDirty%`. Cache hit skips expensive per-pixel `_MEM` opacity loop. Only mark `contentDirty% = TRUE` when pixel content actually changes.
- **`contentDirty%` discipline**: `BLEND_invalidate_cache` does NOT mark layers `contentDirty%`. It only sets `BLEND_COMPOSITE_DIRTY%`, `RENDER_ORDER_DIRTY%`, `SCENE_DIRTY%`, and `COMPOSITE_BELOW_VALID% = FALSE`.
- **Blend composite cache**: `COMPOSITE_BELOW_CACHE&` stores composited layers below `CURRENT_LAYER%`. When only the current layer changes, layers below are restored from cache instead of re-composited. It is only fresh while `COMPOSITE_BELOW_LAYER%` is current: painting doesn't invalidate it (the stroke lands above it), so `SCREEN_render` drops it on any frame where another layer is current. Without that, an edit on a lower layer followed by selecting the cached layer again showed the old composite (2026-11-10: a fill on the background vanished when the text layer above was selected; test `layer-below-cache-stale.sh` - assert with tolerance 0, a stroke is under the default 1500).
- **Never read the OS clipboard in a render path.** `_CLIPBOARDIMAGE` fetches *and decodes* the whole clipboard image on every call. [Linux] Measured 2026-10-06 on a real desktop: ~100ms for a screenshot, versus nothing under Xvfb with an empty clipboard, so headless tests miss it. `MENUBAR_update_checkboxes` (run from `MENUBAR_render`) used to call it every frame while a menu was open, which made menu hover lag (fixed in 2.5.1: it now asks once per menu open). Cache any clipboard-derived UI state and refresh it on an event, never per frame.
- **Menu-open partial present** (`SCREEN_present_canvas`): the final `SCRN.CANVAS&` → window upscale is the dominant per-frame cost at high display scale. [Linux] Measured 2026-10-05 at 4× scale (864×516 viewport, 3456×2064 window) under Xvfb: ~25ms of a 33ms frame. While a menu stays open across consecutive renders, only the bounding rect of canvas pixels that changed since the last present is upscaled, found by a row-string diff against `SCREEN_PRESENT_PREV&`. With that, menu hover drops to ~0.6ms.
  - It is safe because every floating screen-0 overlay hides while `MENUBAR_is_open%`.
  - The copy is kept only while a menu is open, and is used only when `SCREEN_PRESENT_SEQ& = SCREEN_RENDER_SEQ& - 1`, so any other present path in between forces a full upscale.
  - Any new screen-0 overlay that stays visible while a menu is open breaks that assumption, so check it here.
- **True pixel shape** (`OUTPUT/PIXEL-VIEW`, `PXV_`, 2026-12-28): the view may stretch the canvas in one direction, so `SCRN.zoom!` alone is no longer the scale. Across it is `SCRN.zoom! * PXV_X!`, down `SCRN.zoom! * PXV_Y!`, in both directions of the sum (drawing and hit-testing), also for sizes such as a brush ring or a dirty rectangle. `PXV_tick` (main loop) sets the two from the switch and the document's `PXS_W` : `PXS_H`, keeps the middle of the view and fits again if the whole canvas was in view. A stretched canvas at a whole zoom is not on whole px, so sharp zoom takes over below 8x. New overlay = test it with `true-pixel-shape.sh`'s document.
- **Sharp zoom** (`OUTPUT/SHARP`, `SHZ_`, `native/sharp_zoom.h`, 2026-12-27, `PLANS/SHARP-ZOOM.md`): at display scale > 1 and a zoom that is not whole, `RENDER_layers` hands its picture to `SHZ_picture` between `SHZ_begin` and `SHZ_end`; `SCREEN_upscale_rect` then lets `SHZ_put` paint every enlarged px that still shows only the picture with the picture shrunk straight to screen px. What is drawn over the canvas after `SHZ_end` stays as drawn, because its px differ. Off for CRT, GRAYSCALE PREVIEW and the lightbox (`SHZ_wanted%`). ACTUAL PIXELS = `ZOOM_actual!` = 1 / display scale. Test `zoom-sharp.sh`, unit `DEV/sharp-zoom/unit.cpp`.
- **Native upscale** (`SCREEN_upscale_rect` → `native/upscale.h`, R4-42 2026-12-08): every canvas → window upscale (full present, menu partial, status-only / dirty-rect partials) is whole-number row copies at -O3 when screen 0 is exactly `SCRN.w × SCRN.h × displayScale` and both images are 32-bit; otherwise it falls back to the scaling `_PUTIMAGE`. [Linux] Under Xvfb at 2× (958×514 → 1916×1028): `_PUTIMAGE` ~5.8 ms a frame → 0.3 ms. It copies raw pixels (no blend): fine because the canvas is opaque and covers the window. Don't reintroduce a `_PUTIMAGE (…), SCRN.CANVAS&, 0` stretch — call the helper.
- **Measuring render cost**: `QA/tests/perf-hover.sh` (pointer sweeps over the menu bar / canvas / right column under `--perf`, per-section ms + per-thread CPU) and `perf-idle-cpu.sh`. The timed DRAW runs **without** QA's dock dump: `DOCK_DUMP` writes a file on every `DOCK_layout`, which added ~2 ms twice a frame under QA and made `SCREEN_compute_layout` look like the bottleneck (0.18 ms without it). `--perf` sections include `gui panels` / `gui menus+popups` / `gui compose` / `after SkipToPointer` / `windows+overlays` / `layout`; the log is closed after every report so a script can read it mid-run.
- **The frame caps bound hover latency, not render cost**: hover renders at `FPS_CURSOR`, and an idle loop sleeps at `FPS_IDLE`, so the first move after a pause can wait up to 1/FPS_IDLE s. Both default to 60 since R4-43 (Rick 2026-12-08: "raise them to 60, make it the default"; they were 30 / 15 from aacb28f9). Idle CPU measured the same at FPS_IDLE 60 as at 15 (the cost is QB64-PE's display thread, not the loop). A cfg saved before keeps its own values.

---

## Layer System (`GUI/LAYERS.BI` / `GUI/LAYERS.BM`, ~2305 lines)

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
| layerType        | INTEGER    | `LAYER_TYPE_IMAGE` (0), `LAYER_TYPE_TEXT` (1), `LAYER_TYPE_GROUP` (2), `LAYER_TYPE_SYMBOL_PARENT` (3), `LAYER_TYPE_SYMBOL_CHILD` (4), `LAYER_TYPE_AI` (5) |
| aiDataIdx        | INTEGER    | Index into the `AI_LAYER_DATA` pool for `LAYER_TYPE_AI` layers; 0 = none. An AI layer composites exactly like an image layer — the type only drives the `[AI]` panel tag, tooltip, regenerate action, and v29 persistence |
| parentGroupIdx   | INTEGER    | Index of parent group in `LAYERS()` (0 = top-level)    |
| collapsed        | INTEGER    | TRUE if group is collapsed in layer panel               |
| passThrough      | INTEGER    | TRUE = pass-through blend; FALSE = isolated group blend |

Max `MAX_LAYERS` (256) layer slots; the user-facing cap is `CFG.NUM_LAYERS` (Settings → General → Maximum Layers, default 256). 19 blend modes (Normal through Divide) plus Pass Through (`BLEND_PASS_THROUGH = -1`, group-only).

`LAYER_current_image&`: Returns `LAYERS(CURRENT_LAYER%).imgHandle&` or falls back to `SCRN.PAINTING&`.

### Multi-Layer Select

| Variable                     | Type     | Purpose                                          |
| ---------------------------- | -------- | ------------------------------------------------ |
| `MULTI_SELECT_LAYERS(1..64)` | INTEGER  | TRUE for each selected layer index               |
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
- `WORKSPACE_UNDO_undo` / `_redo` when restoring pixel data (now via `HISTORY_undo` / `HISTORY_redo`)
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
- Rendered **before** step 12: cached → only redrawn when `SCENE_DIRTY%`
- Rendered **after** step 13 (`SkipToPointer:`): redrawn every active frame regardless
