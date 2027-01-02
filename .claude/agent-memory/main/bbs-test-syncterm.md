---
name: bbs-test-syncterm
description: See exported ANSI / sixel / RIP / IGS / PETSCII in real SyncTERM - DEV/bbs-test.py (five local telnet ports) and syncterm-dev
metadata:
  type: reference
---

`DEV/bbs-test.py FOLDER` (Rick asked for it 2027-01-01) serves a folder on 127.0.0.1:2323-2327 and opens SyncTERM with a list of
its own, one line for each kind of screen; W = show a file again each time it is exported.

- [Linux] Rick's `/usr/local/bin/syncterm` is 1.10a (Sep 2026): **no IGS**, no UTF-8 entry. `~/.local/bin/syncterm-dev` is the
  author's 2.0beta build (2026-12-31, GitLab artifact, links in the source's docs/HACKING.adoc); the script takes it first.
- On a hidden screen (Xvfb, no window manager) 2.0beta takes keys only after `xdotool windowfocus`; set `SDL_AUDIODRIVER=dummy
  PULSE_SERVER=none`. Screenshots with `scrot`: Homebrew's `import` has no X11.
- SyncTERM's status line leaves 24 rows: that is what it tells the board (NAWS).
- IGS checks: compare with it by eye and behavior only, its code stays unread for ours.
