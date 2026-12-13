---
name: qa-offscreen-wm-keys
description: [Linux] keys the QA harness sends to the window manager (Meta+Home) reach DRAW offscreen unless the bundled openbox rc binds them
metadata:
  type: project
---

[Linux] Offscreen QA runs Xvfb + openbox with qa-harness `drivers/linux-x11/openbox-rc.xml`. A key the harness sends for the WM (draw_launch's `super+Home` = KDE "park") goes to DRAW when openbox has no binding for it: DRAW read it as Home = Flip horizontal (action 315), so every offscreen test started with a flipped, unsaved canvas and new-image-dialog failed whole at File > New's "unsaved changes" (2026-12-12). It had been harmless until R4-110 (992c3dcd, key taps inside one frame now count): xdotool's tap used to be lost.

Fixed in qa-harness 8c022fb: the rc binds W-Home to a no-op. **How to apply:** if the harness ever sends another WM shortcut, bind it in that rc too. The symptom is a test that fails from its first dialog with "You have unsaved changes" — check inputs.log (`--developer`) for a FIRE you did not send. On macOS the harness already skips Meta+Home for the same reason. Related: [[qa-harness-toolkit]], [[one-local-qa-run-per-checkout]].
