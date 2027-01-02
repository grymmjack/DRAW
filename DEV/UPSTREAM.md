# What DRAW does differently from upstream

Everything that could bite when QB64-PE or a library we carry has a new release: what we
vendor, what we changed in it, and which of our code works around or leans on QB64-PE.

**Where it stands (2026-12-20):** nothing here stops us taking a new release. No machine
builds with a patched QB64-PE, CI included, and both vendored libraries come out of their
scripts exactly as they are in git.

```bash
DEV/upstream-check.py            # does this file still match our code and the compiler we build with?
DEV/upstream-check.py --online   # + newer releases, and upstream issues that changed state
DEV/upstream-check.py --vendor   # + pull the vendored libraries again and compare
DEV/upstream-check.py --qb64pe ~/git/qb64pe-new   # check another QB64-PE source tree
```

## The rules

1. **Never hand-edit a vendored file.** The change goes into that library's patch script, so a
   new pull keeps it.
2. **New workaround = new row here**, in the same commit: what is wrong upstream, where our code
   is, the upstream issue, how to tell when it can be removed.
3. **Prefer a fix outside the library** (as `mac-cursor` does) over patching the compiler.
   DRAW must build with a stock QB64-PE tag.
4. Before offering a patch to another project, check that it takes PRs and what it says about AI
   code. **GLFW: no AI-written code or text** ([glfw#2845](https://github.com/glfw/glfw/issues/2845)).

In the tables, `file:text` means that text must be in that file; `qb64pe/...` is the QB64-PE
source tree. The checker reads them, so keep the form, link or not.

## Taking a new QB64-PE release

1. Put the new tag in a folder of its own, beside the current one.
2. Run `DEV/upstream-check.py --online --qb64pe <that folder>`. Read the [release notes](https://github.com/QB64-Phoenix-Edition/QB64pe/releases) against the
   rows it names.
3. Build DRAW with it (`make QB64PE=<that folder>/qb64pe`) and run the tests in the rows it names,
   on the systems they say.
4. Move the farm and the CI pin (`QB64PE_BRANCH`) to the tag together. Take the tag, not main.
5. Update this file: pins, the rows that can be removed, and the tag in the links to QB64-PE's source
   (replace `blob/<old tag>/` with the new one; the checker names any left behind).

## Vendored libraries

| Library | Pinned | Where | Pull it again | Our changes |
|---|---|---|---|---|
| [RmlUi](https://github.com/mikke89/RmlUi) (MIT) | 6.3, from the fork [`grymmjack/RmlUi`](https://github.com/grymmjack/RmlUi/tree/6.3): [`includes/QB64_GJ_LIB/UX/native/vendor.sh:TAG=6.3`](../includes/QB64_GJ_LIB/UX/native/vendor.sh) | [`includes/QB64_GJ_LIB/UX/native/rmlui`](../includes/QB64_GJ_LIB/UX/native/rmlui) | Set `TAG` + `SHA256`, run `vendor.sh` | [`includes/QB64_GJ_LIB/UX/native/patch.py:PATCHES`](../includes/QB64_GJ_LIB/UX/native/patch.py), run by `vendor.sh` (it stops when a patched text is gone): a text field's caret shows only for the left button - any button's mouse-down showed it without focus, so middle-clicking (UX: reset) several fields left carets blinking in each (`WidgetTextInput.cpp` `EventId::Mousedown`; same in upstream 6.3, not filed); and an element's event controllers are attached after its value controllers - RmlUi attaches them in the order of the attributes' names, so `data-event-change` ran before `data-value` had stored the new value and `on-change=` read the one before (`ElementUtilities.cpp` `ApplyDataViewsControllers`; same in upstream 6.3, not filed; checks in `TEST/UX-STATES.BAS`). Files we don't build are left out. The version is also in [`includes/QB64_GJ_LIB/UX/native/build.sh:RMLUI_VERSION`](../includes/QB64_GJ_LIB/UX/native/build.sh) |
| [libmypaint](https://github.com/mypaint/libmypaint) (ISC) | v1.6.1: [`DEV/mypaint/vendor.sh:tag v1.6.1`](mypaint/vendor.sh) | [`native/mypaint`](../native/mypaint) | Check out the tag in `~/git/_ext/libmypaint`, run `vendor.sh` | [`DEV/mypaint/patch.py:def rep(`](mypaint/patch.py): builds as C++ without json-c / glib, clang fixes, the brush zeroed at start (a real bug: blank first stroke). Most edits stop the script when their text is gone; the json-c ones and the casts do not, so run [`DEV/mypaint/unit.cpp`](mypaint/unit.cpp) after a pull |
| [stb_image](https://github.com/nothings/stb/blob/master/stb_image.h) (public domain) | v2.34: [`includes/QB64_GJ_LIB/UX/native/stb_image.h:stb_image - v2.34`](../includes/QB64_GJ_LIB/UX/native/stb_image.h) | one file | Copy the new file over it | None known; not compared with upstream |
| [stb_truetype](https://github.com/nothings/stb/blob/master/stb_truetype.h) (public domain) | v1.28: [`native/stb_truetype.h:stb_truetype.h - v1.28`](../native/stb_truetype.h) | one file | Copy the new file over it, run [`DEV/vector/unit.cpp`](vector/unit.cpp) | None. Used by [`native/font_outline.h:stbtt_GetCodepointShape`](../native/font_outline.h) (Text to Outlines), which puts the baseline where QB64-PE's `_UPRINTSTRING` does: [`qb64pe/internal/c/parts/video/font/font.cpp:pen.y = ((FT_Pos)face->ascender * fnt->defaultHeight)`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/parts/video/font/font.cpp). [`vector-text.sh`](../QA/tests/vector-text.sh) compares the pixels |
| [Spectral.js](https://github.com/rvanwijnen/spectral.js) (MIT) | tables + mixing core, ported to BASIC | [`includes/QB64_GJ_LIB/COLOR/COLOR-PIGMENT.BI:Spectral.js`](../includes/QB64_GJ_LIB/COLOR/COLOR-PIGMENT.BI) | A port: nothing to pull | All of it |

## QB64-PE: workarounds

**Status:** `waiting` = needed until upstream changes. `keep` = harmless for good.
`can be removed` = fixed upstream, ours is no longer needed (test first).

| ID | What is wrong upstream | What we do, and where | Upstream | Leans on | Status / test |
|---|---|---|---|---|---|
| `mac-cursor` | [macOS 26] the cursor turns into the arrow on every mouse move | Hook GLFW's view to set it again: [`native/mac_cursor.h:gj_mac_cursor_keep`](../native/mac_cursor.h), called in [`DRAW.BAS:gj_mac_cursor_keep`](../DRAW.BAS) | [QB64pe#852](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/852) (the bug is GLFW's) | [`qb64pe/internal/c/parts/core/glfw/src/cocoa_window.m:- (void)cursorUpdate:`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/parts/core/glfw/src/cocoa_window.m) [`qb64pe/internal/c/parts/core/glfw/src/cocoa_window.m:- (void)mouseMoved:`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/parts/core/glfw/src/cocoa_window.m) | waiting. If a new GLFW breaks the hook the arrow is back, nothing worse expected. [`dialog-arrow-cursor.sh`](../QA/tests/dialog-arrow-cursor.sh) on the Mac |
| `mac-trackpad` | [macOS] GLFW hands a trackpad's scroll on as wheel turns (its phase is lost: DRAW cannot tell it from a wheel), and a pinch or a double-tap with two fingers (smart zoom) not at all | Hook its view: `scrollWheel:` swapped, `magnifyWithEvent:` and `smartMagnifyWithEvent:` added: [`native/mac_trackpad.h:gj_tp_start`](../native/mac_trackpad.h), read in [`INPUT/TRACKPAD.BM:SUB TRK_read`](../INPUT/TRACKPAD.BM) | not filed (a wish, not a bug) | [`qb64pe/internal/c/parts/core/glfw/src/cocoa_window.m:- (void)scrollWheel:`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/parts/core/glfw/src/cocoa_window.m) | keep. If a new GLFW breaks the hook two fingers are a wheel again. By hand on the Mac; the rest [`trackpad-gestures.sh`](../QA/tests/trackpad-gestures.sh) |
| `mac-drag-freeze` | [macOS] a drag begun just after launch freezes `_MOUSEX` | Read the pointer from the OS: [`INPUT/cursorpos.h:DRAW_global_cursor`](../INPUT/cursorpos.h), [`INPUT/MOUSE.BM:DRAW_global_cursor`](../INPUT/MOUSE.BM) | [QB64pe#774](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/774) | window sized in points or pixels: works out either | waiting. By hand: launch, drag at once |
| `mac-stale-compile` | [macOS] two compiles in one second give the earlier program | Wait for the next second: [`TOOLS/CODE-LAYER-RUN.BM:internal/temp*/qbx*.o`](../TOOLS/CODE-LAYER-RUN.BM) | [QB64pe#848](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/848) | [`qb64pe/Makefile:qbx.o`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/Makefile) | waiting. If the object moves, the wait silently does nothing: a code layer could show the previous program |
| `mac-points` | [macOS] `$RESIZE:ON` windows are sized in points, so panels look twice the size on Retina | Nothing in DRAW. QA pins DISPLAY_SCALE 1 there and skips `QA-DISPLAY-SCALE: 2` tests (qa-harness [`adapters/draw/manifest.sh`](https://github.com/grymmjack/qa-harness/blob/master/adapters/draw/manifest.sh)) | [QB64pe#789](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/789) | | waiting. When it changes: sizes change on every Mac, undo the QA pin, run [`harness-calibration.sh`](../QA/tests/harness-calibration.sh) |
| `mac-numlock` | [macOS] emulated Num Lock starts off; keypad digits have no codes of their own | Read the keypad from the device queue: [`INPUT/NUMPAD.BM:SUB NUMPAD_dev`](../INPUT/NUMPAD.BM) | [QB64pe#846](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/846) | `_BUTTONCHANGE` ids = OS key code + 1; [`qb64pe/internal/c/libqb/src/glut-emu.cpp:keyboardNumLockState`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/libqb/src/glut-emu.cpp) | waiting. [`anim-lightbox-bar.sh`](../QA/tests/anim-lightbox-bar.sh) presses Clear for it |
| `click-place` | A mouse press or release is given the place the pointer has when the event is handled (`glfwGetCursorPos` in the button callback), not where it happened: on a slow frame a click and a quick move away count beside the control | In DRAW's windows a button event keeps the place of the move before it: [`GUI/DIALOG.BM:SUB DLGM_note`](../GUI/DIALOG.BM). The main window still reads `_MOUSEX` as it comes | not filed | [`qb64pe/internal/c/libqb/src/glut-emu.cpp:ReadLogicalCursorPosition`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/libqb/src/glut-emu.cpp) | waiting. [`ux-list-slow-frame.sh`](../QA/tests/ux-list-slow-frame.sh) (reproduces it: DRAW is frozen during the click) |
| `clipboard-stale` | [Linux] `_CLIPBOARD$` now and then waits a whole second and returns the text it had before, or nothing, as if it were the new one: the `clip` library's answer (`m_cv.notify_one` in `call_callback`) can come before the reader waits for it | A read that took that long is made again: [`includes/QB64_GJ_LIB/UX/UX.BM:FUNCTION UX_clip_text$`](../includes/QB64_GJ_LIB/UX/UX.BM). **Paste through it, never `_CLIPBOARD$` itself** | [QB64pe#861](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/861), with a tested fix ([`upstream/clipboard-stale`](upstream/clipboard-stale)) | [`qb64pe/internal/c/parts/os/clipboard/clip/clip_x11.cpp:m_cv.notify_one`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/parts/os/clipboard/clip/clip_x11.cpp) | waiting. [`paste-new-text.sh`](../QA/tests/paste-new-text.sh) |
| `font-clip` | Glyphs taller than the font's stated height are cut off | The fonts themselves are patched: [`DEV/fix-font-metrics.py:hhea`](fix-font-metrics.py) | [QB64pe#702](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/702) | | waiting. A font added or updated needs the script again |
| `sound-locks` | Closing a sound read by `_MEMSOUND` could break unrelated `_MEM` | Wait for the free: [`TOOLS/ANIM-SOUND.BM:SUB ANIM_SND_let_go`](../TOOLS/ANIM-SOUND.BM) | [QB64pe#811](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/811), fixed by our [QB64pe#812](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/812) (in v4.8.0) | | can be removed. Costs only a short wait; users who build with an older QB64-PE still need it |
| `sound-24bit` | `_MEMSOUND` gives nothing for 24-bit audio | Read such WAVs ourselves: [`TOOLS/ANIM-SOUND.BM:FUNCTION ANIM_SND_wav_load&`](../TOOLS/ANIM-SOUND.BM) | not filed | | waiting. The checker can't see a fix: try a 24-bit WAV |
| `sound-ogg` | `_MEMSOUND` gives nothing for an OGG (opened with `noasync` too): its samples are kept as a chain of pieces | Decode it ourselves with the `stb_vorbis` QB64-PE links in: [`TOOLS/ANIM-SOUND.BM:FUNCTION ANIM_SND_ogg_load&`](../TOOLS/ANIM-SOUND.BM), [`native/ogg_pcm.h:stb_vorbis_decode_memory`](../native/ogg_pcm.h) | not filed | [`qb64pe/internal/c/parts/audio/audio.cpp:ma_resource_manager_data_supply_type_decoded`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/parts/audio/audio.cpp) | waiting. If QB64-PE drops or renames `stb_vorbis`, DRAW does not link: remove ours then. [`anim-sound-ogg.sh`](../QA/tests/anim-sound-ogg.sh) |
| `screen-grab` | [Linux, macOS] `_SCREENIMAGE` gives a blank picture | Use the desktop's own tool: [`GUI/CAPTURE.BI:CAPTURE_BACKEND`](../GUI/CAPTURE.BI) | not filed | | waiting. The checker can't see a fix: try `_SCREENIMAGE` |
| `drop-position` | The pointer's position is not reported during a file drag | Wait two frames, then read it: [`INPUT/DROP.BM:DROP_PENDING_FRAMES%`](../INPUT/DROP.BM) | not filed | [`qb64pe/internal/c/libqb/src/glut-emu.cpp:glfwSetDropCallback`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/libqb/src/glut-emu.cpp) | waiting. [`drag-drop-settings.sh`](../QA/tests/drag-drop-settings.sh) |
| `zombies` | [Linux, macOS] `SHELL _DONTWAIT` never collects its child | Collect them once a second: [`native/proc_alive.h:gj_reap_children`](../native/proc_alive.h), [`CORE/INSTANCE.BI:gj_reap_children`](../CORE/INSTANCE.BI) | not filed | [`qb64pe/internal/c/libqb/src/shell.cpp:pid_t pid = fork();`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/libqb/src/shell.cpp) | waiting. If QB64-PE starts waiting for its own children, ours must go: we could take them first. [`shell-children-reaped.sh`](../QA/tests/shell-children-reaped.sh) |
| `no-display` | [Linux] no display = an alert BASIC can't trap | Try the display first: [`native/display_probe.h:gj_x11_display_reachable`](../native/display_probe.h) | not filed | [`qb64pe/internal/c/libqb/src/main-thread-gui.cpp:Failed to initialize window`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/libqb/src/main-thread-gui.cpp) | waiting |
| `xwayland-scale` | [Linux, KDE Wayland] no content scale on Linux: under KWin's "apply scaling themselves" X11 apps get a desktop the Xwayland scale times bigger and must scale themselves, so Auto picked the scale for that size and KWin showed DRAW at 1 / that | Read `Xft.dpi` and scale Auto by it, the viewport's chrome from the scale KWin shows (the window-drawn widgets' cap of 4 times it): [`native/display_probe.h:gj_x11_xft_dpi`](../native/display_probe.h), [`OUTPUT/SCREEN.BM:FUNCTION SCREEN_xwayland_scale!`](../OUTPUT/SCREEN.BM), [`OUTPUT/SCALE.BM:SCREEN_XW_SCALE`](../OUTPUT/SCALE.BM) | not filed | [`qb64pe/internal/c/libqb/src/glut-emu.cpp:GLFW_PLATFORM_X11`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/libqb/src/glut-emu.cpp) (always X11 on Linux) | waiting, until QB64-PE scales by the window's content scale. [`xwayland-scale.sh`](../QA/tests/xwayland-scale.sh) |
| `udt-size` | One more `TYPE` can fail the build: "UDT must have fixed size" on a line nobody touched | Plain variables there: [`CORE/QA-SYNC.BI:plain variables, not a TYPE`](../CORE/QA-SYNC.BI) | not filed (no small repro yet) | | waiting. Seen with v4.7 / main; not tried again on v4.8.1 |
| `icon-cursor` | An icon set on a hidden window is lost, and a new `SCREEN` drops the cursor | Set them again: [`OUTPUT/SCREEN.BM:POINTER_invalidate_os_cursor`](../OUTPUT/SCREEN.BM), [`GUI/POINTER.BM:SUB POINTER_invalidate_os_cursor`](../GUI/POINTER.BM) | not filed | | keep |
| `cga-dim` | `SCREEN 1` shows the dim CGA colours; an EGA / VGA card shows the bright ones | The bright set for SCREEN 1 files: [`TOOLS/QB-GFX-IO.BM:FUNCTION QBGX_cga_palette$`](../TOOLS/QB-GFX-IO.BM) | not filed | | keep: files are for the real thing |
| `varptr-passes` | The translator starts over once for each statement that first needs a variable in conventional memory (`VARPTR$`, `SADD`): 32 `VARPTR$` statements made DRAW's build take about an hour, stuck at 90% | Every `VARPTR$` in one statement: [`TOOLS/DRAW-STR-RUN.BM:FUNCTION DSTRX_vp$`](../TOOLS/DRAW-STR-RUN.BM) | not filed | [`qb64pe/source/qb64pe.bas:cmemlist(VAL(e$)) = 1`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/source/qb64pe.bas) | keep: one statement is one pass whatever upstream does. A new `VARPTR$` / `SADD` anywhere costs a whole pass - put it in `DSTRX_vp$`'s statement |
| `varptr-shorter` | A string in conventional memory (one `VARPTR$` reads) given a value as long or shorter keeps its old length in the `VARPTR$` descriptor: `DRAW "X" + VARPTR$(s$)` then reads the new characters plus stale bytes (`qbs_set`'s "equal length or shorter" path sets `len` but not `cmem_descriptor[0]`) | Empty it first, then assign (every value is then longer, the path that updates it): [`TOOLS/DRAW-STR-RUN.BM:FUNCTION DSTRX_str$`](../TOOLS/DRAW-STR-RUN.BM) | not filed | [`qb64pe/internal/c/libqb/src/qbs.cpp:qbs_set`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/libqb/src/qbs.cpp) | remove when `qbs_set` updates `cmem_descriptor` on that path. `QA/unit/draw-str-unit.bas` (steps: the flat string vs X) fails without it |
| `mouseshow` | Since 4.8.1 a bare `_MOUSESHOW` keeps the last shape | Always `_MOUSESHOW "DEFAULT"` | [QB64pe#843](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/843), done on purpose | | keep. [`dialog-arrow-cursor.sh`](../QA/tests/dialog-arrow-cursor.sh) fails on a bare call |
| `blend-clear` | `_BLEND` onto an empty (alpha 0) pixel darkens a see-through color: DBFFFFFF comes out DBDBDBDB | Composite by hand: [`TOOLS/BAND-FILL.BM:onto an empty pixel darkens`](../TOOLS/BAND-FILL.BM) | not reported | nothing | keep; `fill-bands.sh` (the fade check) |

**Known, with nothing in our code:** [macOS] `_KEYDOWN` can crash while a key goes down or up (no lock
round QB64-PE's `keyheld_buffer`, not filed). [Linux] `_CLIPBOARDIMAGE` misreads palette PNGs with
transparency (not filed). `GET` in `SCREEN 1` with a width that is no multiple of 4 stores a stale
value as each row's last byte (libqb.cpp `sub_graphics_get`, v4.8.1, not filed): DRAW packs its own
arrays, and `QA/unit/qb-gfx-unit.bas` compares SCREEN 1 only at widths of 4, 8, ...

## Other programs' faults we write around

| ID | What is wrong | Ours | Upstream | Take it out when |
|---|---|---|---|---|
| `poppler-mask` | [Linux] poppler's cairo output (GNOME's PDF viewer, `pdftocairo`) paints a stroked line solid when a soft mask is set; a fill or a form gets the mask. Ghostscript is right (seen 2026-12-24) | [`TOOLS/VECTOR-PDF.BM:poppler's cairo viewers forget`](../TOOLS/VECTOR-PDF.BM): a faded stroke goes in a form | not filed | [`vector-fade-files.sh`](../QA/tests/vector-fade-files.sh) passes without it; harmless to keep |
| `rmlui-slider-float` | RmlUi's `input type=range` counts in single precision: with min -60 and step 0.05 its change event gives -2.9 back as -2.899998 (6.3, seen 2026-12-30) | [`includes/QB64_GJ_LIB/UX/native/ux_events.cpp:data-binding-override-value`](../includes/QB64_GJ_LIB/UX/native/ux_events.cpp), `Listener::ProcessEvent`: the event carries the step's own number | not filed | [`code-layer-slider-steps.sh`](../QA/tests/code-layer-slider-steps.sh) passes without it; harmless to keep |

## Code tied to QB64-PE's insides

Not workarounds: features that use parts QB64-PE does not promise to keep.

| ID | What | Ours | Leans on | If it changes |
|---|---|---|---|---|
| `pen-tablet` | Pen pressure hooks the program's window | [`includes/QB64_GJ_LIB/PRESSURE_DEVICE/pressure_device.h:pd_sendEvent`](../includes/QB64_GJ_LIB/PRESSURE_DEVICE/pressure_device.h) | `_WINDOWHANDLE`; [`qb64pe/internal/c/parts/core/glfw/src/cocoa_window.m:@interface GLFWWindow : NSWindow`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/parts/core/glfw/src/cocoa_window.m) | The pen draws like a mouse. By hand, with a tablet, on each OS |
| `key-codes` | Key numbers read off QB64-PE (they moved once already, with GLFW) | [`_COMMON.BI:KEY_LSUPER&    = 100311`](../_COMMON.BI), [`INPUT/NUMPAD.BI:100256`](../INPUT/NUMPAD.BI) | `_KEYDOWN` codes | Shortcuts go dead: [`keyboard-singles.sh`](../QA/tests/keyboard-singles.sh), [`seam-f12-central.sh`](../QA/tests/seam-f12-central.sh) |
| `gl-only-when-asked` | Shaders run in `SUB _GL`, which is in the display order only while one waits | [`TOOLS/SHADER.BM:SUB SHD_order`](../TOOLS/SHADER.BM), [`TOOLS/SHADER.BM:FUNCTION SHD_run%`](../TOOLS/SHADER.BM), [`DRAW.BAS:_DISPLAYORDER`](../DRAW.BAS), [`native/shader_pass.h:shp_drain`](../native/shader_pass.h) | With `_GLRENDER` left out of `_DISPLAYORDER` the program is not stopped for `SUB _GL` each frame, though the SUB exists; the program is held still while it runs (no lock needed); glad's OpenGL is included before our header; the SUB's GL state may be changed as long as it is put back | Every frame slows down, or shaders do nothing: [`shader-layer.sh`](../QA/tests/shader-layer.sh), [`layer-effects.sh`](../QA/tests/layer-effects.sh) |
| `windows-gcc` | [Windows] the UX library is built with QB64-PE's own compiler | [`includes/QB64_GJ_LIB/UX/native/build.sh:internal/c/c_compiler/bin`](../includes/QB64_GJ_LIB/UX/native/build.sh) (make, CI), [`includes/QB64_GJ_LIB/UX/native/build.bat:c_compiler`](../includes/QB64_GJ_LIB/UX/native/build.bat) (the library by itself) | that folder | The Windows build stops |
| `unused-vars` | make and CI fail on unused variables, read from the compiler's text | [`DEV/check-unused-vars.sh:warning: Unused variable`](check-unused-vars.sh) | [`qb64pe/source/qb64pe.bas:"Unused variable"`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/source/qb64pe.bas) | The check passes without checking |

## Done upstream, nothing left here

[QB64pe#701](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/701) (GLFW, with `_MOUSECURSOR`: DRAW needs it), [QB64pe#786](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/786) (window sizes / DPI: our own Windows
DPI code is gone), the `#include <cstdlib>` CI added to QB64-PE on Windows (v4.8.1 has it in
[`qb64pe/internal/c/parts/audio/framework.h:#include <cstdlib>`](https://github.com/QB64-Phoenix-Edition/QB64pe/blob/v4.8.1/internal/c/parts/audio/framework.h); step removed 2026-12-20), [QB64pe#752](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/752) (the Linux package list CI uses). [`DEV/qb64pe-retina-hidpi-fix/`](qb64pe-retina-hidpi-fix/) is a
patch for the old pre-GLFW QB64-PE, kept as history: do not apply it.
[QB64pe#829](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/829) and [QB64pe#830](https://github.com/QB64-Phoenix-Edition/QB64pe/issues/830) are about QB4.5 compatibility ([`DEV/qb45-compat`](qb45-compat)), not DRAW's build.
