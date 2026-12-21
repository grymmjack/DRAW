---
name: feedback-drawrun-never-bare
description: Never run DRAW.run (even --export / --version-like CLI runs) from the tool shell directly - it opens on Rick's desktop; use DEV/offdraw.sh
metadata:
  type: feedback
---

[Linux] The agent's shell has `DISPLAY=:1` + `WAYLAND_DISPLAY=wayland-0` - Rick's live desktop. A bare `./DRAW.run art.png --export out.bsv` opens a real window there (and, until 2026-12-21, faded in the splash).

**Why:** Rick, 2026-12-21, mid-work: "something is showing me the draw splash screen" / "so you're missing a off screen thing somewhere". Two hand checks of an exporter had been run straight from the shell; `draw-qa.sh` runs were fine (Xvfb).

**How to apply:** every ad-hoc DRAW / QB64 GUI run goes through `DEV/offdraw.sh CMD ARGS...` (own Xvfb, throwaway HOME / XDG, 100 s timeout). `env -u DISPLAY` alone makes DRAW exit 3 (no display), so it is no substitute for an export check. Related: [[feedback-qb64pe-never-bare]], [[driving-draw-gui-headless-xdotool]].
