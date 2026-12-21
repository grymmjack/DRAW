---
name: ui-scale-pinned-by-workspace
description: "UI Scale does nothing / Auto picks the wrong scale" = (1) the active workspace fixes every panel scale, (2) [Linux KDE Wayland] a 200% second screen makes Xwayland double the desktop DRAW sees; check both before debugging scaling code
metadata:
  type: project
---

Rick 2026-12-20: "i can't scale the UI any more ... it seems to make no difference except the menu bar".
Cause: his active user workspace `default-2` (`~/.local/share/DRAW/WORKSPACES/default-2.workspace`)
had every `*_PANEL_SCALE` / `*_SCALE` in `[PANELS]` at a fixed number (3, Toolbox / Organizer /
Drawer 6, Preview / Browser 1.5), while DRAW.cfg had them all 0 (Auto). The workspace overlay wins
([[workspace-remember-whole-layout]]), and only an Auto (0) panel follows UI Scale - so only the
unpinned chrome (menu bar) moved. Not a code bug: Settings > PANELS > Panel Scale > SET ALL > AUTO
(then OK) wrote 0s into the workspace and everything followed UI Scale again (reproduced on Xvfb
with a copy of the workspace in a scratch WORKSPACES_DIR, 2026-12-20).

**Why:** a scale report looks like a regression but is usually the workspace layer.
**How to apply:** when UI Scale / a panel scale "does nothing", first read `WORKSPACE=` in the user's
DRAW.cfg and that workspace file's `[PANELS]` scales; reproduce with the workspace copied into a
scratch `WORKSPACES_DIR` ([[qa-user-workspaces-override-builtins]], [[feedback-test-with-user-profile]]).

**Second cause, same day (the real one for the "Auto is wrong" half) - [Linux, KDE Plasma 6 Wayland]:**
Rick streams a 2nd screen to an iPad (Sunshine "phone-display", output `Virtual-iPad`, 200%) next to
his 4K LG at 100%. QB64-PE forces GLFW onto X11 (glut-emu.cpp `GLFW_PLATFORM_X11`), so DRAW is an
Xwayland client. With KDE's "Legacy applications (X11): Apply scaling themselves", KWin set
`[Xwayland] Scale=2` in kwinrc and `Xft.dpi: 192`: `xrandr --listmonitors` showed HDMI-A-1 as
7680x4320, DRAW's probe `raw=7680x4320` -> no preset (4K = 4x) -> algorithm capped at autoMax 4 ->
4x in X px, which KWin shows at half size on the 100% monitor. Fix (Rick chose it, confirmed):
"Scaled by the system" -> kwinrc Scale line gone, Xft.dpi 96, `raw=3840x2160`, 4x again.
Documented in docs/MANUAL/12-settings.md "When the scale looks wrong". A DRAW-side fix (scale from
raw / Xft.dpi*96, then x that factor) was offered, not built.
Probe without a window: `DRAW_HEADLESS=1 QB64PE_LOG_HANDLERS=console QB64PE_LOG_LEVEL=Information
./DRAW.run --config <copy> --option LINUX_HIDPI_SCALE=TRUE` logs `raw=WxH` (headless skips xrdb).
